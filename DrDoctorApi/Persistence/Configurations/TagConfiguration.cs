using DrDoctorApi.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DrDoctorApi.Persistence.Configurations;

public sealed class TagConfiguration : IEntityTypeConfiguration<Tag>
{
    public void Configure(EntityTypeBuilder<Tag> builder)
    {
        builder.ToTable("Tags");

        builder.HasKey(tag => tag.Id);
        builder.Property(tag => tag.Id)
            .ValueGeneratedNever();

        builder.Property(tag => tag.Name)
            .HasMaxLength(50)
            .IsRequired();
        builder.Property(tag => tag.Slug)
            .HasMaxLength(60)
            .IsRequired();
        builder.Property(tag => tag.Description)
            .HasMaxLength(250)
            .IsRequired(false);
        builder.Property(tag => tag.IsActive)
            .HasDefaultValue(true)
            .IsRequired();
        builder.Property(tag => tag.DisplayOrder)
            .IsRequired();

        builder.HasIndex(tag => tag.Slug)
            .IsUnique();

        builder.HasData(CuratedTagSeed.InitialTags);
    }
}
