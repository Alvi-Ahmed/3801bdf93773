using System.Text.Json.Serialization;

namespace device_vital_monitor_server.Models.DTOs;

public class AnalyticsResponseDto
{
    [JsonPropertyName("overall_health_score")]
    public double OverallHealthScore { get; set; }

    [JsonPropertyName("thermal_analytics")]
    public ThermalAnalytics ThermalAnalytics { get; set; } = new ThermalAnalytics();

    [JsonPropertyName("battery_analytics")]
    public BatteryAnalytics BatteryAnalytics { get; set; } = new BatteryAnalytics();

    [JsonPropertyName("memory_analytics")]
    public MemoryAnalytics MemoryAnalytics { get; set; } = new MemoryAnalytics();

    [JsonPropertyName("start_date")]
    public DateTime StartDate { get; set; }

    [JsonPropertyName("end_date")]
    public DateTime EndDate { get; set; }

    [JsonPropertyName("total_data_points")]
    public int TotalDataPoints { get; set; }
}

public class ThermalAnalytics
{
    [JsonPropertyName("average_value")]
    public double AverageValue { get; set; }

    [JsonPropertyName("max_value")]
    public int MaxValue { get; set; }

    [JsonPropertyName("min_value")]
    public int MinValue { get; set; }

    [JsonPropertyName("distribution")]
    public Dictionary<int, int> Distribution { get; set; } = new Dictionary<int, int>();

    [JsonPropertyName("total_readings")]
    public int TotalReadings { get; set; }

    [JsonPropertyName("critical_percentage")]
    public double CriticalPercentage { get; set; }
}

public class BatteryAnalytics
{
    [JsonPropertyName("average_level")]
    public double AverageLevel { get; set; }

    [JsonPropertyName("charging_cycles")]
    public int ChargingCycles { get; set; }

    [JsonPropertyName("time_in_critical_seconds")]
    public long TimeInCriticalSeconds { get; set; }

    [JsonPropertyName("time_in_low_seconds")]
    public long TimeInLowSeconds { get; set; }
}

public class MemoryAnalytics
{
    [JsonPropertyName("average_usage")]
    public double AverageUsage { get; set; }

    [JsonPropertyName("memory_spikes")]
    public int MemorySpikes { get; set; }

    [JsonPropertyName("time_in_critical_seconds")]
    public long TimeInCriticalSeconds { get; set; }

    [JsonPropertyName("time_in_high_seconds")]
    public long TimeInHighSeconds { get; set; }
}
