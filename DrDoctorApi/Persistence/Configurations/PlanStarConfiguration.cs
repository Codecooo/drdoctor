using DrDoctorApi.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DrDoctorApi.Persistence.Configurations;

public sealed class PlanStarConfiguration : IEntityTypeConfiguration<PlanStar>
{
    public void Configure(EntityTypeBuilder<PlanStar> builder)
    {
        builder.ToTable("PlanStars");

        builder.HasKey(star => new { star.PlanId, star.UserId });

        builder.Property(star => star.CreatedAt)
            .HasColumnType("timestamp with time zone")
            .IsRequired();

        builder.HasOne(star => star.Plan)
            .WithMany(plan => plan.PlanStars)
            .HasForeignKey(star => star.PlanId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(star => star.User)
            .WithMany()
            .HasForeignKey(star => star.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasIndex(star => star.UserId);
    }
}
