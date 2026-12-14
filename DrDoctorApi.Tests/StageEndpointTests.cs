using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using DrDoctorApi.Contracts.Stages;
using DrDoctorApi.Endpoints;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace DrDoctorApi.Tests;

public sealed class StageEndpointTests
{
    [Fact]
    public async Task Stage_list_is_paginated_filtered_and_does_not_include_stage_documents()
    {
        await using var app = await CreateAppAsync();
        using var client = app.GetTestClient();

        var response = await client.GetAsync("/api/stages?page=1&pageSize=1&category=MAIN");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        using var result = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        var root = result.RootElement;
        Assert.Equal(1, root.GetProperty("page").GetInt32());
        Assert.Equal(1, root.GetProperty("pageSize").GetInt32());
        Assert.Equal(2, root.GetProperty("totalCount").GetInt32());
        Assert.Equal(2, root.GetProperty("totalPages").GetInt32());
        var item = Assert.Single(root.GetProperty("items").EnumerateArray().ToArray());
        Assert.Equal("stage-a", item.GetProperty("stageId").GetString());
        Assert.False(item.TryGetProperty("data", out _));
    }

    [Fact]
    public async Task Stage_detail_returns_normalized_document_and_source_metadata()
    {
        await using var app = await CreateAppAsync();
        using var client = app.GetTestClient();

        var response = await client.GetAsync("/api/stages/stage-a");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var detail = await response.Content.ReadFromJsonAsync<StageDetailDto>();
        Assert.NotNull(detail);
        Assert.Equal("stage-a", detail.StageId);
        Assert.Equal("MAIN", detail.Category);
        Assert.Equal("partial", detail.Status);
        Assert.Equal(3, detail.SchemaVersion);
        Assert.Equal("source-revision", detail.SourceRevision);
        Assert.Equal("stage-content-hash", detail.ContentHash);
        Assert.Equal("stage-a", detail.Data.GetProperty("metadata").GetProperty("id").GetString());
    }

    [Fact]
    public async Task Stage_detail_returns_not_found_for_unknown_stage()
    {
        await using var app = await CreateAppAsync();
        using var client = app.GetTestClient();

        var response = await client.GetAsync("/api/stages/not-imported");

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task Stage_list_rejects_out_of_range_pagination()
    {
        await using var app = await CreateAppAsync();
        using var client = app.GetTestClient();

        var response = await client.GetAsync("/api/stages?page=0&pageSize=101");

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var problem = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        Assert.Equal(400, problem.RootElement.GetProperty("status").GetInt32());
    }

    private static async Task<WebApplication> CreateAppAsync()
    {
        var builder = WebApplication.CreateBuilder();
        builder.WebHost.UseTestServer();
        builder.Services.AddDbContextFactory<ApplicationDbContext>(options =>
            options.UseInMemoryDatabase(Guid.NewGuid().ToString()));
        builder.Services.AddAuthorization();

        var app = builder.Build();
        app.UseAuthorization();
        app.MapStageEndpoints();

        await using var context = await app.Services
            .GetRequiredService<IDbContextFactory<ApplicationDbContext>>()
            .CreateDbContextAsync();
        context.Stages.AddRange(
            CreateStage("stage-a", "MAIN"),
            CreateStage("stage-b", "SIDE"),
            CreateStage("stage-c", "MAIN"));
        await context.SaveChangesAsync();

        await app.StartAsync();
        return app;
    }

    private static Stage CreateStage(string stageId, string category) => new()
    {
        StageId = stageId,
        Code = $"{stageId}-code",
        Name = $"{stageId} name",
        Category = category,
        Status = "partial",
        Data = JsonSerializer.SerializeToElement(new { metadata = new { id = stageId } }),
        ContentHash = "stage-content-hash",
        SchemaVersion = 3,
        SourceRevision = "source-revision",
        UpdatedAt = DateTimeOffset.UtcNow
    };
}
