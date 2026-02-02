# Device Vital Monitor API

A .NET 10.0 Web API for monitoring device vitals (thermal, battery, memory) with analytics capabilities.

## Features

- Store device vital metrics (thermal value, battery level, memory usage)
- Query historical data with filters
- Generate analytics with health scores
- SQLite database for persistence
- Swagger UI for API testing
- CORS enabled for Flutter app integration

## API Endpoints

### 1. POST /api/vitals
Store a new vital entry.

**Request Body:**
```json
{
  "device_id": "device-123",
  "timestamp": "2026-01-29T10:30:00Z",
  "thermal_value": 2,
  "battery_level": 85,
  "memory_usage": 60
}
```

**Response:** 201 Created with the saved entity including `id` and `created_at`

### 2. GET /api/vitals
Retrieve historical vital logs.

**Query Parameters:**
- `start_date` (optional): Filter by start date (ISO8601)
- `end_date` (optional): Filter by end date (ISO8601)
- `device_id` (optional): Filter by specific device
- `limit` (optional, default: 100, max: 1000): Number of entries to return

**Example:**
```
GET /api/vitals?device_id=device-123&start_date=2026-01-01T00:00:00Z&limit=50
```

### 3. GET /api/vitals/analytics
Get analytics and health metrics.

**Query Parameters:**
- `start_date` (optional): Analysis start date
- `end_date` (optional): Analysis end date
- `device_id` (optional): Filter by specific device

**Response includes:**
- Overall health score (0-100)
- Thermal analytics (average, distribution, critical percentage)
- Battery analytics (average level, charging cycles, time in critical/low states)
- Memory analytics (average usage, spikes, time in critical/high states)

## Getting Started

### Prerequisites
- .NET 10.0 SDK
- Entity Framework Core CLI tools

### Installation

1. Restore packages:
```bash
dotnet restore
```

2. The database will be created automatically on first run with migrations applied.

### Running the API

```bash
dotnet run
```

The API will be available at:
- HTTP: `http://localhost:5000`
- HTTPS: `https://localhost:5001`
- Swagger UI: `http://localhost:5000/swagger`

## Database

The application uses SQLite with the database file created at:
```
DeviceVitalMonitor.db
```

### Manual Migration Commands (if needed)

Create a new migration:
```bash
dotnet ef migrations add MigrationName
```

Apply migrations:
```bash
dotnet ef database update
```

## Project Structure

```
device_vital_monitor_server/
├── Controllers/
│   └── VitalsController.cs         # API endpoints
├── Data/
│   └── ApplicationDbContext.cs     # EF Core DbContext
├── Models/
│   ├── DeviceVital.cs              # Entity model
│   └── DTOs/
│       ├── VitalRequestDto.cs      # POST request DTO
│       ├── VitalResponseDto.cs     # Response DTO
│       └── AnalyticsResponseDto.cs # Analytics response DTO
├── Services/
│   ├── IVitalService.cs            # Service interface
│   └── VitalService.cs             # Business logic implementation
├── Migrations/                      # EF Core migrations
├── Program.cs                       # Application startup
└── appsettings.json                # Configuration
```

## Analytics Calculations

### Overall Health Score
```
health_score = (thermal_score * 0.3) + (battery_score * 0.4) + (memory_score * 0.3)
```

Where:
- **Thermal Score**: `(1 - critical_percentage/100) * 100`
- **Battery Score**: `average_battery_level`
- **Memory Score**: `(1 - (memory_spikes/total_readings)) * 100`

### Key Metrics

**Thermal Analytics:**
- Average value (0-3 scale)
- Distribution of readings
- Critical percentage (thermal = 3)

**Battery Analytics:**
- Average battery level
- Charging cycles (transitions from <20% to >80%)
- Time in critical state (<20%)
- Time in low state (<50%)

**Memory Analytics:**
- Average memory usage
- Memory spikes (jumps >30% from previous reading)
- Time in critical state (>85%)
- Time in high state (>70%)

## Configuration

Edit `appsettings.json` to configure:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Data Source=DeviceVitalMonitor.db"
  }
}
```

## CORS Configuration

CORS is enabled for all origins to support Flutter app integration. For production, update the CORS policy in `Program.cs` to restrict allowed origins.

## Testing

Use Swagger UI to test endpoints:
1. Run the application
2. Navigate to `http://localhost:5000/swagger`
3. Try out the endpoints with sample data

## Flutter App Integration

Update your Flutter app's API base URL to point to this backend:

```dart
// lib/core/constants/api_constants.dart
static const String baseUrl = 'http://localhost:5000';
// or your deployed URL: 'https://your-domain.com'
```

## Validation Rules

- `thermal_value`: Must be between 0 and 3
- `battery_level`: Must be between 0 and 100
- `memory_usage`: Must be between 0 and 100
- `device_id`: Required, max 200 characters
- `timestamp`: Required, valid ISO8601 datetime
- Duplicate entries (same device_id + timestamp) are rejected with 409 Conflict

## License

MIT License
