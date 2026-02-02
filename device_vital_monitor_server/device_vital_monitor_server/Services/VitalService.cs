using Microsoft.EntityFrameworkCore;
using device_vital_monitor_server.Data;
using device_vital_monitor_server.Models;
using device_vital_monitor_server.Models.DTOs;

namespace device_vital_monitor_server.Services;

public class VitalService : IVitalService
{
    private readonly ApplicationDbContext _db;
    private readonly ILogger<VitalService> _logger;
    private const int DefaultLimit = 100;
    private const int MaxLimit = 1000;
    private static readonly TimeSpan ReadingInterval = TimeSpan.FromMinutes(5);

    public VitalService(ApplicationDbContext db, ILogger<VitalService> logger)
    {
        _db = db;
        _logger = logger;
    }

    public async Task<DeviceVital> CreateVitalAsync(VitalRequestDto dto)
    {
        // Check for duplicate entry (same device_id and timestamp)
        var exists = await _db.DeviceVitals
            .AsNoTracking()
            .AnyAsync(v => v.DeviceId == dto.DeviceId && v.Timestamp == dto.Timestamp);

        if (exists)
        {
            throw new InvalidOperationException("Duplicate entry for device_id and timestamp.");
        }

        var entity = new DeviceVital
        {
            DeviceId = dto.DeviceId,
            Timestamp = dto.Timestamp.ToUniversalTime(),
            ThermalValue = dto.ThermalValue,
            BatteryLevel = dto.BatteryLevel,
            MemoryUsage = dto.MemoryUsage,
            CreatedAt = DateTime.UtcNow
        };

        _db.DeviceVitals.Add(entity);
        await _db.SaveChangesAsync();
        
        _logger.LogInformation("Created vital entry for device {DeviceId} at {Timestamp}", 
            entity.DeviceId, entity.Timestamp);
        
        return entity;
    }

    public async Task<List<VitalResponseDto>> GetVitalsAsync(string? deviceId, int limit = DefaultLimit)
    {
        if (limit <= 0) limit = DefaultLimit;
        limit = Math.Min(limit, MaxLimit);

        var query = _db.DeviceVitals.AsNoTracking().AsQueryable();

        if (!string.IsNullOrWhiteSpace(deviceId))
            query = query.Where(v => v.DeviceId == deviceId);


        var results = await query
            .OrderByDescending(v => v.Timestamp)
            .Take(limit)
            .Select(v => new VitalResponseDto
            {
                Id = v.Id,
                DeviceId = v.DeviceId,
                Timestamp = v.Timestamp,
                ThermalValue = v.ThermalValue,
                BatteryLevel = v.BatteryLevel,
                MemoryUsage = v.MemoryUsage,
                CreatedAt = v.CreatedAt
            })
            .ToListAsync();

        _logger.LogInformation("Retrieved {Count} vital entries", results.Count);
        
        return results;
    }

    public async Task<AnalyticsResponseDto> GetAnalyticsAsync(DateTime? start, DateTime? end, string? deviceId)
    {
        // Default range to last 30 days
        if (start == null && end == null)
        {
            end = DateTime.UtcNow;
            start = end.Value.AddDays(-30);
        }

        var query = _db.DeviceVitals.AsNoTracking().AsQueryable();

        if (!string.IsNullOrWhiteSpace(deviceId))
            query = query.Where(v => v.DeviceId == deviceId);

        if (start != null)
            query = query.Where(v => v.Timestamp >= start.Value.ToUniversalTime());

        if (end != null)
            query = query.Where(v => v.Timestamp <= end.Value.ToUniversalTime());

        // Order by timestamp ascending for sequential analysis
        var readings = await query.OrderBy(v => v.Timestamp).ToListAsync();

        var response = new AnalyticsResponseDto
        {
            StartDate = start!.Value.ToUniversalTime(),
            EndDate = end!.Value.ToUniversalTime(),
            TotalDataPoints = readings.Count
        };

        if (!readings.Any())
        {
            _logger.LogInformation("No data found for analytics query");
            response.OverallHealthScore = 0;
            return response;
        }

        // ===== THERMAL ANALYTICS =====
        response.ThermalAnalytics.TotalReadings = readings.Count;
        response.ThermalAnalytics.AverageValue = Math.Round((double)readings.Average(r => r.ThermalValue), 2);
        response.ThermalAnalytics.MaxValue = readings.Max(r => r.ThermalValue);
        response.ThermalAnalytics.MinValue = readings.Min(r => r.ThermalValue);
        
        var distribution = readings.GroupBy(r => r.ThermalValue)
            .ToDictionary(g => g.Key, g => g.Count());
        
        // Ensure all thermal values 0-3 are present in distribution
        for (int i = 0; i <= 3; i++)
        {
            response.ThermalAnalytics.Distribution[i] = distribution.ContainsKey(i) ? distribution[i] : 0;
        }
        
        var criticalCount = response.ThermalAnalytics.Distribution.ContainsKey(3) 
            ? response.ThermalAnalytics.Distribution[3] : 0;
        response.ThermalAnalytics.CriticalPercentage = 
            Math.Round((double)criticalCount / readings.Count * 100, 2);

        // ===== BATTERY ANALYTICS =====
        response.BatteryAnalytics.AverageLevel = Math.Round((double)readings.Average(r => r.BatteryLevel), 2);

        // Count charging cycles: transitions from <20% to >80%
        int chargingCycles = 0;
        int prevBattery = readings.First().BatteryLevel;
        for (int i = 1; i < readings.Count; i++)
        {
            var cur = readings[i].BatteryLevel;
            if (prevBattery < 20 && cur > 80)
            {
                chargingCycles++;
            }
            prevBattery = cur;
        }
        response.BatteryAnalytics.ChargingCycles = chargingCycles;

        // Time in critical (<20%) and low (<50%) - assuming 5-minute intervals
        var batteryCriticalCount = readings.Count(r => r.BatteryLevel < 20);
        var batteryLowCount = readings.Count(r => r.BatteryLevel < 50);
        response.BatteryAnalytics.TimeInCriticalSeconds = 
            batteryCriticalCount * (long)ReadingInterval.TotalSeconds;
        response.BatteryAnalytics.TimeInLowSeconds = 
            batteryLowCount * (long)ReadingInterval.TotalSeconds;

        // ===== MEMORY ANALYTICS =====
        response.MemoryAnalytics.AverageUsage = Math.Round((double)readings.Average(r => r.MemoryUsage), 2);

        // Count memory spikes: jumps >30% from previous reading
        int memorySpikes = 0;
        int prevMem = readings.First().MemoryUsage;
        for (int i = 1; i < readings.Count; i++)
        {
            var cur = readings[i].MemoryUsage;
            if (cur - prevMem > 30)
            {
                memorySpikes++;
            }
            prevMem = cur;
        }
        response.MemoryAnalytics.MemorySpikes = memorySpikes;

        // Time in critical (>85%) and high (>70%)
        var memoryCriticalCount = readings.Count(r => r.MemoryUsage > 85);
        var memoryHighCount = readings.Count(r => r.MemoryUsage > 70);
        response.MemoryAnalytics.TimeInCriticalSeconds = 
            memoryCriticalCount * (long)ReadingInterval.TotalSeconds;
        response.MemoryAnalytics.TimeInHighSeconds = 
            memoryHighCount * (long)ReadingInterval.TotalSeconds;

        // ===== OVERALL HEALTH SCORE =====
        // thermal_score = (1 - critical_percentage/100) * 100
        var thermalScore = (1.0 - (response.ThermalAnalytics.CriticalPercentage / 100.0)) * 100.0;
        
        // battery_score = average_battery_level
        var batteryScore = response.BatteryAnalytics.AverageLevel;
        
        // memory_score = (1 - (memory_spikes/total_readings)) * 100
        var memoryScore = (1.0 - ((double)response.MemoryAnalytics.MemorySpikes / Math.Max(1, (int)readings.Count))) * 100.0;

        response.OverallHealthScore = Math.Round(
            thermalScore * 0.3 + batteryScore * 0.4 + memoryScore * 0.3, 2);

        _logger.LogInformation("Calculated analytics for {Count} data points. Health Score: {Score}", 
            readings.Count, response.OverallHealthScore);

        return response;
    }
}
