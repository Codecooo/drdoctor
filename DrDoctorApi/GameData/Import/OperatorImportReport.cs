namespace DrDoctorApi.GameData.Import;

public sealed record OperatorImportFailure(string OperatorId, string Output, string Reason);

public sealed record OperatorImportReport(
    string CompilerVersion,
    int OperatorSchemaVersion,
    string? SourceRevision,
    int Imported,
    int Updated,
    int Unchanged,
    int Skipped,
    IReadOnlyList<OperatorImportFailure> Failures)
{
    public int Failed => Failures.Count;
}

public sealed record PlanOperatorReconciliationFailure(Guid PlanId, string Reason);

public sealed record PlanOperatorReconciliationReport(
    int PlansChecked,
    int PlansUpdated,
    int PlansUnchanged,
    IReadOnlyList<PlanOperatorReconciliationFailure> Failures)
{
    public int Failed => Failures.Count;
}

public sealed record GameDataImportReport(
    StageImportReport Stages,
    OperatorImportReport Operators,
    PlanOperatorReconciliationReport Reconciliation)
{
    public bool HasFailures =>
        Stages.Failed > 0 ||
        Operators.Failed > 0 ||
        Reconciliation.Failed > 0;
}
