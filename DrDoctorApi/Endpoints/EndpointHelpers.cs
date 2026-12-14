using System.Security.Claims;

namespace DrDoctorApi.Endpoints;

internal static class EndpointHelpers
{
    public const int DefaultPageSize = 20;
    public const int MaximumPageSize = 100;

    public static bool TryGetUserId(ClaimsPrincipal principal, out Guid userId)
    {
        var claimValue =
            principal.FindFirstValue(ClaimTypes.NameIdentifier) ??
            principal.FindFirstValue("sub");
        return Guid.TryParse(claimValue, out userId);
    }

    public static Guid? GetOptionalUserId(ClaimsPrincipal principal) =>
        TryGetUserId(principal, out var userId) ? userId : null;

    public static bool TryGetPagination(
        int? page,
        int? pageSize,
        out int selectedPage,
        out int selectedPageSize,
        out int offset,
        out Dictionary<string, string[]> errors)
    {
        selectedPage = page ?? 1;
        selectedPageSize = pageSize ?? DefaultPageSize;
        errors = new Dictionary<string, string[]>();

        if (selectedPage < 1)
        {
            errors["page"] = ["Page must be greater than or equal to 1."];
        }

        if (selectedPageSize < 1 || selectedPageSize > MaximumPageSize)
        {
            errors["pageSize"] = [$"Page size must be between 1 and {MaximumPageSize}."];
        }

        var offsetValue = (long)(selectedPage - 1) * selectedPageSize;
        if (offsetValue > int.MaxValue)
        {
            errors["page"] = ["Requested page is outside the supported range."];
        }

        offset = errors.Count == 0 ? (int)offsetValue : 0;
        return errors.Count == 0;
    }
}
