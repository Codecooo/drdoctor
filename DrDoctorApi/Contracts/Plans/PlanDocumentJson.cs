using System.Text.Json;
using System.Text.Json.Serialization;

namespace DrDoctorApi.Contracts.Plans;

public static class PlanDocumentJson
{
    public const int MaximumDocumentSizeBytes = 256 * 1024;

    public static void Configure(JsonSerializerOptions options)
    {
        options.Converters.Add(new JsonStringEnumConverter(allowIntegerValues: false));
    }

    public static JsonSerializerOptions CreateOptions()
    {
        var options = new JsonSerializerOptions(JsonSerializerDefaults.Web);
        Configure(options);
        return options;
    }
}
