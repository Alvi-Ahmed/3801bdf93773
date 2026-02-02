# Design Decisions & Ambiguity Resolution

This document explains how I handled ambiguities and made design decisions throughout the project when requirements were unclear or incomplete.

---

## Ambiguity 1: Background Logging Scope & Platform Constraints

**Question**: What does "background service to log vitals every 15 minutes" mean exactly? Should it work when:
- App is in background but still in memory?
- App is completely closed/killed?
- Device is locked/screen off?
- Network is unavailable?

**Options Considered**:

- **Option A**: Simple Timer-based foreground logging only
  - Pros: Easy to implement, direct sensor access, no platform restrictions
  - Cons: Stops working when app is backgrounded or closed
  
- **Option B**: WorkManager for true background execution
  - Pros: Runs even when app is killed, survives device restarts
  - Cons: Cannot access platform channels (sensors) in background isolate, 15-minute minimum interval on Android
  
- **Option C**: Hybrid approach with caching
  - Pros: Gets fresh data in foreground, sends cached data in background
  - Cons: More complex architecture, data might be stale

**Decision**: I chose **Option C** (Hybrid with Caching) because:
1. Users expect "background logging" to mean the app works even when not actively using it
2. Platform limitations (MissingPluginException in background isolates) make pure background sensor access impossible
3. Caching strategy provides the best user experience - fresh data when app is active, automatic uploads when backgrounded

**Trade-offs Accepted**:
- **Complexity**: Required SharedPreferences caching layer and lifecycle management
- **Staleness**: Background logs send the last collected foreground data (max 15 minutes old)
- **Storage**: Vitals cached in device storage until successfully uploaded

**Assumptions**:
- Users primarily care about continuous data collection, not real-time freshness
- 15-minute staleness is acceptable for device health monitoring
- The value of not losing data when app is backgrounded outweighs data freshness concerns

**Implementation Details**:
```dart
// Foreground: Collect fresh vitals + cache + send
_logVitals() {
  final vitals = await _platformDataSource.getVitals();
  await _cacheVitals(vitals);  // Store for background
  await _sendToBackend(vitals);
}

// Background: Send cached vitals (no sensor access)
callbackDispatcher() {
  final cachedVitals = await _getCachedVitals();
  await _sendToBackend(cachedVitals);
}
```

---

## Ambiguity 2: Device Identification Strategy

**Question**: How should devices be uniquely identified? Should the ID:
- Persist across app reinstalls?
- Be globally unique or user-specific?
- Include hardware identifiers?
- Be human-readable or opaque?

**Options Considered**:

- **Option A**: Generate new UUID on each app launch
  - Pros: Simple, privacy-friendly
  - Cons: Each session creates a "new device" in backend, no historical tracking
  
- **Option B**: Use hardware identifiers (IMEI, MAC address, Android ID)
  - Pros: Truly unique, persists across reinstalls
  - Cons: Privacy concerns, requires extra permissions, deprecated on modern Android/iOS
  
- **Option C**: Generate once and persist in SharedPreferences
  - Pros: Stable per install, no permissions needed, privacy-friendly
  - Cons: Changes on reinstall, not globally unique across devices

**Decision**: I chose **Option C** (Generated + Persisted) because:
1. No sensitive permissions required (respects user privacy)
2. Sufficient for the use case - tracking device health trends per installation
3. Format `{platform}_device_{timestamp}` provides useful metadata
4. Backend can implement user-level grouping if needed

**Trade-offs Accepted**:
- **Reinstall behavior**: Device ID changes if user uninstalls and reinstalls (acceptable for a demo/assignment)
- **No cross-device correlation**: Can't track "same physical device" across reinstalls
- **Not hardware-based**: Two users on same device get different IDs (good for privacy)

**Assumptions**:
- The backend doesn't require globally unique hardware identifiers
- Per-installation tracking is sufficient for monitoring use cases
- Privacy and avoiding permissions is more important than cross-reinstall persistence

**Implementation**:
```dart
Future<String> _getDeviceId() async {
  // Check cache first
  if (_cachedDeviceId != null) return _cachedDeviceId!;
  
  // Check persistent storage
  final prefs = await SharedPreferences.getInstance();
  String? deviceId = prefs.getString('persistent_device_id');
  
  // Generate if doesn't exist
  if (deviceId == null) {
    final platform = Platform.isAndroid ? 'android' : 'ios';
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    deviceId = '${platform}_device_$timestamp';
    await prefs.setString('persistent_device_id', deviceId);
  }
  
  _cachedDeviceId = deviceId;
  return deviceId;
}
```

---

## Ambiguity 3: Analytics Calculation Scope & Time Ranges

**Question**: When the backend calculates analytics (rolling averages, distributions, health scores), what should be the:
- Default time range if none specified?
- Maximum lookback period?
- Handling of sparse or missing data?
- Calculation frequency?

**Options Considered**:

- **Option A**: Fixed 30-day window
  - Pros: Predictable, simple to understand
  - Cons: Might be too long for new devices, too short for long-term trends
  
- **Option B**: Configurable time range via query parameters
  - Pros: Flexible, supports multiple use cases
  - Cons: More complex API, requires UI for date selection
  
- **Option C**: Smart defaults with optional overrides (last 30 days, but configurable)
  - Pros: Simple for basic use, powerful for advanced use
  - Cons: Need to design sensible defaults

**Decision**: I chose **Option C** (Smart defaults with optional parameters) because:
1. 30 days provides sufficient data for meaningful trends without overwhelming storage
2. Query parameters allow future expansion (last 7 days, last 90 days, custom ranges)
3. Backend can handle sparse data gracefully (e.g., device installed yesterday → analyze available data)

**Trade-offs Accepted**:
- **Complexity**: Backend needs date parsing and validation logic
- **Performance**: Calculating analytics on 30 days of data (2,880 readings at 15-min intervals) requires efficient queries
- **Empty states**: New devices with <24 hours of data might show incomplete analytics

**Assumptions**:
- Users care about recent trends more than historical data
- 30 days balances "enough data for patterns" vs "storage/performance concerns"
- Backend can optimize queries with proper indexing on `device_id` and `timestamp`

**API Design**:
```
GET /api/vitals/analytics
Query Parameters:
- start_date (optional, defaults to 30 days ago)
- end_date (optional, defaults to now)
- device_id (required)

Response includes:
- total_data_points (so frontend knows if data is sparse)
- date range used (for clarity)
- per-metric analytics (thermal, battery, memory)
```

---

## Ambiguity 4: Sensor Failure & Invalid Data Handling

**Question**: What should happen when:
- A sensor returns null or invalid values?
- Platform-specific sensors aren't available?
- Permission is denied for battery/memory access?
- Values are outside expected ranges (e.g., thermal > 3)?

**Options Considered**:

- **Option A**: Fail the entire logging operation
  - Pros: Data integrity - either log everything or nothing
  - Cons: One bad sensor blocks all logging, poor UX
  
- **Option B**: Log partial data with nulls for failed sensors
  - Pros: Some data is better than no data
  - Cons: Backend needs to handle nulls, analytics might be skewed
  
- **Option C**: Use sentinel values (e.g., -1) for missing data
  - Pros: Avoids null handling complexity
  - Cons: Sentinel values pollute analytics, might be confused with real data

**Decision**: I chose **Option A** (Fail-fast) for this assignment because:
1. It's a controlled demo environment - sensor failures shouldn't happen
2. Makes debugging easier - clear errors rather than silently degraded data
3. Maintains data consistency - every log has complete information
4. Simpler backend analytics - no need to handle partial/missing data

**Trade-offs Accepted**:
- **Availability**: A single sensor failure prevents logging (acceptable for demo)
- **No graceful degradation**: All-or-nothing approach
- **Production consideration**: In a real app, I'd use Option B with proper null handling

**Assumptions**:
- The assignment environment has working sensors
- Data completeness is more valuable than availability for this demo
- Backend expects complete vital records

**Error Handling**:
```dart
try {
  final vital = Vital(
    deviceId: await _getDeviceId(),
    thermalValue: await _getThermalValue(),  // Throws if fails
    batteryLevel: await _getBatteryLevel(),  // Throws if fails
    memoryUsage: await _getMemoryUsage(),    // Throws if fails
    timestamp: DateTime.now(),
  );
  await _repository.logVital(vital);
} catch (e) {
  print('Vital logging failed: $e');
  // Don't send partial data to backend
}
```

---

## Ambiguity 5: Clean Architecture Boundaries & DTO Layer

**Question**: Where should JSON parsing and data transformation happen?
- Parse JSON directly into domain entities?
- Create a separate DTO/Model layer?
- Where to handle snake_case ↔ camelCase conversion?
- Who owns the int.parse() logic for distribution keys?

**Options Considered**:

- **Option A**: Parse JSON directly into domain entities
  - Pros: Fewer files, less boilerplate, faster development
  - Cons: Violates Clean Architecture - domain knows about JSON format
  
- **Option B**: Create DTO layer in infrastructure
  - Pros: Clean separation, domain entities stay pure, easy to swap data formats
  - Cons: More boilerplate, need `fromJson()` + `toDomain()` for each entity
  
- **Option C**: Use code generation (json_serializable, freezed)
  - Pros: Reduces boilerplate, type-safe, maintainable
  - Cons: Build step required, harder to debug generated code

**Decision**: I chose **Option B** (Manual DTO layer) because:
1. Demonstrates understanding of Clean Architecture principles
2. Makes the architectural intent explicit (good for code review/interview)
3. Provides clear place for format-specific transformations (string keys → int keys)
4. Domain entities can evolve independently of API format changes

**Trade-offs Accepted**:
- **Boilerplate**: ~200 lines of model code for 4 analytics entities
- **Manual maintenance**: Need to update both model and entity if fields change
- **Time investment**: Takes longer than direct parsing

**Assumptions**:
- Code clarity and architecture are more important than development speed for this assignment
- Reviewers value seeing proper Clean Architecture implementation
- The extra time investment demonstrates engineering maturity

**Pattern Applied**:
```dart
// Infrastructure Model (knows about JSON)
class ThermalAnalyticsModel {
  final Map<String, dynamic> distribution;  // JSON format
  
  factory ThermalAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return ThermalAnalyticsModel(
      distribution: json['distribution'] as Map<String, dynamic>,
    );
  }
  
  // Transformation happens here
  ThermalAnalytics toDomain() {
    final distributionMap = <int, int>{};
    distribution.forEach((key, value) {
      distributionMap[int.parse(key)] = value as int;
    });
    return ThermalAnalytics(distribution: distributionMap);
  }
}

// Domain Entity (doesn't know about JSON)
class ThermalAnalytics {
  final Map<int, int> distribution;  // Domain format
}
```

---

## Ambiguity 6: State Management & Data Caching Strategy

**Question**: How should the app manage state for:
- Current vital values displayed in UI?
- Historical data for charts/graphs?
- Analytics summary data?
- Loading/error states?

**Options Considered**:

- **Option A**: StatefulWidget with local state
  - Pros: Simple, no dependencies, straightforward for small apps
  - Cons: State lost on navigation, hard to share across widgets, testing difficult
  
- **Option B**: Provider or Riverpod
  - Pros: Reactive, testable, widely used, good for medium apps
  - Cons: Learning curve, might be overkill for simple use cases
  
- **Option C**: BLoC pattern
  - Pros: Clear separation, event-driven, great for complex state
  - Cons: Verbose, steep learning curve, might be overengineered

**Decision**: I chose **Option B** (Riverpod) because:
1. Assignment context suggested Clean Architecture → likely expects proper state management
2. Riverpod integrates well with repository pattern
3. Makes testing easier - can mock providers
4. Demonstrates knowledge of modern Flutter best practices

**Trade-offs Accepted**:
- **Dependency**: Added riverpod to pubspec.yaml
- **Learning curve**: Requires understanding providers, consumers, refs
- **Boilerplate**: Need provider declarations

**Assumptions**:
- The assignment values proper state management patterns
- Future features might require complex state (charts, filters, settings)
- Testability is important for evaluation

**Implementation**:
```dart
// Provider definitions
final vitalServiceProvider = Provider((ref) => VitalLoggingService(...));

final analyticsProvider = FutureProvider.autoDispose((ref) async {
  final repository = ref.read(analyticsRepositoryProvider);
  return await repository.getAnalyticsSummary();
});

// Usage in widgets
class AnalyticsScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(analyticsProvider);
    
    return analyticsAsync.when(
      data: (analytics) => AnalyticsView(analytics),
      loading: () => CircularProgressIndicator(),
      error: (err, stack) => ErrorView(err),
    );
  }
}
```

---

## Key Assumptions Made

### 1. **Platform Support**
**Assumption**: Focus on Android as primary platform (iOS implementation is similar but not tested)

**Reasoning**: 
- Assignment mentioned WorkManager which is Android-first
- Testing on iOS requires Xcode/Mac setup
- Android tooling is more accessible
- Core architecture (Clean Architecture, Riverpod) is platform-agnostic

### 2. **Network Availability**
**Assumption**: The backend API is generally available, with graceful degradation for temporary failures

**Reasoning**:
- Background logging caches data and retries, handling temporary network issues
- No elaborate offline-first architecture (like local SQLite + sync queue)
- For a demo assignment, assuming reliable network is reasonable

### 3. **User Privacy**
**Assumption**: Users consent to device monitoring and data collection

**Reasoning**:
- No consent flow or privacy policy in the app
- Real production app would need explicit permission for device monitoring
- Assignment focused on technical implementation, not legal compliance

### 4. **Thermal Sensor Values**
**Assumption**: Values 0-3 represent thermal states (normal → critical), with higher = worse

**Reasoning**:
- Platform sensor returns int values 0-3
- Analytics track "critical percentage" suggesting high values are problematic
- Distribution map counts occurrences of each thermal level

### 5. **Single User Context**
**Assumption**: App is used by one user per device installation (no multi-user login)

**Reasoning**:
- No authentication/authorization in requirements
- Device ID is per-installation, not per-user
- Backend API doesn't include user tokens

### 6. **Data Retention**
**Assumption**: Backend handles data retention policies (e.g., delete data older than 90 days)

**Reasoning**:
- App doesn't implement local data cleanup
- Analytics calculated server-side on arbitrary time ranges
- Storage optimization is backend concern

---

## Questions I Would Ask a Product Manager

### About User Experience:
1. **Should users receive notifications about critical device health?**
   - E.g., "Your device temperature has been critical for 30+ minutes"
   - Would help justify the background logging feature
   
2. **What actions can users take based on the analytics?**
   - Is this purely informational, or should we suggest actions? ("Close background apps to reduce memory usage")
   - Affects whether we need a recommendations/suggestions feature

3. **Who is the target user?**
   - Power users who want detailed metrics?
   - Average users who want simple health indicators?
   - IT admins managing multiple devices?

### About Technical Requirements:
4. **What's the acceptable delay between data collection and visualization?**
   - Real-time (need WebSocket/SSE)?
   - Near real-time (polling every minute)?
   - Eventually consistent (sync every 15 minutes is fine)?

5. **Should the app work offline?**
   - Cache and sync when online?
   - Show "last known" analytics?
   - Disable features when offline?

6. **What's the expected data volume per device?**
   - Affects storage decisions (SQLite vs SharedPreferences vs none)
   - 15-minute intervals = 2,880 readings/month = ~50KB/month (small)

### About Business Logic:
7. **How is the "overall health score" calculated?**
   - Equal weight to thermal, battery, memory?
   - Custom algorithm with thresholds?
   - Machine learning model?

8. **What defines "critical" for each vital?**
   - Thermal: Level 3 only? Or 2 and 3?
   - Battery: <20%? <10%?
   - Memory: >90%? >95%?

9. **Should we support multiple devices per user account?**
   - Would require user authentication
   - Device selection UI
   - Comparative analytics across devices

### About Edge Cases:
10. **What happens if a device never goes to background?**
    - User keeps app open 24/7
    - Should we still use WorkManager, or just the foreground timer?

11. **What if sensors return impossible values?**
    - Battery level > 100%?
    - Negative memory usage?
    - Thermal value outside 0-3?

12. **How should we handle timezone changes?**
    - User travels across timezones
    - Daylight saving time transitions
    - Should timestamps be UTC or local time?

---

## When I Made Independent Decisions vs. Sought Clarification

### Independent Decisions (Design Choices):
✅ **Clean Architecture implementation** - Standard pattern, well-documented
✅ **Riverpod for state management** - Modern Flutter best practice
✅ **DTO layer for JSON parsing** - Architectural decision with clear trade-offs
✅ **15-minute logging interval** - Given in requirements (platform constraint made it optimal)
✅ **Device ID format** - Technical implementation detail, low user impact

### Would Have Sought Clarification (Product/Business Decisions):
⚠️ **Health score calculation** - Business logic that affects user perception
⚠️ **"Critical" thresholds** - Defines alerting/warnings, high user impact
⚠️ **Multi-device support** - Affects entire architecture and auth strategy
⚠️ **Notification requirements** - Major feature, needs PM buy-in
⚠️ **Data retention policy** - Legal/compliance implications

### Principle Applied:
- **Make independent decisions** when they're:
  - Technical implementation details
  - Reversible without major refactoring
  - Standard industry practices
  - Low impact on user experience

- **Seek clarification** when decisions:
  - Affect user-facing behavior significantly
  - Have legal/compliance implications
  - Require business logic knowledge
  - Lock in future architecture directions

---

*Last Updated: February 2, 2026*
