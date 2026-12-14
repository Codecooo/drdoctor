using System.Security.Claims;
using System.Text.Json;
using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using DrDoctorApi.Plans;
using Microsoft.EntityFrameworkCore;

namespace DrDoctorApi.Endpoints;

public static class PlanEndpoints
{
    private const int DefaultPageSize = 20;
    private const int MaximumPageSize = 100;
    private const int MaximumVideoUrlLength = 2048;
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
            .Produces(StatusCodes.Status404NotFound);
        plans.MapDelete("/{planId:guid}", DeleteAsync)
            .WithName("DeletePlan")
            .RequireAuthorization()
            .Produces(StatusCodes.Status204NoContent)
            .Produces(StatusCodes.Status404NotFound);

        return endpoints;
    }

    private static async Task<IResult> ListMineAsync(
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        int? page,
        int? pageSize,
        CancellationToken cancellationToken)
    {
        if (!TryGetUserId(httpContext.User, out var userId))
        {
            return Results.Unauthorized();
        }

        if (!TryGetPagination(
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
        var items = await query
            .OrderByDescending(plan => plan.UpdatedAt)
            .ThenByDescending(plan => plan.Id)
            .Skip((int)offset)
            .Take(selectedPageSize)
            .Select(plan => new PlanListItemDto(
                plan.Id,
                plan.StageId,
                plan.Title,
                plan.Description,
                plan.VideoUrl,
                plan.Visibility,
                plan.ContentVersion,
                plan.CreatedAt,
                plan.UpdatedAt,
                plan.PublishedAt))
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
        ApplicationDbContext dbContext,
        int? page,
        int? pageSize,
        string? stageId,
        CancellationToken cancellationToken)
    {
        if (!TryGetPagination(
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
            return Results.ValidationProblem(new Dictionary<string, string[]>
            {
                ["stageId"] = ["Stage ID must not exceed 100 characters."]
            });
        }

        var query = dbContext.Plans
            .AsNoTracking()
            .Where(plan => plan.Visibility == PlanVisibility.Public);
        if (!string.IsNullOrWhiteSpace(selectedStageId))
        {
            query = query.Where(plan => plan.StageId == selectedStageId);
        }

        var totalCount = await query.CountAsync(cancellationToken);
        var items = await query
            .OrderByDescending(plan => plan.PublishedAt)
            .ThenByDescending(plan => plan.Id)
            .Skip(offset)
            .Take(selectedPageSize)
            .Select(plan => new PlanListItemDto(
                plan.Id,
                plan.StageId,
                plan.Title,
                plan.Description,
                plan.VideoUrl,
                plan.Visibility,
                plan.ContentVersion,
                plan.CreatedAt,
                plan.UpdatedAt,
                plan.PublishedAt))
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
        var query = dbContext.Plans
            .AsNoTracking()
            .Where(plan => plan.Id == planId);

        if (TryGetUserId(httpContext.User, out var userId))
        {
            query = query.Where(plan =>
                plan.Visibility == PlanVisibility.Public || plan.UserId == userId);
        }
        else
        {
            query = query.Where(plan => plan.Visibility == PlanVisibility.Public);
        }

        var plan = await query.SingleOrDefaultAsync(cancellationToken);
        return plan is null ? Results.NotFound() : Results.Ok(ToDetailDto(plan));
    }

    private static async Task<IResult> CreateAsync(
        CreatePlanRequest request,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        if (!TryGetUserId(httpContext.User, out var userId))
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

        dbContext.Plans.Add(plan);
        await dbContext.SaveChangesAsync(cancellationToken);
        return Results.CreatedAtRoute(
            GetPlanRouteName,
            new { planId = plan.Id },
            ToDetailDto(plan));
    }

    private static async Task<IResult> UpdateAsync(
        Guid planId,
        UpdatePlanRequest request,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        if (!TryGetUserId(httpContext.User, out var userId))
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
        if (errors.Count > 0)
        {
            return Results.ValidationProblem(errors);
        }

        plan.Title = request.Title!.Trim();
        plan.Description = request.Description;
        plan.VideoUrl = request.VideoUrl?.Trim();
        plan.Content = SerializeContent(request.Content!);
        plan.ContentVersion = request.Content!.Version!.Value;
        plan.UpdatedAt = DateTimeOffset.UtcNow;

        await dbContext.SaveChangesAsync(cancellationToken);
        return Results.Ok(ToDetailDto(plan));
    }

    private static async Task<IResult> DeleteAsync(
        Guid planId,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        if (!TryGetUserId(httpContext.User, out var userId))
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

        dbContext.Plans.Remove(plan);
        await dbContext.SaveChangesAsync(cancellationToken);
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
        if (!TryGetUserId(httpContext.User, out var userId))
        {
            return Results.Unauthorized();
        }

        var source = await dbContext.Plans
            .AsNoTracking()
            .SingleOrDefaultAsync(
                plan => plan.Id == planId && plan.Visibility == PlanVisibility.Public,
                cancellationToken);
        if (source is null)
        {
            return Results.NotFound();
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

        dbContext.Plans.Add(fork);
        await dbContext.SaveChangesAsync(cancellationToken);
        return Results.CreatedAtRoute(
            GetPlanRouteName,
            new { planId = fork.Id },
            ToDetailDto(fork));
    }

    private static async Task<IResult> SetVisibilityAsync(
        Guid planId,
        PlanVisibility visibility,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        CancellationToken cancellationToken)
    {
        if (!TryGetUserId(httpContext.User, out var userId))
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

        return Results.Ok(ToDetailDto(plan));
    }

    private static bool TryGetPagination(
        int? page,
        int? pageSize,
        out int selectedPage,
        out int selectedPageSize,
        out int offset,
        out Dictionary<string, string[]> errors)
    {
        selectedPage = page ?? 1;
        selectedPageSize = pageSize ?? DefaultPageSize;
        errors = new Dictionary<string, string[]>();

        if (selectedPage < 1)
        {
            errors["page"] = ["Page must be greater than or equal to 1."];
        }

        if (selectedPageSize < 1 || selectedPageSize > MaximumPageSize)
        {
            errors["pageSize"] = [$"Page size must be between 1 and {MaximumPageSize}."];
        }

        var offsetValue = (long)(selectedPage - 1) * selectedPageSize;
        if (offsetValue > int.MaxValue)
        {
            errors["page"] = ["Requested page is outside the supported range."];
        }

        offset = errors.Count == 0 ? (int)offsetValue : 0;
        return errors.Count == 0;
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

    private static PlanDetailDto ToDetailDto(Plan plan)
    {
        var content = plan.Content.Deserialize<PlanDocumentDto>(PlanDocumentJson.CreateOptions());
        if (content is null)
        {
            throw new InvalidDataException($"Plan {plan.Id} has a null content document.");
        }

        return new PlanDetailDto(
            plan.Id,
            plan.StageId,
            plan.ParentPlanId,
            plan.Title,
            plan.Description,
            plan.VideoUrl,
            plan.Visibility,
            content,
            plan.ContentVersion,
            plan.CreatedAt,
            plan.UpdatedAt,
            plan.PublishedAt);
    }

    private static bool TryGetUserId(ClaimsPrincipal principal, out Guid userId)
    {
        var claimValue =
            principal.FindFirstValue(ClaimTypes.NameIdentifier) ??
            principal.FindFirstValue("sub");
        return Guid.TryParse(claimValue, out userId);
    }
}
