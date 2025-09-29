import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import '../../models/user/user_model.dart';
import '../../core/exceptions/auth_exceptions.dart';
import '../supabase/supabase_service.dart';
import 'i_auth_service.dart';

part 'auth_service.g.dart';

@riverpod
IAuthService authService(Ref ref) {
  // Always use real Supabase service
  return AuthService(ref.read(supabaseServiceProvider));
}

class AuthService implements IAuthService {
  final SupabaseClient _supabase;

  AuthService(this._supabase);

  // Get current authenticated user
  @override
  Future<UserModel?> getCurrentUser({int retryCount = 0, int maxRetries = 3}) async {
    print('🔍 [AUTH_SERVICE] Starting getCurrentUser() (attempt ${retryCount + 1}/${maxRetries + 1})...');

    try {
      print('🔐 [AUTH_SERVICE] Checking Supabase session...');
      final session = _supabase.auth.currentSession;
      
      if (session == null) {
        print('❌ [AUTH_SERVICE] No active Supabase session found');
        return null;
      }
      
      print('✅ [AUTH_SERVICE] Active session found');
      print('   - User ID: ${session.user.id}');
      print('   - Session expires: ${session.expiresAt}');
      print('   - User email: ${session.user.email ?? 'null'}');
      print('   - Access token present: ${session.accessToken.isNotEmpty}');
      
      // Check if session is expired (Supabase v2 timing issue)
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final expiresAt = session.expiresAt ?? 0;
      final isExpired = expiresAt <= now;
      
      print('⏰ [AUTH_SERVICE] Session expiry check:');
      print('   - Current time: $now');
      print('   - Expires at: $expiresAt');
      print('   - Is expired: $isExpired');
      
      if (isExpired) {
        print('⚠️ [AUTH_SERVICE] Session is expired, waiting for token refresh...');
        
        // Wait for token refresh event (Supabase v2 pattern)
        final completer = Completer<UserModel?>();
        late StreamSubscription subscription;
        
        // Set up a timeout to avoid infinite waiting
        Timer(const Duration(seconds: 5), () {
          if (!completer.isCompleted) {
            print('⏱️ [AUTH_SERVICE] Token refresh timeout reached');
            subscription.cancel();
            completer.complete(null);
          }
        });
        
        subscription = _supabase.auth.onAuthStateChange.listen((data) {
          print('🔄 [AUTH_SERVICE] Auth state change event: ${data.event}');
          if (data.event == AuthChangeEvent.tokenRefreshed && data.session != null) {
            print('✅ [AUTH_SERVICE] Token refreshed successfully');
            subscription.cancel();
            if (!completer.isCompleted) {
              // Recursively call getCurrentUser with refreshed session
              getCurrentUser(retryCount: retryCount, maxRetries: maxRetries).then(completer.complete).catchError(completer.completeError);
            }
          } else if (data.event == AuthChangeEvent.signedOut) {
            print('❌ [AUTH_SERVICE] User signed out during token refresh');
            subscription.cancel();
            if (!completer.isCompleted) {
              completer.complete(null);
            }
          }
        });
        
        return await completer.future;
      }
      
      print('📡 [AUTH_SERVICE] Querying users table...');
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', session.user.id)
          .maybeSingle();

      print('✅ [AUTH_SERVICE] Database query completed');
      print('   - Response data: $response');

      if (response == null) {
        print('⚠️ [AUTH_SERVICE] No user record found in database');
        print('   - This can happen during registration or if user record was deleted');
        print('   - User ID: ${session.user.id}');

        // Retry logic for timing issues during registration
        if (retryCount < maxRetries) {
          print('🔄 [AUTH_SERVICE] Retrying getCurrentUser() in 1 second... (${retryCount + 1}/$maxRetries)');
          await Future.delayed(const Duration(seconds: 1));
          return await getCurrentUser(retryCount: retryCount + 1, maxRetries: maxRetries);
        }

        print('❌ [AUTH_SERVICE] Max retries reached - user record not found');
        print('   - Returning null - user needs to complete registration');
        return null;
      }

      print('🏗️ [AUTH_SERVICE] Creating UserModel from database response...');
      final userModel = UserModel.fromJson(response);

      print('✅ [AUTH_SERVICE] UserModel created successfully');
      print('   - User ID: ${userModel.id}');
      print('   - Email: ${userModel.email}');
      print('   - Role: ${userModel.role}');
      print('   - Status: ${userModel.status}');
      print('   - Full Name: ${userModel.fullName}');

      return userModel;
    } catch (e, stackTrace) {
      print('💥 [AUTH_SERVICE] Exception in getCurrentUser(): $e');
      print('📍 [AUTH_SERVICE] Stack trace: $stackTrace');
      throw Exception('Failed to get current user: $e');
    }
  }

  // Sign in with email and password
  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    print('🔐 [AUTH_SERVICE] Starting signIn for email: $email');
    
    try {
      print('📤 [AUTH_SERVICE] Calling Supabase auth.signInWithPassword...');
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      print('📥 [AUTH_SERVICE] Supabase auth response received');
      print('   - user: ${response.user?.id ?? 'null'}');
      print('   - session: ${response.session?.accessToken != null ? '[PRESENT]' : 'null'}');

      if (response.user == null) {
        print('❌ [AUTH_SERVICE] No user in response - sign in failed');
        throw Exception('Sign in failed - no user returned');
      }

      print('✅ [AUTH_SERVICE] Supabase authentication successful for user: ${response.user!.id}');
      print('📤 [AUTH_SERVICE] Fetching user data from database...');

      // Get user data from database with business_hub role check
      final userData = await _supabase
          .from('users')
          .select()
          .eq('id', response.user!.id)
          .eq('role', 'business_hub')
          .single();

      print('📥 [AUTH_SERVICE] User data fetched from database:');
      print('   - id: ${userData['id']}');
      print('   - email: ${userData['email']}');
      print('   - role: ${userData['role']}');
      print('   - status: ${userData['status']}');
      print('   - full_name: ${userData['full_name']}');

      print('✅ [AUTH_SERVICE] Creating UserModel from database data...');
      final userModel = UserModel.fromJson(userData);
      print('✅ [AUTH_SERVICE] UserModel created successfully');
      
      return userModel;
    } on AuthException catch (e) {
      print('💥 [AUTH_SERVICE] AuthException (credential error): ${e.message}');
      print('   - statusCode: ${e.statusCode}');
      // This is a credential error - throw specific exception
      throw AuthCredentialException(_getAuthErrorMessage(e.message));
    } catch (e, stackTrace) {
      print('💥 [AUTH_SERVICE] General exception during signIn: $e');
      print('📍 [AUTH_SERVICE] Stack trace: $stackTrace');
      throw Exception('Sign in failed: $e');
    }
  }

  // Check for existing registration to prevent duplicates
  Future<Map<String, bool>> checkExistingRegistration(String email, String phoneNumber) async {
    print('🔍 [AUTH_SERVICE] Checking for existing registration...');
    print('   - Email: $email');
    print('   - Phone: $phoneNumber');

    try {
      // Check for existing user with same email
      final emailResponse = await _supabase
          .from('users')
          .select('id, email')
          .eq('email', email)
          .maybeSingle();

      // Check for existing user with same phone number
      final phoneResponse = await _supabase
          .from('users')
          .select('id, phone_number')
          .eq('phone_number', phoneNumber)
          .maybeSingle();

      final emailExists = emailResponse != null;
      final phoneExists = phoneResponse != null;

      print('📊 [AUTH_SERVICE] Duplicate check results:');
      print('   - Email exists: $emailExists');
      print('   - Phone exists: $phoneExists');

      return {
        'emailExists': emailExists,
        'phoneExists': phoneExists,
      };
    } catch (e) {
      print('💥 [AUTH_SERVICE] Error checking existing registration: $e');
      // Return false to allow registration attempt (let database constraints handle it)
      return {'emailExists': false, 'phoneExists': false};
    }
  }

  // Sign up with email and password
  @override
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required UserRole role,
    Map<String, dynamic>? businessData,
  }) async {
    print('🔐 [AUTH_SERVICE] Starting signUp...');
    print('📝 [AUTH_SERVICE] Parameters:');
    print('   - email: $email');
    print('   - fullName: $fullName');
    print('   - phoneNumber: $phoneNumber');
    print('   - role: ${role.name}');
    print('   - businessData: $businessData');

    // Check for existing registration first
    final duplicateCheck = await checkExistingRegistration(email, phoneNumber);
    if (duplicateCheck['emailExists'] == true) {
      print('❌ [AUTH_SERVICE] Email already registered: $email');
      throw Exception('An account with this email already exists. Please use a different email or try logging in.');
    }
    if (duplicateCheck['phoneExists'] == true) {
      print('❌ [AUTH_SERVICE] Phone number already registered: $phoneNumber');
      throw Exception('An account with this phone number already exists. Please use a different phone number.');
    }

    String? createdUserId;
    try {
      print('🔑 [AUTH_SERVICE] Creating Supabase auth user...');
      // Create auth user with display name
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName, // Set display name in auth user metadata
        },
      );

      print('📥 [AUTH_SERVICE] Supabase auth response:');
      print('   - user: ${response.user?.id}');
      print('   - session: ${response.session?.accessToken != null ? 'PRESENT' : 'NULL'}');

      if (response.user == null) {
        print('❌ [AUTH_SERVICE] Failed to create Supabase auth user');
        throw Exception('Failed to create account');
      }

      createdUserId = response.user!.id;
      print('✅ [AUTH_SERVICE] Supabase auth user created: $createdUserId');

      // Create user profile
      final userData = {
        'id': response.user!.id,
        'email': email,
        'full_name': fullName,
        'phone_number': phoneNumber,
        'role': _getRoleString(role),
        'status': 'pending',
        'role_data': businessData,
        'created_at': DateTime.now().toIso8601String(),
      };

      print('💾 [AUTH_SERVICE] Inserting user profile data:');
      print('   - userData: $userData');

      await _supabase.from('users').insert(userData);
      print('✅ [AUTH_SERVICE] User profile created successfully');

      // If it's a business hub, create business hub entry
      if (role == UserRole.businessHub && businessData != null) {
        print('🏢 [AUTH_SERVICE] Creating business hub entry...');
        await _createBusinessHub(response.user!.id, businessData);
        print('✅ [AUTH_SERVICE] Business hub created successfully');
      }

      print('🎉 [AUTH_SERVICE] Complete signUp successful, returning UserModel');
      return UserModel.fromJson(userData);
    } on AuthException catch (e) {
      print('🔴 [AUTH_SERVICE] AuthException: ${e.message}');
      // If we created an auth user but failed later, clean it up
      if (createdUserId != null) {
        print('🧹 [AUTH_SERVICE] Cleaning up orphaned auth user: $createdUserId');
        try {
          await _supabase.auth.admin.deleteUser(createdUserId);
          print('✅ [AUTH_SERVICE] Orphaned auth user cleaned up successfully');
        } catch (cleanupError) {
          print('⚠️ [AUTH_SERVICE] Failed to clean up orphaned auth user: $cleanupError');
        }
      }
      throw Exception(_getAuthErrorMessage(e.message));
    } on PostgrestException catch (e) {
      print('💥 [AUTH_SERVICE] PostgrestException during signUp: ${e.message}');
      print('   - Code: ${e.code}');
      print('   - Details: ${e.details}');
      // If we created an auth user but failed later, clean it up
      if (createdUserId != null) {
        print('🧹 [AUTH_SERVICE] Cleaning up orphaned auth user due to database error: $createdUserId');
        try {
          await _supabase.auth.admin.deleteUser(createdUserId);
          print('✅ [AUTH_SERVICE] Orphaned auth user cleaned up successfully');
        } catch (cleanupError) {
          print('⚠️ [AUTH_SERVICE] Failed to clean up orphaned auth user: $cleanupError');
        }
      }
      throw Exception('Sign up failed: ${e.message}');
    } catch (e, stackTrace) {
      print('💥 [AUTH_SERVICE] General exception: $e');
      print('📍 [AUTH_SERVICE] Stack trace: $stackTrace');
      // If we created an auth user but failed later, clean it up
      if (createdUserId != null) {
        print('🧹 [AUTH_SERVICE] Cleaning up orphaned auth user due to general error: $createdUserId');
        try {
          await _supabase.auth.admin.deleteUser(createdUserId);
          print('✅ [AUTH_SERVICE] Orphaned auth user cleaned up successfully');
        } catch (cleanupError) {
          print('⚠️ [AUTH_SERVICE] Failed to clean up orphaned auth user: $cleanupError');
        }
      }
      throw Exception('Sign up failed: $e');
    }
  }

  // Create business hub entry
  Future<void> _createBusinessHub(String userId, Map<String, dynamic> data) async {
    debugPrint('🏢 [BUSINESS_HUB] Creating business hub for user: $userId');
    debugPrint('📝 [BUSINESS_HUB] Input data keys: ${data.keys.join(', ')}');
    debugPrint('📝 [BUSINESS_HUB] Full input data: $data');

    try {
      // Validate required fields before processing
      final requiredFields = ['name', 'municipality', 'province', 'manager_name'];
      for (String field in requiredFields) {
        if (!data.containsKey(field) || data[field] == null || data[field].toString().trim().isEmpty) {
          debugPrint('❌ [BUSINESS_HUB] Missing or empty required field: $field');
          throw Exception('Missing required field: $field');
        }
      }

      debugPrint('✅ [BUSINESS_HUB] Required field validation passed');

      // Use provided BHCODE from territory data, or generate if not available
      String bhcode;
      if (data.containsKey('bhcode') && data['bhcode'] != null) {
        bhcode = data['bhcode'] as String;
        debugPrint('📍 [BUSINESS_HUB] Using provided BHCODE from territory: $bhcode');
      } else {
        debugPrint('🔢 [BUSINESS_HUB] Generating BHCODE...');
        bhcode = await _generateBHCode();
        debugPrint('✅ [BUSINESS_HUB] Generated BHCODE: $bhcode');
      }

      // Build business hub data step by step with validation
      final businessHubData = <String, dynamic>{
        'user_id': userId,
        'bhcode': bhcode,
        'name': data['name']?.toString().trim(),
        'municipality': data['municipality']?.toString().trim(),
        'province': data['province']?.toString().trim(),
        'manager_name': data['manager_name']?.toString().trim(),
        'territory_name': data['territory_name']?.toString().trim() ?? '${data['municipality']} Territory',
        'commission_rate': 50.00, // 50% default rate (stored as decimal)
        'total_revenue': 0.00,
        'current_balance': 0.00, // No initial balance for self-registration
        'initial_balance': 0.00, // No initial balance for self-registration
        'uses_system_commission_rate': true,
        'created_by': userId, // Self-registration: user creates their own hub
        'last_modified_by': userId, // Self-registration: initial creator
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      // Add consolidated location data as JSONB
      debugPrint('🌍 [BUSINESS_HUB] Processing consolidated location data:');
      final locationData = <String, dynamic>{};

      // Check if location data is passed as a nested object (new structure)
      if (data.containsKey('location') && data['location'] is Map<String, dynamic>) {
        final locationObj = data['location'] as Map<String, dynamic>;
        debugPrint('   - Found nested location object with keys: ${locationObj.keys.join(', ')}');

        // Extract data from nested location object
        if (locationObj.containsKey('display') && locationObj['display'] != null) {
          locationData['display'] = locationObj['display'].toString().trim();
          debugPrint('   - Display (from location): ${locationData['display']}');
        }

        if (locationObj.containsKey('plus_code') && locationObj['plus_code'] != null) {
          locationData['plus_code'] = locationObj['plus_code'].toString().trim();
          debugPrint('   - Plus Code (from location): ${locationData['plus_code']}');
        }

        if (locationObj.containsKey('coordinates') && locationObj['coordinates'] != null) {
          final coords = locationObj['coordinates'] as Map<String, dynamic>;
          if (coords.containsKey('lat') && coords.containsKey('lng')) {
            locationData['coordinates'] = {
              'lat': coords['lat'],
              'lng': coords['lng'],
            };
            debugPrint('   - Coordinates (from location): ${locationData['coordinates']}');
          } else {
            debugPrint('⚠️ [BUSINESS_HUB] Invalid coordinates in location object: $coords');
            throw Exception('Business hub data validation failed: location coordinates must contain lat/lng fields');
          }
        }

        if (locationObj.containsKey('accuracy_meters') && locationObj['accuracy_meters'] != null) {
          locationData['accuracy_meters'] = locationObj['accuracy_meters'];
          debugPrint('   - Accuracy (from location): ${locationData['accuracy_meters']} meters');
        }

        if (locationObj.containsKey('source') && locationObj['source'] != null) {
          locationData['source'] = locationObj['source'].toString();
          debugPrint('   - Source (from location): ${locationData['source']}');
        }

        if (locationObj.containsKey('validation_status') && locationObj['validation_status'] != null) {
          locationData['validation_status'] = locationObj['validation_status'].toString();
          debugPrint('   - Validation Status (from location): ${locationData['validation_status']}');
        }

        if (locationObj.containsKey('administrative') && locationObj['administrative'] != null) {
          locationData['administrative'] = locationObj['administrative'];
          debugPrint('   - Administrative (from location): ${locationObj['administrative']}');
        }

        if (locationObj.containsKey('territory') && locationObj['territory'] != null) {
          locationData['territory'] = locationObj['territory'];
          debugPrint('   - Territory (from location): ${locationObj['territory']}');
        }

      } else {
        // Fallback to old structure - extract from individual fields
        debugPrint('   - Using fallback extraction from individual fields');

        // Display address from territory selection (Format: "Q963+87, Digos, Davao del Sur, Philippines")
        if (data.containsKey('formatted_address') && data['formatted_address'] != null && data['formatted_address'].toString().trim().isNotEmpty) {
          locationData['display'] = data['formatted_address'].toString().trim();
          debugPrint('   - Display: ${locationData['display']}');
        } else if (data.containsKey('hierarchical_address') && data['hierarchical_address'] != null && data['hierarchical_address'].toString().trim().isNotEmpty) {
          locationData['display'] = data['hierarchical_address'].toString().trim();
          debugPrint('   - Display (fallback): ${locationData['display']}');
        } else {
          // Fallback to municipality, province format if no formatted address
          String fallbackDisplay = '';
          if (data.containsKey('municipality') && data['municipality'] != null) {
            fallbackDisplay = data['municipality'].toString().trim();
          }
          if (data.containsKey('province') && data['province'] != null) {
            if (fallbackDisplay.isNotEmpty) fallbackDisplay += ', ';
            fallbackDisplay += data['province'].toString().trim();
          }
          if (fallbackDisplay.isNotEmpty) {
            fallbackDisplay += ', Philippines';
            locationData['display'] = fallbackDisplay;
            debugPrint('   - Display (fallback from municipality/province): ${locationData['display']}');
          }
        }

        // Plus Code (extracted from display if not provided separately)
        if (data.containsKey('plus_code') && data['plus_code'] != null) {
          locationData['plus_code'] = data['plus_code'].toString().trim();
          debugPrint('   - Plus Code: ${locationData['plus_code']}');
        }

        // Coordinates - REQUIRED for database constraint
        if (data.containsKey('coordinates') && data['coordinates'] != null) {
          final coords = data['coordinates'] as Map<String, dynamic>;
          // Ensure coordinates have lat and lng keys
          if (coords.containsKey('lat') && coords.containsKey('lng')) {
            locationData['coordinates'] = {
              'lat': coords['lat'],
              'lng': coords['lng'],
            };
            debugPrint('   - Coordinates: ${locationData['coordinates']}');
          } else if (coords.containsKey('latitude') && coords.containsKey('longitude')) {
            // Handle latitude/longitude keys
            locationData['coordinates'] = {
              'lat': coords['latitude'],
              'lng': coords['longitude'],
            };
            debugPrint('   - Coordinates (converted): ${locationData['coordinates']}');
          } else {
            debugPrint('⚠️ [BUSINESS_HUB] Invalid coordinates format: $coords');
            throw Exception('Business hub data validation failed: coordinates must contain lat/lng fields');
          }
        } else {
          debugPrint('❌ [BUSINESS_HUB] Missing coordinates in input data');
          throw Exception('Business hub data validation failed: coordinates are required');
        }

        // Location accuracy
        if (data.containsKey('location_accuracy_meters') && data['location_accuracy_meters'] != null) {
          locationData['accuracy_meters'] = data['location_accuracy_meters'];
          debugPrint('   - Accuracy: ${locationData['accuracy_meters']} meters');
        }

        // Location source
        if (data.containsKey('location_source') && data['location_source'] != null) {
          locationData['source'] = data['location_source'].toString();
          debugPrint('   - Source: ${locationData['source']}');
        } else {
          locationData['source'] = 'user_selection';
          debugPrint('   - Source (default): ${locationData['source']}');
        }

        // Validation status
        if (data.containsKey('location_validation_status') && data['location_validation_status'] != null) {
          locationData['validation_status'] = data['location_validation_status'].toString();
          debugPrint('   - Validation Status: ${locationData['validation_status']}');
        } else {
          locationData['validation_status'] = 'pending';
          debugPrint('   - Validation Status (default): ${locationData['validation_status']}');
        }
      }

      // Ensure we have required fields regardless of extraction method
      if (!locationData.containsKey('display') || locationData['display'].toString().trim().isEmpty) {
        // Generate fallback display address
        String fallbackDisplay = '';
        if (data.containsKey('municipality') && data['municipality'] != null) {
          fallbackDisplay = data['municipality'].toString().trim();
        }
        if (data.containsKey('province') && data['province'] != null) {
          if (fallbackDisplay.isNotEmpty) fallbackDisplay += ', ';
          fallbackDisplay += data['province'].toString().trim();
        }
        if (fallbackDisplay.isNotEmpty) {
          fallbackDisplay += ', Philippines';
          locationData['display'] = fallbackDisplay;
          debugPrint('   - Display (final fallback): ${locationData['display']}');
        }
      }

      if (!locationData.containsKey('coordinates')) {
        debugPrint('❌ [BUSINESS_HUB] No coordinates found in any format');
        debugPrint('   - Available keys: ${data.keys.join(', ')}');
        if (data.containsKey('location')) {
          final loc = data['location'] as Map<String, dynamic>?;
          debugPrint('   - Location object keys: ${loc?.keys.join(', ') ?? 'null'}');
        }
        throw Exception('Business hub data validation failed: coordinates are required but not found');
      }

      // Set default values for missing optional fields
      if (!locationData.containsKey('source')) {
        locationData['source'] = 'user_selection';
        debugPrint('   - Source (final default): ${locationData['source']}');
      }

      if (!locationData.containsKey('validation_status')) {
        locationData['validation_status'] = 'pending';
        debugPrint('   - Validation Status (final default): ${locationData['validation_status']}');
      }

      // Administrative data
      final administrative = <String, dynamic>{};
      if (data.containsKey('region') && data['region'] != null) {
        administrative['region'] = data['region'].toString().trim();
      }
      if (data.containsKey('province') && data['province'] != null) {
        administrative['province'] = data['province'].toString().trim();
      }
      if (data.containsKey('municipality') && data['municipality'] != null) {
        administrative['municipality'] = data['municipality'].toString().trim();
      }
      if (data.containsKey('barangay') && data['barangay'] != null) {
        administrative['barangay'] = data['barangay'].toString().trim();
      }
      if (data.containsKey('zone') && data['zone'] != null) {
        administrative['zone'] = data['zone'].toString().trim();
      }
      if (data.containsKey('district') && data['district'] != null) {
        administrative['district'] = data['district'].toString().trim();
      }

      if (administrative.isNotEmpty) {
        locationData['administrative'] = administrative;
        debugPrint('   - Administrative: $administrative');
      }

      // Territory data
      final territory = <String, dynamic>{};
      if (data.containsKey('territory_boundaries') && data['territory_boundaries'] != null) {
        final boundaries = data['territory_boundaries'] as Map<String, dynamic>;
        if (boundaries.containsKey('radiusKm')) {
          territory['radius_km'] = boundaries['radiusKm'];
        }
        territory['is_within_bounds'] = data['is_within_territory_bounds'] ?? true;
        territory['distance_from_center'] = data['distance_from_center'] ?? 0.0;
        territory['boundaries'] = boundaries;
        if (data.containsKey('location_selected_at')) {
          territory['selected_at'] = data['location_selected_at'].toString();
        }
      }

      if (territory.isNotEmpty) {
        locationData['territory'] = territory;
        debugPrint('   - Territory: $territory');
      }

      // Add the consolidated location JSONB field
      if (locationData.isNotEmpty) {
        // Validate that location data meets database constraint requirements
        if (!locationData.containsKey('display') || !locationData.containsKey('coordinates')) {
          debugPrint('⚠️ [BUSINESS_HUB] Invalid location data structure - missing required fields');
          debugPrint('   - Has display: ${locationData.containsKey('display')}');
          debugPrint('   - Has coordinates: ${locationData.containsKey('coordinates')}');
          throw Exception('Business hub data validation failed: location data structure is invalid');
        }

        final coords = locationData['coordinates'] as Map<String, dynamic>?;
        if (coords == null || !coords.containsKey('lat') || !coords.containsKey('lng')) {
          debugPrint('⚠️ [BUSINESS_HUB] Invalid coordinates structure');
          debugPrint('   - Coordinates: $coords');
          throw Exception('Business hub data validation failed: coordinates structure is invalid');
        }

        businessHubData['location'] = locationData;
        debugPrint('📍 [BUSINESS_HUB] Consolidated location data: $locationData');
      } else {
        // Set empty location as per constraint requirement
        businessHubData['location'] = <String, dynamic>{};
        debugPrint('📍 [BUSINESS_HUB] Setting empty location data');
      }

      // Territory boundaries - still needed for business logic
      if (data.containsKey('territory_boundaries') && data['territory_boundaries'] != null) {
        try {
          businessHubData['territory_boundaries'] = data['territory_boundaries'];
          debugPrint('🗺️ [BUSINESS_HUB] Added territory boundaries for business logic');
        } catch (e) {
          debugPrint('⚠️ [BUSINESS_HUB] Invalid territory boundaries format: $e');
          businessHubData['territory_boundaries'] = <String, dynamic>{};
        }
      }

      debugPrint('💾 [BUSINESS_HUB] Preparing to insert business hub data:');
      debugPrint('   - Data keys: ${businessHubData.keys.join(', ')}');
      debugPrint('   - User ID: ${businessHubData['user_id']}');
      debugPrint('   - BHCODE: ${businessHubData['bhcode']}');
      debugPrint('   - Name: ${businessHubData['name']}');
      debugPrint('   - Municipality: ${businessHubData['municipality']}');
      debugPrint('   - Province: ${businessHubData['province']}');

      debugPrint('🔄 [BUSINESS_HUB] Executing database insert...');
      await _supabase.from('business_hubs').insert(businessHubData);
      debugPrint('✅ [BUSINESS_HUB] Business hub inserted successfully');

    } on PostgrestException catch (e) {
      debugPrint('💥 [BUSINESS_HUB] PostgrestException (Database Error):');
      debugPrint('   - Code: ${e.code}');
      debugPrint('   - Message: ${e.message}');
      debugPrint('   - Details: ${e.details}');
      debugPrint('   - Hint: ${e.hint}');
      debugPrint('   - User ID: $userId');
      debugPrint('   - Input data keys: ${data.keys.join(', ')}');

      String errorMessage;
      if (e.code == '23505') {
        // Unique constraint violation
        if (e.message.contains('business_hubs_bhcode_key')) {
          errorMessage = 'Business Hub code ${data['bhcode'] ?? 'generated'} already exists';
        } else if (e.message.contains('business_hubs_user_id_key')) {
          errorMessage = 'User already has a business hub registered';
        } else {
          errorMessage = 'Duplicate business hub data: ${e.message}';
        }
      } else if (e.code == '23503') {
        // Foreign key constraint violation
        if (e.message.contains('user_id')) {
          errorMessage = 'Invalid user ID for business hub creation';
        } else {
          errorMessage = 'Invalid reference data in business hub: ${e.message}';
        }
      } else if (e.code == '23514') {
        // Check constraint violation
        errorMessage = 'Business hub data validation failed: ${e.message}';
      } else if (e.code == '42703') {
        // Column does not exist
        errorMessage = 'Database schema error - missing column: ${e.message}';
      } else if (e.code == '22P02') {
        // Invalid text representation
        errorMessage = 'Invalid data format in business hub fields: ${e.message}';
      } else {
        errorMessage = 'Database error creating business hub: ${e.message}';
      }

      throw Exception(errorMessage);

    } catch (e, stackTrace) {
      debugPrint('💥 [BUSINESS_HUB] Unexpected Exception creating business hub:');
      debugPrint('   - Type: ${e.runtimeType}');
      debugPrint('   - Message: $e');
      debugPrint('   - User ID: $userId');
      debugPrint('   - Stack trace: $stackTrace');

      // Check for common error patterns
      final errorString = e.toString().toLowerCase();
      String errorMessage;

      if (errorString.contains('json') || errorString.contains('serialize')) {
        errorMessage = 'Territory data format error - please select territory again';
      } else if (errorString.contains('timeout')) {
        errorMessage = 'Database timeout creating business hub - please try again';
      } else if (errorString.contains('connection')) {
        errorMessage = 'Database connection error creating business hub';
      } else if (errorString.contains('constraint')) {
        errorMessage = 'Business hub data validation failed';
      } else {
        errorMessage = 'Failed to create business hub: $e';
      }

      throw Exception(errorMessage);
    }
  }

  // Generate unique BHCODE
  Future<String> _generateBHCode() async {
    try {
      // Get count of existing business hubs for sequence
      final response = await _supabase
          .from('business_hubs')
          .select('id')
          .count();

      final sequence = (response.count + 1).toString().padLeft(6, '0');
      return 'BHCODE$sequence';
    } catch (e) {
      throw Exception('Failed to generate BHCODE: $e');
    }
  }

  // Reset password
  @override
  Future<void> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw Exception(_getAuthErrorMessage(e.message));
    } catch (e) {
      throw Exception('Password reset failed: $e');
    }
  }

  // Sign out
  @override
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }

  // Update user profile
  @override
  Future<UserModel> updateProfile({
    required String userId,
    String? fullName,
    String? phoneNumber,
    String? profileImageUrl,
  }) async {
    try {
      final updates = <String, dynamic>{};
      
      if (fullName != null) updates['full_name'] = fullName;
      if (phoneNumber != null) updates['phone_number'] = phoneNumber;
      if (profileImageUrl != null) updates['profile_image_url'] = profileImageUrl;
      
      updates['updated_at'] = DateTime.now().toIso8601String();

      await _supabase
          .from('users')
          .update(updates)
          .eq('id', userId);

      // Get updated user data
      final userData = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .single();

      return UserModel.fromJson(userData);
    } catch (e) {
      throw Exception('Profile update failed: $e');
    }
  }

  // Change password
  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } on AuthException catch (e) {
      throw Exception(_getAuthErrorMessage(e.message));
    } catch (e) {
      throw Exception('Password change failed: $e');
    }
  }

  // Verify email
  Future<void> verifyEmail() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('No authenticated user');

      // Update email verification status
      await _supabase
          .from('users')
          .update({
            'email_verified_at': DateTime.now().toIso8601String(),
          })
          .eq('id', user.id);
    } catch (e) {
      throw Exception('Email verification failed: $e');
    }
  }

  // Helper method to convert auth error messages to user-friendly messages
  String _getAuthErrorMessage(String message) {
    switch (message.toLowerCase()) {
      case 'invalid login credentials':
        return 'Invalid email or password. Please try again.';
      case 'email not confirmed':
        return 'Please confirm your email address before signing in.';
      case 'too many requests':
        return 'Too many login attempts. Please try again later.';
      case 'user not found':
        return 'No account found with this email address.';
      case 'weak password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'email already registered':
        return 'An account with this email already exists.';
      case 'missing email or phone':
      case 'email or phone required':
        return 'Email is required. Please enter your email address.';
      default:
        // Check if message contains "email or phone" and replace with just "email"
        if (message.toLowerCase().contains('email or phone')) {
          return message.toLowerCase().replaceAll('email or phone', 'email');
        }
        return message;
    }
  }

  // Listen to auth state changes
  @override
  Stream<UserModel?> get authStateChanges {
    return _supabase.auth.onAuthStateChange.asyncMap((data) async {
      if (data.session == null) return null;
      return await getCurrentUser();
    });
  }

  // Helper method to convert UserRole enum to database string
  String _getRoleString(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'admin';
      case UserRole.businessHub:
        return 'business_hub';
      case UserRole.loadingStation:
        return 'loading_station';
      case UserRole.rider:
        return 'rider';
      case UserRole.merchant:
        return 'merchant';
      case UserRole.customer:
        return 'customer';
      case UserRole.shareholder:
        return 'shareholder';
    }
  }
}