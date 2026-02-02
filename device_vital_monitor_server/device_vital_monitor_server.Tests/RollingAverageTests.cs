using device_vital_monitor_server.Data;
using device_vital_monitor_server.Models;
using device_vital_monitor_server.Services;
using FluentAssertions;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Moq;
using Xunit;

namespace device_vital_monitor_server.Tests;

/// <summary>
/// Unit tests for rolling average calculations in analytics
/// Tests verify thermal, battery, and memory average computations
/// </summary>
public class RollingAverageTests : IDisposable
{
    private readonly ApplicationDbContext _context;
    private readonly VitalService _service;
    private readonly Mock<ILogger<VitalService>> _mockLogger;

    public RollingAverageTests()
    {
        // Setup in-memory database
        var options = new DbContextOptionsBuilder<ApplicationDbContext>()
            .UseInMemoryDatabase(databaseName: Guid.NewGuid().ToString())
            .Options;

        _context = new ApplicationDbContext(options);
        _mockLogger = new Mock<ILogger<VitalService>>();
        _service = new VitalService(_context, _mockLogger.Object);
    }

    public void Dispose()
    {
        _context.Database.EnsureDeleted();
        _context.Dispose();
    }

    #region Thermal Average Tests

    [Fact]
    public async Task ThermalAverage_WithSingleReading_ShouldReturnSameValue()
    {
        // Arrange
        var deviceId = "device-001";
        var vital = new DeviceVital
        {
            DeviceId = deviceId,
            Timestamp = DateTime.UtcNow,
            ThermalValue = 2,
            BatteryLevel = 50,
            MemoryUsage = 50,
            CreatedAt = DateTime.UtcNow
        };
        _context.DeviceVitals.Add(vital);
        await _context.SaveChangesAsync();

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        result.ThermalAnalytics.AverageValue.Should().Be(2.0);
    }

    [Fact]
    public async Task ThermalAverage_WithMultipleReadings_ShouldCalculateCorrectAverage()
    {
        // Arrange
        var deviceId = "device-002";
        var readings = new[]
        {
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-20), ThermalValue = 0, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-15), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-10), ThermalValue = 2, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-5), ThermalValue = 3, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow }
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Expected average: (0 + 1 + 2 + 3) / 4 = 1.5
        var expectedAverage = 1.5;

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        result.ThermalAnalytics.AverageValue.Should().Be(expectedAverage);
        result.ThermalAnalytics.TotalReadings.Should().Be(4);
    }

    [Fact]
    public async Task ThermalAverage_WithAllSameValues_ShouldReturnThatValue()
    {
        // Arrange
        var deviceId = "device-003";
        var readings = new[]
        {
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-15), ThermalValue = 2, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-10), ThermalValue = 2, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-5), ThermalValue = 2, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow }
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        result.ThermalAnalytics.AverageValue.Should().Be(2.0);
    }

    [Fact]
    public async Task ThermalAnalytics_ShouldCalculateMinMaxCorrectly()
    {
        // Arrange
        var deviceId = "device-004";
        var readings = new[]
        {
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-20), ThermalValue = 0, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-15), ThermalValue = 3, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-10), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow }
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        result.ThermalAnalytics.MinValue.Should().Be(0);
        result.ThermalAnalytics.MaxValue.Should().Be(3);
    }

    [Fact]
    public async Task ThermalAnalytics_ShouldCalculateDistributionCorrectly()
    {
        // Arrange
        var deviceId = "device-005";
        var readings = new[]
        {
            // 2x value 0, 3x value 1, 1x value 2, 4x value 3
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-50), ThermalValue = 0, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-45), ThermalValue = 0, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-40), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-35), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-30), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-25), ThermalValue = 2, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-20), ThermalValue = 3, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-15), ThermalValue = 3, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-10), ThermalValue = 3, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-5), ThermalValue = 3, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow }
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        result.ThermalAnalytics.Distribution[0].Should().Be(2);
        result.ThermalAnalytics.Distribution[1].Should().Be(3);
        result.ThermalAnalytics.Distribution[2].Should().Be(1);
        result.ThermalAnalytics.Distribution[3].Should().Be(4);
        result.ThermalAnalytics.CriticalPercentage.Should().Be(40.0); // 4/10 * 100 = 40%
    }

    #endregion

    #region Battery Average Tests

    [Fact]
    public async Task BatteryAverage_WithSingleReading_ShouldReturnSameValue()
    {
        // Arrange
        var deviceId = "device-006";
        var vital = new DeviceVital
        {
            DeviceId = deviceId,
            Timestamp = DateTime.UtcNow,
            ThermalValue = 1,
            BatteryLevel = 75,
            MemoryUsage = 50,
            CreatedAt = DateTime.UtcNow
        };
        _context.DeviceVitals.Add(vital);
        await _context.SaveChangesAsync();

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        result.BatteryAnalytics.AverageLevel.Should().Be(75.0);
    }

    [Fact]
    public async Task BatteryAverage_WithMultipleReadings_ShouldCalculateCorrectAverage()
    {
        // Arrange
        var deviceId = "device-007";
        var readings = new[]
        {
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-20), ThermalValue = 1, BatteryLevel = 100, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-15), ThermalValue = 1, BatteryLevel = 80, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-10), ThermalValue = 1, BatteryLevel = 60, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-5), ThermalValue = 1, BatteryLevel = 40, MemoryUsage = 50, CreatedAt = DateTime.UtcNow }
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Expected average: (100 + 80 + 60 + 40) / 4 = 70
        var expectedAverage = 70.0;

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        result.BatteryAnalytics.AverageLevel.Should().Be(expectedAverage);
    }

    [Fact]
    public async Task BatteryAnalytics_ShouldDetectChargingCycles()
    {
        // Arrange
        var deviceId = "device-008";
        var readings = new[]
        {
            // Cycle 1: 15 -> 85
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-50), ThermalValue = 1, BatteryLevel = 15, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-45), ThermalValue = 1, BatteryLevel = 85, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            // Cycle 2: 10 -> 90
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-40), ThermalValue = 1, BatteryLevel = 10, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-35), ThermalValue = 1, BatteryLevel = 90, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            // Not a cycle: stays high
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-30), ThermalValue = 1, BatteryLevel = 85, MemoryUsage = 50, CreatedAt = DateTime.UtcNow }
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        result.BatteryAnalytics.ChargingCycles.Should().Be(2);
    }

    [Fact]
    public async Task BatteryAnalytics_ShouldCalculateCriticalTime()
    {
        // Arrange
        var deviceId = "device-009";
        var readings = new[]
        {
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-20), ThermalValue = 1, BatteryLevel = 15, MemoryUsage = 50, CreatedAt = DateTime.UtcNow }, // Critical
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-15), ThermalValue = 1, BatteryLevel = 10, MemoryUsage = 50, CreatedAt = DateTime.UtcNow }, // Critical
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-10), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow }, // Not critical
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-5), ThermalValue = 1, BatteryLevel = 80, MemoryUsage = 50, CreatedAt = DateTime.UtcNow }  // Not critical
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert - 2 readings below 20%, each represents 5 minutes = 300 seconds
        result.BatteryAnalytics.TimeInCriticalSeconds.Should().Be(600); // 2 * 300
    }

    #endregion

    #region Memory Average Tests

    [Fact]
    public async Task MemoryAverage_WithSingleReading_ShouldReturnSameValue()
    {
        // Arrange
        var deviceId = "device-010";
        var vital = new DeviceVital
        {
            DeviceId = deviceId,
            Timestamp = DateTime.UtcNow,
            ThermalValue = 1,
            BatteryLevel = 50,
            MemoryUsage = 65,
            CreatedAt = DateTime.UtcNow
        };
        _context.DeviceVitals.Add(vital);
        await _context.SaveChangesAsync();

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        result.MemoryAnalytics.AverageUsage.Should().Be(65.0);
    }

    [Fact]
    public async Task MemoryAverage_WithMultipleReadings_ShouldCalculateCorrectAverage()
    {
        // Arrange
        var deviceId = "device-011";
        var readings = new[]
        {
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-20), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 40, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-15), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-10), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 60, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-5), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 70, CreatedAt = DateTime.UtcNow }
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Expected average: (40 + 50 + 60 + 70) / 4 = 55
        var expectedAverage = 55.0;

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        result.MemoryAnalytics.AverageUsage.Should().Be(expectedAverage);
    }

    [Fact]
    public async Task MemoryAnalytics_ShouldDetectMemorySpikes()
    {
        // Arrange
        var deviceId = "device-012";
        var readings = new[]
        {
            // Spike 1: 30 -> 65 (jump of 35%)
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-25), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 30, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-20), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 65, CreatedAt = DateTime.UtcNow },
            // Not a spike: 65 -> 85 (jump of 20%)
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-15), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 85, CreatedAt = DateTime.UtcNow },
            // Spike 2: 40 -> 75 (jump of 35%)
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-10), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 40, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-5), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 75, CreatedAt = DateTime.UtcNow }
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        result.MemoryAnalytics.MemorySpikes.Should().Be(2);
    }

    [Fact]
    public async Task MemoryAnalytics_ShouldCalculateCriticalAndHighTime()
    {
        // Arrange
        var deviceId = "device-013";
        var readings = new[]
        {
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-25), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 90, CreatedAt = DateTime.UtcNow }, // Critical (>85)
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-20), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 88, CreatedAt = DateTime.UtcNow }, // Critical (>85)
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-15), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 75, CreatedAt = DateTime.UtcNow }, // High (>70)
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-10), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 60, CreatedAt = DateTime.UtcNow }, // Normal
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-5), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 80, CreatedAt = DateTime.UtcNow }  // High (>70)
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert - 2 readings >85% for critical, 3 readings >70% for high (75, 80 plus the 2 critical ones)
        result.MemoryAnalytics.TimeInCriticalSeconds.Should().Be(600); // 2 * 300
        result.MemoryAnalytics.TimeInHighSeconds.Should().Be(1200); // 4 * 300 (75, 88, 90, 80)
    }

    #endregion

    #region Overall Health Score Tests

    [Fact]
    public async Task HealthScore_WithPerfectConditions_ShouldBeHigh()
    {
        // Arrange
        var deviceId = "device-014";
        var readings = new[]
        {
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-15), ThermalValue = 0, BatteryLevel = 100, MemoryUsage = 30, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-10), ThermalValue = 0, BatteryLevel = 100, MemoryUsage = 30, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-5), ThermalValue = 0, BatteryLevel = 100, MemoryUsage = 30, CreatedAt = DateTime.UtcNow }
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        // thermal_score = (1 - 0/100) * 100 = 100
        // battery_score = 100
        // memory_score = (1 - 0/3) * 100 = 100
        // overall = 100 * 0.3 + 100 * 0.4 + 100 * 0.3 = 100
        result.OverallHealthScore.Should().Be(100.0);
    }

    [Fact]
    public async Task HealthScore_WithPoorConditions_ShouldBeLow()
    {
        // Arrange
        var deviceId = "device-015";
        var readings = new[]
        {
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-15), ThermalValue = 3, BatteryLevel = 10, MemoryUsage = 95, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-10), ThermalValue = 3, BatteryLevel = 10, MemoryUsage = 90, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = DateTime.UtcNow.AddMinutes(-5), ThermalValue = 3, BatteryLevel = 10, MemoryUsage = 95, CreatedAt = DateTime.UtcNow }
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert - Health score should be low (poor conditions)
        result.OverallHealthScore.Should().BeLessThan(40.0);
        result.ThermalAnalytics.CriticalPercentage.Should().Be(100.0);
        result.BatteryAnalytics.AverageLevel.Should().Be(10.0);
    }

    #endregion

    #region Edge Cases and Multiple Devices

    [Fact]
    public async Task Analytics_WithNoData_ShouldReturnZeroHealthScore()
    {
        // Arrange
        var deviceId = "device-nonexistent";

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        result.TotalDataPoints.Should().Be(0);
        result.OverallHealthScore.Should().Be(0);
    }

    [Fact]
    public async Task Analytics_WithDateRange_ShouldOnlyIncludeDataInRange()
    {
        // Arrange
        var deviceId = "device-016";
        var baseTime = DateTime.UtcNow;
        var readings = new[]
        {
            new DeviceVital { DeviceId = deviceId, Timestamp = baseTime.AddDays(-40), ThermalValue = 0, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = baseTime.AddDays(-20), ThermalValue = 1, BatteryLevel = 60, MemoryUsage = 60, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = baseTime.AddDays(-10), ThermalValue = 2, BatteryLevel = 70, MemoryUsage = 70, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = deviceId, Timestamp = baseTime.AddDays(-5), ThermalValue = 3, BatteryLevel = 80, MemoryUsage = 80, CreatedAt = DateTime.UtcNow }
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Act - Only get data from last 15 days
        var result = await _service.GetAnalyticsAsync(
            baseTime.AddDays(-15),
            baseTime,
            deviceId);

        // Assert - Should only include the last 2 readings
        result.TotalDataPoints.Should().Be(2);
        result.ThermalAnalytics.AverageValue.Should().Be(2.5); // (2 + 3) / 2
    }

    [Fact]
    public async Task Analytics_WithMultipleDevices_ShouldFilterByDevice()
    {
        // Arrange
        var device1 = "device-017";
        var device2 = "device-018";
        var readings = new[]
        {
            new DeviceVital { DeviceId = device1, Timestamp = DateTime.UtcNow.AddMinutes(-10), ThermalValue = 1, BatteryLevel = 50, MemoryUsage = 50, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = device1, Timestamp = DateTime.UtcNow.AddMinutes(-5), ThermalValue = 2, BatteryLevel = 60, MemoryUsage = 60, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = device2, Timestamp = DateTime.UtcNow.AddMinutes(-10), ThermalValue = 3, BatteryLevel = 70, MemoryUsage = 70, CreatedAt = DateTime.UtcNow },
            new DeviceVital { DeviceId = device2, Timestamp = DateTime.UtcNow.AddMinutes(-5), ThermalValue = 0, BatteryLevel = 80, MemoryUsage = 80, CreatedAt = DateTime.UtcNow }
        };
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Act
        var result1 = await _service.GetAnalyticsAsync(null, null, device1);
        var result2 = await _service.GetAnalyticsAsync(null, null, device2);

        // Assert
        result1.TotalDataPoints.Should().Be(2);
        result1.ThermalAnalytics.AverageValue.Should().Be(1.5); // (1 + 2) / 2
        
        result2.TotalDataPoints.Should().Be(2);
        result2.ThermalAnalytics.AverageValue.Should().Be(1.5); // (3 + 0) / 2
    }

    [Fact]
    public async Task Analytics_WithLargeDataset_ShouldCalculateAccurately()
    {
        // Arrange
        var deviceId = "device-019";
        var readings = new List<DeviceVital>();
        
        // Generate 100 readings with predictable pattern
        for (int i = 0; i < 100; i++)
        {
            readings.Add(new DeviceVital
            {
                DeviceId = deviceId,
                Timestamp = DateTime.UtcNow.AddMinutes(-500 + i * 5),
                ThermalValue = i % 4, // Cycles through 0, 1, 2, 3
                BatteryLevel = 50 + (i % 50), // Cycles 50-99
                MemoryUsage = 30 + (i % 60), // Cycles 30-89
                CreatedAt = DateTime.UtcNow
            });
        }
        
        _context.DeviceVitals.AddRange(readings);
        await _context.SaveChangesAsync();

        // Act
        var result = await _service.GetAnalyticsAsync(null, null, deviceId);

        // Assert
        result.TotalDataPoints.Should().Be(100);
        result.ThermalAnalytics.AverageValue.Should().BeApproximately(1.5, 0.01); // Average of 0,1,2,3
        result.ThermalAnalytics.TotalReadings.Should().Be(100);
    }

    #endregion
}
