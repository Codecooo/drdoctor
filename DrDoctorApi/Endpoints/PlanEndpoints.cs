using System.Text.Json;
using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using DrDoctorApi.Plans;
using DrDoctorApi.Storage;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace DrDoctorApi.Endpoints;

public static class PlanEndpoints
{
    private const int MaximumVideoUrlLength = 2048;
    private const int MaximumTagSlugLength = 60;
    private const int MaximumOperatorIdLength = 100;
    private const string GetPlanRouteName = "GetPlan";

    public static IEndpointRouteBuilder MapPlanEndpoints(this IEndpointRouteBuilder endpoints)
    {
        var plans = endpoints.MapGroup("/api/plans")
            .WithTags("Plans");

        plans.MapGet("/mine", ListMineAsync)
            .WithName("ListMyPlans")
            .RequireAuthorization()
            .Produces<PlanListResponseDto>(StatusCodes.Status200OK)
            .ProducesValidationProblem();
        plans.MapGet("/public", ListPublicAsync)
            .WithName("ListPublicPlans")
            .AllowAnonymous()
            .Produces<PlanListResponseDto>(StatusCodes.Status200OK)
            .ProducesValidationProblem();
        plans.MapGet("/{planId:guid}", GetAsync)
            .WithName(GetPlanRouteName)
            .AllowAnonymous()
            .Produces<PlanDetailDto>(StatusCodes.Status200OK)
            .Produces(StatusCodes.Status404NotFound);
        plans.MapPost("/", CreateAsync)
            .WithName("CreatePlan")
            .RequireAuthorization()
            .Produces<PlanDetailDto>(StatusCodes.Status201Created)
            .ProducesValidationProblem();
        plans.MapPut("/{planId:guid}", UpdateAsync)
            .WithName("UpdatePlan")
            .RequireAuthorization()
            .Produces<PlanDetailDto>(StatusCodes.Status200OK)
            .ProducesValidationProblem()
            .Produces(StatusCodes.Status404NotFound);
        plans.MapPut("/{planId:guid}/publish", PublishAsync)
            .WithName("PublishPlan")
            .RequireAuthorization()
            .Produces<PlanDetailDto>(StatusCodes.Status200OK)
            .Produces(StatusCodes.Status404NotFound);
        plans.MapPut("/{planId:guid}/unpublish", UnpublishAsync)
            .WithName("UnpublishPlan")
            .RequireAuthorization()
            .Produces<PlanDetailDto>(StatusCodes.Status200OK)
            .Produces(StatusCodes.Status404NotFound);
        plans.MapPost("/{planId:guid}/fork", ForkAsync)
            .WithName("ForkPlan")
            .RequireAuthorization()
            .Produces<PlanDetailDto>(StatusCodes.Status201Created)
            .ProducesValidationProblem()
            .Produces(StatusCodes.Status404NotFound);
        plans.MapDelete("/{planId:guid}", DeleteAsync)
            .WithName("DeletePlan")
            .RequireAuthorization()
            .Produces(StatusCodes.Status204NoContent)
            .Produces(StatusCodes.Status404NotFound)
            .ProducesProblem(StatusCodes.Status500InternalServerError);

        return endpoints;
    }

    private static async Task<IResult> ListMineAsync(
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        int? page,
        int? pageSize,
        CancellationToken cancellationToken)
    {
        if (!EndpointHelpers.TryGetUserId(httpContext.User, out var userId))
        {
            return Results.Unauthorized();
        }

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

        var query = dbContext.Plans
            .AsNoTracking()
            .Where(plan => plan.UserId == userId);
        var totalCount = await query.CountAsync(cancellationToken);
        var items = await ProjectPlanListItems(
                query
                    .OrderByDescending(plan => plan.UpdatedAt)
                    .ThenByDescending(plan => plan.Id)
                    .Skip(offset)
                    .Take(selectedPageSize),
                userId)
            .ToListAsync(cancellationToken);

        var totalPages = (int)Math.Ceiling(totalCount / (double)selectedPageSize);
        return Results.Ok(new PlanListResponseDto(
            items,
            selectedPage,
            selectedPageSize,
            totalCount,
            totalPages));
    }

    private static async Task<IResult> ListPublicAsync(
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        int? page,
        int? pageSize,
        string? stageId,
        [FromQuery(Name = "tag")] string[]? tag,
        [FromQuery(Name = "operatorId")] string[]? operatorId,
        string? sort,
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

        var selectedStageId = stageId?.Trim();
        if (selectedStageId?.Length > 100)
        {
            errors["stageId"] = ["Stage ID must not exceed 100 characters."];
        }

        var tagSlugs = NormalizeFilterValues(tag, MaximumTagSlugLength, "tag", lowercase: true, errors);
        var operatorIds = NormalizeFilterValues(operatorId, MaximumOperatorIdLength, "operatorId", lowercase: false, errors);

        var normalizedSort = string.IsNullOrWhiteSpace(sort)
            ? "newest"
            : sort.Trim().ToLowerInvariant();
        if (normalizedSort is not ("newest" or "popular" or "updated"))
        {
            errors["sort"] = ["Sort must be 'newest', 'popular', or 'updated'."];
        }

        if (errors.Count > 0)
        {
            return Results.ValidationProblem(errors);
        }

        var query = dbContext.Plans
            .AsNoTracking()
            .Where(plan => plan.Visibility == PlanVisibility.Public);

        if (!string.IsNullOrWhiteSpace(selectedStageId))
        {
            query = query.Where(plan => plan.StageId == selectedStageId);
        }

        if (tagSlugs.Count > 0)
        {
            query = query.Where(plan =>
                plan.PlanTags.Any(pt => pt.Tag.IsActive && tagSlugs.Contains(pt.Tag.Slug)));
        }

        if (operatorIds.Count > 0)
        {
            query = query.Where(plan =>
                plan.PlanOperators.Any(po => operatorIds.Contains(po.OperatorId)));
        }

        var totalCount = await query.CountAsync(cancellationToken);

        IOrderedQueryable<Plan> orderedQuery = normalizedSort switch
        {
            "popular" => query
                .OrderByDescending(plan => plan.PlanStars.Count())
                .ThenByDescending(plan => plan.PublishedAt)
                .ThenByDescending(plan => plan.Id),
            "updated" => query
                .OrderByDescending(plan => plan.UpdatedAt)
                .ThenByDescending(plan => plan.Id),
            _ => query
                .OrderByDescending(plan => plan.PublishedAt)
                .ThenByDescending(plan => plan.Id)
        };

        var currentUserId = EndpointHelpers.GetOptionalUserId(httpContext.User);
        var items = await ProjectPlanListItems(
                orderedQuery.Skip(offset).Take(selectedPageSize),
                currentUserId)
            .ToListAsync(cancellationToken);

        var totalPages = (int)Math.Ceiling(totalCount / (double)selectedPageSize);
        return Results.Ok(new PlanListResponseDto(
            items,
            selectedPage,
            selectedPageSize,
            totalCount,
            totalPages));
    }

    private static async Task<IResult> GetAsync(
        Guid planId,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        var currentUserId = EndpointHelpers.GetOptionalUserId(httpContext.User);
        var query = dbContext.Plans
            .AsNoTracking()
            .Where(plan => plan.Id == planId);

        if (currentUserId.HasValue)
        {
            var userId = currentUserId.Value;
            query = query.Where(plan =>
                plan.Visibility == PlanVisibility.Public || plan.UserId == userId);
        }
        else
        {
            query = query.Where(plan => plan.Visibility == PlanVisibility.Public);
        }

        var detail = await ProjectPlanDetailAsync(query, currentUserId, cancellationToken);
        return detail is null ? Results.NotFound() : Results.Ok(detail);
    }

    private static async Task<IResult> CreateAsync(
        CreatePlanRequest request,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        if (!EndpointHelpers.TryGetUserId(httpContext.User, out var userId))
        {
            return Results.Unauthorized();
        }

        var errors = new Dictionary<string, string[]>();
        ValidatePlanFields(request.Title, request.VideoUrl, errors);

        var stageId = request.StageId?.Trim();
        if (string.IsNullOrWhiteSpace(stageId))
        {
            errors["stageId"] = ["Stage ID is required."];
        }
        else if (stageId.Length > 100)
        {
            errors["stageId"] = ["Stage ID must not exceed 100 characters."];
        }

        Stage? stage = null;
        if (!string.IsNullOrWhiteSpace(stageId) && stageId.Length <= 100)
        {
            stage = await dbContext.Stages
                .AsNoTracking()
                .SingleOrDefaultAsync(item => item.StageId == stageId, cancellationToken);
            if (stage is null)
            {
                errors["stageId"] = ["The specified stage does not exist."];
            }
        }

        AddDocumentErrors(
            errors,
            request.Content,
            stage is null ? null : StageMapDimensionsExtractor.TryExtract(stage.Data));

        IReadOnlyDictionary<string, int> operatorOrders = new Dictionary<string, int>(StringComparer.Ordinal);
        if (errors.Count == 0 &&
            PlanOperatorExtractor.TryExtract(request.Content, out operatorOrders, out _))
        {
            await ValidateCatalogOperatorsAsync(dbContext, operatorOrders.Keys, errors, cancellationToken);
        }

        var requestedTagIds = await ValidateTagIdsAsync(dbContext, request.TagIds, errors, cancellationToken);
        if (errors.Count > 0)
        {
            return Results.ValidationProblem(errors);
        }

        var now = DateTimeOffset.UtcNow;
        var plan = new Plan
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            StageId = stageId!,
            Title = request.Title!.Trim(),
            Description = request.Description,
            VideoUrl = request.VideoUrl?.Trim(),
            Visibility = PlanVisibility.Private,
            Content = SerializeContent(request.Content!),
            ContentVersion = request.Content!.Version!.Value,
            CreatedAt = now,
            UpdatedAt = now
        };

        await using var transaction = dbContext.Database.IsRelational()
            ? await dbContext.Database.BeginTransactionAsync(cancellationToken)
            : null;

        dbContext.Plans.Add(plan);
        foreach (var (opId, firstOrder) in operatorOrders)
        {
            dbContext.PlanOperators.Add(new PlanOperator
            {
                PlanId = plan.Id,
                OperatorId = opId,
                FirstDeploymentOrder = firstOrder
            });
        }

        foreach (var tagId in requestedTagIds)
        {
            dbContext.PlanTags.Add(new PlanTag
            {
                PlanId = plan.Id,
                TagId = tagId
            });
        }

        await dbContext.SaveChangesAsync(cancellationToken);
        if (transaction is not null)
        {
            await transaction.CommitAsync(cancellationToken);
        }

        var detail = await GetRequiredPlanDetailAsync(dbContext, plan.Id, userId, cancellationToken);
        return Results.CreatedAtRoute(
            GetPlanRouteName,
            new { planId = plan.Id },
            detail);
    }

    private static async Task<IResult> UpdateAsync(
        Guid planId,
        UpdatePlanRequest request,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        if (!EndpointHelpers.TryGetUserId(httpContext.User, out var userId))
        {
            return Results.Unauthorized();
        }

        var plan = await dbContext.Plans
            .AsTracking()
            .SingleOrDefaultAsync(
                item => item.Id == planId && item.UserId == userId,
                cancellationToken);
        if (plan is null)
        {
            return Results.NotFound();
        }

        var errors = new Dictionary<string, string[]>();
        ValidatePlanFields(request.Title, request.VideoUrl, errors);

        var stageData = await dbContext.Stages
            .AsNoTracking()
            .Where(stage => stage.StageId == plan.StageId)
            .Select(stage => stage.Data)
            .SingleOrDefaultAsync(cancellationToken);
        AddDocumentErrors(
            errors,
            request.Content,
            StageMapDimensionsExtractor.TryExtract(stageData));

        IReadOnlyDictionary<string, int> operatorOrders = new Dictionary<string, int>(StringComparer.Ordinal);
        if (errors.Count == 0 &&
            PlanOperatorExtractor.TryExtract(request.Content, out operatorOrders, out _))
        {
            await ValidateCatalogOperatorsAsync(dbContext, operatorOrders.Keys, errors, cancellationToken);
        }

        var requestedTagIds = await ValidateTagIdsAsync(dbContext, request.TagIds, errors, cancellationToken);
        if (errors.Count > 0)
        {
            return Results.ValidationProblem(errors);
        }

        await using var transaction = dbContext.Database.IsRelational()
            ? await dbContext.Database.BeginTransactionAsync(cancellationToken)
            : null;

        plan.Title = request.Title!.Trim();
        plan.Description = request.Description;
        plan.VideoUrl = request.VideoUrl?.Trim();
        plan.Content = SerializeContent(request.Content!);
        plan.ContentVersion = request.Content!.Version!.Value;
        plan.UpdatedAt = DateTimeOffset.UtcNow;

        await SynchronizePlanOperatorsAsync(dbContext, plan.Id, operatorOrders, cancellationToken);
        await SynchronizePlanTagsAsync(dbContext, plan.Id, requestedTagIds, cancellationToken);

        await dbContext.SaveChangesAsync(cancellationToken);
        if (transaction is not null)
        {
            await transaction.CommitAsync(cancellationToken);
        }

        var detail = await GetRequiredPlanDetailAsync(dbContext, plan.Id, userId, cancellationToken);
        return Results.Ok(detail);
    }

    private static async Task<IResult> DeleteAsync(
        Guid planId,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        [FromServices] IPlanThumbnailStorage thumbnailStorage,
        ILoggerFactory loggerFactory,
        CancellationToken cancellationToken)
    {
        if (!EndpointHelpers.TryGetUserId(httpContext.User, out var userId))
        {
            return Results.Unauthorized();
        }

        var plan = await dbContext.Plans
            .AsTracking()
            .SingleOrDefaultAsync(
                item => item.Id == planId && item.UserId == userId,
                cancellationToken);
        if (plan is null)
        {
            return Results.NotFound();
        }

        var thumbnailKey = plan.ThumbnailKey;
        dbContext.Plans.Remove(plan);
        await dbContext.SaveChangesAsync(cancellationToken);

        if (!string.IsNullOrWhiteSpace(thumbnailKey))
        {
            try
            {
                await thumbnailStorage.DeleteAsync(thumbnailKey, cancellationToken);
            }
            catch (Exception exception) when (exception is IOException or UnauthorizedAccessException or InvalidOperationException)
            {
                var logger = loggerFactory.CreateLogger("DrDoctorApi.Endpoints.PlanEndpoints");
                logger.LogError(
                    exception,
                    "Plan {PlanId} was deleted, but thumbnail blob {ThumbnailKey} could not be removed.",
                    planId,
                    thumbnailKey);
                return Results.Problem(
                    statusCode: StatusCodes.Status500InternalServerError,
                    title: "Plan deleted, but thumbnail cleanup failed.",
                    detail: "The plan record was deleted, but its stored thumbnail object could not be removed.");
            }
        }

        return Results.NoContent();
    }

    private static Task<IResult> PublishAsync(
        Guid planId,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken) =>
        SetVisibilityAsync(
            planId,
            PlanVisibility.Public,
            httpContext,
            dbContext,
            cancellationToken);

    private static Task<IResult> UnpublishAsync(
        Guid planId,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken) =>
        SetVisibilityAsync(
            planId,
            PlanVisibility.Private,
            httpContext,
            dbContext,
            cancellationToken);

    private static async Task<IResult> ForkAsync(
        Guid planId,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        if (!EndpointHelpers.TryGetUserId(httpContext.User, out var userId))
        {
            return Results.Unauthorized();
        }

        var source = await dbContext.Plans
            .AsNoTracking()
            .Where(plan => plan.Id == planId && plan.Visibility == PlanVisibility.Public)
            .Select(plan => new
            {
                plan.Id,
                plan.StageId,
                plan.Title,
                plan.Description,
                plan.VideoUrl,
                plan.Content,
                plan.ContentVersion,
                ActiveTagIds = plan.PlanTags
                    .Where(pt => pt.Tag.IsActive)
                    .Select(pt => pt.TagId)
                    .ToList()
            })
            .SingleOrDefaultAsync(cancellationToken);
        if (source is null)
        {
            return Results.NotFound();
        }

        var sourceDocument = source.Content.Deserialize<PlanDocumentDto>(PlanDocumentJson.CreateOptions());
        if (!PlanOperatorExtractor.TryExtract(sourceDocument, out var operatorOrders, out var extractionError))
        {
            return Results.ValidationProblem(new Dictionary<string, string[]>
            {
                ["content"] = [extractionError ?? "Source plan content is invalid."]
            });
        }

        var errors = new Dictionary<string, string[]>();
        await ValidateCatalogOperatorsAsync(dbContext, operatorOrders.Keys, errors, cancellationToken);
        if (errors.Count > 0)
        {
            return Results.ValidationProblem(errors);
        }

        var now = DateTimeOffset.UtcNow;
        var fork = new Plan
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            StageId = source.StageId,
            ParentPlanId = source.Id,
            Title = source.Title,
            Description = source.Description,
            VideoUrl = source.VideoUrl,
            Visibility = PlanVisibility.Private,
            Content = source.Content.Clone(),
            ContentVersion = source.ContentVersion,
            CreatedAt = now,
            UpdatedAt = now
        };

        await using var transaction = dbContext.Database.IsRelational()
            ? await dbContext.Database.BeginTransactionAsync(cancellationToken)
            : null;

        dbContext.Plans.Add(fork);
        foreach (var (opId, firstOrder) in operatorOrders)
        {
            dbContext.PlanOperators.Add(new PlanOperator
            {
                PlanId = fork.Id,
                OperatorId = opId,
                FirstDeploymentOrder = firstOrder
            });
        }

        foreach (var tagId in source.ActiveTagIds.Distinct())
        {
            dbContext.PlanTags.Add(new PlanTag
            {
                PlanId = fork.Id,
                TagId = tagId
            });
        }

        await dbContext.SaveChangesAsync(cancellationToken);
        if (transaction is not null)
        {
            await transaction.CommitAsync(cancellationToken);
        }

        var detail = await GetRequiredPlanDetailAsync(dbContext, fork.Id, userId, cancellationToken);
        return Results.CreatedAtRoute(
            GetPlanRouteName,
            new { planId = fork.Id },
            detail);
    }

    private static async Task<IResult> SetVisibilityAsync(
        Guid planId,
        PlanVisibility visibility,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        if (!EndpointHelpers.TryGetUserId(httpContext.User, out var userId))
        {
            return Results.Unauthorized();
        }

        var plan = await dbContext.Plans
            .AsTracking()
            .SingleOrDefaultAsync(
                item => item.Id == planId && item.UserId == userId,
                cancellationToken);
        if (plan is null)
        {
            return Results.NotFound();
        }

        if (plan.Visibility != visibility)
        {
            var now = DateTimeOffset.UtcNow;
            plan.Visibility = visibility;
            if (visibility == PlanVisibility.Public)
            {
                plan.PublishedAt ??= now;
            }

            plan.UpdatedAt = now;
            await dbContext.SaveChangesAsync(cancellationToken);
        }
        else if (visibility == PlanVisibility.Public && plan.PublishedAt is null)
        {
            var now = DateTimeOffset.UtcNow;
            plan.PublishedAt = now;
            plan.UpdatedAt = now;
            await dbContext.SaveChangesAsync(cancellationToken);
        }

        var detail = await GetRequiredPlanDetailAsync(dbContext, plan.Id, userId, cancellationToken);
        return Results.Ok(detail);
    }

    private static IQueryable<PlanListItemDto> ProjectPlanListItems(
        IQueryable<Plan> query,
        Guid? currentUserId) =>
        query.Select(plan => new PlanListItemDto(
            plan.Id,
            plan.StageId,
            plan.Title,
            plan.Description,
            plan.VideoUrl,
            plan.Visibility,
            plan.ContentVersion,
            plan.CreatedAt,
            plan.UpdatedAt,
            plan.PublishedAt,
            plan.ThumbnailKey != null ? $"/api/plans/{plan.Id}/thumbnail" : null,
            new PlanAuthorDto(
                plan.UserId,
                plan.User != null ? plan.User.UserName : null),
            plan.PlanOperators
                .OrderBy(po => po.FirstDeploymentOrder)
                .ThenBy(po => po.OperatorId)
                .Select(po => new PlanOperatorSummaryDto(
                    po.OperatorId,
                    po.Operator.Name,
                    po.Operator.Rarity,
                    po.Operator.AvatarUrl))
                .ToList(),
            plan.PlanTags
                .Where(pt => pt.Tag.IsActive)
                .OrderBy(pt => pt.Tag.DisplayOrder)
                .ThenBy(pt => pt.Tag.Name)
                .Select(pt => new PlanTagSummaryDto(
                    pt.TagId,
                    pt.Tag.Name,
                    pt.Tag.Slug))
                .ToList(),
            plan.PlanStars.Count(),
            plan.PlanComments.Count(comment => comment.DeletedAt == null),
            currentUserId.HasValue && plan.PlanStars.Any(star => star.UserId == currentUserId.Value)));

    private static async Task<PlanDetailDto> GetRequiredPlanDetailAsync(
        ApplicationDbContext dbContext,
        Guid planId,
        Guid? currentUserId,
        CancellationToken cancellationToken)
    {
        var query = dbContext.Plans
            .AsNoTracking()
            .Where(plan => plan.Id == planId);
        return await ProjectPlanDetailAsync(query, currentUserId, cancellationToken)
            ?? throw new InvalidOperationException($"Plan {planId} could not be reloaded.");
    }

    private static async Task<PlanDetailDto?> ProjectPlanDetailAsync(
        IQueryable<Plan> query,
        Guid? currentUserId,
        CancellationToken cancellationToken)
    {
        var projected = await query
            .Select(plan => new
            {
                plan.Id,
                plan.StageId,
                plan.ParentPlanId,
                plan.Title,
                plan.Description,
                plan.VideoUrl,
                plan.Visibility,
                plan.Content,
                plan.ContentVersion,
                plan.CreatedAt,
                plan.UpdatedAt,
                plan.PublishedAt,
                ThumbnailUrl = plan.ThumbnailKey != null ? $"/api/plans/{plan.Id}/thumbnail" : null,
                Author = new PlanAuthorDto(
                    plan.UserId,
                    plan.User != null ? plan.User.UserName : null),
                Operators = plan.PlanOperators
                    .OrderBy(po => po.FirstDeploymentOrder)
                    .ThenBy(po => po.OperatorId)
                    .Select(po => new PlanOperatorSummaryDto(
                        po.OperatorId,
                        po.Operator.Name,
                        po.Operator.Rarity,
                        po.Operator.AvatarUrl))
                    .ToList(),
                Tags = plan.PlanTags
                    .Where(pt => pt.Tag.IsActive)
                    .OrderBy(pt => pt.Tag.DisplayOrder)
                    .ThenBy(pt => pt.Tag.Name)
                    .Select(pt => new PlanTagSummaryDto(
                        pt.TagId,
                        pt.Tag.Name,
                        pt.Tag.Slug))
                    .ToList(),
                StarCount = plan.PlanStars.Count(),
                CommentCount = plan.PlanComments.Count(comment => comment.DeletedAt == null),
                IsStarred = currentUserId.HasValue &&
                    plan.PlanStars.Any(star => star.UserId == currentUserId.Value)
            })
            .SingleOrDefaultAsync(cancellationToken);

        if (projected is null)
        {
            return null;
        }

        var content = projected.Content.Deserialize<PlanDocumentDto>(PlanDocumentJson.CreateOptions());
        if (content is null)
        {
            throw new InvalidDataException($"Plan {projected.Id} has a null content document.");
        }

        return new PlanDetailDto(
            projected.Id,
            projected.StageId,
            projected.ParentPlanId,
            projected.Title,
            projected.Description,
            projected.VideoUrl,
            projected.Visibility,
            content,
            projected.ContentVersion,
            projected.CreatedAt,
            projected.UpdatedAt,
            projected.PublishedAt,
            projected.ThumbnailUrl,
            projected.Author,
            projected.Operators,
            projected.Tags,
            projected.StarCount,
            projected.CommentCount,
            projected.IsStarred);
    }

    private static async Task ValidateCatalogOperatorsAsync(
        ApplicationDbContext dbContext,
        IEnumerable<string> operatorIds,
        IDictionary<string, string[]> errors,
        CancellationToken cancellationToken)
    {
        var requestedIds = operatorIds.Distinct(StringComparer.Ordinal).ToList();
        if (requestedIds.Count == 0)
        {
            return;
        }

        var existingIds = await dbContext.Operators
            .AsNoTracking()
            .Where(op => requestedIds.Contains(op.Id))
            .Select(op => op.Id)
            .ToListAsync(cancellationToken);

        var missingIds = requestedIds
            .Except(existingIds, StringComparer.Ordinal)
            .OrderBy(id => id, StringComparer.Ordinal)
            .ToList();
        if (missingIds.Count > 0)
        {
            errors["content.placements"] = [$"Unknown operator ID(s): {string.Join(", ", missingIds)}."];
        }
    }

    private static async Task<IReadOnlyList<Guid>> ValidateTagIdsAsync(
        ApplicationDbContext dbContext,
        IReadOnlyList<Guid>? requestedTagIds,
        IDictionary<string, string[]> errors,
        CancellationToken cancellationToken)
    {
        if (requestedTagIds is null || requestedTagIds.Count == 0)
        {
            return [];
        }

        var distinctTagIds = requestedTagIds.Distinct().ToList();
        if (distinctTagIds.Contains(Guid.Empty))
        {
            errors["tagIds"] = ["Tag IDs must be valid non-empty GUIDs."];
            return [];
        }

        var activeTagIds = await dbContext.Tags
            .AsNoTracking()
            .Where(tag => distinctTagIds.Contains(tag.Id) && tag.IsActive)
            .Select(tag => tag.Id)
            .ToListAsync(cancellationToken);

        if (activeTagIds.Count != distinctTagIds.Count)
        {
            errors["tagIds"] = ["One or more tag IDs are unknown or inactive."];
            return [];
        }

        return distinctTagIds;
    }

    private static async Task SynchronizePlanOperatorsAsync(
        ApplicationDbContext dbContext,
        Guid planId,
        IReadOnlyDictionary<string, int> desiredOperators,
        CancellationToken cancellationToken)
    {
        var existingRows = await dbContext.PlanOperators
            .AsTracking()
            .Where(po => po.PlanId == planId)
            .ToListAsync(cancellationToken);

        var existingMap = existingRows.ToDictionary(po => po.OperatorId, StringComparer.Ordinal);
        foreach (var existing in existingRows)
        {
            if (!desiredOperators.TryGetValue(existing.OperatorId, out var firstOrder))
            {
                dbContext.PlanOperators.Remove(existing);
            }
            else if (existing.FirstDeploymentOrder != firstOrder)
            {
                existing.FirstDeploymentOrder = firstOrder;
            }
        }

        foreach (var (operatorId, firstOrder) in desiredOperators)
        {
            if (!existingMap.ContainsKey(operatorId))
            {
                dbContext.PlanOperators.Add(new PlanOperator
                {
                    PlanId = planId,
                    OperatorId = operatorId,
                    FirstDeploymentOrder = firstOrder
                });
            }
        }
    }

    private static async Task SynchronizePlanTagsAsync(
        ApplicationDbContext dbContext,
        Guid planId,
        IReadOnlyList<Guid> desiredTagIds,
        CancellationToken cancellationToken)
    {
        var existingRows = await dbContext.PlanTags
            .AsTracking()
            .Where(pt => pt.PlanId == planId)
            .ToListAsync(cancellationToken);

        var desiredSet = desiredTagIds.ToHashSet();
        var existingSet = new HashSet<Guid>();

        foreach (var existing in existingRows)
        {
            if (!desiredSet.Contains(existing.TagId))
            {
                dbContext.PlanTags.Remove(existing);
            }
            else
            {
                existingSet.Add(existing.TagId);
            }
        }

        foreach (var tagId in desiredTagIds)
        {
            if (!existingSet.Contains(tagId))
            {
                dbContext.PlanTags.Add(new PlanTag
                {
                    PlanId = planId,
                    TagId = tagId
                });
            }
        }
    }

    private static List<string> NormalizeFilterValues(
        string[]? rawValues,
        int maxLength,
        string fieldName,
        bool lowercase,
        IDictionary<string, string[]> errors)
    {
        var normalized = new List<string>();
        if (rawValues is null || rawValues.Length == 0)
        {
            return normalized;
        }

        foreach (var raw in rawValues)
        {
            var trimmed = raw?.Trim();
            if (string.IsNullOrWhiteSpace(trimmed))
            {
                errors[fieldName] = [$"Filter '{fieldName}' values must not be empty."];
                return [];
            }

            if (trimmed.Length > maxLength)
            {
                errors[fieldName] = [$"Filter '{fieldName}' values must not exceed {maxLength} characters."];
                return [];
            }

            normalized.Add(lowercase ? trimmed.ToLowerInvariant() : trimmed);
        }

        return normalized.Distinct(StringComparer.Ordinal).ToList();
    }

    private static void ValidatePlanFields(
        string? title,
        string? videoUrl,
        IDictionary<string, string[]> errors)
    {
        if (string.IsNullOrWhiteSpace(title))
        {
            errors["title"] = ["Title is required."];
        }
        else if (title.Trim().Length > 150)
        {
            errors["title"] = ["Title must not exceed 150 characters."];
        }

        if (videoUrl is null)
        {
            return;
        }

        var trimmedVideoUrl = videoUrl.Trim();
        if (trimmedVideoUrl.Length is 0 or > MaximumVideoUrlLength)
        {
            errors["videoUrl"] = [$"Video URL must contain 1 to {MaximumVideoUrlLength} characters."];
        }
        else if (!Uri.TryCreate(trimmedVideoUrl, UriKind.Absolute, out var uri) ||
                 (uri.Scheme != Uri.UriSchemeHttps && uri.Scheme != Uri.UriSchemeHttp))
        {
            errors["videoUrl"] = ["Video URL must be an absolute HTTP or HTTPS URL."];
        }
    }

    private static void AddDocumentErrors(
        IDictionary<string, string[]> errors,
        PlanDocumentDto? content,
        StageMapDimensions? mapDimensions)
    {
        var documentErrors = PlanDocumentValidator.Validate(content, mapDimensions);
        foreach (var group in documentErrors.GroupBy(error => error.Field, StringComparer.Ordinal))
        {
            errors[group.Key] = group.Select(error => error.Message).ToArray();
        }
    }

    private static JsonElement SerializeContent(PlanDocumentDto content) =>
        JsonSerializer.SerializeToElement(content, PlanDocumentJson.CreateOptions());
}
