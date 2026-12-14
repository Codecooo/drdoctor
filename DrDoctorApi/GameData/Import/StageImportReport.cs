namespace DrDoctorApi.GameData.Import;

public sealed record StageImportFailure(string StageId, string Output, string Reason);

public sealed record StageImportReport(
    string CompilerVersion,
    string SourceRevision,
    int Imported,
    int Updated,
    int Unchanged,
    int Skipped,
    IReadOnlyList<StageImportFailure> Failures)
{
    public int Failed => Failures.Count;
}
