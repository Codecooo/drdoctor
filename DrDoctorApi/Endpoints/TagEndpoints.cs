using DrDoctorApi.Contracts.Tags;
using DrDoctorApi.Persistence;
using Microsoft.EntityFrameworkCore;

namespace DrDoctorApi.Endpoints;

public static class TagEndpoints
{
    public static IEndpointRouteBuilder MapTagEndpoints(this IEndpointRouteBuilder endpoints)
    {
        var tags = endpoints.MapGroup("/api/tags")
            .WithTags("Tags")
            .AllowAnonymous();

        tags.MapGet("/", ListAsync)
            .WithName("ListTags")
            .Produces<IReadOnlyList<TagDto>>(StatusCodes.Status200OK);

        tags.MapGet("/{slug}", GetBySlugAsync)
            .WithName("GetTagBySlug")
            .Produces<TagDto>(StatusCodes.Status200OK)
            .Produces(StatusCodes.Status404NotFound);

        return endpoints;
    }

    private static async Task<IResult> ListAsync(
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        var items = await dbContext.Tags
            .AsNoTracking()
            .Where(tag => tag.IsActive)
            .OrderBy(tag => tag.DisplayOrder)
            .ThenBy(tag => tag.Name)
            .Select(tag => new TagDto(
                tag.Id,
                tag.Name,
                tag.Slug,
                tag.Description,
                tag.DisplayOrder))
            .ToListAsync(cancellationToken);

        return Results.Ok(items);
    }

    private static async Task<IResult> GetBySlugAsync(
        string slug,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        var normalizedSlug = slug.Trim().ToLowerInvariant();
        if (string.IsNullOrWhiteSpace(normalizedSlug) || normalizedSlug.Length > 60)
        {
            return Results.NotFound();
        }

        var tag = await dbContext.Tags
            .AsNoTracking()
            .Where(item => item.IsActive && item.Slug == normalizedSlug)
            .Select(item => new TagDto(
                item.Id,
                item.Name,
                item.Slug,
                item.Description,
                item.DisplayOrder))
            .SingleOrDefaultAsync(cancellationToken);

        return tag is null ? Results.NotFound() : Results.Ok(tag);
    }
}
