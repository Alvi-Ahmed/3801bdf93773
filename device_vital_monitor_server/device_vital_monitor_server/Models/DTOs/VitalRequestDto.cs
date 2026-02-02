using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace device_vital_monitor_server.Models.DTOs;

public class VitalRequestDto
{
    [Required]
    [JsonPropertyName("device_id")]
    public string DeviceId { get; set; } = string.Empty;

    [Required]
    [JsonPropertyName("timestamp")]
    public DateTime Timestamp { get; set; }

    [Required]
    [Range(0, 3)]
    [JsonPropertyName("thermal_value")]
    public int ThermalValue { get; set; }

    [Required]
    [Range(0, 100)]
    [JsonPropertyName("battery_level")]
    public int BatteryLevel { get; set; }

    [Required]
    [Range(0, 100)]
    [JsonPropertyName("memory_usage")]
    public int MemoryUsage { get; set; }
}
