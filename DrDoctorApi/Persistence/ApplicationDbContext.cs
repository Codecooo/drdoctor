using DrDoctorApi.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace DrDoctorApi.Persistence;

public sealed class ApplicationDbContext(
    DbContextOptions<ApplicationDbContext> options)
    : IdentityDbContext<ApplicationUser, IdentityRole<Guid>, Guid>(options)
{
    public DbSet<Stage> Stages => Set<Stage>();

    public DbSet<Plan> Plans => Set<Plan>();

    public DbSet<Operator> Operators => Set<Operator>();

    public DbSet<PlanOperator> PlanOperators => Set<PlanOperator>();

    public DbSet<PlanStar> PlanStars => Set<PlanStar>();

    public DbSet<PlanComment> PlanComments => Set<PlanComment>();

    public DbSet<Tag> Tags => Set<Tag>();

    public DbSet<PlanTag> PlanTags => Set<PlanTag>();

    protected override void OnModelCreating(ModelBuilder builder)
    {
        base.OnModelCreating(builder);
        builder.ApplyConfigurationsFromAssembly(typeof(ApplicationDbContext).Assembly);
    }
}
