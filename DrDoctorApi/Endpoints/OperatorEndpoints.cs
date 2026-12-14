using DrDoctorApi.Contracts.Operators;
using DrDoctorApi.Contracts.Stages;
using DrDoctorApi.Persistence;
using Microsoft.EntityFrameworkCore;

namespace DrDoctorApi.Endpoints;

public static class OperatorEndpoints
{
    public static IEndpointRouteBuilder MapOperatorEndpoints(this IEndpointRouteBuilder endpoints)
    {
        var operators = endpoints.MapGroup("/api/operators")
            .WithTags("Operators")
            .AllowAnonymous();

        operators.MapGet("/", ListAsync)
            .WithName("ListOperators")
            .Produces<PaginatedResponseDto<OperatorListItemDto>>(StatusCodes.Status200OK)
            .ProducesValidationProblem();

        operators.MapGet("/{operatorId}", GetAsync)
            .WithName("GetOperator")
            .Produces<OperatorDetailDto>(StatusCodes.Status200OK)
            .Produces(StatusCodes.Status404NotFound);

        return endpoints;
    }

    private static async Task<IResult> ListAsync(
        ApplicationDbContext dbContext,
        int? page,
        int? pageSize,
        string? profession,
        short? rarity,
        string? position,
        CancellationToken cancellationToken)
    {
        if (!EndpointHelpers.TryGetPagination(
                page,
                pageSize,
                out var selectedPage,
                out var selectedPageSize,
                out var offset,
                out var errors))
        {
            return Results.ValidationProblem(errors);
        }

        var selectedProfession = profession?.Trim().ToUpperInvariant();
        if (selectedProfession?.Length > 50)
        {
            errors["profession"] = ["Profession filter must not exceed 50 characters."];
        }

        var selectedPosition = position?.Trim().ToUpperInvariant();
        if (selectedPosition?.Length > 30)
        {
            errors["position"] = ["Position filter must not exceed 30 characters."];
        }

        if (rarity is < 0 or > 6)
        {
            errors["rarity"] = ["Rarity must be between 0 and 6."];
        }

        if (errors.Count > 0)
        {
            return Results.ValidationProblem(errors);
        }

        var query = dbContext.Operators.AsNoTracking();
        if (!string.IsNullOrWhiteSpace(selectedProfession))
        {
            query = query.Where(op => op.Profession == selectedProfession);
        }

        if (rarity.HasValue)
        {
            var selectedRarity = rarity.Value;
            query = query.Where(op => op.Rarity == selectedRarity);
        }

        if (!string.IsNullOrWhiteSpace(selectedPosition))
        {
            query = query.Where(op => op.Position == selectedPosition);
        }

        var totalCount = await query.CountAsync(cancellationToken);
        var items = await query
            .OrderBy(op => op.Id)
            .Skip(offset)
            .Take(selectedPageSize)
            .Select(op => new OperatorListItemDto(
                op.Id,
                op.Name,
                op.Appellation,
                op.Rarity,
                op.Profession,
                op.SubProfessionId,
                op.Position,
                op.Tags,
                op.AvatarUrl,
                op.Status,
                op.SchemaVersion,
                op.SourceRevision,
                op.UpdatedAt))
            .ToListAsync(cancellationToken);

        var totalPages = (int)Math.Ceiling(totalCount / (double)selectedPageSize);
        return Results.Ok(new PaginatedResponseDto<OperatorListItemDto>(
            items,
            selectedPage,
            selectedPageSize,
            totalCount,
            totalPages));
    }

    private static async Task<IResult> GetAsync(
        string operatorId,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        var op = await dbContext.Operators
            .AsNoTracking()
            .Where(item => item.Id == operatorId)
            .Select(item => new OperatorDetailDto(
                item.Id,
                item.Name,
                item.Appellation,
                item.Rarity,
                item.Profession,
                item.SubProfessionId,
                item.Position,
                item.Tags,
                item.AvatarUrl,
                item.Data,
                item.Status,
                item.SchemaVersion,
                item.SourceRevision,
                item.ContentHash,
                item.UpdatedAt))
            .SingleOrDefaultAsync(cancellationToken);

        return op is null ? Results.NotFound() : Results.Ok(op);
    }
}
