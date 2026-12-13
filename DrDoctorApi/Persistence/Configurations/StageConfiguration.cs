using DrDoctorApi.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DrDoctorApi.Persistence.Configurations;

public sealed class StageConfiguration : IEntityTypeConfiguration<Stage>
{
    public void Configure(EntityTypeBuilder<Stage> builder)
    {
        builder.ToTable("Stages");
        builder.HasKey(stage => stage.StageId);

        builder.Property(stage => stage.StageId)
            .HasMaxLength(100);
        builder.Property(stage => stage.Code)
            .HasMaxLength(100);
        builder.Property(stage => stage.Name)
            .HasMaxLength(200);
        builder.Property(stage => stage.Category)
            .HasMaxLength(100);
        builder.Property(stage => stage.Status)
            .HasMaxLength(30)
            .IsRequired();
        builder.Property(stage => stage.Data)
            .HasColumnType("jsonb")
            .IsRequired();
        builder.Property(stage => stage.ContentHash)
            .HasMaxLength(64)
            .IsRequired();
        builder.Property(stage => stage.SchemaVersion)
            .IsRequired();
        builder.Property(stage => stage.SourceRevision)
            .HasMaxLength(40)
            .IsRequired();
        builder.Property(stage => stage.UpdatedAt)
            .HasColumnType("timestamp with time zone")
            .IsRequired();

        builder.HasIndex(stage => stage.ContentHash);
    }
}
