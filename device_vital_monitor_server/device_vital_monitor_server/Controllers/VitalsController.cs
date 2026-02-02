using Microsoft.AspNetCore.Mvc;
using device_vital_monitor_server.Services;
using device_vital_monitor_server.Models.DTOs;

namespace device_vital_monitor_server.Controllers;

[ApiController]
[Route("api/[controller]")]
public class VitalsController : ControllerBase
{
    private readonly IVitalService _service;
    private readonly ILogger<VitalsController> _logger;

    public VitalsController(IVitalService service, ILogger<VitalsController> logger)
    {
        _service = service;
        _logger = logger;
    }

    /// <summary>
    /// Accept and store vital log entries
    /// </summary>
    [HttpPost]
    [ProducesResponseType(StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> PostVital([FromBody] VitalRequestDto dto)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(new 
            { 
                error = "Validation failed", 
                details = ModelState.Values
                    .SelectMany(v => v.Errors)
                    .Select(e => e.ErrorMessage)
                    .ToList()
            });
        }

        try
        {
            var entity = await _service.CreateVitalAsync(dto);
            var result = new VitalResponseDto
            {
                Id = entity.Id,
                DeviceId = entity.DeviceId,
                Timestamp = entity.Timestamp,
                ThermalValue = entity.ThermalValue,
                BatteryLevel = entity.BatteryLevel,
                MemoryUsage = entity.MemoryUsage,
                CreatedAt = entity.CreatedAt
            };

            return CreatedAtAction(nameof(GetVitals), new { device_id = result.DeviceId }, result);
        }
        catch (InvalidOperationException ex)
        {
            _logger.LogWarning(ex, "Duplicate vital entry attempt");
            return Conflict(new { error = ex.Message });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error creating vital entry");
            return StatusCode(500, new { error = "Internal server error" });
        }
    }

    /// <summary>
    /// Return last 100 logs with optional filtering by device
    /// </summary>
    [HttpGet]
    [ProducesResponseType(StatusCodes.Status200OK)]
    public async Task<IActionResult> GetVitals(
        [FromQuery(Name = "device_id")] string? deviceId,
        [FromQuery(Name = "limit")] int? limit)
    {
        try
        {
            int l = limit ?? 100;
            var results = await _service.GetVitalsAsync(deviceId, l);
            return Ok(results);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving vitals");
            return StatusCode(500, new { error = "Internal server error" });
        }
    }

    /// <summary>
    /// Return analytics with rolling averages and insights
    /// </summary>
    [HttpGet("analytics")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    public async Task<IActionResult> GetAnalytics(
        [FromQuery(Name = "start_date")] DateTime? start,
        [FromQuery(Name = "end_date")] DateTime? end,
        [FromQuery(Name = "device_id")] string? deviceId)
    {
        try
        {
            var analytics = await _service.GetAnalyticsAsync(start, end, deviceId);
            return Ok(analytics);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error calculating analytics");
            return StatusCode(500, new { error = "Internal server error" });
        }
    }
}
