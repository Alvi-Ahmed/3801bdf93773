# Device Vital Monitor Server - Unit Tests

This test project contains comprehensive unit tests for the Device Vital Monitor Server application.

## Test Coverage

### 1. Data Validation Tests (`DataValidationTests.cs`)
Tests the validation logic for sensor data input, ensuring that invalid values are rejected.

#### Thermal Value Validation (0-3 range)
- ✅ Valid values (0, 1, 2, 3) are accepted
- ✅ Out-of-range values (-1, 4, 10, etc.) are rejected
- ✅ Boundary values (0 and 3) are validated
- ✅ Invalid thermal values produce appropriate validation errors

#### Battery Level Validation (0-100 range)
- ✅ Valid battery levels (0-100) are accepted
- ✅ Out-of-range values (-1, 101, etc.) are rejected
- ✅ Boundary values (0 and 100) are validated
- ✅ Invalid battery levels produce appropriate validation errors

#### Memory Usage Validation (0-100 range)
- ✅ Valid memory usage (0-100) is accepted
- ✅ Out-of-range values (-1, 101, etc.) are rejected
- ✅ Boundary values (0 and 100) are validated
- ✅ Invalid memory values produce appropriate validation errors

#### Required Field Validation
- ✅ DeviceId cannot be empty
- ✅ Multiple validation errors are caught simultaneously
- ✅ Critical but valid scenarios (e.g., low battery, high memory) pass validation

**Total Tests: 28**

### 2. Rolling Average & Analytics Tests (`RollingAverageTests.cs`)
Tests the analytics calculations including rolling averages, health scores, and device metrics.

#### Thermal Analytics
- ✅ Average calculation with single and multiple readings
- ✅ Min/Max value detection
- ✅ Distribution calculation across thermal states (0-3)
- ✅ Critical percentage calculation
- ✅ All same values return that value

#### Battery Analytics
- ✅ Average battery level calculation
- ✅ Charging cycle detection (transitions from <20% to >80%)
- ✅ Time in critical state (<20%) calculation
- ✅ Time in low state (<50%) calculation

#### Memory Analytics
- ✅ Average memory usage calculation
- ✅ Memory spike detection (jumps >30% between readings)
- ✅ Time in critical state (>85%) calculation
- ✅ Time in high state (>70%) calculation

#### Overall Health Score
- ✅ Perfect conditions yield high scores (near 100)
- ✅ Poor conditions yield low scores
- ✅ Formula: `thermal_score * 0.3 + battery_score * 0.4 + memory_score * 0.3`

#### Edge Cases & Multi-Device Support
- ✅ No data returns zero health score
- ✅ Date range filtering works correctly
- ✅ Device filtering isolates data per device
- ✅ Large datasets (100+ readings) calculate accurately

**Total Tests: 27**

## Test Technologies

- **xUnit**: Testing framework
- **FluentAssertions**: Fluent assertion library for readable test assertions
- **Moq**: Mocking framework for dependencies
- **EF Core In-Memory Database**: In-memory database for isolated, fast tests

## Running the Tests

### Run all tests
```bash
dotnet test
```

### Run with detailed output
```bash
dotnet test --verbosity detailed
```

### Run specific test class
```bash
dotnet test --filter "FullyQualifiedName~DataValidationTests"
dotnet test --filter "FullyQualifiedName~RollingAverageTests"
```

### Run tests with coverage (requires coverlet)
```bash
dotnet test /p:CollectCoverage=true /p:CoverageReportsFolder=./coverage
```

## Test Results Summary

```
Total Tests: 55
✅ Passed: 55
❌ Failed: 0
⏭️  Skipped: 0
```

## Test Architecture

### DataValidationTests
- Uses `System.ComponentModel.DataAnnotations.Validator` to validate DTOs
- Tests boundary conditions and edge cases
- Validates single and multiple field errors
- No database required - pure validation logic

### RollingAverageTests
- Uses EF Core In-Memory database for isolation
- Each test gets a fresh database instance (via unique GUID naming)
- Tests dispose of database after execution
- Mock logger prevents console noise during tests

## Key Testing Patterns

### Arrange-Act-Assert (AAA)
All tests follow the AAA pattern:
```csharp
// Arrange - Set up test data
var dto = new VitalRequestDto { ... };

// Act - Execute the code under test
var result = ValidateModel(dto);

// Assert - Verify the results
result.Should().BeEmpty();
```

### In-Memory Database Pattern
```csharp
var options = new DbContextOptionsBuilder<ApplicationDbContext>()
    .UseInMemoryDatabase(databaseName: Guid.NewGuid().ToString())
    .Options;
```

### Test Isolation
- Each test uses a unique database instance
- Tests can run in parallel without interference
- `IDisposable` ensures cleanup after each test

## Future Test Enhancements

Potential areas for additional test coverage:

1. **Controller Tests**: Test HTTP endpoints, status codes, and error handling
2. **Integration Tests**: Test full request/response cycle with real database
3. **Performance Tests**: Validate analytics performance with large datasets
4. **Concurrency Tests**: Test simultaneous vital submissions
5. **Migration Tests**: Verify database schema migrations work correctly

## Writing New Tests

### Adding Data Validation Tests
```csharp
[Theory]
[InlineData(validValue1)]
[InlineData(validValue2)]
public void NewField_WithinRange_ShouldBeValid(int value)
{
    var dto = new VitalRequestDto { NewField = value, ... };
    var results = ValidateModel(dto);
    results.Should().BeEmpty();
}
```

### Adding Analytics Tests
```csharp
[Fact]
public async Task NewAnalytic_ShouldCalculateCorrectly()
{
    // Arrange
    var readings = new[] { ... };
    _context.DeviceVitals.AddRange(readings);
    await _context.SaveChangesAsync();

    // Act
    var result = await _service.GetAnalyticsAsync(null, null, deviceId);

    // Assert
    result.NewAnalytic.Should().Be(expectedValue);
}
```

## Interview Tips

When discussing these tests, highlight:

1. **Comprehensive Coverage**: Both validation and business logic are tested
2. **Test Isolation**: Each test is independent and can run in any order
3. **Readable Tests**: FluentAssertions makes assertions self-documenting
4. **Fast Execution**: In-memory database keeps tests fast (< 1s total)
5. **Edge Cases**: Boundary conditions, empty data, and multi-device scenarios covered
6. **Real Business Logic**: Tests verify actual health score calculations and analytics

## Dependencies

All required packages are automatically installed:

```xml
<PackageReference Include="Microsoft.EntityFrameworkCore.InMemory" Version="10.0.2" />
<PackageReference Include="Moq" Version="4.20.72" />
<PackageReference Include="FluentAssertions" Version="8.8.0" />
<PackageReference Include="xunit" Version="2.9.2" />
<PackageReference Include="xunit.runner.visualstudio" Version="2.8.2" />
```

## Continuous Integration

These tests can be integrated into CI/CD pipelines:

```yaml
# Example GitHub Actions workflow
- name: Run Tests
  run: dotnet test --no-build --verbosity normal
```

## License

Same as parent project.
