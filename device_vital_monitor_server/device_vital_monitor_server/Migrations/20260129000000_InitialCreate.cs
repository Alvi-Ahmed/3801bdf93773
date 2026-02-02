using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace device_vital_monitor_server.Migrations
{
    /// <inheritdoc />
    public partial class InitialCreate : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "DeviceVitals",
                columns: table => new
                {
                    Id = table.Column<long>(type: "INTEGER", nullable: false)
                        .Annotation("Sqlite:Autoincrement", true),
                    DeviceId = table.Column<string>(type: "TEXT", maxLength: 200, nullable: false),
                    Timestamp = table.Column<DateTime>(type: "TEXT", nullable: false),
                    ThermalValue = table.Column<int>(type: "INTEGER", nullable: false),
                    BatteryLevel = table.Column<int>(type: "INTEGER", nullable: false),
                    MemoryUsage = table.Column<int>(type: "INTEGER", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "TEXT", nullable: false, defaultValueSql: "CURRENT_TIMESTAMP")
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_DeviceVitals", x => x.Id);
                });

            migrationBuilder.CreateIndex(
                name: "IX_DeviceVitals_DeviceId",
                table: "DeviceVitals",
                column: "DeviceId");

            migrationBuilder.CreateIndex(
                name: "IX_DeviceVitals_Timestamp",
                table: "DeviceVitals",
                column: "Timestamp");

            migrationBuilder.CreateIndex(
                name: "IX_DeviceVitals_DeviceId_Timestamp",
                table: "DeviceVitals",
                columns: new[] { "DeviceId", "Timestamp" },
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "DeviceVitals");
        }
    }
}
