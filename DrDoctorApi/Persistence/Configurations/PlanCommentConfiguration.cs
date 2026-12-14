using DrDoctorApi.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DrDoctorApi.Persistence.Configurations;

public sealed class PlanCommentConfiguration : IEntityTypeConfiguration<PlanComment>
{
    public void Configure(EntityTypeBuilder<PlanComment> builder)
    {
        builder.ToTable("PlanComments");

        builder.HasKey(comment => comment.Id);
        builder.Property(comment => comment.Id)
            .ValueGeneratedNever();

        builder.Property(comment => comment.Content)
            .HasMaxLength(2000)
            .IsRequired();
        builder.Property(comment => comment.CreatedAt)
            .HasColumnType("timestamp with time zone")
            .IsRequired();
        builder.Property(comment => comment.UpdatedAt)
            .HasColumnType("timestamp with time zone")
            .IsRequired(false);
        builder.Property(comment => comment.DeletedAt)
            .HasColumnType("timestamp with time zone")
            .IsRequired(false);

        builder.HasOne(comment => comment.Plan)
            .WithMany(plan => plan.PlanComments)
            .HasForeignKey(comment => comment.PlanId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(comment => comment.User)
            .WithMany()
            .HasForeignKey(comment => comment.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasIndex(comment => new { comment.PlanId, comment.CreatedAt })
            .IsDescending(false, true)
            .HasFilter("\"DeletedAt\" IS NULL");
    }
}
