#!/bin/bash

echo "=========================================="
echo "Device Vital Monitor API - Test Suite"
echo "=========================================="
echo ""

BASE_URL="http://localhost:5000"
API_URL="${BASE_URL}/api/vitals"

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to check if server is running
check_server() {
    echo -n "Checking if server is running... "
    if curl -s "${BASE_URL}/swagger/index.html" > /dev/null; then
        echo -e "${GREEN}✓ Server is running${NC}"
        return 0
    else
        echo -e "${RED}✗ Server is not running${NC}"
        echo ""
        echo "Please start the server first:"
        echo "  cd device_vital_monitor_server && dotnet run"
        exit 1
    fi
}

# Test 1: POST valid vital entry
test_post_valid() {
    echo ""
    echo "Test 1: POST valid vital entry"
    echo "--------------------------------"
    
    RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "${API_URL}" \
        -H "Content-Type: application/json" \
        -d '{
            "device_id": "test-device-001",
            "timestamp": "2026-01-29T12:00:00Z",
            "thermal_value": 2,
            "battery_level": 85,
            "memory_usage": 60
        }')
    
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | head -n-1)
    
    if [ "$HTTP_CODE" = "201" ]; then
        echo -e "${GREEN}✓ PASSED${NC} - Status: 201 Created"
        echo "Response: $BODY" | head -c 100
        echo "..."
    else
        echo -e "${RED}✗ FAILED${NC} - Expected: 201, Got: $HTTP_CODE"
        echo "Response: $BODY"
    fi
}

# Test 2: POST invalid thermal value
test_post_invalid() {
    echo ""
    echo "Test 2: POST invalid thermal value (>3)"
    echo "---------------------------------------"
    
    RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "${API_URL}" \
        -H "Content-Type: application/json" \
        -d '{
            "device_id": "test-device-001",
            "timestamp": "2026-01-29T12:05:00Z",
            "thermal_value": 5,
            "battery_level": 85,
            "memory_usage": 60
        }')
    
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    
    if [ "$HTTP_CODE" = "400" ]; then
        echo -e "${GREEN}✓ PASSED${NC} - Status: 400 Bad Request"
    else
        echo -e "${RED}✗ FAILED${NC} - Expected: 400, Got: $HTTP_CODE"
    fi
}

# Test 3: GET vitals
test_get_vitals() {
    echo ""
    echo "Test 3: GET vitals"
    echo "------------------"
    
    RESPONSE=$(curl -s -w "\n%{http_code}" "${API_URL}")
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | head -n-1)
    
    if [ "$HTTP_CODE" = "200" ]; then
        echo -e "${GREEN}✓ PASSED${NC} - Status: 200 OK"
        COUNT=$(echo "$BODY" | grep -o "device_id" | wc -l | tr -d ' ')
        echo "Retrieved $COUNT entries"
    else
        echo -e "${RED}✗ FAILED${NC} - Expected: 200, Got: $HTTP_CODE"
    fi
}

# Test 4: GET analytics
test_get_analytics() {
    echo ""
    echo "Test 4: GET analytics"
    echo "---------------------"
    
    RESPONSE=$(curl -s -w "\n%{http_code}" "${API_URL}/analytics")
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | head -n-1)
    
    if [ "$HTTP_CODE" = "200" ]; then
        echo -e "${GREEN}✓ PASSED${NC} - Status: 200 OK"
        if echo "$BODY" | grep -q "overall_health_score"; then
            echo -e "${GREEN}✓${NC} Contains overall_health_score"
        fi
        if echo "$BODY" | grep -q "thermal_analytics"; then
            echo -e "${GREEN}✓${NC} Contains thermal_analytics"
        fi
        if echo "$BODY" | grep -q "battery_analytics"; then
            echo -e "${GREEN}✓${NC} Contains battery_analytics"
        fi
        if echo "$BODY" | grep -q "memory_analytics"; then
            echo -e "${GREEN}✓${NC} Contains memory_analytics"
        fi
    else
        echo -e "${RED}✗ FAILED${NC} - Expected: 200, Got: $HTTP_CODE"
    fi
}

# Test 5: Swagger UI
test_swagger() {
    echo ""
    echo "Test 5: Swagger UI accessibility"
    echo "---------------------------------"
    
    if curl -s "${BASE_URL}/swagger/index.html" > /dev/null; then
        echo -e "${GREEN}✓ PASSED${NC} - Swagger UI is accessible"
        echo "URL: ${BASE_URL}/swagger"
    else
        echo -e "${RED}✗ FAILED${NC} - Swagger UI not accessible"
    fi
}

# Main execution
echo "Starting test suite..."
echo ""

check_server

test_post_valid
test_post_invalid
test_get_vitals
test_get_analytics
test_swagger

echo ""
echo "=========================================="
echo "Test suite complete!"
echo "=========================================="
echo ""
echo "For manual testing, visit:"
echo "  ${BASE_URL}/swagger"
echo ""
