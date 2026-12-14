using System.Security.Cryptography;

namespace DrDoctorApi.GameData.Import;

internal static class ManifestPathHelper
{
    public static string ResolveOutputPath(string rootPath, string output)
    {
        if (Path.IsPathRooted(output))
        {
            throw new InvalidDataException("Manifest output paths must be relative to the input directory.");
        }

        var fullPath = Path.GetFullPath(Path.Combine(rootPath, output));
        var rootPrefix = Path.EndsInDirectorySeparator(rootPath)
            ? rootPath
            : rootPath + Path.DirectorySeparatorChar;
        var comparison = OperatingSystem.IsWindows()
            ? StringComparison.OrdinalIgnoreCase
            : StringComparison.Ordinal;

        if (!fullPath.StartsWith(rootPrefix, comparison))
        {
            throw new InvalidDataException("Manifest output path escapes the input directory.");
        }

        return fullPath;
    }

    public static string ComputeSha256Hex(ReadOnlySpan<byte> bytes) =>
        Convert.ToHexString(SHA256.HashData(bytes)).ToLowerInvariant();
}
