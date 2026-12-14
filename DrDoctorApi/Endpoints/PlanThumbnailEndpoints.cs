using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using DrDoctorApi.Storage;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace DrDoctorApi.Endpoints;

public static class PlanThumbnailEndpoints
{
    private const long MaximumMultipartBodyBytes = ThumbnailValidator.MaximumFileSizeBytes + (512 * 1024);

    public static IEndpointRouteBuilder MapPlanThumbnailEndpoints(this IEndpointRouteBuilder endpoints)
    {
        var thumbnails = endpoints.MapGroup("/api/plans/{planId:guid}/thumbnail")
            .WithTags("PlanThumbnails");

        thumbnails.MapPut("/", UploadAsync)
            .WithName("UploadPlanThumbnail")
            .RequireAuthorization()
            .DisableAntiforgery()
            .WithMetadata(new RequestSizeLimitAttribute(MaximumMultipartBodyBytes))
            .Produces<PlanThumbnailDto>(StatusCodes.Status200OK)
            .ProducesValidationProblem()
            .Produces(StatusCodes.Status404NotFound)
            .ProducesProblem(StatusCodes.Status500InternalServerError);

        thumbnails.MapGet("/", GetAsync)
            .WithName("GetPlanThumbnail")
            .AllowAnonymous()
            .Produces(StatusCodes.Status200OK)
            .Produces(StatusCodes.Status404NotFound);

        thumbnails.MapDelete("/", DeleteAsync)
            .WithName("DeletePlanThumbnail")
            .RequireAuthorization()
            .Produces(StatusCodes.Status204NoContent)
            .Produces(StatusCodes.Status404NotFound)
            .ProducesProblem(StatusCodes.Status500InternalServerError);

        return endpoints;
    }

    private static async Task<IResult> UploadAsync(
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

        if (!httpContext.Request.HasFormContentType)
        {
            return Results.ValidationProblem(new Dictionary<string, string[]>
            {
                ["file"] = ["A multipart/form-data upload containing an image file is required."]
            });
        }

        IFormCollection form;
        try
        {
            form = await httpContext.Request.ReadFormAsync(cancellationToken);
        }
        catch (InvalidDataException exception)
        {
            return Results.ValidationProblem(new Dictionary<string, string[]>
            {
                ["file"] = [$"Malformed multipart request: {exception.Message}"]
            });
        }

        if (form.Files.Count == 0)
        {
            return Results.ValidationProblem(new Dictionary<string, string[]>
            {
                ["file"] = ["An image file is required."]
            });
        }

        var file = form.Files.GetFile("file") ?? (form.Files.Count == 1 ? form.Files[0] : null);
        if (file is null)
        {
            return Results.ValidationProblem(new Dictionary<string, string[]>
            {
                ["file"] = ["Provide a single image file in the 'file' form field."]
            });
        }

        if (file.Length <= 0)
        {
            return Results.ValidationProblem(new Dictionary<string, string[]>
            {
                ["file"] = ["Uploaded thumbnail file must not be empty."]
            });
        }

        if (file.Length > ThumbnailValidator.MaximumFileSizeBytes)
        {
            return Results.ValidationProblem(new Dictionary<string, string[]>
            {
                ["file"] = [$"Thumbnail file size must not exceed {ThumbnailValidator.MaximumFileSizeBytes} bytes (5 MiB)."]
            });
        }

        using var buffer = new MemoryStream();
        await using (var sourceStream = file.OpenReadStream())
        {
            var chunk = new byte[81920];
            long totalRead = 0;
            while (true)
            {
                var read = await sourceStream.ReadAsync(chunk, cancellationToken);
                if (read == 0)
                {
                    break;
                }

                totalRead += read;
                if (totalRead > ThumbnailValidator.MaximumFileSizeBytes)
                {
                    return Results.ValidationProblem(new Dictionary<string, string[]>
                    {
                        ["file"] = [$"Thumbnail file size must not exceed {ThumbnailValidator.MaximumFileSizeBytes} bytes (5 MiB)."]
                    });
                }

                buffer.Write(chunk, 0, read);
            }
        }

        if (buffer.Length == 0)
        {
            return Results.ValidationProblem(new Dictionary<string, string[]>
            {
                ["file"] = ["Uploaded thumbnail file must not be empty."]
            });
        }

        var bytes = buffer.GetBuffer().AsSpan(0, (int)buffer.Length);
        if (!ThumbnailValidator.TryDetectContentType(bytes, out var verifiedContentType))
        {
            return Results.ValidationProblem(new Dictionary<string, string[]>
            {
                ["file"] = ["Unsupported image format. Only JPEG, PNG, and WebP images are accepted."]
            });
        }

        buffer.Position = 0;
        var newKey = await thumbnailStorage.SaveAsync(buffer, verifiedContentType, cancellationToken);
        var oldKey = plan.ThumbnailKey;
        var now = DateTimeOffset.UtcNow;

        try
        {
            plan.ThumbnailKey = newKey;
            plan.ThumbnailContentType = verifiedContentType;
            plan.ThumbnailUpdatedAt = now;
            plan.UpdatedAt = now;
            await dbContext.SaveChangesAsync(cancellationToken);
        }
        catch
        {
            var logger = loggerFactory.CreateLogger("DrDoctorApi.Endpoints.PlanThumbnailEndpoints");
            try
            {
                await thumbnailStorage.DeleteAsync(newKey, CancellationToken.None);
            }
            catch (Exception cleanupException)
            {
                logger.LogError(
                    cleanupException,
                    "Failed to clean up newly uploaded thumbnail {ThumbnailKey} after DB failure on plan {PlanId}.",
                    newKey,
                    planId);
            }

            throw;
        }

        if (!string.IsNullOrWhiteSpace(oldKey))
        {
            try
            {
                await thumbnailStorage.DeleteAsync(oldKey, cancellationToken);
            }
            catch (Exception cleanupException) when (cleanupException is IOException or UnauthorizedAccessException or InvalidOperationException)
            {
                var logger = loggerFactory.CreateLogger("DrDoctorApi.Endpoints.PlanThumbnailEndpoints");
                logger.LogWarning(
                    cleanupException,
                    "Plan {PlanId} thumbnail updated to {NewKey}, but old thumbnail {OldKey} could not be removed.",
                    planId,
                    newKey,
                    oldKey);
            }
        }

        return Results.Ok(new PlanThumbnailDto(
            plan.Id,
            $"/api/plans/{plan.Id}/thumbnail",
            verifiedContentType,
            now));
    }

    private static async Task<IResult> GetAsync(
        Guid planId,
        HttpContext httpContext,
        ApplicationDbContext dbContext,
        [FromServices] IPlanThumbnailStorage thumbnailStorage,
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

        var thumbnail = await query
            .Select(plan => new
            {
                plan.ThumbnailKey,
                plan.ThumbnailContentType
            })
            .SingleOrDefaultAsync(cancellationToken);

        if (thumbnail is null ||
            string.IsNullOrWhiteSpace(thumbnail.ThumbnailKey) ||
            string.IsNullOrWhiteSpace(thumbnail.ThumbnailContentType))
        {
            return Results.NotFound();
        }

        var stream = await thumbnailStorage.OpenReadAsync(thumbnail.ThumbnailKey, cancellationToken);
        if (stream is null)
        {
            return Results.NotFound();
        }

        httpContext.Response.Headers.CacheControl = "private, no-store";
        httpContext.Response.Headers.XContentTypeOptions = "nosniff";
        return Results.File(stream, thumbnail.ThumbnailContentType);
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

        var oldKey = plan.ThumbnailKey;
        if (string.IsNullOrWhiteSpace(oldKey))
        {
            return Results.NoContent();
        }

        var now = DateTimeOffset.UtcNow;
        plan.ThumbnailKey = null;
        plan.ThumbnailContentType = null;
        plan.ThumbnailUpdatedAt = null;
        plan.UpdatedAt = now;
        await dbContext.SaveChangesAsync(cancellationToken);

        try
        {
            await thumbnailStorage.DeleteAsync(oldKey, cancellationToken);
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException or InvalidOperationException)
        {
            var logger = loggerFactory.CreateLogger("DrDoctorApi.Endpoints.PlanThumbnailEndpoints");
            logger.LogError(
                exception,
                "Cleared thumbnail metadata on plan {PlanId}, but failed to remove stored blob {ThumbnailKey}.",
                planId,
                oldKey);
            return Results.Problem(
                statusCode: StatusCodes.Status500InternalServerError,
                title: "Thumbnail metadata cleared, but storage cleanup failed.",
                detail: "The thumbnail reference was removed from the plan, but the stored image object could not be deleted.");
        }

        return Results.NoContent();
    }
}
