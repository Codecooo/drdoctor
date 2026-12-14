using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace DrDoctorApi.Endpoints;

public static class StarEndpoints
{
    public static IEndpointRouteBuilder MapStarEndpoints(this IEndpointRouteBuilder endpoints)
    {
        var plans = endpoints.MapGroup("/api/plans/{planId:guid}/star")
            .WithTags("PlanStars");

        plans.MapPut("/", StarAsync)
            .WithName("StarPlan")
            .RequireAuthorization()
            .Produces<PlanStarStatusDto>(StatusCodes.Status200OK)
            .Produces(StatusCodes.Status404NotFound);

        plans.MapDelete("/", UnstarAsync)
            .WithName("UnstarPlan")
            .RequireAuthorization()
            .Produces<PlanStarStatusDto>(StatusCodes.Status200OK)
            .Produces(StatusCodes.Status404NotFound);

        return endpoints;
    }

    private static async Task<IResult> StarAsync(
        Guid planId,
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

        var alreadyStarred = await dbContext.PlanStars
            .AsNoTracking()
            .AnyAsync(
                star => star.PlanId == planId && star.UserId == userId,
                cancellationToken);

        if (!alreadyStarred)
        {
            var star = new PlanStar
            {
                PlanId = planId,
                UserId = userId,
                CreatedAt = DateTimeOffset.UtcNow
            };
            dbContext.PlanStars.Add(star);

            try
            {
                await dbContext.SaveChangesAsync(cancellationToken);
            }
            catch (DbUpdateException exception)
                when (exception.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
            {
                dbContext.Entry(star).State = EntityState.Detached;
            }
            catch (ArgumentException) when (!dbContext.Database.IsRelational())
            {
                dbContext.Entry(star).State = EntityState.Detached;
            }
        }

        var starCount = await dbContext.PlanStars
            .AsNoTracking()
            .CountAsync(star => star.PlanId == planId, cancellationToken);

        return Results.Ok(new PlanStarStatusDto(true, starCount));
    }

    private static async Task<IResult> UnstarAsync(
        Guid planId,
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

        if (dbContext.Database.IsRelational())
        {
            await dbContext.PlanStars
                .Where(star => star.PlanId == planId && star.UserId == userId)
                .ExecuteDeleteAsync(cancellationToken);
        }
        else
        {
            var existing = await dbContext.PlanStars
                .AsTracking()
                .SingleOrDefaultAsync(
                    star => star.PlanId == planId && star.UserId == userId,
                    cancellationToken);
            if (existing is not null)
            {
                dbContext.PlanStars.Remove(existing);
                try
                {
                    await dbContext.SaveChangesAsync(cancellationToken);
                }
                catch (DbUpdateConcurrencyException)
                {
                    // Another concurrent DELETE already removed the row.
                }
            }
        }

        var starCount = await dbContext.PlanStars
            .AsNoTracking()
            .CountAsync(star => star.PlanId == planId, cancellationToken);

        return Results.Ok(new PlanStarStatusDto(false, starCount));
    }
}
