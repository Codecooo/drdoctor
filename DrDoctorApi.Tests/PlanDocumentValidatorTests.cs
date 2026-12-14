using System.Text.Json;
using DrDoctorApi.Contracts.Plans;
using DrDoctorApi.Plans;

namespace DrDoctorApi.Tests;

public sealed class PlanDocumentValidatorTests
{
    [Fact]
    public void Valid_document_round_trips_with_string_enums()
    {
        var document = CreateDocument();
        var json = JsonSerializer.Serialize(document, PlanDocumentJson.CreateOptions());

        using var parsedJson = JsonDocument.Parse(json);
        var placement = parsedJson.RootElement.GetProperty("placements")[0];
        Assert.Equal("Right", placement.GetProperty("direction").GetString());
        Assert.Equal(
            "E2",
            placement.GetProperty("recommendation").GetProperty("promotion").GetString());

        var roundTripped = JsonSerializer.Deserialize<PlanDocumentDto>(
            json,
            PlanDocumentJson.CreateOptions());
        Assert.Empty(PlanDocumentValidator.Validate(roundTripped));
    }

    [Fact]
    public void Empty_placements_are_valid_but_missing_placements_are_not()
    {
        var emptyDocument = new PlanDocumentDto
        {
            Version = PlanDocumentValidator.SupportedVersion,
            Placements = []
        };
        var missingPlacements = emptyDocument with { Placements = null };

        Assert.Empty(PlanDocumentValidator.Validate(emptyDocument));
        Assert.Contains(
            PlanDocumentValidator.Validate(missingPlacements),
            error => error.Field == "placements");
    }

    [Fact]
    public void Validator_rejects_unsupported_versions_and_duplicate_identifiers_and_orders()
    {
        var placement = CreatePlacement();
        var document = CreateDocument() with
        {
            Version = 2,
            Placements = [placement, placement with { Id = " placement-1 " }]
        };

        var errors = PlanDocumentValidator.Validate(document);

        Assert.Contains(errors, error => error.Field == "version");
        Assert.Contains(errors, error => error.Field == "placements[1].id");
        Assert.Contains(errors, error => error.Field == "placements[1].operatorId");
        Assert.Contains(errors, error => error.Field == "placements[1].deploymentOrder");
    }

    [Fact]
    public void Validator_rejects_missing_required_fields_invalid_direction_and_negative_coordinates()
    {
        var placement = CreatePlacement() with
        {
            OperatorId = " ",
            Position = new PlanPositionDto { X = -1 },
            Direction = (CardinalDirection)99,
            DeploymentOrder = 0
        };
        var document = CreateDocument() with { Placements = [placement] };

        var errors = PlanDocumentValidator.Validate(document);

        Assert.Contains(errors, error => error.Field == "placements[0].operatorId");
        Assert.Contains(errors, error => error.Field == "placements[0].position.x");
        Assert.Contains(errors, error => error.Field == "placements[0].position.y");
        Assert.Contains(errors, error => error.Field == "placements[0].direction");
        Assert.Contains(errors, error => error.Field == "placements[0].deploymentOrder");
    }

    [Fact]
    public void Validator_checks_map_bounds_when_dimensions_are_available()
    {
        var placement = CreatePlacement() with
        {
            Position = new PlanPositionDto { X = 11, Y = 8 }
        };

        var errors = PlanDocumentValidator.Validate(
            CreateDocument() with { Placements = [placement] },
            new StageMapDimensions(11, 8));

        Assert.Contains(errors, error => error.Field == "placements[0].position.x");
        Assert.Contains(errors, error => error.Field == "placements[0].position.y");
    }

    [Fact]
    public void Validator_rejects_invalid_recommendations_and_incomplete_skill_selection()
    {
        var placement = CreatePlacement() with
        {
            Recommendation = new OperatorRecommendationDto
            {
                Promotion = (OperatorPromotion)99,
                Level = 0,
                SkillIndex = 0,
                SkillLevel = 8,
                Mastery = 4
            }
        };

        var incompleteSkillPlacement = CreatePlacement() with
        {
            Id = "placement-2",
            OperatorId = "operator-test-2",
            DeploymentOrder = 2,
            Recommendation = new OperatorRecommendationDto { Mastery = 0 }
        };
        var incompleteSkillLevelPlacement = CreatePlacement() with
        {
            Id = "placement-3",
            OperatorId = "operator-test-3",
            DeploymentOrder = 3,
            Recommendation = new OperatorRecommendationDto { SkillIndex = 2 }
        };
        var errors = PlanDocumentValidator.Validate(
            CreateDocument() with
            {
                Placements = [placement, incompleteSkillPlacement, incompleteSkillLevelPlacement]
            });

        Assert.Contains(errors, error => error.Field == "placements[0].recommendation.promotion");
        Assert.Contains(errors, error => error.Field == "placements[0].recommendation.level");
        Assert.Contains(errors, error => error.Field == "placements[0].recommendation.skillIndex");
        Assert.Contains(errors, error => error.Field == "placements[0].recommendation.skillLevel");
        Assert.Contains(errors, error => error.Field == "placements[0].recommendation.mastery");
        Assert.Contains(errors, error => error.Field == "placements[1].recommendation.mastery");
        Assert.Contains(errors, error => error.Field == "placements[2].recommendation");
    }

    [Fact]
    public void Json_configuration_rejects_numeric_enum_ordinals()
    {
        Assert.Throws<JsonException>(() =>
            JsonSerializer.Deserialize<CardinalDirection>("1", PlanDocumentJson.CreateOptions()));
    }

    [Fact]
    public void Validator_enforces_document_and_placement_limits()
    {
        var oversizedDocument = CreateDocument() with
        {
            Notes = new string('x', PlanDocumentJson.MaximumDocumentSizeBytes)
        };
        var excessivePlacements = CreateDocument() with
        {
            Placements = Enumerable.Range(0, PlanDocumentValidator.MaximumPlacements + 1)
                .Select(index => CreatePlacement() with
                {
                    Id = $"placement-{index}",
                    OperatorId = $"operator-{index}",
                    DeploymentOrder = index + 1
                })
                .ToArray()
        };

        Assert.Contains(
            PlanDocumentValidator.Validate(oversizedDocument),
            error => error.Field == "document");
        Assert.Contains(
            PlanDocumentValidator.Validate(excessivePlacements),
            error => error.Field == "placements");
    }

    private static PlanDocumentDto CreateDocument() => new()
    {
        Version = PlanDocumentValidator.SupportedVersion,
        Placements = [CreatePlacement()]
    };

    private static PlanPlacementDto CreatePlacement() => new()
    {
        Id = "placement-1",
        OperatorId = "char_002_amiya",
        Position = new PlanPositionDto { X = 3, Y = 2 },
        Direction = CardinalDirection.Right,
        DeploymentOrder = 1,
        Recommendation = new OperatorRecommendationDto
        {
            Promotion = OperatorPromotion.E2,
            Level = 60,
            SkillIndex = 2,
            SkillLevel = 7,
            Mastery = 3
        }
    };
}
