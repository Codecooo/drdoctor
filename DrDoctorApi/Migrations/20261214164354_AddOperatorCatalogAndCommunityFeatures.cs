using System;
using System.Text.Json;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace DrDoctorApi.Migrations;

/// <inheritdoc />
public partial class _20261214164354_AddOperatorCatalogAndCommunityFeatures : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<string>(
            name: "ThumbnailContentType",
            table: "Plans",
            type: "character varying(50)",
            maxLength: 50,
            nullable: true);

        migrationBuilder.AddColumn<string>(
            name: "ThumbnailKey",
            table: "Plans",
            type: "character varying(500)",
            maxLength: 500,
            nullable: true);

        migrationBuilder.AddColumn<DateTimeOffset>(
            name: "ThumbnailUpdatedAt",
            table: "Plans",
            type: "timestamp with time zone",
            nullable: true);

        migrationBuilder.CreateTable(
            name: "Operators",
            columns: table => new
            {
                Id = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                Name = table.Column<string>(type: "character varying(150)", maxLength: 150, nullable: false),
                Appellation = table.Column<string>(type: "character varying(150)", maxLength: 150, nullable: false),
                Rarity = table.Column<short>(type: "smallint", nullable: false),
                Profession = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: false),
                SubProfessionId = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                Position = table.Column<string>(type: "character varying(30)", maxLength: 30, nullable: false),
                Tags = table.Column<string[]>(type: "text[]", nullable: false),
                AvatarUrl = table.Column<string>(type: "text", nullable: true),
                Data = table.Column<JsonElement>(type: "jsonb", nullable: false),
                Status = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                ContentHash = table.Column<string>(type: "character varying(64)", maxLength: 64, nullable: false),
                SchemaVersion = table.Column<int>(type: "integer", nullable: false),
                SourceRevision = table.Column<string>(type: "character varying(40)", maxLength: 40, nullable: true),
                UpdatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_Operators", x => x.Id);
                table.CheckConstraint("CK_Operators_Status", "\"Status\" IN ('complete', 'partial')");
            });

        migrationBuilder.CreateTable(
            name: "PlanComments",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "uuid", nullable: false),
                PlanId = table.Column<Guid>(type: "uuid", nullable: false),
                UserId = table.Column<Guid>(type: "uuid", nullable: false),
                Content = table.Column<string>(type: "character varying(2000)", maxLength: 2000, nullable: false),
                CreatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                UpdatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: true),
                DeletedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: true)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_PlanComments", x => x.Id);
                table.ForeignKey(
                    name: "FK_PlanComments_AspNetUsers_UserId",
                    column: x => x.UserId,
                    principalTable: "AspNetUsers",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
                table.ForeignKey(
                    name: "FK_PlanComments_Plans_PlanId",
                    column: x => x.PlanId,
                    principalTable: "Plans",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateTable(
            name: "PlanStars",
            columns: table => new
            {
                PlanId = table.Column<Guid>(type: "uuid", nullable: false),
                UserId = table.Column<Guid>(type: "uuid", nullable: false),
                CreatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_PlanStars", x => new { x.PlanId, x.UserId });
                table.ForeignKey(
                    name: "FK_PlanStars_AspNetUsers_UserId",
                    column: x => x.UserId,
                    principalTable: "AspNetUsers",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
                table.ForeignKey(
                    name: "FK_PlanStars_Plans_PlanId",
                    column: x => x.PlanId,
                    principalTable: "Plans",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateTable(
            name: "Tags",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "uuid", nullable: false),
                Name = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: false),
                Slug = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                Description = table.Column<string>(type: "character varying(250)", maxLength: 250, nullable: true),
                IsActive = table.Column<bool>(type: "boolean", nullable: false, defaultValue: true),
                DisplayOrder = table.Column<int>(type: "integer", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_Tags", x => x.Id);
            });

        migrationBuilder.CreateTable(
            name: "PlanOperators",
            columns: table => new
            {
                PlanId = table.Column<Guid>(type: "uuid", nullable: false),
                OperatorId = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                FirstDeploymentOrder = table.Column<int>(type: "integer", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_PlanOperators", x => new { x.PlanId, x.OperatorId });
                table.ForeignKey(
                    name: "FK_PlanOperators_Operators_OperatorId",
                    column: x => x.OperatorId,
                    principalTable: "Operators",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
                table.ForeignKey(
                    name: "FK_PlanOperators_Plans_PlanId",
                    column: x => x.PlanId,
                    principalTable: "Plans",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateTable(
            name: "PlanTags",
            columns: table => new
            {
                PlanId = table.Column<Guid>(type: "uuid", nullable: false),
                TagId = table.Column<Guid>(type: "uuid", nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_PlanTags", x => new { x.PlanId, x.TagId });
                table.ForeignKey(
                    name: "FK_PlanTags_Plans_PlanId",
                    column: x => x.PlanId,
                    principalTable: "Plans",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
                table.ForeignKey(
                    name: "FK_PlanTags_Tags_TagId",
                    column: x => x.TagId,
                    principalTable: "Tags",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Restrict);
            });

        migrationBuilder.InsertData(
            table: "Tags",
            columns: new[] { "Id", "Description", "DisplayOrder", "IsActive", "Name", "Slug" },
            values: new object[,]
            {
                { new Guid("a1000000-0000-0000-0000-000000000001"), "Single-operator or solo-relay deployment strategies.", 1, true, "1P Relay", "1p-relay" },
                { new Guid("a1000000-0000-0000-0000-000000000002"), "Strategies built primarily around lower-rarity operators.", 2, true, "Low Rarity", "low-rarity" },
                { new Guid("a1000000-0000-0000-0000-000000000003"), "Hands-free deployment layouts requiring minimal manual skill timing.", 3, true, "AFK", "afk" },
                { new Guid("a1000000-0000-0000-0000-000000000004"), "Strategies focused on defeating the stage boss.", 4, true, "Boss Kill", "boss-kill" },
                { new Guid("a1000000-0000-0000-0000-000000000005"), "Minimal-squad setups leaving slots open for trust farming.", 5, true, "Trust Farming", "trust-farming" },
                { new Guid("a1000000-0000-0000-0000-000000000006"), "Plans tailored for Challenge Mode restrictions.", 6, true, "Challenge Mode", "challenge-mode" },
                { new Guid("a1000000-0000-0000-0000-000000000007"), "Strategies for limited-time or side-story event stages.", 7, true, "Event Stage", "event-stage" },
                { new Guid("a1000000-0000-0000-0000-000000000008"), "High-risk Contingency Contract strategies (Risk 18 or higher).", 8, true, "Risk 18+", "risk-18-plus" },
                { new Guid("a1000000-0000-0000-0000-000000000009"), "Spawn-camp or burst setups optimized for fast clear times.", 9, true, "Fast Clear", "fast-clear" },
                { new Guid("a1000000-0000-0000-0000-000000000010"), "Strategies that exclude 6-star operators.", 10, true, "No 6-Star", "no-6-star" }
            });

        migrationBuilder.CreateIndex(
            name: "IX_Operators_ContentHash",
            table: "Operators",
            column: "ContentHash");

        migrationBuilder.CreateIndex(
            name: "IX_Operators_Position",
            table: "Operators",
            column: "Position");

        migrationBuilder.CreateIndex(
            name: "IX_Operators_Profession",
            table: "Operators",
            column: "Profession");

        migrationBuilder.CreateIndex(
            name: "IX_Operators_Rarity",
            table: "Operators",
            column: "Rarity");

        migrationBuilder.CreateIndex(
            name: "IX_PlanComments_PlanId_CreatedAt",
            table: "PlanComments",
            columns: new[] { "PlanId", "CreatedAt" },
            descending: new[] { false, true },
            filter: "\"DeletedAt\" IS NULL");

        migrationBuilder.CreateIndex(
            name: "IX_PlanComments_UserId",
            table: "PlanComments",
            column: "UserId");

        migrationBuilder.CreateIndex(
            name: "IX_PlanOperators_OperatorId",
            table: "PlanOperators",
            column: "OperatorId");

        migrationBuilder.CreateIndex(
            name: "IX_PlanStars_UserId",
            table: "PlanStars",
            column: "UserId");

        migrationBuilder.CreateIndex(
            name: "IX_PlanTags_TagId",
            table: "PlanTags",
            column: "TagId");

        migrationBuilder.CreateIndex(
            name: "IX_Tags_Slug",
            table: "Tags",
            column: "Slug",
            unique: true);
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropTable(
            name: "PlanComments");

        migrationBuilder.DropTable(
            name: "PlanOperators");

        migrationBuilder.DropTable(
            name: "PlanStars");

        migrationBuilder.DropTable(
            name: "PlanTags");

        migrationBuilder.DropTable(
            name: "Operators");

        migrationBuilder.DropTable(
            name: "Tags");

        migrationBuilder.DropColumn(
            name: "ThumbnailContentType",
            table: "Plans");

        migrationBuilder.DropColumn(
            name: "ThumbnailKey",
            table: "Plans");

        migrationBuilder.DropColumn(
            name: "ThumbnailUpdatedAt",
            table: "Plans");
    }
}
