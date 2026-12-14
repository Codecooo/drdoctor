using DrDoctorApi.Contracts.Stages;
using DrDoctorApi.Persistence;
using Microsoft.EntityFrameworkCore;

namespace DrDoctorApi.Endpoints;

public static class StageEndpoints
{
    private const int DefaultPageSize = 20;
    private const int MaximumPageSize = 100;

    public static IEndpointRouteBuilder MapStageEndpoints(this IEndpointRouteBuilder endpoints)
    {
        var stages = endpoints.MapGroup("/api/stages")
            .WithTags("Stages")
            .AllowAnonymous();

        stages.MapGet("/", ListAsync)
            .WithName("ListStages")
            .Produces<PaginatedResponseDto<StageListItemDto>>(StatusCodes.Status200OK)
            .ProducesValidationProblem();
        stages.MapGet("/{stageId}", GetAsync)
            .WithName("GetStage")
            .Produces<StageDetailDto>(StatusCodes.Status200OK)
            .Produces(StatusCodes.Status404NotFound);

        return endpoints;
    }

    private static async Task<IResult> ListAsync(
        ApplicationDbContext dbContext,
        int? page,
        int? pageSize,
        string? category,
        CancellationToken cancellationToken)
    {
        var selectedPage = page ?? 1;
        var selectedPageSize = pageSize ?? DefaultPageSize;
        var errors = new Dictionary<string, string[]>();

        if (selectedPage < 1)
        {
            errors["page"] = ["Page must be greater than or equal to 1."];
        }

        if (selectedPageSize < 1 || selectedPageSize > MaximumPageSize)
        {
            errors["pageSize"] = [$"Page size must be between 1 and {MaximumPageSize}."];
        }

        var offset = (long)(selectedPage - 1) * selectedPageSize;
        if (offset > int.MaxValue)
        {
            errors["page"] = ["Requested page is outside the supported range."];
        }

        if (errors.Count > 0)
        {
            return Results.ValidationProblem(errors);
        }

        var query = dbContext.Stages.AsNoTracking();
        if (!string.IsNullOrWhiteSpace(category))
        {
            var selectedCategory = category.Trim();
            query = query.Where(stage => stage.Category == selectedCategory);
        }

        var totalCount = await query.CountAsync(cancellationToken);
        var items = await query
            .OrderBy(stage => stage.StageId)
            .Skip((int)offset)
            .Take(selectedPageSize)
            .Select(stage => new StageListItemDto(
                stage.StageId,
                stage.Code,
                stage.Name,
                stage.Category,
                stage.Status,
                stage.SchemaVersion,
                stage.SourceRevision,
                stage.UpdatedAt))
            .ToListAsync(cancellationToken);

        var totalPages = (int)Math.Ceiling(totalCount / (double)selectedPageSize);
        return Results.Ok(new PaginatedResponseDto<StageListItemDto>(
            items,
            selectedPage,
            selectedPageSize,
            totalCount,
            totalPages));
    }

    private static async Task<IResult> GetAsync(
        string stageId,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        var stage = await dbContext.Stages
            .AsNoTracking()
            .Where(item => item.StageId == stageId)
            .Select(item => new StageDetailDto(
                item.StageId,
                item.Code,
                item.Name,
                item.Category,
                item.Status,
                item.Data,
                item.SchemaVersion,
                item.SourceRevision,
                item.ContentHash,
                item.UpdatedAt))
            .SingleOrDefaultAsync(cancellationToken);

        return stage is null ? Results.NotFound() : Results.Ok(stage);
    }
}
