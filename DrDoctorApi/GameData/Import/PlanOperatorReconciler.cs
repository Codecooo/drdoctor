using System.Text.Json;
using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using DrDoctorApi.Plans;
using Microsoft.EntityFrameworkCore;

namespace DrDoctorApi.GameData.Import;

public sealed class PlanOperatorReconciler(
    IDbContextFactory<ApplicationDbContext> dbContextFactory,
    ILogger<PlanOperatorReconciler> logger)
{
    public async Task<PlanOperatorReconciliationReport> ReconcileAsync(
        CancellationToken cancellationToken = default)
    {
        await using var readContext = await dbContextFactory.CreateDbContextAsync(cancellationToken);
        var knownOperatorIds = (await readContext.Operators
                .AsNoTracking()
                .Select(op => op.Id)
                .ToListAsync(cancellationToken))
            .ToHashSet(StringComparer.Ordinal);

        var plans = await readContext.Plans
            .AsNoTracking()
            .Select(plan => new { plan.Id, plan.Content })
            .ToListAsync(cancellationToken);

        var serializerOptions = PlanDocumentJson.CreateOptions();
        var updated = 0;
        var unchanged = 0;
        var failures = new List<PlanOperatorReconciliationFailure>();

        foreach (var plan in plans)
        {
            cancellationToken.ThrowIfCancellationRequested();

            PlanDocumentDto? document;
            try
            {
                document = plan.Content.Deserialize<PlanDocumentDto>(serializerOptions);
            }
            catch (JsonException exception)
            {
                var reason = $"Malformed plan JSON content: {exception.Message}";
                logger.LogWarning("Cannot reconcile plan {PlanId}: {Reason}", plan.Id, reason);
                failures.Add(new PlanOperatorReconciliationFailure(plan.Id, reason));
                continue;
            }

            if (!PlanOperatorExtractor.TryExtract(document, out var desired, out var extractionError))
            {
                var reason = extractionError ?? "Invalid plan document placements.";
                logger.LogWarning("Cannot reconcile plan {PlanId}: {Reason}", plan.Id, reason);
                failures.Add(new PlanOperatorReconciliationFailure(plan.Id, reason));
                continue;
            }

            var missingOperatorIds = desired.Keys
                .Where(operatorId => !knownOperatorIds.Contains(operatorId))
                .OrderBy(id => id, StringComparer.Ordinal)
                .ToList();
            if (missingOperatorIds.Count > 0)
            {
                var reason = $"Plan references missing catalog operator ID(s): {string.Join(", ", missingOperatorIds)}";
                logger.LogWarning("Cannot reconcile plan {PlanId}: {Reason}", plan.Id, reason);
                failures.Add(new PlanOperatorReconciliationFailure(plan.Id, reason));
                continue;
            }

            await using var writeContext = await dbContextFactory.CreateDbContextAsync(cancellationToken);
            var existingRows = await writeContext.PlanOperators
                .AsTracking()
                .Where(po => po.PlanId == plan.Id)
                .ToListAsync(cancellationToken);

            var existingMap = existingRows.ToDictionary(po => po.OperatorId, StringComparer.Ordinal);
            var isIdentical = existingMap.Count == desired.Count &&
                desired.All(kvp =>
                    existingMap.TryGetValue(kvp.Key, out var existingRow) &&
                    existingRow.FirstDeploymentOrder == kvp.Value);

            if (isIdentical)
            {
                unchanged++;
                continue;
            }

            await using var transaction = writeContext.Database.IsRelational()
                ? await writeContext.Database.BeginTransactionAsync(cancellationToken)
                : null;

            foreach (var existingRow in existingRows)
            {
                if (!desired.TryGetValue(existingRow.OperatorId, out var desiredOrder))
                {
                    writeContext.PlanOperators.Remove(existingRow);
                }
                else if (existingRow.FirstDeploymentOrder != desiredOrder)
                {
                    existingRow.FirstDeploymentOrder = desiredOrder;
                }
            }

            foreach (var (operatorId, firstOrder) in desired)
            {
                if (!existingMap.ContainsKey(operatorId))
                {
                    writeContext.PlanOperators.Add(new PlanOperator
                    {
                        PlanId = plan.Id,
                        OperatorId = operatorId,
                        FirstDeploymentOrder = firstOrder
                    });
                }
            }

            await writeContext.SaveChangesAsync(cancellationToken);
            if (transaction is not null)
            {
                await transaction.CommitAsync(cancellationToken);
            }

            updated++;
        }

        return new PlanOperatorReconciliationReport(
            plans.Count,
            updated,
            unchanged,
            failures);
    }
}
