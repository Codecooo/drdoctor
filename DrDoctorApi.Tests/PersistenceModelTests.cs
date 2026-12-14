using DrDoctorApi.Models;
using DrDoctorApi.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Metadata;

namespace DrDoctorApi.Tests;

public sealed class PersistenceModelTests
{
    [Fact]
    public void Stage_plan_and_operator_documents_are_mapped_to_jsonb()
    {
        using var context = CreateContext();

        var stageData = context.Model
            .FindEntityType(typeof(Stage))!
            .FindProperty(nameof(Stage.Data))!;
        var planContent = context.Model
            .FindEntityType(typeof(Plan))!
            .FindProperty(nameof(Plan.Content))!;
        var operatorData = context.Model
            .FindEntityType(typeof(Operator))!
            .FindProperty(nameof(Operator.Data))!;

        Assert.Equal("jsonb", stageData.GetColumnType());
        Assert.Equal("jsonb", planContent.GetColumnType());
        Assert.Equal("jsonb", operatorData.GetColumnType());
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
    public void Community_and_catalog_relationships_have_explicit_keys_indexes_and_delete_behaviors()
    {
        using var context = CreateContext();
        var designModel = context.GetService<IDesignTimeModel>().Model;

        var operatorType = designModel.FindEntityType(typeof(Operator))!;
        Assert.Equal("smallint", operatorType.FindProperty(nameof(Operator.Rarity))!.GetColumnType());
        Assert.Equal("text[]", operatorType.FindProperty(nameof(Operator.Tags))!.GetColumnType());
        Assert.True(operatorType.FindProperty(nameof(Operator.AvatarUrl))!.IsNullable);
        Assert.True(operatorType.FindProperty(nameof(Operator.SourceRevision))!.IsNullable);

        var planOperatorType = designModel.FindEntityType(typeof(PlanOperator))!;
        Assert.Equal(
            [nameof(PlanOperator.PlanId), nameof(PlanOperator.OperatorId)],
            planOperatorType.FindPrimaryKey()!.Properties.Select(p => p.Name));
        Assert.Equal(
            DeleteBehavior.Cascade,
            planOperatorType.GetForeignKeys().Single(fk => fk.PrincipalEntityType.ClrType == typeof(Plan)).DeleteBehavior);
        Assert.Equal(
            DeleteBehavior.Restrict,
            planOperatorType.GetForeignKeys().Single(fk => fk.PrincipalEntityType.ClrType == typeof(Operator)).DeleteBehavior);
        Assert.Contains(planOperatorType.GetIndexes(), index =>
            index.Properties.Select(p => p.Name).SequenceEqual([nameof(PlanOperator.OperatorId)]));

        var planStarType = designModel.FindEntityType(typeof(PlanStar))!;
        Assert.Equal(
            [nameof(PlanStar.PlanId), nameof(PlanStar.UserId)],
            planStarType.FindPrimaryKey()!.Properties.Select(p => p.Name));
        Assert.Equal(
            DeleteBehavior.Cascade,
            planStarType.GetForeignKeys().Single(fk => fk.PrincipalEntityType.ClrType == typeof(Plan)).DeleteBehavior);
        Assert.Equal(
            DeleteBehavior.Cascade,
            planStarType.GetForeignKeys().Single(fk => fk.PrincipalEntityType.ClrType == typeof(ApplicationUser)).DeleteBehavior);
        Assert.Contains(planStarType.GetIndexes(), index =>
            index.Properties.Select(p => p.Name).SequenceEqual([nameof(PlanStar.UserId)]));

        var planCommentType = designModel.FindEntityType(typeof(PlanComment))!;
        Assert.Equal(2000, planCommentType.FindProperty(nameof(PlanComment.Content))!.GetMaxLength());
        Assert.Contains(planCommentType.GetIndexes(), index =>
            index.Properties.Select(p => p.Name).SequenceEqual([nameof(PlanComment.PlanId), nameof(PlanComment.CreatedAt)]) &&
            index.IsDescending is { } desc && desc.SequenceEqual([false, true]) &&
            index.GetFilter() == "\"DeletedAt\" IS NULL");

        var tagType = designModel.FindEntityType(typeof(Tag))!;
        Assert.Contains(tagType.GetIndexes(), index =>
            index.IsUnique && index.Properties.Select(p => p.Name).SequenceEqual([nameof(Tag.Slug)]));
        Assert.Equal(10, CuratedTagSeed.InitialTags.Count);

        var planTagType = designModel.FindEntityType(typeof(PlanTag))!;
        Assert.Equal(
            [nameof(PlanTag.PlanId), nameof(PlanTag.TagId)],
            planTagType.FindPrimaryKey()!.Properties.Select(p => p.Name));
        Assert.Equal(
            DeleteBehavior.Cascade,
            planTagType.GetForeignKeys().Single(fk => fk.PrincipalEntityType.ClrType == typeof(Plan)).DeleteBehavior);
        Assert.Equal(
            DeleteBehavior.Restrict,
            planTagType.GetForeignKeys().Single(fk => fk.PrincipalEntityType.ClrType == typeof(Tag)).DeleteBehavior);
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
    public void Plan_video_url_and_thumbnail_columns_are_nullable()
    {
        using var context = CreateContext();
        var planType = context.Model.FindEntityType(typeof(Plan))!;

        Assert.True(planType.FindProperty(nameof(Plan.VideoUrl))!.IsNullable);
        Assert.True(planType.FindProperty(nameof(Plan.ThumbnailKey))!.IsNullable);
        Assert.True(planType.FindProperty(nameof(Plan.ThumbnailContentType))!.IsNullable);
        Assert.True(planType.FindProperty(nameof(Plan.ThumbnailUpdatedAt))!.IsNullable);
        Assert.Equal(500, planType.FindProperty(nameof(Plan.ThumbnailKey))!.GetMaxLength());
        Assert.Equal(50, planType.FindProperty(nameof(Plan.ThumbnailContentType))!.GetMaxLength());
    }

    private static ApplicationDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<ApplicationDbContext>()
            .UseNpgsql("Host=localhost;Database=drdoctor_model_test;Username=test;Password=test")
            .Options;

        return new ApplicationDbContext(options);
    }
}
