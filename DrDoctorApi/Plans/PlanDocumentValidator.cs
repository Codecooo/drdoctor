using System.Text.Json;
using DrDoctorApi.Contracts.Plans;

namespace DrDoctorApi.Plans;

public static class PlanDocumentValidator
{
    public const int SupportedVersion = 1;
    public const int MaximumPlacements = 100;

    private const int MinimumOperatorLevel = 1;

    public static IReadOnlyList<PlanDocumentValidationError> Validate(
        PlanDocumentDto? document,
        StageMapDimensions? mapDimensions = null)
    {
        var errors = new List<PlanDocumentValidationError>();
        if (document is null)
        {
            errors.Add(new PlanDocumentValidationError("document", "A plan document is required."));
            return errors;
        }

        if (document.Version != SupportedVersion)
        {
            errors.Add(new PlanDocumentValidationError(
                "version",
                $"Plan document version must be {SupportedVersion}."));
        }

        if (document.Placements is null)
        {
            errors.Add(new PlanDocumentValidationError(
                "placements",
                "The placements array is required."));
            return errors;
        }

        if (document.Placements.Count > MaximumPlacements)
        {
            errors.Add(new PlanDocumentValidationError(
                "placements",
                $"A plan may contain at most {MaximumPlacements} placements."));
            return errors;
        }

        if (mapDimensions is { Width: < 1 } or { Height: < 1 })
        {
            errors.Add(new PlanDocumentValidationError(
                "mapDimensions",
                "Stage map width and height must be positive."));
            return errors;
        }

        var placementIds = new HashSet<string>(StringComparer.Ordinal);
        var operatorIds = new HashSet<string>(StringComparer.Ordinal);
        var deploymentOrders = new HashSet<int>();

        for (var index = 0; index < document.Placements.Count; index++)
        {
            var placement = document.Placements[index];
            var field = $"placements[{index}]";
            if (placement is null)
            {
                errors.Add(new PlanDocumentValidationError(field, "A placement object is required."));
                continue;
            }

            ValidateIdentifier(placement.Id, $"{field}.id", "Placement ID", placementIds, errors);
            ValidateIdentifier(
                placement.OperatorId,
                $"{field}.operatorId",
                "Operator ID",
                operatorIds,
                errors);

            ValidatePosition(placement.Position, field, mapDimensions, errors);
            ValidateDirection(placement.Direction, field, errors);
            ValidateDeploymentOrder(placement.DeploymentOrder, field, deploymentOrders, errors);
            ValidateRecommendation(placement.Recommendation, field, errors);
        }

        if (errors.Count == 0 &&
            JsonSerializer.SerializeToUtf8Bytes(document, PlanDocumentJson.CreateOptions()).Length >
            PlanDocumentJson.MaximumDocumentSizeBytes)
        {
            errors.Add(new PlanDocumentValidationError(
                "document",
                $"The serialized plan document must not exceed {PlanDocumentJson.MaximumDocumentSizeBytes} bytes."));
        }

        return errors;
    }

    private static void ValidateIdentifier(
        string? value,
        string field,
        string label,
        HashSet<string> seen,
        ICollection<PlanDocumentValidationError> errors)
    {
        if (string.IsNullOrWhiteSpace(value))
        {
            errors.Add(new PlanDocumentValidationError(field, $"{label} must not be empty."));
            return;
        }

        var normalizedValue = value.Trim();
        if (!seen.Add(normalizedValue))
        {
            errors.Add(new PlanDocumentValidationError(field, $"{label} must be unique."));
        }
    }

    private static void ValidatePosition(
        PlanPositionDto? position,
        string field,
        StageMapDimensions? mapDimensions,
        ICollection<PlanDocumentValidationError> errors)
    {
        if (position is null)
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.position",
                "A map position is required."));
            return;
        }

        if (position.X is null)
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.position.x",
                "The x coordinate is required."));
        }
        else if (position.X < 0 ||
                 (mapDimensions is { } dimensions && position.X >= dimensions.Width))
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.position.x",
                mapDimensions is null
                    ? "The x coordinate must be non-negative."
                    : $"The x coordinate must be between 0 and {mapDimensions.Value.Width - 1}."));
        }

        if (position.Y is null)
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.position.y",
                "The y coordinate is required."));
        }
        else if (position.Y < 0 ||
                 (mapDimensions is { } dimensions && position.Y >= dimensions.Height))
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.position.y",
                mapDimensions is null
                    ? "The y coordinate must be non-negative."
                    : $"The y coordinate must be between 0 and {mapDimensions.Value.Height - 1}."));
        }
    }

    private static void ValidateDirection(
        CardinalDirection? direction,
        string field,
        ICollection<PlanDocumentValidationError> errors)
    {
        if (direction is null || !Enum.IsDefined(direction.Value))
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.direction",
                "Direction must be Up, Right, Down, or Left."));
        }
    }

    private static void ValidateDeploymentOrder(
        int? deploymentOrder,
        string field,
        HashSet<int> seen,
        ICollection<PlanDocumentValidationError> errors)
    {
        if (deploymentOrder is null || deploymentOrder <= 0)
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.deploymentOrder",
                "Deployment order must be a positive integer."));
            return;
        }

        if (!seen.Add(deploymentOrder.Value))
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.deploymentOrder",
                "Deployment order must be unique within the plan."));
        }
    }

    private static void ValidateRecommendation(
        OperatorRecommendationDto? recommendation,
        string field,
        ICollection<PlanDocumentValidationError> errors)
    {
        if (recommendation is null)
        {
            return;
        }

        if (recommendation.Promotion is { } promotion && !Enum.IsDefined(promotion))
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.recommendation.promotion",
                "Promotion must be E0, E1, or E2."));
        }

        if (recommendation.Level is { } level && level < MinimumOperatorLevel)
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.recommendation.level",
                $"Operator level must be at least {MinimumOperatorLevel}."));
        }

        if (recommendation.SkillIndex is <= 0)
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.recommendation.skillIndex",
                "Skill index must be a positive, one-based integer."));
        }

        if (recommendation.SkillLevel is { } skillLevel &&
            (skillLevel < 1 || skillLevel > 7))
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.recommendation.skillLevel",
                "Skill level must be between 1 and 7."));
        }

        if (recommendation.Mastery is { } mastery &&
            (mastery < 0 || mastery > 3))
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.recommendation.mastery",
                "Mastery must be between 0 and 3."));
        }

        if (recommendation.SkillIndex.HasValue != recommendation.SkillLevel.HasValue)
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.recommendation",
                "Skill index and skill level must be supplied together."));
        }

        if (recommendation.Mastery.HasValue && !recommendation.SkillIndex.HasValue)
        {
            errors.Add(new PlanDocumentValidationError(
                $"{field}.recommendation.mastery",
                "A skill must be selected when a mastery recommendation is supplied."));
        }
    }
}
