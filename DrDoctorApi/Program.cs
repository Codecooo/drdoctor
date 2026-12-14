using System.Data.Common;
using System.Text.Json;
using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Endpoints;
using DrDoctorApi.GameData.Import;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Scalar.AspNetCore;

var isStageImport = args.Length > 0 && args[0] == "--import-stages";
if (isStageImport && args.Length != 2)
{
    Console.Error.WriteLine("Usage: dotnet run -- --import-stages <compiler-output-directory>");
    return 2;
}

var builder = WebApplication.CreateBuilder(isStageImport ? Array.Empty<string>() : args);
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

if (isStageImport)
{
    try
    {
        var importer = app.Services.GetRequiredService<StageDataImporter>();
        var report = await importer.ImportAsync(args[1]);
        Console.WriteLine(
            $"Stage import finished: {report.Imported} imported, {report.Updated} updated, " +
            $"{report.Unchanged} unchanged, {report.Skipped} skipped, {report.Failed} failed " +
            $"(compiler {report.CompilerVersion}, schema 3, source {report.SourceRevision}).");

        foreach (var failure in report.Failures)
        {
            Console.Error.WriteLine(
                $"Failed stage {failure.StageId} ({failure.Output}): {failure.Reason}");
        }

        return report.Failed == 0 ? 0 : 1;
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
        app.Logger.LogError(exception, "Stage import could not be completed.");
        Console.Error.WriteLine($"Stage import failed: {exception.Message}");
        return 1;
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
app.MapPlanEndpoints();

await app.RunAsync();
return 0;
