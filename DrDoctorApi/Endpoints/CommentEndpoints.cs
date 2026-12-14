using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Contracts.Stages;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using Microsoft.EntityFrameworkCore;

namespace DrDoctorApi.Endpoints;

public static class CommentEndpoints
{
    private const int MaximumCommentLength = 2000;

    public static IEndpointRouteBuilder MapCommentEndpoints(this IEndpointRouteBuilder endpoints)
    {
        var comments = endpoints.MapGroup("/api/plans/{planId:guid}/comments")
            .WithTags("PlanComments");

        comments.MapGet("/", ListAsync)
            .WithName("ListPlanComments")
            .AllowAnonymous()
            .Produces<PaginatedResponseDto<PlanCommentDto>>(StatusCodes.Status200OK)
            .ProducesValidationProblem()
            .Produces(StatusCodes.Status404NotFound);

        comments.MapPost("/", CreateAsync)
            .WithName("CreatePlanComment")
            .RequireAuthorization()
            .Produces<PlanCommentDto>(StatusCodes.Status201Created)
            .ProducesValidationProblem()
            .Produces(StatusCodes.Status404NotFound);

        comments.MapPatch("/{commentId:guid}", UpdateAsync)
            .WithName("UpdatePlanComment")
            .RequireAuthorization()
            .Produces<PlanCommentDto>(StatusCodes.Status200OK)
            .ProducesValidationProblem()
            .Produces(StatusCodes.Status403Forbidden)
            .Produces(StatusCodes.Status404NotFound);

        comments.MapDelete("/{commentId:guid}", DeleteAsync)
            .WithName("DeletePlanComment")
            .RequireAuthorization()
            .Produces(StatusCodes.Status204NoContent)
            .Produces(StatusCodes.Status403Forbidden)
            .Produces(StatusCodes.Status404NotFound);

        return endpoints;
    }

    private static async Task<IResult> ListAsync(
        Guid planId,
        ApplicationDbContext dbContext,
        int? page,
        int? pageSize,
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

        var isPublicPlan = await dbContext.Plans
            .AsNoTracking()
            .AnyAsync(
                plan => plan.Id == planId && plan.Visibility == PlanVisibility.Public,
                cancellationToken);
        if (!isPublicPlan)
        {
            return Results.NotFound();
        }

        var query = dbContext.PlanComments
            .AsNoTracking()
            .Where(comment => comment.PlanId == planId && comment.DeletedAt == null);

        var totalCount = await query.CountAsync(cancellationToken);
        var items = await query
            .OrderByDescending(comment => comment.CreatedAt)
            .ThenByDescending(comment => comment.Id)
            .Skip(offset)
            .Take(selectedPageSize)
            .Select(comment => new PlanCommentDto(
                comment.Id,
                comment.PlanId,
                new PlanCommentAuthorDto(
                    comment.UserId,
                    comment.User != null ? comment.User.UserName : null),
                comment.Content,
                comment.CreatedAt,
                comment.UpdatedAt))
            .ToListAsync(cancellationToken);

        var totalPages = (int)Math.Ceiling(totalCount / (double)selectedPageSize);
        return Results.Ok(new PaginatedResponseDto<PlanCommentDto>(
            items,
            selectedPage,
            selectedPageSize,
            totalCount,
            totalPages));
    }

    private static async Task<IResult> CreateAsync(
        Guid planId,
        CreatePlanCommentRequest request,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        if (!EndpointHelpers.TryGetUserId(httpContext.User, out var userId))
        {
            return Results.Unauthorized();
        }

        var isPublicPlan = await dbContext.Plans
            .AsNoTracking()
            .AnyAsync(
                plan => plan.Id == planId && plan.Visibility == PlanVisibility.Public,
                cancellationToken);
        if (!isPublicPlan)
        {
            return Results.NotFound();
        }

        if (!TryValidateContent(request.Content, out var trimmedContent, out var errors))
        {
            return Results.ValidationProblem(errors);
        }

        var comment = new PlanComment
        {
            Id = Guid.NewGuid(),
            PlanId = planId,
            UserId = userId,
            Content = trimmedContent,
            CreatedAt = DateTimeOffset.UtcNow
        };

        dbContext.PlanComments.Add(comment);
        await dbContext.SaveChangesAsync(cancellationToken);

        var dto = await GetCommentDtoAsync(dbContext, comment.Id, cancellationToken);
        return Results.Created($"/api/plans/{planId}/comments/{comment.Id}", dto);
    }

    private static async Task<IResult> UpdateAsync(
        Guid planId,
        Guid commentId,
        UpdatePlanCommentRequest request,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        if (!EndpointHelpers.TryGetUserId(httpContext.User, out var userId))
        {
            return Results.Unauthorized();
        }

        var isPublicPlan = await dbContext.Plans
            .AsNoTracking()
            .AnyAsync(
                plan => plan.Id == planId && plan.Visibility == PlanVisibility.Public,
                cancellationToken);
        if (!isPublicPlan)
        {
            return Results.NotFound();
        }

        var comment = await dbContext.PlanComments
            .AsTracking()
            .SingleOrDefaultAsync(
                item => item.Id == commentId && item.PlanId == planId && item.DeletedAt == null,
                cancellationToken);
        if (comment is null)
        {
            return Results.NotFound();
        }

        if (comment.UserId != userId)
        {
            return Results.Forbid();
        }

        if (!TryValidateContent(request.Content, out var trimmedContent, out var errors))
        {
            return Results.ValidationProblem(errors);
        }

        comment.Content = trimmedContent;
        comment.UpdatedAt = DateTimeOffset.UtcNow;
        await dbContext.SaveChangesAsync(cancellationToken);

        var dto = await GetCommentDtoAsync(dbContext, comment.Id, cancellationToken);
        return Results.Ok(dto);
    }

    private static async Task<IResult> DeleteAsync(
        Guid planId,
        Guid commentId,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        if (!EndpointHelpers.TryGetUserId(httpContext.User, out var userId))
        {
            return Results.Unauthorized();
        }

        var isPublicPlan = await dbContext.Plans
            .AsNoTracking()
            .AnyAsync(
                plan => plan.Id == planId && plan.Visibility == PlanVisibility.Public,
                cancellationToken);
        if (!isPublicPlan)
        {
            return Results.NotFound();
        }

        var comment = await dbContext.PlanComments
            .AsTracking()
            .SingleOrDefaultAsync(
                item => item.Id == commentId && item.PlanId == planId && item.DeletedAt == null,
                cancellationToken);
        if (comment is null)
        {
            return Results.NotFound();
        }

        if (comment.UserId != userId)
        {
            return Results.Forbid();
        }

        comment.DeletedAt = DateTimeOffset.UtcNow;
        await dbContext.SaveChangesAsync(cancellationToken);
        return Results.NoContent();
    }

    private static async Task<PlanCommentDto> GetCommentDtoAsync(
        ApplicationDbContext dbContext,
        Guid commentId,
        CancellationToken cancellationToken) =>
        await dbContext.PlanComments
            .AsNoTracking()
            .Where(item => item.Id == commentId)
            .Select(item => new PlanCommentDto(
                item.Id,
                item.PlanId,
                new PlanCommentAuthorDto(
                    item.UserId,
                    item.User != null ? item.User.UserName : null),
                item.Content,
                item.CreatedAt,
                item.UpdatedAt))
            .SingleAsync(cancellationToken);

    private static bool TryValidateContent(
        string? rawContent,
        out string trimmedContent,
        out Dictionary<string, string[]> errors)
    {
        errors = new Dictionary<string, string[]>();
        trimmedContent = rawContent?.Trim() ?? string.Empty;

        if (string.IsNullOrWhiteSpace(trimmedContent))
        {
            errors["content"] = ["Comment content is required."];
            return false;
        }

        if (trimmedContent.Length > MaximumCommentLength)
        {
            errors["content"] = [$"Comment content must not exceed {MaximumCommentLength} characters."];
            return false;
        }

        return true;
    }
}
