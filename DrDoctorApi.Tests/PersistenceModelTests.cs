using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Metadata;

namespace DrDoctorApi.Tests;

public sealed class PersistenceModelTests
{
    [Fact]
    public void Stage_and_plan_documents_are_mapped_to_jsonb()
    {
        using var context = CreateContext();

        var stageData = context.Model
            .FindEntityType(typeof(Stage))!
            .FindProperty(nameof(Stage.Data))!;
        var planContent = context.Model
            .FindEntityType(typeof(Plan))!
            .FindProperty(nameof(Plan.Content))!;

        Assert.Equal("jsonb", stageData.GetColumnType());
        Assert.Equal("jsonb", planContent.GetColumnType());
    }

    [Fact]
    public void Plan_relationships_have_explicit_delete_behaviors()
    {
        using var context = CreateContext();
        var planType = context.Model.FindEntityType(typeof(Plan))!;

        var stageForeignKey = planType.GetForeignKeys()
            .Single(foreignKey => foreignKey.PrincipalEntityType.ClrType == typeof(Stage));
        var parentForeignKey = planType.GetForeignKeys()
            .Single(foreignKey => foreignKey.Properties.Any(
                property => property.Name == nameof(Plan.ParentPlanId)));
        var userForeignKey = planType.GetForeignKeys()
            .Single(foreignKey => foreignKey.PrincipalEntityType.ClrType == typeof(ApplicationUser));

        Assert.Equal(DeleteBehavior.Restrict, stageForeignKey.DeleteBehavior);
        Assert.Equal(DeleteBehavior.SetNull, parentForeignKey.DeleteBehavior);
        Assert.Equal(DeleteBehavior.Cascade, userForeignKey.DeleteBehavior);
    }

    [Fact]
    public void Plan_visibility_is_stored_as_a_string_and_expected_indexes_exist()
    {
        using var context = CreateContext();
        var planType = context.GetService<IDesignTimeModel>()
            .Model.FindEntityType(typeof(Plan))!;
        var visibility = planType.FindProperty(nameof(Plan.Visibility))!;

        Assert.Equal("character varying(20)", visibility.GetColumnType());
        Assert.Contains(planType.GetIndexes(), index =>
            index.Properties.Select(property => property.Name)
                .SequenceEqual([nameof(Plan.StageId), nameof(Plan.Visibility)]));
        Assert.Contains(planType.GetIndexes(), index =>
            index.Properties.Select(property => property.Name)
                .SequenceEqual([nameof(Plan.UserId), nameof(Plan.UpdatedAt)]) &&
            index.IsDescending is { } descending &&
            descending.SequenceEqual([false, true]));
        Assert.Contains(planType.GetIndexes(), index =>
            index.Properties.Select(property => property.Name)
                .SequenceEqual([nameof(Plan.ParentPlanId)]));
    }

    [Fact]
    public void Plan_video_url_is_nullable()
    {
        using var context = CreateContext();
        var planType = context.Model.FindEntityType(typeof(Plan))!;
        var videoUrl = planType.FindProperty(nameof(Plan.VideoUrl))!;

        Assert.True(videoUrl.IsNullable);
    }

    private static ApplicationDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<ApplicationDbContext>()
            .UseNpgsql("Host=localhost;Database=drdoctor_model_test;Username=test;Password=test")
            .Options;

        return new ApplicationDbContext(options);
    }
}
