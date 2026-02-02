using Microsoft.EntityFrameworkCore;
using device_vital_monitor_server.Data;
using device_vital_monitor_server.Services;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container
builder.Services.AddControllers()
    .AddJsonOptions(options =>
    {
        // JSON serializer options - snake_case handled via JsonPropertyName attributes
        options.JsonSerializerOptions.PropertyNamingPolicy = null;
    });

// Add OpenAPI support (new .NET 10 approach)
builder.Services.AddOpenApi();

// Add Swagger UI
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// Configure CORS for Flutter app
builder.Services.AddCors(options =>
{
    options.AddPolicy("FlutterApp", policy =>
    {
        policy.AllowAnyOrigin()
            .AllowAnyHeader()
            .AllowAnyMethod();
    });
});

// Configure SQLite DbContext
builder.Services.AddDbContext<ApplicationDbContext>(options =>
    options.UseSqlite(builder.Configuration.GetConnectionString("DefaultConnection") 
        ?? "Data Source=DeviceVitalMonitor.db"));

// Register services
builder.Services.AddScoped<IVitalService, VitalService>();

var app = builder.Build();

// Apply migrations automatically on startup
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
    db.Database.Migrate();
}

// Configure the HTTP request pipeline
app.MapOpenApi();

// Enable Swagger UI
app.UseSwagger();
app.UseSwaggerUI(options =>
{
    options.SwaggerEndpoint("/openapi/v1.json", "Device Vital Monitor API v1");
});

app.UseCors("FlutterApp");

// app.UseHttpsRedirection();

app.MapControllers();

app.Run();

