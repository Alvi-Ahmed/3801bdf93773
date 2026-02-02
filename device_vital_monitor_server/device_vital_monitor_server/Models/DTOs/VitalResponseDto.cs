using System.Text.Json.Serialization;

namespace device_vital_monitor_server.Models.DTOs;

public class VitalResponseDto
{
    [JsonPropertyName("id")]
    public long Id { get; set; }

    [JsonPropertyName("device_id")]
    public string DeviceId { get; set; } = string.Empty;

    [JsonPropertyName("timestamp")]
    public DateTime Timestamp { get; set; }

    [JsonPropertyName("thermal_value")]
    public int ThermalValue { get; set; }

    [JsonPropertyName("battery_level")]
    public int BatteryLevel { get; set; }

    [JsonPropertyName("memory_usage")]
    public int MemoryUsage { get; set; }

    [JsonPropertyName("created_at")]
    public DateTime CreatedAt { get; set; }
}
