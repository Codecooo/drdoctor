using DrDoctorApi.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DrDoctorApi.Persistence.Configurations;

public sealed class PlanOperatorConfiguration : IEntityTypeConfiguration<PlanOperator>
{
    public void Configure(EntityTypeBuilder<PlanOperator> builder)
    {
        builder.ToTable("PlanOperators");

        builder.HasKey(po => new { po.PlanId, po.OperatorId });

        builder.Property(po => po.OperatorId)
            .HasMaxLength(100)
            .IsRequired();
        builder.Property(po => po.FirstDeploymentOrder)
            .IsRequired();

        builder.HasOne(po => po.Plan)
            .WithMany(plan => plan.PlanOperators)
            .HasForeignKey(po => po.PlanId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(po => po.Operator)
            .WithMany(op => op.PlanOperators)
            .HasForeignKey(po => po.OperatorId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(po => po.OperatorId);
    }
}
