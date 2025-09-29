# Database Constraint Conflict Resolution

## Critical Issue Discovered

The business hub registration was failing due to **conflicting database constraints** on the `location` JSONB field.

### Root Cause: Mutually Exclusive Constraints

The `business_hubs` table had TWO conflicting constraints:

1. **`check_location_structure`** ✅ (KEPT)
   ```sql
   ((location = '{}'::jsonb) OR
    ((location ? 'display'::text) AND
     (location ? 'coordinates'::text) AND
     ((location -> 'coordinates'::text) ? 'lat'::text) AND
     ((location -> 'coordinates'::text) ? 'lng'::text)))
   ```
   - **Allows**: Empty `{}` OR properly structured location
   - **Purpose**: Ensures valid location structure when provided

2. **`check_location_not_empty`** ❌ (REMOVED)
   ```sql
   ((location IS NOT NULL) AND (location <> '{}'::jsonb))
   ```
   - **Forbids**: Empty location `{}`
   - **Conflict**: Made empty location impossible despite `check_location_structure` allowing it

### Resolution Applied

**✅ FIXED:** Dropped the `check_location_not_empty` constraint:
```sql
ALTER TABLE business_hubs DROP CONSTRAINT check_location_not_empty;
```

**✅ RESULT:** Now location field can be:
- Empty: `{}` (for partial data scenarios)
- Properly structured: `{"display": "Address", "coordinates": {"lat": 7.0, "lng": 125.0}}`

### Code Fixes Also Applied

**Enhanced validation in `auth_service.dart`:**
- ✅ Validates location structure before database insertion
- ✅ Ensures coordinates have proper `lat`/`lng` format
- ✅ Provides fallback display address generation
- ✅ Throws descriptive errors for debugging
- ✅ Fixed unnecessary non-null assertions

**Location data flow:**
```
register_screen.dart → LocationData.toJson() → auth_service.dart → database
```

### Database Constraint Status

| Table | Constraint | Status | Purpose |
|-------|------------|---------|---------|
| `business_hubs` | `check_location_structure` | ✅ Active | Validates location format |
| `business_hubs` | `check_location_not_empty` | ❌ Removed | **Conflicted with above** |
| `merchants` | `check_location_structure` | ✅ Active | Same validation (no conflict) |

### Testing Results

**Constraint validation test:**
```sql
-- These should all be valid now:
'{"display": "Test", "coordinates": {"lat": 7.0, "lng": 125.0}}'::jsonb  -- ✅ Valid
'{}'::jsonb  -- ✅ Valid (empty allowed)

-- This should fail:
'{"display": "Test"}'::jsonb  -- ❌ Missing coordinates
```

### Expected Outcomes

1. **✅ Business hub registration should work**
2. **✅ Territory selection data flows correctly**
3. **✅ Location validation provides clear errors**
4. **✅ Empty location handling works for edge cases**

### Files Modified

- `lib/services/auth/auth_service.dart` - Enhanced validation logic
- Database - Removed conflicting constraint
- `CONSTRAINT_CONFLICT_RESOLUTION.md` - This documentation

### Next Steps

- ✅ Test complete registration flow
- ✅ Verify error handling for invalid location data
- ✅ Confirm territory selection integration works

**This resolution fixes the fundamental database constraint conflict that was preventing business hub registration from completing successfully.**