# AI Collaboration Story

Modern engineering involves knowing how to use tools like Copilot, ChatGPT, or Claude effectively. This document demonstrates my "Engineer + AI" workflow.

---

## The Prompts

### Prompt 1: Data-Driven Debugging

**Prompt**: 
```
{"overall_health_score":85,"thermal_analytics":{"average_value":1.5,"max_value":3,"min_value":0,"distribution":{"0":1,"1":0,"2":0,"3":1},"total_readings":2,"critical_percentage":50},"battery_analytics":{"average_level":100,"charging_cycles":0,"time_in_critical_seconds":0,"time_in_low_seconds":0},"memory_analytics":{"average_usage":77.5,"memory_spikes":0,"time_in_critical_seconds":300,"time_in_high_seconds":300},"start_date":"2025-12-31T05:53:13.952593Z","end_date":"2026-01-30T05:53:13.952593Z","total_data_points":2}

this is what I am getting in response
```

**Result**: AI immediately identified snake_case vs camelCase mismatch and updated all 20+ field mappings:

```dart
return VitalAnalyticsSummary(
  startDate: DateTime.parse(data['start_date'] as String),  // was 'startDate'
  endDate: DateTime.parse(data['end_date'] as String),      // was 'endDate'
  totalDataPoints: data['total_data_points'] as int,        // was 'totalDataPoints'
  overallHealthScore: (data['overall_health_score'] as num).toDouble(),
);
```

**Why it works**: Instead of describing the problem ("parsing fails"), I provided the actual API response. This gave AI concrete data to analyze, eliminating ambiguity and enabling a one-shot fix.

---

### Prompt 2: Architecture Violation Recognition

**Prompt**: 
```
for the response we are getting shouldn't we use entity and models?
```

**Result**: AI created a proper DTO layer with 4 model files:

```dart
// infrastructure/models/thermal_analytics_model.dart
class ThermalAnalyticsModel {
  final Map<String, dynamic> distribution;  // Keep as-is from JSON
  
  factory ThermalAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return ThermalAnalyticsModel(
      distribution: json['distribution'] as Map<String, dynamic>,
      // ... other fields
    );
  }
  
  ThermalAnalytics toDomain() {
    // Transform string keys to int keys HERE
    final distributionMap = <int, int>{};
    distribution.forEach((key, value) {
      distributionMap[int.parse(key)] = value as int;
    });
    
    return ThermalAnalytics(distribution: distributionMap);
  }
}
```

**Why it works**: Clean Architecture's Dependency Rule says domain entities shouldn't know about JSON format. The model layer acts as an adapter:
- Models handle JSON serialization (infrastructure concern)
- Entities represent business concepts (domain concern)
- Can swap JSON for protobuf/GraphQL without touching domain

---

### Prompt 3: Root Cause Analysis

**Prompt**: 
```
getting string is not subtype of int in analytic summery fetch
```

**Result**: After debugging, AI recognized the JSON key type issue and provided explicit key conversion:

```dart
final distributionData = data['distribution'] as Map<String, dynamic>;
final distribution = <int, int>{};
distributionData.forEach((key, value) {
  distribution[int.parse(key)] = value as int;  // Explicit conversion
});
```

**Why it works**: Providing exact error messages helps AI identify the specific problem. This led to discovering we needed DTOs instead of direct entity parsing.

---

## The Wins

### Win 1: JSON Format Detection 

**Before**: App expected camelCase from .NET backend, crashed on startup with type errors.

**After**: AI analyzed actual JSON payload and updated 20+ field names across 4 parser methods in one pass.

**Key insight**: Providing concrete data (actual JSON) > describing the problem verbally.

---

### Win 2: Bulk Architectural Refactoring 

**Before**: Data source parsing JSON directly into domain entities, violating Clean Architecture.

**After**: AI generated 4 model files with consistent `fromJson()` + `toDomain()` pattern:
- `ThermalAnalyticsModel`
- `BatteryAnalyticsModel`
- `MemoryAnalyticsModel`
- `VitalAnalyticsSummaryModel`



---

### Win 3: Technical Debt Identification 

**Before**: Codebase had unused mock implementations, dead domain models, obsolete dependencies.

**After**: AI analyzed and removed ~150 lines:
- `MockVitalHistoryRepository`
- Unused models: `ChargingCycle`, `MemorySpike`, `VitalTrend`
- Dead methods across 5 files
- `mockito` dependency



---

## The Failures

### Failure: JSON Key Type Mismatch

**Verbatim Prompt When Error Occurred**:
```
getting string is not subtype of int in analytic summery fetch
```

**The Error**: 
```
type 'String' is not a subtype of type 'int' in type cast
```

**What AI Generated Initially**:
```dart
distribution: Map<int, int>.from(data['distribution'] as Map),
```

**The Problem**: 
JSON specification requires all object keys to be strings. The backend sent:
```json
"distribution": {"0": 1, "1": 0, "2": 0, "3": 1}
```
Not:
```json
"distribution": {0: 1, 1: 0, 2: 0, 3: 1}  // This is invalid JSON
```

AI assumed Dart's `Map.from()` would handle the conversion automatically, but it doesn't convert key types.

**My Debugging Process**:
1. Ran the app and got the crash
2. Examined the actual JSON response from backend using network inspector
3. Saw keys were strings: `"0"`, `"1"`, `"2"`, `"3"`
4. Understood the type mismatch: JSON string keys vs Dart int keys
5. Asked AI about the specific error with context

**The Fix AI Provided**:
```dart
final distributionData = data['distribution'] as Map<String, dynamic>;
final distribution = <int, int>{};
distributionData.forEach((key, value) {
  distribution[int.parse(key)] = value as int;
});
```

**Lesson Learned**: 
- AI doesn't always know JSON serialization quirks across languages
- Always test with real API responses, not mock data
- When something fails, provide the actual error message to AI
- This failure led to discovering we should use DTOs/Models instead of parsing directly into entities

---

## The Understanding

### AI-Generated Code: ThermalAnalyticsModel

```dart
class ThermalAnalyticsModel {
  final double averageValue;
  final int maxValue;
  final int minValue;
  final Map<String, dynamic> distribution;
  final int totalReadings;
  final double criticalPercentage;

  const ThermalAnalyticsModel({
    required this.averageValue,
    required this.maxValue,
    required this.minValue,
    required this.distribution,
    required this.totalReadings,
    required this.criticalPercentage,
  });

  factory ThermalAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return ThermalAnalyticsModel(
      averageValue: (json['average_value'] as num).toDouble(),
      maxValue: json['max_value'] as int,
      minValue: json['min_value'] as int,
      distribution: json['distribution'] as Map<String, dynamic>,
      totalReadings: json['total_readings'] as int,
      criticalPercentage: (json['critical_percentage'] as num).toDouble(),
    );
  }

  ThermalAnalytics toDomain() {
    // Convert string keys to int keys for domain entity
    final distributionMap = <int, int>{};
    distribution.forEach((key, value) {
      distributionMap[int.parse(key)] = value as int;
    });

    return ThermalAnalytics(
      averageValue: averageValue,
      maxValue: maxValue,
      minValue: minValue,
      distribution: distributionMap,
      totalReadings: totalReadings,
      criticalPercentage: criticalPercentage,
    );
  }
}
```

### Line-by-Line Explanation (In My Own Words):

**Lines 1-6** (Properties):
```dart
final Map<String, dynamic> distribution;
```
**This is the key property** - it's deliberately `Map<String, dynamic>` instead of `Map<int, int>`. Why? Because this is an infrastructure model that mirrors the JSON structure exactly. JSON objects can only have string keys (per JSON spec), so `"distribution": {"0": 1, "1": 0}` comes in with string keys. If I tried to use `Map<int, int>` here, deserialization would fail immediately.

```dart
final double averageValue;
final double criticalPercentage;
```
These are typed as `double` even though the backend might send integers sometimes. The conversion happens in `fromJson()` to ensure type consistency.

**Lines 8-15** (Constructor):
```dart
const ThermalAnalyticsModel({ required ... });
```
Immutable constructor with all fields required. The `const` keyword is important for performance - it allows Dart to create compile-time constants. Since all fields are `final`, this object is immutable after creation, which prevents bugs from accidental mutations.

**Lines 17-26** (fromJson Factory):
```dart
factory ThermalAnalyticsModel.fromJson(Map<String, dynamic> json)
```
Factory constructor pattern - standard Dart idiom for deserialization. It takes raw JSON and returns a typed object.

```dart
averageValue: (json['average_value'] as num).toDouble(),
```
**Two-stage type handling**: First cast to `num` (Dart's supertype for both `int` and `double`), then convert to `double`. This is crucial because JSON doesn't distinguish between 1.5 and 1 - both are valid numbers. If the backend sends `"average_value": 2` (int) or `"average_value": 2.5` (double), both work. Without the `num` cast first, we'd get runtime errors on integers.

```dart
distribution: json['distribution'] as Map<String, dynamic>,
```
**Critical line** - we're NOT transforming the keys here. Just casting to the expected type. The raw JSON structure is preserved. This is infrastructure layer thinking - "keep it close to the wire format."

**Lines 28-43** (toDomain Method):
```dart
ThermalAnalytics toDomain()
```
**This is where the architectural boundary crossing happens.** Everything above this method is infrastructure concerns (JSON, serialization, API formats). Everything below is domain concerns (business logic, type safety, domain rules).

```dart
final distributionMap = <int, int>{};
distribution.forEach((key, value) {
  distributionMap[int.parse(key)] = value as int;
});
```
**Here's the fix for "The Failure" from earlier.** This is where we transform JSON's string keys (`"0"`, `"1"`, `"2"`) into proper domain integers (0, 1, 2). Why here and not in `fromJson()`? 

1. **Separation of concerns**: `fromJson()` should only handle deserialization. `toDomain()` handles semantic transformations.
2. **Better error handling**: If `int.parse()` fails, we know it's a domain conversion problem, not a JSON parsing problem. The stack trace will be clearer.
3. **Testing**: Can test JSON deserialization independently from domain logic.
4. **Flexibility**: If the backend changes to use integer keys someday, only this method changes - `fromJson()` stays the same.

```dart
return ThermalAnalytics(
  distribution: distributionMap,
  // ... other fields
);
```
Return the domain entity with the transformed data. The domain entity's `distribution` property is `Map<int, int>` - a proper, type-safe map for business logic. The domain layer never sees JSON concerns.

### Why This Two-Phase Pattern Matters:

1. **Clear Boundaries**: JSON concerns stay in infrastructure, business logic stays in domain
2. **Easier Testing**: Can test deserialization and domain conversion independently
3. **Better Error Messages**: Know whether the API sent bad data vs our transformation logic failed
4. **Flexibility**: Can swap JSON for any other format (XML, protobuf, GraphQL) by just changing models, domain stays untouched
5. **Single Responsibility**: Each layer does one thing - models handle format, entities handle business rules

---

*Last Updated: February 2, 2026*
