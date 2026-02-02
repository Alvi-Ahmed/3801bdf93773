#!/bin/bash

echo "🚀 Starting Device Vital Monitor API..."
echo ""

# Navigate to project directory
cd "$(dirname "$0")/device_vital_monitor_server"

# Check if .NET is installed
if ! command -v dotnet &> /dev/null; then
    echo "❌ .NET SDK not found. Please install .NET 10.0 SDK first."
    exit 1
fi

echo "✅ .NET SDK found"

# Restore packages
echo "📦 Restoring NuGet packages..."
dotnet restore --no-cache

# Build project
echo "🔨 Building project..."
dotnet build --no-restore

if [ $? -ne 0 ]; then
    echo "❌ Build failed. Please check for errors."
    exit 1
fi

echo "✅ Build successful"
echo ""
echo "🌐 Starting API server..."
echo "   - Swagger UI: http://localhost:5000/swagger"
echo "   - API Base:   http://localhost:5000/api"
echo "   - HTTPS:      https://localhost:5001"
echo ""
echo "Press Ctrl+C to stop the server"
echo ""

# Run the application
dotnet run --no-build
