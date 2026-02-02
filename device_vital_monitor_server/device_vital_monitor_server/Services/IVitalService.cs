using device_vital_monitor_server.Models;
using device_vital_monitor_server.Models.DTOs;

namespace device_vital_monitor_server.Services;

public interface IVitalService
{
    Task<DeviceVital> CreateVitalAsync(VitalRequestDto dto);
    Task<List<VitalResponseDto>> GetVitalsAsync(string? deviceId, int limit = 100);
    Task<AnalyticsResponseDto> GetAnalyticsAsync(DateTime? start, DateTime? end, string? deviceId);
}
