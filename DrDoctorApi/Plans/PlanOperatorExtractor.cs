using DrDoctorApi.Contracts.Plans;

namespace DrDoctorApi.Plans;

public static class PlanOperatorExtractor
{
    public static bool TryExtract(
        PlanDocumentDto? document,
        out IReadOnlyDictionary<string, int> operatorOrders,
        out string? errorReason)
    {
        var result = new Dictionary<string, int>(StringComparer.Ordinal);
        if (document is null)
        {
            operatorOrders = result;
            errorReason = "Plan content document is null.";
            return false;
        }

        if (document.Placements is null)
        {
            operatorOrders = result;
            errorReason = "Plan content placements array is null.";
            return false;
        }

        for (var i = 0; i < document.Placements.Count; i++)
        {
            var placement = document.Placements[i];
            if (placement is null)
            {
                operatorOrders = new Dictionary<string, int>(StringComparer.Ordinal);
                errorReason = $"Placement at index {i} is null.";
                return false;
            }

            if (string.IsNullOrWhiteSpace(placement.OperatorId))
            {
                operatorOrders = new Dictionary<string, int>(StringComparer.Ordinal);
                errorReason = $"Placement at index {i} has an empty operatorId.";
                return false;
            }

            var operatorId = placement.OperatorId.Trim();
            var deploymentOrder = placement.DeploymentOrder is > 0
                ? placement.DeploymentOrder.Value
                : i + 1;

            if (result.TryGetValue(operatorId, out var existingOrder))
            {
                if (deploymentOrder < existingOrder)
                {
                    result[operatorId] = deploymentOrder;
                }
            }
            else
            {
                result[operatorId] = deploymentOrder;
            }
        }

        operatorOrders = result;
        errorReason = null;
        return true;
    }
}
