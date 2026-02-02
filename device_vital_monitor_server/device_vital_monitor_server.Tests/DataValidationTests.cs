using System.ComponentModel.DataAnnotations;
using device_vital_monitor_server.Models.DTOs;
using FluentAssertions;
using Xunit;

namespace device_vital_monitor_server.Tests;

/// <summary>
/// Unit tests for data validation on VitalRequestDto
/// Tests validate that thermal, battery, and memory values are within acceptable ranges
/// </summary>
public class DataValidationTests
{
    private List<ValidationResult> ValidateModel(VitalRequestDto dto)
    {
        var validationResults = new List<ValidationResult>();
        var validationContext = new ValidationContext(dto);
        Validator.TryValidateObject(dto, validationContext, validationResults, true);
        return validationResults;
    }

    #region Thermal Value Tests

    [Fact]
    public void ThermalValue_WithinRange_ShouldBeValid()
    {
        // Arrange - Test all valid thermal values (0-3)
        var validValues = new[] { 0, 1, 2, 3 };

        foreach (var thermalValue in validValues)
        {
            var dto = new VitalRequestDto
            {
                DeviceId = "device-001",
                Timestamp = DateTime.UtcNow,
                ThermalValue = thermalValue,
                BatteryLevel = 50,
                MemoryUsage = 50
            };

            // Act
            var validationResults = ValidateModel(dto);

            // Assert
            validationResults.Should().BeEmpty($"ThermalValue {thermalValue} should be valid");
        }
    }

    [Theory]
    [InlineData(-1)]
    [InlineData(4)]
    [InlineData(10)]
    [InlineData(-100)]
    [InlineData(100)]
    public void ThermalValue_OutOfRange_ShouldBeInvalid(int invalidValue)
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "device-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = invalidValue,
            BatteryLevel = 50,
            MemoryUsage = 50
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().NotBeEmpty("ThermalValue should be between 0 and 3");
        validationResults.Should().Contain(vr => vr.MemberNames.Contains("ThermalValue"));
    }

    [Fact]
    public void ThermalValue_AtLowerBoundary_ShouldBeValid()
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "device-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 0,
            BatteryLevel = 50,
            MemoryUsage = 50
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().BeEmpty("ThermalValue 0 should be valid");
    }

    [Fact]
    public void ThermalValue_AtUpperBoundary_ShouldBeValid()
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "device-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 3,
            BatteryLevel = 50,
            MemoryUsage = 50
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().BeEmpty("ThermalValue 3 should be valid");
    }

    #endregion

    #region Battery Level Tests

    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(50)]
    [InlineData(99)]
    [InlineData(100)]
    public void BatteryLevel_WithinRange_ShouldBeValid(int batteryLevel)
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "device-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 1,
            BatteryLevel = batteryLevel,
            MemoryUsage = 50
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().BeEmpty($"BatteryLevel {batteryLevel} should be valid");
    }

    [Theory]
    [InlineData(-1)]
    [InlineData(101)]
    [InlineData(150)]
    [InlineData(-50)]
    [InlineData(999)]
    public void BatteryLevel_OutOfRange_ShouldBeInvalid(int invalidValue)
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "device-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 1,
            BatteryLevel = invalidValue,
            MemoryUsage = 50
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().NotBeEmpty("BatteryLevel should be between 0 and 100");
        validationResults.Should().Contain(vr => vr.MemberNames.Contains("BatteryLevel"));
    }

    [Fact]
    public void BatteryLevel_AtLowerBoundary_ShouldBeValid()
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "device-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 1,
            BatteryLevel = 0,
            MemoryUsage = 50
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().BeEmpty("BatteryLevel 0 should be valid");
    }

    [Fact]
    public void BatteryLevel_AtUpperBoundary_ShouldBeValid()
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "device-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 1,
            BatteryLevel = 100,
            MemoryUsage = 50
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().BeEmpty("BatteryLevel 100 should be valid");
    }

    #endregion

    #region Memory Usage Tests

    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(50)]
    [InlineData(99)]
    [InlineData(100)]
    public void MemoryUsage_WithinRange_ShouldBeValid(int memoryUsage)
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "device-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 1,
            BatteryLevel = 50,
            MemoryUsage = memoryUsage
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().BeEmpty($"MemoryUsage {memoryUsage} should be valid");
    }

    [Theory]
    [InlineData(-1)]
    [InlineData(101)]
    [InlineData(150)]
    [InlineData(-50)]
    [InlineData(999)]
    public void MemoryUsage_OutOfRange_ShouldBeInvalid(int invalidValue)
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "device-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 1,
            BatteryLevel = 50,
            MemoryUsage = invalidValue
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().NotBeEmpty("MemoryUsage should be between 0 and 100");
        validationResults.Should().Contain(vr => vr.MemberNames.Contains("MemoryUsage"));
    }

    [Fact]
    public void MemoryUsage_AtLowerBoundary_ShouldBeValid()
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "device-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 1,
            BatteryLevel = 50,
            MemoryUsage = 0
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().BeEmpty("MemoryUsage 0 should be valid");
    }

    [Fact]
    public void MemoryUsage_AtUpperBoundary_ShouldBeValid()
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "device-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 1,
            BatteryLevel = 50,
            MemoryUsage = 100
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().BeEmpty("MemoryUsage 100 should be valid");
    }

    #endregion

    #region Required Field Tests

    [Fact]
    public void DeviceId_WhenEmpty_ShouldBeInvalid()
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 1,
            BatteryLevel = 50,
            MemoryUsage = 50
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().NotBeEmpty("DeviceId is required");
        validationResults.Should().Contain(vr => vr.MemberNames.Contains("DeviceId"));
    }

    #endregion

    #region Combined Validation Tests

    [Fact]
    public void ValidDto_WithAllValidFields_ShouldPassValidation()
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "device-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 2,
            BatteryLevel = 75,
            MemoryUsage = 60
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().BeEmpty("All fields are valid");
    }

    [Fact]
    public void InvalidDto_WithMultipleInvalidFields_ShouldFailWithMultipleErrors()
    {
        // Arrange
        var dto = new VitalRequestDto
        {
            DeviceId = "device-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 10,  // Invalid: > 3
            BatteryLevel = -5,  // Invalid: < 0
            MemoryUsage = 150   // Invalid: > 100
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().HaveCount(3, "Three fields are invalid");
        validationResults.Should().Contain(vr => vr.MemberNames.Contains("ThermalValue"));
        validationResults.Should().Contain(vr => vr.MemberNames.Contains("BatteryLevel"));
        validationResults.Should().Contain(vr => vr.MemberNames.Contains("MemoryUsage"));
    }

    [Fact]
    public void CriticalScenario_BatteryLow_MemoryHigh_ThermalCritical_ShouldBeValid()
    {
        // Arrange - Represents a critical device state but still valid values
        var dto = new VitalRequestDto
        {
            DeviceId = "device-critical-001",
            Timestamp = DateTime.UtcNow,
            ThermalValue = 3,   // Critical
            BatteryLevel = 5,   // Very low but valid
            MemoryUsage = 95    // High but valid
        };

        // Act
        var validationResults = ValidateModel(dto);

        // Assert
        validationResults.Should().BeEmpty("Critical but valid values should pass validation");
    }

    #endregion
}
