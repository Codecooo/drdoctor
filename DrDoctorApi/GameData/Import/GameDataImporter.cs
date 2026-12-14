namespace DrDoctorApi.GameData.Import;

public sealed class GameDataImporter(
    StageDataImporter stageImporter,
    OperatorDataImporter operatorImporter,
    PlanOperatorReconciler reconciler)
{
    public async Task<GameDataImportReport> ImportAsync(
        string inputDirectory,
        CancellationToken cancellationToken = default)
    {
        var stageReport = await stageImporter.ImportAsync(inputDirectory, cancellationToken);
        var operatorReport = await operatorImporter.ImportAsync(inputDirectory, cancellationToken);
        var reconciliationReport = await reconciler.ReconcileAsync(cancellationToken);

        return new GameDataImportReport(
            stageReport,
            operatorReport,
            reconciliationReport);
    }
}
