# Device Vital Monitor System

A full-stack application for monitoring device health metrics (thermal, battery, memory) with a Flutter mobile app and .NET backend API.

## Prerequisites

- **.NET 10.0 SDK** - [Download](https://dotnet.microsoft.com/download)
- **Flutter SDK 3.10.7+** - [Installation guide](https://docs.flutter.dev/get-started/install)

Verify installation:
```bash
dotnet --version
flutter doctor
```

## Backend Setup (.NET Server)

1. **Navigate and restore dependencies:**
   ```bash
   cd device_vital_monitor_server
   dotnet restore
   ```

2. **Start the server:**
   ```bash
   ./start.sh
   ```
   Or manually:
   ```bash
   cd device_vital_monitor_server
   dotnet run
   ```

3. **Verify it's running:**
   - API: http://localhost:5000
   - Swagger UI: http://localhost:5000/swagger

## Frontend Setup (Flutter App)

1. **Navigate and install dependencies:**
   ```bash
   cd device_vital_monitor_flutter_app
   flutter pub get
   ```

2. **Run the app:**
   ```bash
   flutter run -d chrome
   ```
   Or list devices and choose:
   ```bash
   flutter devices
   flutter run -d <device-id>
   ```

## Quick Start

**Terminal 1 - Start backend:**
```bash
cd device_vital_monitor_server && ./start.sh
```

**Terminal 2 - Start frontend:**
```bash
cd device_vital_monitor_flutter_app && flutter run -d chrome
```

## Network Configuration

- **Web/macOS:** Use `http://localhost:5000`
- **iOS Simulator/Physical Device:** Use your computer's IP (e.g., `http://192.168.1.100:5000`)
- **Android Emulator:** Use `http://10.0.2.2:5000`

## Common Issues

**Port already in use:**
```bash
lsof -ti:5000 | xargs kill -9
```

**Flutter dependencies issue:**
```bash
flutter clean && flutter pub get
```

**Cannot connect to API:**
- Ensure backend is running at http://localhost:5000
- Check network configuration above for your platform


