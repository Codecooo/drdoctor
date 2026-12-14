using System.Data.Common;
using System.Text.Json;
using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Endpoints;
using DrDoctorApi.GameData.Import;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using DrDoctorApi.Storage;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Scalar.AspNetCore;

var importMode = args.Length > 0 ? args[0] : null;
var isImportCommand = importMode is "--import-stages" or "--import-operators" or "--import-game-data";
if (isImportCommand && args.Length != 2)
{
    Console.Error.WriteLine(
        $"Usage: dotnet run -- {importMode} <compiler-output-directory>");
    return 2;
}

var builder = WebApplication.CreateBuilder(isImportCommand ? Array.Empty<string>() : args);
builder.WebHost.ConfigureKestrel(options =>
    options.Limits.MaxRequestBodySize = 1024 * 1024);

var connectionString = builder.Configuration.GetConnectionString("DefaultConnection");
if (string.IsNullOrWhiteSpace(connectionString))
{
    throw new InvalidOperationException(
        "Connection string 'DefaultConnection' is required. Set ConnectionStrings__DefaultConnection.");
}

builder.Services.AddDbContextFactory<ApplicationDbContext>(options =>
    options.UseNpgsql(connectionString));
builder.Services.AddSingleton<StageDataImporter>();
builder.Services.AddSingleton<OperatorDataImporter>();
builder.Services.AddSingleton<PlanOperatorReconciler>();
builder.Services.AddSingleton<GameDataImporter>();
builder.Services.Configure<ThumbnailStorageOptions>(
    builder.Configuration.GetSection(ThumbnailStorageOptions.SectionName));
builder.Services.AddSingleton<IPlanThumbnailStorage, LocalPlanThumbnailStorage>();

builder.Services
    .AddIdentityCore<ApplicationUser>(options => options.User.RequireUniqueEmail = true)
    .AddEntityFrameworkStores<ApplicationDbContext>()
    .AddSignInManager()
    .AddApiEndpoints();

builder.Services
    .AddAuthentication(IdentityConstants.BearerScheme)
    .AddBearerToken(IdentityConstants.BearerScheme, options =>
    {
        options.BearerTokenExpiration = TimeSpan.FromHours(1);
        options.RefreshTokenExpiration = TimeSpan.FromDays(14);
    });
builder.Services.AddAuthorization();
builder.Services.ConfigureHttpJsonOptions(options =>
    PlanDocumentJson.Configure(options.SerializerOptions));

builder.Services.AddOpenApi();

var app = builder.Build();

if (isImportCommand)
{
    try
    {
        var inputDirectory = args[1];
        switch (importMode)
        {
            case "--import-stages":
            {
                var importer = app.Services.GetRequiredService<StageDataImporter>();
                var report = await importer.ImportAsync(inputDirectory);
                PrintStageReport(report);
                return report.Failed == 0 ? 0 : 1;
            }
            case "--import-operators":
            {
                var operatorImporter = app.Services.GetRequiredService<OperatorDataImporter>();
                var reconciler = app.Services.GetRequiredService<PlanOperatorReconciler>();
                var opReport = await operatorImporter.ImportAsync(inputDirectory);
                PrintOperatorReport(opReport);
                var recReport = await reconciler.ReconcileAsync();
                PrintReconciliationReport(recReport);
                return opReport.Failed == 0 && recReport.Failed == 0 ? 0 : 1;
            }
            case "--import-game-data":
            {
                var gameDataImporter = app.Services.GetRequiredService<GameDataImporter>();
                var report = await gameDataImporter.ImportAsync(inputDirectory);
                PrintStageReport(report.Stages);
                PrintOperatorReport(report.Operators);
                PrintReconciliationReport(report.Reconciliation);
                return report.HasFailures ? 1 : 0;
            }
            default:
                return 2;
        }
    }
    catch (Exception exception) when (
        exception is IOException or
        UnauthorizedAccessException or
        ArgumentException or
        InvalidDataException or
        JsonException or
        InvalidOperationException or
        DbException)
    {
        app.Logger.LogError(exception, "Game data import could not be completed.");
        Console.Error.WriteLine($"Import failed: {exception.Message}");
        return 1;
    }
}

static void PrintStageReport(StageImportReport report)
{
    Console.WriteLine(
        $"Stage import finished: {report.Imported} imported, {report.Updated} updated, " +
        $"{report.Unchanged} unchanged, {report.Skipped} skipped, {report.Failed} failed " +
        $"(compiler {report.CompilerVersion}, schema 3, source {report.SourceRevision}).");

    foreach (var failure in report.Failures)
    {
        Console.Error.WriteLine(
            $"Failed stage {failure.StageId} ({failure.Output}): {failure.Reason}");
    }
}

static void PrintOperatorReport(OperatorImportReport report)
{
    Console.WriteLine(
        $"Operator import finished: {report.Imported} imported, {report.Updated} updated, " +
        $"{report.Unchanged} unchanged, {report.Skipped} skipped, {report.Failed} failed " +
        $"(compiler {report.CompilerVersion}, schema {report.OperatorSchemaVersion}, source {report.SourceRevision ?? "none"}).");

    foreach (var failure in report.Failures)
    {
        Console.Error.WriteLine(
            $"Failed operator {failure.OperatorId} ({failure.Output}): {failure.Reason}");
    }
}

static void PrintReconciliationReport(PlanOperatorReconciliationReport report)
{
    Console.WriteLine(
        $"Plan operator reconciliation finished: {report.PlansChecked} checked, " +
        $"{report.PlansUpdated} updated, {report.PlansUnchanged} unchanged, {report.Failed} failed.");

    foreach (var failure in report.Failures)
    {
        Console.Error.WriteLine(
            $"Failed plan reconciliation {failure.PlanId}: {failure.Reason}");
    }
}

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
    app.MapScalarApiReference();
}

app.UseHttpsRedirection();
app.UseAuthentication();
app.UseAuthorization();

app.MapGroup("/api/auth").MapIdentityApi<ApplicationUser>();
app.MapStageEndpoints();
app.MapOperatorEndpoints();
app.MapTagEndpoints();
app.MapPlanEndpoints();
app.MapStarEndpoints();
app.MapCommentEndpoints();
app.MapPlanThumbnailEndpoints();

await app.RunAsync();
return 0;
