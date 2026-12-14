using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace DrDoctorApi.Migrations;

/// <inheritdoc />
public partial class _20261214053755_AddPlanVideoUrl : Migration
{
    /// <inheritdoc />
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<string>(
            name: "VideoUrl",
            table: "Plans",
            type: "text",
            nullable: true);
    }

    /// <inheritdoc />
    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropColumn(
            name: "VideoUrl",
            table: "Plans");
    }
}
