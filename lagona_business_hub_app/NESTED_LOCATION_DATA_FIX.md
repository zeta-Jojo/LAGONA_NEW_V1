# Nested Location Data Structure Fix

## Issue Resolved

**Problem:** Business hub registration was failing with error:
```
❌ [BUSINESS_HUB] Missing coordinates in input data
Exception: Business hub data validation failed: coordinates are required
```

**Root Cause:** The auth service validation logic was looking for coordinates directly in the `data` object, but the register screen was passing coordinates nested inside a `location` object.

## Data Structure Analysis

**What was being passed (from register_screen.dart):**
```dart
businessData = {
  'name': 'Laguna Hub',
  'municipality': 'Digos',
  'province': 'Davao del Sur',
  'location': {
    'display': 'Q963+98 Digos, Davao del Sur, Philippines',
    'plus_code': 'Q963+98 Digos, Davao del Sur, Philippines',
    'coordinates': {
      'lat': 6.7609041,
      'lng': 125.3532852
    },
    'accuracy_meters': 10.0,
    'source': 'geocoded',
    'validation_status': 'valid',
    'administrative': {...},
    'territory': {...}
  }
}
```

**What auth service was looking for (old logic):**
```dart
if (data.containsKey('coordinates')) {  // ❌ Looking in wrong place
  final coords = data['coordinates'];   // ❌ This doesn't exist
}
```

## Solution Implemented

**Enhanced location data extraction in `auth_service.dart`:**

### 1. Nested Location Object Detection
```dart
if (data.containsKey('location') && data['location'] is Map<String, dynamic>) {
  final locationObj = data['location'] as Map<String, dynamic>;
  // Extract all location data from nested object
}
```

### 2. Comprehensive Data Extraction
```dart
// Extract coordinates from nested structure
if (locationObj.containsKey('coordinates')) {
  final coords = locationObj['coordinates'] as Map<String, dynamic>;
  locationData['coordinates'] = {
    'lat': coords['lat'],
    'lng': coords['lng'],
  };
}

// Extract other location properties
locationData['display'] = locationObj['display'];
locationData['plus_code'] = locationObj['plus_code'];
locationData['accuracy_meters'] = locationObj['accuracy_meters'];
locationData['source'] = locationObj['source'];
locationData['validation_status'] = locationObj['validation_status'];
locationData['administrative'] = locationObj['administrative'];
locationData['territory'] = locationObj['territory'];
```

### 3. Backward Compatibility
The fix maintains backward compatibility with old data structure:
```dart
} else {
  // Fallback to old structure - extract from individual fields
  debugPrint('   - Using fallback extraction from individual fields');

  // Original coordinate extraction logic
  if (data.containsKey('coordinates')) {
    final coords = data['coordinates'] as Map<String, dynamic>;
    // ... existing logic
  }
}
```

### 4. Enhanced Error Handling
```dart
if (!locationData.containsKey('coordinates')) {
  debugPrint('❌ [BUSINESS_HUB] No coordinates found in any format');
  debugPrint('   - Available keys: ${data.keys.join(', ')}');
  if (data.containsKey('location')) {
    final loc = data['location'] as Map<String, dynamic>?;
    debugPrint('   - Location object keys: ${loc?.keys.join(', ') ?? 'null'}');
  }
  throw Exception('Business hub data validation failed: coordinates are required but not found');
}
```

### 5. Robust Fallback System
```dart
// Ensure we have required fields regardless of extraction method
if (!locationData.containsKey('display') || locationData['display'].toString().trim().isEmpty) {
  // Generate fallback display address from municipality/province
  String fallbackDisplay = '';
  if (data.containsKey('municipality')) fallbackDisplay = data['municipality'];
  if (data.containsKey('province')) fallbackDisplay += ', ${data['province']}';
  if (fallbackDisplay.isNotEmpty) {
    fallbackDisplay += ', Philippines';
    locationData['display'] = fallbackDisplay;
  }
}
```

## Database Cleanup

**Orphaned user removed:**
- User ID: `429b6bc6-076a-4e7c-bf34-8e9946262c8c`
- Email: `jexxejs@gmail.com`
- Status: Created but business hub creation failed

## Files Modified

1. **`lib/services/auth/auth_service.dart`** (lines 412-589)
   - Added nested location object detection
   - Enhanced coordinate extraction logic
   - Improved error handling and debugging
   - Maintained backward compatibility
   - Added comprehensive fallback mechanisms

2. **Database cleanup**
   - Removed orphaned user record

## Expected Results

✅ **Registration should now work correctly:**
- Coordinates are properly extracted from nested location structure
- Display address is generated correctly
- All location metadata is preserved
- Enhanced debugging helps identify future issues

✅ **Backward compatibility maintained:**
- Old data structure still works (fallback mode)
- Existing integrations not affected

✅ **Better error handling:**
- Clear debugging information when issues occur
- Detailed logging of data structure analysis
- Descriptive error messages for troubleshooting

## Testing Verification

The fix handles both data structures:

**New structure:** `data['location']['coordinates']` ✅
**Old structure:** `data['coordinates']` ✅

Registration should now complete successfully with proper location data processing and database constraint compliance.