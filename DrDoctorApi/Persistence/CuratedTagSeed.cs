using DrDoctorApi.Models;

namespace DrDoctorApi.Persistence;

public static class CuratedTagSeed
{
    public static readonly IReadOnlyList<Tag> InitialTags =
    [
        new Tag
        {
            Id = Guid.Parse("a1000000-0000-0000-0000-000000000001"),
            Name = "1P Relay",
            Slug = "1p-relay",
            Description = "Single-operator or solo-relay deployment strategies.",
            IsActive = true,
            DisplayOrder = 1
        },
        new Tag
        {
            Id = Guid.Parse("a1000000-0000-0000-0000-000000000002"),
            Name = "Low Rarity",
            Slug = "low-rarity",
            Description = "Strategies built primarily around lower-rarity operators.",
            IsActive = true,
            DisplayOrder = 2
        },
        new Tag
        {
            Id = Guid.Parse("a1000000-0000-0000-0000-000000000003"),
            Name = "AFK",
            Slug = "afk",
            Description = "Hands-free deployment layouts requiring minimal manual skill timing.",
            IsActive = true,
            DisplayOrder = 3
        },
        new Tag
        {
            Id = Guid.Parse("a1000000-0000-0000-0000-000000000004"),
            Name = "Boss Kill",
            Slug = "boss-kill",
            Description = "Strategies focused on defeating the stage boss.",
            IsActive = true,
            DisplayOrder = 4
        },
        new Tag
        {
            Id = Guid.Parse("a1000000-0000-0000-0000-000000000005"),
            Name = "Trust Farming",
            Slug = "trust-farming",
            Description = "Minimal-squad setups leaving slots open for trust farming.",
            IsActive = true,
            DisplayOrder = 5
        },
        new Tag
        {
            Id = Guid.Parse("a1000000-0000-0000-0000-000000000006"),
            Name = "Challenge Mode",
            Slug = "challenge-mode",
            Description = "Plans tailored for Challenge Mode restrictions.",
            IsActive = true,
            DisplayOrder = 6
        },
        new Tag
        {
            Id = Guid.Parse("a1000000-0000-0000-0000-000000000007"),
            Name = "Event Stage",
            Slug = "event-stage",
            Description = "Strategies for limited-time or side-story event stages.",
            IsActive = true,
            DisplayOrder = 7
        },
        new Tag
        {
            Id = Guid.Parse("a1000000-0000-0000-0000-000000000008"),
            Name = "Risk 18+",
            Slug = "risk-18-plus",
            Description = "High-risk Contingency Contract strategies (Risk 18 or higher).",
            IsActive = true,
            DisplayOrder = 8
        },
        new Tag
        {
            Id = Guid.Parse("a1000000-0000-0000-0000-000000000009"),
            Name = "Fast Clear",
            Slug = "fast-clear",
            Description = "Spawn-camp or burst setups optimized for fast clear times.",
            IsActive = true,
            DisplayOrder = 9
        },
        new Tag
        {
            Id = Guid.Parse("a1000000-0000-0000-0000-000000000010"),
            Name = "No 6-Star",
            Slug = "no-6-star",
            Description = "Strategies that exclude 6-star operators.",
            IsActive = true,
            DisplayOrder = 10
        }
    ];
}
