using System.Text.Json;
using DrDoctorApi.Contracts.Plans;

namespace DrDoctorApi.Plans;

public static class StageMapDimensionsExtractor
{
    public static StageMapDimensions? TryExtract(JsonElement stageData)
    {
        if (stageData.ValueKind != JsonValueKind.Object ||
            !stageData.TryGetProperty("map", out var map) ||
            map.ValueKind != JsonValueKind.Object ||
            !map.TryGetProperty("grid", out var grid) ||
            grid.ValueKind != JsonValueKind.Array)
        {
            return null;
        }

        var height = grid.GetArrayLength();
        if (height == 0)
        {
            return null;
        }

        var width = -1;
        foreach (var row in grid.EnumerateArray())
        {
            if (row.ValueKind != JsonValueKind.Array)
            {
                return null;
            }

            var rowWidth = row.GetArrayLength();
            if (rowWidth == 0 || (width >= 0 && width != rowWidth))
            {
                return null;
            }

            width = rowWidth;
        }

        return width > 0 ? new StageMapDimensions(width, height) : null;
    }
}
