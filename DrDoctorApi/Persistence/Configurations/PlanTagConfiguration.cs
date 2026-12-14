using DrDoctorApi.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DrDoctorApi.Persistence.Configurations;

public sealed class PlanTagConfiguration : IEntityTypeConfiguration<PlanTag>
{
    public void Configure(EntityTypeBuilder<PlanTag> builder)
    {
        builder.ToTable("PlanTags");

        builder.HasKey(pt => new { pt.PlanId, pt.TagId });

        builder.HasOne(pt => pt.Plan)
            .WithMany(plan => plan.PlanTags)
            .HasForeignKey(pt => pt.PlanId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(pt => pt.Tag)
            .WithMany(tag => tag.PlanTags)
            .HasForeignKey(pt => pt.TagId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(pt => pt.TagId);
    }
}
