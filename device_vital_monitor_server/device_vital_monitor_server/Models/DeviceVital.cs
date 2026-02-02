using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace device_vital_monitor_server.Models;

public class DeviceVital
{
    [Key]
    [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
    public long Id { get; set; }

    [Required]
    [MaxLength(200)]
    public string DeviceId { get; set; } = string.Empty;

    [Required]
    public DateTime Timestamp { get; set; }

    [Required]
    [Range(0, 3)]
    public int ThermalValue { get; set; }

    [Required]
    [Range(0, 100)]
    public int BatteryLevel { get; set; }

    [Required]
    [Range(0, 100)]
    public int MemoryUsage { get; set; }

    [Required]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
