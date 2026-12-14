using DrDoctorApi.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DrDoctorApi.Persistence.Configurations;

public sealed class OperatorConfiguration : IEntityTypeConfiguration<Operator>
{
    public void Configure(EntityTypeBuilder<Operator> builder)
    {
        builder.ToTable("Operators", table =>
        {
            table.HasCheckConstraint(
                "CK_Operators_Status",
                "\"Status\" IN ('complete', 'partial')");
        });

        builder.HasKey(op => op.Id);

        builder.Property(op => op.Id)
            .HasMaxLength(100);
        builder.Property(op => op.Name)
            .HasMaxLength(150)
            .IsRequired();
        builder.Property(op => op.Appellation)
            .HasMaxLength(150)
            .IsRequired();
        builder.Property(op => op.Rarity)
            .HasColumnType("smallint")
            .IsRequired();
        builder.Property(op => op.Profession)
            .HasMaxLength(50)
            .IsRequired();
        builder.Property(op => op.SubProfessionId)
            .HasMaxLength(100)
            .IsRequired();
        builder.Property(op => op.Position)
            .HasMaxLength(30)
            .IsRequired();
        builder.PrimitiveCollection(op => op.Tags)
            .HasColumnType("text[]")
            .IsRequired();
        builder.Property(op => op.AvatarUrl)
            .HasColumnType("text")
            .IsRequired(false);
        builder.Property(op => op.Data)
            .HasColumnType("jsonb")
            .IsRequired();
        builder.Property(op => op.Status)
            .HasMaxLength(20)
            .IsRequired();
        builder.Property(op => op.ContentHash)
            .HasMaxLength(64)
            .IsRequired();
        builder.Property(op => op.SchemaVersion)
            .IsRequired();
        builder.Property(op => op.SourceRevision)
            .HasMaxLength(40)
            .IsRequired(false);
        builder.Property(op => op.UpdatedAt)
            .HasColumnType("timestamp with time zone")
            .IsRequired();

        builder.HasIndex(op => op.ContentHash);
        builder.HasIndex(op => op.Profession);
        builder.HasIndex(op => op.Rarity);
        builder.HasIndex(op => op.Position);
    }
}
