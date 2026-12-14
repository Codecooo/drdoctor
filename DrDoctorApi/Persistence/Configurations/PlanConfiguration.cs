using DrDoctorApi.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DrDoctorApi.Persistence.Configurations;

public sealed class PlanConfiguration : IEntityTypeConfiguration<Plan>
{
    public void Configure(EntityTypeBuilder<Plan> builder)
    {
        builder.ToTable("Plans", table =>
        {
            table.HasCheckConstraint(
                "CK_Plans_Visibility",
                "\"Visibility\" IN ('Private', 'Public')");
            table.HasCheckConstraint(
                "CK_Plans_ContentVersion",
                "\"ContentVersion\" > 0");
        });

        builder.HasKey(plan => plan.Id);
        builder.Property(plan => plan.Id)
            .ValueGeneratedNever();
        builder.Property(plan => plan.StageId)
            .HasMaxLength(100)
            .IsRequired();
        builder.Property(plan => plan.Title)
            .HasMaxLength(150)
            .IsRequired();
        builder.Property(plan => plan.Description);
        builder.Property(plan => plan.VideoUrl)
            .IsRequired(false);
        builder.Property(plan => plan.Visibility)
            .HasConversion<string>()
            .HasMaxLength(20)
            .IsRequired();
        builder.Property(plan => plan.Content)
            .HasColumnType("jsonb")
            .IsRequired();
        builder.Property(plan => plan.ContentVersion)
            .IsRequired();
        builder.Property(plan => plan.CreatedAt)
            .HasColumnType("timestamp with time zone")
            .IsRequired();
        builder.Property(plan => plan.UpdatedAt)
            .HasColumnType("timestamp with time zone")
            .IsRequired();
        builder.Property(plan => plan.PublishedAt)
            .HasColumnType("timestamp with time zone");
        builder.Property(plan => plan.ThumbnailKey)
            .HasMaxLength(500)
            .IsRequired(false);
        builder.Property(plan => plan.ThumbnailContentType)
            .HasMaxLength(50)
            .IsRequired(false);
        builder.Property(plan => plan.ThumbnailUpdatedAt)
            .HasColumnType("timestamp with time zone")
            .IsRequired(false);

        builder.HasOne(plan => plan.User)
            .WithMany()
            .HasForeignKey(plan => plan.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(plan => plan.Stage)
            .WithMany(stage => stage.Plans)
            .HasForeignKey(plan => plan.StageId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(plan => plan.ParentPlan)
            .WithMany(plan => plan.Forks)
            .HasForeignKey(plan => plan.ParentPlanId)
            .OnDelete(DeleteBehavior.SetNull);

        builder.HasIndex(plan => new { plan.StageId, plan.Visibility });
        builder.HasIndex(plan => new { plan.UserId, plan.UpdatedAt })
            .IsDescending(false, true);
        builder.HasIndex(plan => plan.ParentPlanId);
    }
}
