using Microsoft.EntityFrameworkCore;
using device_vital_monitor_server.Models;

namespace device_vital_monitor_server.Data;

public class ApplicationDbContext : DbContext
{
    public DbSet<DeviceVital> DeviceVitals { get; set; }

    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
        : base(options)
    {
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        var entity = modelBuilder.Entity<DeviceVital>();
        
        entity.HasKey(e => e.Id);
        
        entity.Property(e => e.DeviceId)
            .IsRequired()
            .HasMaxLength(200);
        
        entity.Property(e => e.Timestamp)
            .IsRequired();
        
        entity.Property(e => e.ThermalValue)
            .IsRequired();
        
        entity.Property(e => e.BatteryLevel)
            .IsRequired();
        
        entity.Property(e => e.MemoryUsage)
            .IsRequired();
        
        entity.Property(e => e.CreatedAt)
            .HasDefaultValueSql("CURRENT_TIMESTAMP")
            .ValueGeneratedOnAdd();

        // Indexes for performance
        entity.HasIndex(e => e.DeviceId);
        entity.HasIndex(e => e.Timestamp);
        entity.HasIndex(e => new { e.DeviceId, e.Timestamp })
            .IsUnique();
    }
}
