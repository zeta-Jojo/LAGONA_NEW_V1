import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/user/user_model.dart';
import '../../core/exceptions/auth_exceptions.dart';
import '../supabase/supabase_service.dart';
import '../merchant/merchant_service.dart';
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
    try {
      final session = _supabase.auth.currentSession;

      if (session == null) {
        return null;
      }

      // Check if session is expired (Supabase v2 timing issue)
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final expiresAt = session.expiresAt ?? 0;
      final isExpired = expiresAt <= now;

      if (isExpired) {
        // Wait for token refresh event (Supabase v2 pattern)
        final completer = Completer<UserModel?>();
        late StreamSubscription subscription;

        // Set up a timeout to avoid infinite waiting
        Timer(const Duration(seconds: 5), () {
          if (!completer.isCompleted) {
            subscription.cancel();
            completer.complete(null);
          }
        });

        subscription = _supabase.auth.onAuthStateChange.listen((data) {
          if (data.event == AuthChangeEvent.tokenRefreshed && data.session != null) {
            subscription.cancel();
            if (!completer.isCompleted) {
              // Recursively call getCurrentUser with refreshed session
              getCurrentUser(retryCount: retryCount, maxRetries: maxRetries).then(completer.complete).catchError(completer.completeError);
            }
          } else if (data.event == AuthChangeEvent.signedOut) {
            subscription.cancel();
            if (!completer.isCompleted) {
              completer.complete(null);
            }
          }
        });

        return await completer.future;
      }

      final response = await _supabase
          .from('users')
          .select()
          .eq('id', session.user.id)
          .maybeSingle();

      if (response == null) {
        // Retry logic for timing issues during registration
        if (retryCount < maxRetries) {
          debugPrint('🔄 [AUTH_SERVICE] User data not found, retrying... (${retryCount + 1}/$maxRetries)');
          await Future.delayed(const Duration(seconds: 1));
          return await getCurrentUser(retryCount: retryCount + 1, maxRetries: maxRetries);
        }

        // Ghost session detected: auth session exists but user data is missing
        debugPrint('👻 [AUTH_SERVICE] Ghost session detected - valid auth session but no user data');
        debugPrint('   • Session User ID: ${session.user.id}');
        debugPrint('   • Session Email: ${session.user.email}');
        debugPrint('   • Auto-clearing invalid session...');

        // Clear the invalid session automatically
        await signOut();

        // Throw specific exception for ghost session
        throw UserDataMissingException(
          'Your account data is no longer available. Please sign in again.',
          session.user.id,
        );
      }

      final userModel = UserModel.fromJson(response);

      return userModel;
    } catch (e) {
      throw Exception('Failed to get current user: $e');
    }
  }

  // Sign in with email and password
  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Sign in failed - no user returned');
      }

      // Get user data from database with merchant role check
      final userData = await _supabase
          .from('users')
          .select()
          .eq('id', response.user!.id)
          .eq('role', 'merchant')
          .single();

      final userModel = UserModel.fromJson(userData);

      return userModel;
    } on AuthException catch (e) {
      // This is a credential error - throw specific exception
      throw AuthCredentialException(_getAuthErrorMessage(e.message));
    } catch (e) {
      throw Exception('Sign in failed: $e');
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
    File? dtiDocument,
    File? businessLogo,
    File? gcashQrCode,
    File? businessPermitFile, // Business permit document file
    File? birDocument, // BIR Registration certificate
    File? dohSanitaryDocument, // DOH Sanitary permit
  }) async {
    User? createdAuthUser;
    String? createdUserId;

    try {
      debugPrint('🚀 [AUTH_SERVICE] Starting sign up process for: $email');

      // Step 1: Create auth user with display name
      debugPrint('📝 [AUTH_SERVICE] Step 1: Creating auth user...');
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName, // Set display name in auth user metadata
        },
      );

      if (response.user == null) {
        throw Exception('Failed to create auth user account');
      }

      createdAuthUser = response.user;
      createdUserId = response.user!.id;
      debugPrint('✅ [AUTH_SERVICE] Step 1 completed: Auth user created with ID: $createdUserId');

      // Step 2: Create user profile in public.users
      debugPrint('📝 [AUTH_SERVICE] Step 2: Creating user profile...');
      final userData = {
        'id': createdUserId,
        'email': email,
        'full_name': fullName,
        'phone_number': phoneNumber,
        'role': _getRoleString(role),
        'status': 'pending',
        'role_data': businessData,
        'created_at': DateTime.now().toIso8601String(),
      };

      await _supabase.from('users').insert(userData);
      debugPrint('✅ [AUTH_SERVICE] Step 2 completed: User profile created');

      // Step 3: Create role-specific entries
      if (role == UserRole.businessHub && businessData != null) {
        debugPrint('📝 [AUTH_SERVICE] Step 3: Creating business hub entry...');
        await _createBusinessHub(createdUserId, businessData);
        debugPrint('✅ [AUTH_SERVICE] Step 3 completed: Business hub entry created');
      }

      if (role == UserRole.merchant && businessData != null) {
        debugPrint('📝 [AUTH_SERVICE] Step 3: Creating merchant entry...');
        await _createMerchant(
          createdUserId,
          businessData,
          dtiDocument: dtiDocument,
          businessLogo: businessLogo,
          gcashQrCode: gcashQrCode,
          businessPermitFile: businessPermitFile,
          birDocument: birDocument,
          dohSanitaryDocument: dohSanitaryDocument,
        );
        debugPrint('✅ [AUTH_SERVICE] Step 3 completed: Merchant entry created');
      }

      debugPrint('🎉 [AUTH_SERVICE] Sign up completed successfully for: $email');
      return UserModel.fromJson(userData);

    } on AuthException catch (e) {
      debugPrint('❌ [AUTH_SERVICE] Auth exception during sign up: ${e.message}');
      // Auth exceptions typically happen at step 1, so no cleanup needed
      throw Exception(_getAuthErrorMessage(e.message));
    } catch (e) {
      debugPrint('💥 [AUTH_SERVICE] Unexpected error during sign up: $e');
      debugPrint('🧹 [AUTH_SERVICE] Attempting cleanup of partial registration...');

      // Enhanced error handling with rollback
      await _cleanupFailedRegistration(createdAuthUser, createdUserId, role);

      throw Exception('Sign up failed: $e');
    }
  }

  /// Clean up partial registration data when sign up fails
  Future<void> _cleanupFailedRegistration(User? authUser, String? userId, UserRole role) async {
    if (userId == null) {
      debugPrint('🧹 [AUTH_SERVICE] No user ID to clean up');
      return;
    }

    try {
      debugPrint('🧹 [AUTH_SERVICE] Starting cleanup for user ID: $userId');

      // Step 1: Remove role-specific entries
      if (role == UserRole.merchant) {
        try {
          await _supabase.from('merchants').delete().eq('user_id', userId);
          debugPrint('🧹 [AUTH_SERVICE] Cleaned up merchant entry');
        } catch (e) {
          debugPrint('⚠️ [AUTH_SERVICE] Failed to clean up merchant entry: $e');
        }
      }

      if (role == UserRole.businessHub) {
        try {
          await _supabase.from('business_hubs').delete().eq('user_id', userId);
          debugPrint('🧹 [AUTH_SERVICE] Cleaned up business hub entry');
        } catch (e) {
          debugPrint('⚠️ [AUTH_SERVICE] Failed to clean up business hub entry: $e');
        }
      }

      // Step 2: Remove user profile from public.users
      try {
        await _supabase.from('users').delete().eq('id', userId);
        debugPrint('🧹 [AUTH_SERVICE] Cleaned up user profile');
      } catch (e) {
        debugPrint('⚠️ [AUTH_SERVICE] Failed to clean up user profile: $e');
      }

      // Step 3: Remove auth user (most important to prevent ghost sessions)
      if (authUser != null) {
        try {
          // Note: This requires admin privileges in production
          await _supabase.auth.admin.deleteUser(userId);
          debugPrint('🧹 [AUTH_SERVICE] Cleaned up auth user - ghost session prevented');
        } catch (e) {
          debugPrint('⚠️ [AUTH_SERVICE] Failed to clean up auth user: $e');
          debugPrint('👻 [AUTH_SERVICE] WARNING: Ghost session may remain for user: $userId');

          // Alternative: Sign out the user to clear local session
          try {
            await _supabase.auth.signOut();
            debugPrint('🧹 [AUTH_SERVICE] Signed out to clear local session');
          } catch (signOutError) {
            debugPrint('⚠️ [AUTH_SERVICE] Failed to sign out: $signOutError');
          }
        }
      }

      debugPrint('✅ [AUTH_SERVICE] Cleanup completed for failed registration');
    } catch (e) {
      debugPrint('💥 [AUTH_SERVICE] Critical error during cleanup: $e');
      debugPrint('🚨 [AUTH_SERVICE] Manual cleanup may be required for user: $userId');
    }
  }

  // Create business hub entry
  Future<void> _createBusinessHub(String userId, Map<String, dynamic> data) async {
    try {
      // Use provided BHCODE from territory data, or generate if not available
      String bhcode;
      if (data.containsKey('bhcode') && data['bhcode'] != null) {
        bhcode = data['bhcode'] as String;
      } else {
        bhcode = await _generateBHCode();
      }

      // Build unified location data for business hub
      final locationData = _buildUnifiedLocationData(data);

      final businessHubData = {
        'user_id': userId,
        'bhcode': bhcode,
        'name': data['name'],
        'municipality': data['municipality'],
        'province': data['province'],
        'manager_name': data['manager_name'],
        'territory_name': data['territory_name'] ?? '${data['municipality']} Territory',
        'commission_rate': 50.00, // 50% default rate (stored as decimal)
        'total_revenue': 0.00,
        'current_balance': 0.00, // No initial balance for self-registration
        'initial_balance': 0.00, // No initial balance for self-registration
        'uses_system_commission_rate': true,
        'created_by': userId, // Self-registration: user creates their own hub
        'last_modified_by': userId, // Self-registration: initial creator
        'location': locationData, // Unified location data
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      await _supabase.from('business_hubs').insert(businessHubData);
    } catch (e) {
      throw Exception('Failed to create business hub: $e');
    }
  }

  // Create merchant entry with Business Hub relationship
  Future<String> _createMerchant(
    String userId,
    Map<String, dynamic> data, {
    File? dtiDocument,
    File? businessLogo,
    File? gcashQrCode,
    File? businessPermitFile,
    File? birDocument,
    File? dohSanitaryDocument,
  }) async {
    debugPrint('🏪 [AUTH_SERVICE] _createMerchant() called');
    debugPrint('   • User ID: $userId');
    debugPrint('   • Business Data Keys: ${data.keys.join(', ')}');
    debugPrint('   • BHCODE: ${data['bhcode']}');
    debugPrint('   • Municipality: ${data['municipality']}');
    debugPrint('   • Province: ${data['province']}');

    // ✅ Enhanced debug logging for operating hours received
    debugPrint('🕐 [AUTH_SERVICE] === Operating Hours Received Check ===');
    debugPrint('🕐 [AUTH_SERVICE] Operating hours data received from Provider:');
    debugPrint('   • Contains operating_hours key: ${data.containsKey('operating_hours')}');
    debugPrint('   • Operating hours value: ${data['operating_hours']}');
    debugPrint('   • Operating hours type: ${data['operating_hours'].runtimeType}');
    debugPrint('   • Operating hours is null: ${data['operating_hours'] == null}');
    if (data['operating_hours'] != null && data['operating_hours'] is Map) {
      final hours = data['operating_hours'] as Map;
      debugPrint('   • Operating hours keys: ${hours.keys.join(', ')}');
      debugPrint('   • Sample day (monday): ${hours['monday']}');
    }
    debugPrint('🕐 [AUTH_SERVICE] === End Operating Hours Check ===');

    try {
      debugPrint('🔍 [AUTH_SERVICE] Step 1: Finding business hub...');

      // Find and validate the business hub to establish relationship
      String? businessHubId;

      if (data.containsKey('bhcode') && data['bhcode'] != null) {
        debugPrint('   • Searching by BHCODE: ${data['bhcode']}');
        // First try to find by BHCODE
        businessHubId = await _findBusinessHubByCode(data['bhcode'] as String);
        debugPrint('   • BHCODE search result: $businessHubId');
      } else if (data.containsKey('municipality') && data.containsKey('province')) {
        debugPrint('   • Searching by location: ${data['municipality']}, ${data['province']}');
        // Fallback: find active business hub by municipality and province
        businessHubId = await _findActiveBusinessHub(
          data['municipality'] as String,
          data['province'] as String
        );
        debugPrint('   • Location search result: $businessHubId');
      }

      if (businessHubId == null) {
        debugPrint('❌ [AUTH_SERVICE] No business hub found!');
        debugPrint('   • BHCODE provided: ${data['bhcode']}');
        debugPrint('   • Location: ${data['municipality']}, ${data['province']}');
        throw Exception(
          'No active Business Hub found for ${data['municipality']}, ${data['province']}. '
          'Please contact admin to set up a Business Hub in your area before registering.'
        );
      }

      debugPrint('✅ [AUTH_SERVICE] Step 1 completed: Business hub found');
      debugPrint('   • Business Hub ID: $businessHubId');

      debugPrint('🏷️ [AUTH_SERVICE] Step 2: Generating merchant code...');
      // Generate unique MCODE for merchant using database function
      final mcode = await _generateMerchantCode(businessHubId);
      debugPrint('✅ [AUTH_SERVICE] Step 2 completed: MCODE generated');
      debugPrint('   • MCODE: $mcode');

      debugPrint('📍 [AUTH_SERVICE] Step 3: Building location data...');
      // Use existing validated location data if available, otherwise build from legacy fields
      Map<String, dynamic> locationData;
      if (data.containsKey('location') && data['location'] != null) {
        // Use validated LocationData that was already created in registration screen
        locationData = data['location'] as Map<String, dynamic>;
        debugPrint('   • Using pre-validated LocationData from registration screen');
        final coords = locationData['coordinates'] as Map<String, dynamic>?;
        if (coords != null) {
          debugPrint('   • Coordinates: ${coords['lat']}, ${coords['lng']}');
        }
        debugPrint('   • Plus Code: ${locationData['plus_code']}');
      } else {
        // Fallback: Build from legacy fields (only for backward compatibility)
        debugPrint('   • No validated LocationData found, building from legacy fields');
        locationData = _buildUnifiedLocationData(data);
      }
      debugPrint('✅ [AUTH_SERVICE] Step 3 completed: Location data ready');
      debugPrint('   • Location display: ${locationData['display']}');

      debugPrint('📄 [AUTH_SERVICE] Step 4: Preparing merchant data...');

      // Extract formatted address for database trigger validation
      String? formattedAddress;
      if (data.containsKey('formatted_address') && data['formatted_address'] != null) {
        formattedAddress = data['formatted_address'] as String;
      } else if (data.containsKey('hierarchical_address') && data['hierarchical_address'] != null) {
        formattedAddress = data['hierarchical_address'] as String;
      } else if (locationData.containsKey('display') && locationData['display'] != null) {
        formattedAddress = locationData['display'] as String;
      } else {
        // Fallback: construct from municipality and province
        formattedAddress = '${data['municipality']}, ${data['province']}, Philippines';
      }

      debugPrint('   • Formatted address: $formattedAddress');
      debugPrint('   • Location source: ${data['location_source'] ?? 'geocoded'}');

      // Create merchant data structure
      final merchantData = {
        'user_id': userId,
        'mcode': mcode,
        'business_hub_id': businessHubId, // Link to Business Hub
        'business_name': data['name'],
        'business_type': data['restaurant_type'] ?? 'Restaurant',
        'address': data['hierarchical_address'] ?? '${data['municipality']}, ${data['province']}',
        'business_description': data['business_description'],
        'municipality': data['municipality'],
        'province': data['province'],
        'bhcode': data['bhcode'], // Store BHCODE for quick reference
        'commission_rate': 5.00, // 5% platform fee for merchants
        'total_orders': 0,
        'total_revenue': 0.00,
        'delivery_radius': data['territory_boundaries']?['radiusKm'] ?? 5, // From territory selection
        'minimum_order': 0,
        'preparation_time': 30, // Default 30 minutes
        'contact_number': data['phone_number'],
        'gcash_number': data['gcash_number'], // Add GCash number
        'status': 'pending', // Will be approved by admin
        'is_open': false,
        'accepting_orders': false,
        'average_rating': 0,
        'rating_count': 0,
        'operating_hours': data['operating_hours'], // Use operating hours from user input
        'location': locationData, // Unified location data (contains all location info)
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      debugPrint('✅ [AUTH_SERVICE] Step 4 completed: Merchant data prepared');
      debugPrint('   • Business name: ${merchantData['business_name']}');
      debugPrint('   • MCODE: ${merchantData['mcode']}');
      debugPrint('   • Business Hub ID: ${merchantData['business_hub_id']}');

      debugPrint('💾 [AUTH_SERVICE] Step 5: Inserting merchant into database...');

      // Basic validation before database insert
      if (merchantData['address'] == null || (merchantData['address'] as String).isEmpty) {
        throw Exception('Missing address - required for database insert');
      }

      // ✅ Validate operating hours
      if (merchantData['operating_hours'] == null) {
        debugPrint('⚠️ [AUTH_SERVICE] WARNING: Operating hours is null - this should not happen!');
        debugPrint('   • This indicates the operating hours were lost in the data flow');
        debugPrint('   • Check merchant_provider.dart businessData mapping');
        throw Exception('Missing operating hours - required for merchant registration');
      } else {
        final operatingHours = merchantData['operating_hours'] as Map<String, dynamic>;
        debugPrint('✅ [AUTH_SERVICE] Operating hours validation passed');
        debugPrint('   • Operating hours keys: ${operatingHours.keys.join(', ')}');

        // Validate at least one day is open
        bool hasOpenDay = operatingHours.values.any((day) {
          if (day is Map<String, dynamic>) {
            return day['is_closed'] == false;
          }
          return false;
        });

        if (!hasOpenDay) {
          debugPrint('⚠️ [AUTH_SERVICE] WARNING: All days are closed - unusual business hours');
        }
      }

      debugPrint('   • Pre-insert validation passed');
      debugPrint('   • Address: ${merchantData['address']}');
      debugPrint('   • Location data: ${merchantData['location'] != null ? "Present" : "Missing"}');

      final merchantResponse = await _supabase
          .from('merchants')
          .insert(merchantData)
          .select('id')
          .single();

      debugPrint('✅ [AUTH_SERVICE] Step 5 completed: Merchant inserted successfully');
      final merchantId = merchantResponse['id'] as String;
      debugPrint('   • Merchant ID: $merchantId');

      // Upload documents if provided
      debugPrint('📎 [AUTH_SERVICE] Step 6: Checking for documents...');

      final merchantService = MerchantService();
      var documentsUploaded = 0;

      // Check for DTI document
      if (dtiDocument != null) {
        try {
          debugPrint('   • DTI document provided, uploading...');
          final result = await merchantService.uploadMerchantDocumentFromFile(
            merchantId: merchantId,
            documentType: 'dti',
            documentFile: dtiDocument,
          );
          if (result != null) {
            documentsUploaded++;
            debugPrint('   • ✅ DTI document uploaded successfully');
          } else {
            debugPrint('   • ⚠️ DTI document upload failed');
          }
        } catch (e) {
          debugPrint('   • ❌ DTI document upload error: $e');
        }
      } else {
        debugPrint('   • No DTI document provided');
      }

      // Check for business logo
      if (businessLogo != null) {
        try {
          debugPrint('   • Business logo provided, uploading...');
          final result = await merchantService.uploadMerchantDocumentFromFile(
            merchantId: merchantId,
            documentType: 'logo',
            documentFile: businessLogo,
          );
          if (result != null) {
            documentsUploaded++;
            debugPrint('   • ✅ Business logo uploaded successfully');
          } else {
            debugPrint('   • ⚠️ Business logo upload failed');
          }
        } catch (e) {
          debugPrint('   • ❌ Business logo upload error: $e');
        }
      } else {
        debugPrint('   • No business logo provided');
      }

      // Check for GCash QR code
      if (gcashQrCode != null) {
        try {
          debugPrint('   • GCash QR code provided, uploading...');
          final result = await merchantService.uploadMerchantDocumentFromFile(
            merchantId: merchantId,
            documentType: 'gcash_qr',
            documentFile: gcashQrCode,
          );
          if (result != null) {
            documentsUploaded++;
            debugPrint('   • ✅ GCash QR code uploaded successfully');
          } else {
            debugPrint('   • ⚠️ GCash QR code upload failed');
          }
        } catch (e) {
          debugPrint('   • ❌ GCash QR code upload error: $e');
        }
      } else {
        debugPrint('   • No GCash QR code provided');
      }

      // Check for business permit
      if (businessPermitFile != null) {
        try {
          debugPrint('   • Business permit provided, uploading...');
          final result = await merchantService.uploadMerchantDocumentFromFile(
            merchantId: merchantId,
            documentType: 'business_permit',
            documentFile: businessPermitFile,
          );
          if (result != null) {
            documentsUploaded++;
            debugPrint('   • ✅ Business permit uploaded successfully');
          } else {
            debugPrint('   • ⚠️ Business permit upload failed');
          }
        } catch (e) {
          debugPrint('   • ❌ Business permit upload error: $e');
        }
      } else {
        debugPrint('   • No business permit provided');
      }

      // Check for BIR document
      if (birDocument != null) {
        try {
          debugPrint('   • BIR document provided, uploading...');
          final result = await merchantService.uploadMerchantDocumentFromFile(
            merchantId: merchantId,
            documentType: 'bir',
            documentFile: birDocument,
          );
          if (result != null) {
            documentsUploaded++;
            debugPrint('   • ✅ BIR document uploaded successfully');
          } else {
            debugPrint('   • ⚠️ BIR document upload failed');
          }
        } catch (e) {
          debugPrint('   • ❌ BIR document upload error: $e');
        }
      } else {
        debugPrint('   • No BIR document provided');
      }

      // Check for DOH sanitary document
      if (dohSanitaryDocument != null) {
        try {
          debugPrint('   • DOH sanitary document provided, uploading...');
          final result = await merchantService.uploadMerchantDocumentFromFile(
            merchantId: merchantId,
            documentType: 'doh',
            documentFile: dohSanitaryDocument,
          );
          if (result != null) {
            documentsUploaded++;
            debugPrint('   • ✅ DOH sanitary document uploaded successfully');
          } else {
            debugPrint('   • ⚠️ DOH sanitary document upload failed');
          }
        } catch (e) {
          debugPrint('   • ❌ DOH sanitary document upload error: $e');
        }
      } else {
        debugPrint('   • No DOH sanitary document provided');
      }

      if (documentsUploaded > 0) {
        debugPrint('✅ [AUTH_SERVICE] Step 6 completed: $documentsUploaded documents uploaded successfully');
      } else {
        debugPrint('ℹ️ [AUTH_SERVICE] Step 6 completed: No documents uploaded');
      }

      debugPrint('🎉 [AUTH_SERVICE] Merchant creation completed successfully!');
      debugPrint('   • Final Merchant ID: $merchantId');
      return merchantId;
    } catch (e, stackTrace) {
      debugPrint('💥 [AUTH_SERVICE] _createMerchant() failed with exception:');
      debugPrint('   • Error: ${e.toString()}');
      debugPrint('   • Type: ${e.runtimeType}');
      debugPrint('   • Stack trace: $stackTrace');
      throw Exception('Failed to create merchant: $e');
    }
  }


  // Build unified location data structure for JSONB field
  Map<String, dynamic> _buildUnifiedLocationData(Map<String, dynamic> data) {
    final coordinates = data['coordinates'] as Map<String, dynamic>?;
    final territoryBoundaries = data['territory_boundaries'] as Map<String, dynamic>?;

    // Build display address with priority order for best accuracy
    String displayAddress = '';
    String? plusCode = data['plus_code'] as String?;

    // Priority 1: Use formatted_address from Google Maps/geocoding if available
    if (data.containsKey('formatted_address') && data['formatted_address'] != null && (data['formatted_address'] as String).isNotEmpty) {
      displayAddress = data['formatted_address'] as String;
      debugPrint('   • Using formatted_address: $displayAddress');
    }
    // Priority 2: Use hierarchical_address from territory selection
    else if (data.containsKey('hierarchical_address') && data['hierarchical_address'] != null && (data['hierarchical_address'] as String).isNotEmpty) {
      displayAddress = data['hierarchical_address'] as String;
      debugPrint('   • Using hierarchical_address: $displayAddress');
    }
    // Priority 3: Check if there's an 'address' field in the data
    else if (data.containsKey('address') && data['address'] != null && (data['address'] as String).isNotEmpty) {
      displayAddress = data['address'] as String;
      debugPrint('   • Using address field: $displayAddress');
    }
    // Priority 4: Fallback to municipality, province construction
    else {
      displayAddress = '${data['municipality']}, ${data['province']}, Philippines';
      debugPrint('   • Using fallback address: $displayAddress');
    }

    // Validate and normalize coordinates
    final validCoordinates = coordinates != null &&
        coordinates.containsKey('lat') &&
        coordinates.containsKey('lng') &&
        coordinates['lat'] is num &&
        coordinates['lng'] is num;

    Map<String, dynamic> finalCoordinates;
    if (validCoordinates) {
      // Ensure coordinates are proper doubles
      final lat = (coordinates['lat'] as num).toDouble();
      final lng = (coordinates['lng'] as num).toDouble();

      // Validate coordinate ranges
      if (lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180) {
        finalCoordinates = {'lat': lat, 'lng': lng};

        // Generate Plus Code if missing and coordinates are valid
        if ((plusCode == null || plusCode.isEmpty) && lat != 0.0 && lng != 0.0) {
          plusCode = _generatePlusCodeFromCoordinates(lat, lng, data['municipality'] as String?);
          debugPrint('   • Generated Plus Code: $plusCode');
        }
      } else {
        debugPrint('   • ⚠️ Warning: Coordinates out of valid range, using fallback');
        finalCoordinates = {'lat': 0.0, 'lng': 0.0};
      }
    } else {
      debugPrint('❌ [AUTH_SERVICE] CRITICAL: Invalid or missing coordinates in location data');
      debugPrint('   • This should not happen if LocationData validation was done properly');
      debugPrint('   • Raw coordinates data: $coordinates');
      throw Exception(
        'Invalid location coordinates provided to _buildUnifiedLocationData(). '
        'Location validation must be done before calling AuthService._createMerchant().'
      );
    }

    // Validate Plus Code format if provided
    if (plusCode != null && plusCode.isNotEmpty) {
      final isValidPlusCode = RegExp(r'^[23456789CFGHJMPQRVWX]{4,8}\+[23456789CFGHJMPQRVWX]{2,3}').hasMatch(plusCode);
      if (!isValidPlusCode) {
        debugPrint('   • ⚠️ Warning: Invalid Plus Code format: $plusCode, clearing it');
        plusCode = '';
      }
    }

    // Enhanced display address with Plus Code integration for better geocoding
    if (plusCode != null && plusCode.isNotEmpty && !displayAddress.contains(plusCode)) {
      // If we have a valid plus code, enhance the display address
      final municipality = data['municipality'] as String? ?? '';
      final province = data['province'] as String? ?? '';
      if (municipality.isNotEmpty && province.isNotEmpty) {
        displayAddress = '$plusCode $municipality, $province, Philippines';
        debugPrint('   • Enhanced display with Plus Code: $displayAddress');
      }
    }

    return {
      'display': displayAddress,
      'plus_code': plusCode ?? '',
      'coordinates': finalCoordinates,
      'accuracy_meters': (data['location_accuracy_meters'] as num?)?.toDouble() ?? 10.0,
      'source': data['location_source'] ?? 'geocoded',
      'validation_status': data['location_validation_status'] ?? 'valid', // Default to valid if location selected
      'administrative': {
        'region': data['region'] ?? '',
        'province': data['province'] ?? '',
        'municipality': data['municipality'] ?? '',
        'barangay': data['barangay'] ?? '',
        'zone': data['zone'] ?? '',
        'district': data['district'] ?? '',
      },
      'territory': {
        'radius_km': (territoryBoundaries?['radiusKm'] as num?)?.toDouble() ?? (data['delivery_radius'] as num?)?.toDouble() ?? 5.0,
        'is_within_bounds': data['is_within_territory_bounds'] ?? true,
        'distance_from_center': (data['distance_from_hub_center'] as num?)?.toDouble() ?? 0.0,
        'boundaries': territoryBoundaries ?? {},
        'selected_at': data['location_selected_at'] ?? DateTime.now().toIso8601String(),
      },
    };
  }

  // Generate a Plus Code from coordinates using a simplified algorithm
  String _generatePlusCodeFromCoordinates(double lat, double lng, String? municipality) {
    try {
      // Simplified Plus Code generation (basic implementation)
      // This creates a 6-character Plus Code (4+2 format) which is sufficient for city-level precision

      // Plus Codes use base-20 encoding with specific characters
      const codeAlphabet = '23456789CFGHJMPQRVWX';

      // Adjust coordinates to positive values for encoding
      final adjustedLat = lat + 90.0;  // Range: 0 to 180
      final adjustedLng = lng + 180.0; // Range: 0 to 360

      // Encode to base-20 (simplified version)
      final latCode = _encodeToBase20(adjustedLat, 90.0, codeAlphabet);
      final lngCode = _encodeToBase20(adjustedLng, 180.0, codeAlphabet);

      // Create 4+2 format Plus Code
      final plusCode = '${latCode.substring(0, 2)}${lngCode.substring(0, 2)}+${latCode.substring(2, 3)}${lngCode.substring(2, 3)}';

      // Add locality if provided for better readability
      if (municipality != null && municipality.isNotEmpty) {
        return '$plusCode $municipality, Philippines';
      }

      return '$plusCode Philippines';
    } catch (e) {
      debugPrint('   • ⚠️ Error generating Plus Code: $e');
      return '';
    }
  }

  // Helper function to encode coordinates to base-20
  String _encodeToBase20(double value, double scale, String alphabet) {
    try {
      // Normalize value to 0-1 range, then scale up for precision
      final normalized = value / (scale * 2.0);
      final scaled = (normalized * 8000000).floor(); // Precision scaling

      // Convert to base-20
      String result = '';
      int remaining = scaled;
      for (int i = 0; i < 4; i++) {
        result = alphabet[remaining % 20] + result;
        remaining ~/= 20;
      }

      return result.length >= 3 ? result.substring(0, 3) : result.padLeft(3, alphabet[0]);
    } catch (e) {
      debugPrint('   • ⚠️ Error in base-20 encoding: $e');
      return 'QQQ'; // Fallback
    }
  }

  // Real-time territory validation for merchant registration
  Future<Map<String, dynamic>> validateMerchantTerritory({
    required String businessHubId,
    required Map<String, double> merchantCoordinates,
    required int deliveryRadius,
  }) async {
    try {
      // Call database function to validate territory
      final response = await _supabase.rpc('validate_merchant_territory', params: {
        'p_business_hub_id': businessHubId,
        'p_merchant_coordinates': merchantCoordinates,
        'p_delivery_radius': deliveryRadius,
      });

      final isValid = response as bool? ?? false;

      // Get additional territory information
      final hubInfo = await _supabase
          .from('business_hubs')
          .select('territory_boundaries, name, municipality, province')
          .eq('id', businessHubId)
          .maybeSingle();

      if (hubInfo == null) {
        return {
          'isValid': false,
          'message': 'Business Hub not found',
          'errorType': 'hub_not_found',
        };
      }

      // Get merchant density information
      final densityResponse = await _supabase.rpc('get_merchant_density_by_hub', params: {
        'p_business_hub_id': businessHubId,
      });

      final densityData = densityResponse is List && densityResponse.isNotEmpty
          ? densityResponse.first
          : {};

      final currentDensity = densityData['merchant_density_per_km2']?.toDouble() ?? 0.0;
      final maxDensity = 10.0; // Maximum 10 merchants per km²

      if (!isValid) {
        return {
          'isValid': false,
          'message': 'Restaurant location is outside ${hubInfo['name']} territory boundaries. '
              'Please select a location within ${hubInfo['municipality']}, ${hubInfo['province']}.',
          'errorType': 'outside_territory',
          'hubInfo': hubInfo,
        };
      }

      if (currentDensity >= maxDensity) {
        return {
          'isValid': false,
          'message': 'Territory has reached maximum merchant density (${currentDensity.toStringAsFixed(1)}/km²). '
              'Please contact admin to expand territory or choose a different area.',
          'errorType': 'density_exceeded',
          'currentDensity': currentDensity,
          'maxDensity': maxDensity,
        };
      }

      return {
        'isValid': true,
        'message': 'Location is valid and within territory boundaries',
        'hubInfo': hubInfo,
        'densityInfo': {
          'current': currentDensity,
          'max': maxDensity,
          'available': maxDensity - currentDensity,
        },
      };
    } catch (e) {
      return {
        'isValid': false,
        'message': 'Territory validation failed: $e',
        'errorType': 'validation_error',
      };
    }
  }

  // Validate merchant location data format (for real-time validation)
  Map<String, dynamic> validateLocationData({
    required Map<String, double>? coordinates,
    String? formattedAddress,
    String? plusCode,
    String? locationSource,
  }) {
    final errors = <String>[];

    // Validate coordinates
    if (coordinates == null ||
        !coordinates.containsKey('lat') ||
        !coordinates.containsKey('lng')) {
      errors.add('Valid coordinates (latitude and longitude) are required');
    } else {
      final lat = coordinates['lat']!;
      final lng = coordinates['lng']!;

      // Basic coordinate range validation
      if (lat < -90 || lat > 90) {
        errors.add('Invalid latitude: must be between -90 and 90');
      }
      if (lng < -180 || lng > 180) {
        errors.add('Invalid longitude: must be between -180 and 180');
      }

      // Philippines coordinate range validation
      if (lat < 4.0 || lat > 21.0 || lng < 116.0 || lng > 127.0) {
        errors.add('Coordinates appear to be outside the Philippines');
      }
    }

    // Validate formatted address for geocoded locations
    if (locationSource == 'geocoded' && (formattedAddress == null || formattedAddress.trim().isEmpty)) {
      errors.add('Formatted address is required for geocoded locations');
    }

    // Validate Plus Code format if provided
    if (plusCode != null && plusCode.isNotEmpty) {
      final plusCodePattern = RegExp(r'^[23456789CFGHJMPQRVWX]{4}\+[23456789CFGHJMPQRVWX]{2,3}');
      if (!plusCodePattern.hasMatch(plusCode)) {
        errors.add('Invalid Plus Code format');
      }
    }

    return {
      'isValid': errors.isEmpty,
      'errors': errors,
      'message': errors.isEmpty
          ? 'Location data is valid'
          : 'Location validation failed: ${errors.join(', ')}',
    };
  }

  // Check merchant density for a specific business hub
  Future<Map<String, dynamic>> checkMerchantDensity(String businessHubId) async {
    try {
      final response = await _supabase.rpc('get_merchant_density_by_hub', params: {
        'p_business_hub_id': businessHubId,
      });

      if (response == null || (response is List && response.isEmpty)) {
        return {
          'success': false,
          'message': 'Unable to retrieve density information',
        };
      }

      final data = response is List ? response.first : response;
      final currentDensity = data['merchant_density_per_km2']?.toDouble() ?? 0.0;
      final activeMerchants = data['active_merchants'] ?? 0;
      final pendingMerchants = data['pending_merchants'] ?? 0;
      final territoryRadius = data['territory_radius_km']?.toDouble() ?? 0.0;

      const maxDensity = 10.0;
      final availableSlots = maxDensity - currentDensity;
      final canAcceptNew = currentDensity < maxDensity;

      return {
        'success': true,
        'canAcceptNew': canAcceptNew,
        'currentDensity': currentDensity,
        'maxDensity': maxDensity,
        'availableSlots': availableSlots > 0 ? availableSlots : 0,
        'activeMerchants': activeMerchants,
        'pendingMerchants': pendingMerchants,
        'territoryRadius': territoryRadius,
        'message': canAcceptNew
            ? 'Territory can accept new merchants (${availableSlots.toStringAsFixed(1)} slots available)'
            : 'Territory has reached maximum merchant capacity',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to check merchant density: $e',
      };
    }
  }

  // Generate unique MCODE using database function
  Future<String> _generateMerchantCode(String businessHubId) async {
    try {
      // Call the database function to generate proper merchant code
      final response = await _supabase
          .rpc('generate_merchant_code', params: {
            'business_hub_id': businessHubId,
          });

      if (response == null || response.isEmpty) {
        throw Exception('Database function returned empty merchant code');
      }

      return response as String;
    } catch (e) {
      throw Exception('Failed to generate merchant code: $e');
    }
  }

  // Find business hub by BHCODE and validate it's active
  Future<String?> _findBusinessHubByCode(String bhcode) async {
    debugPrint('🔍 [AUTH_SERVICE] _findBusinessHubByCode() called with: $bhcode');

    try {
      // Step 1: Query business hub by BHCODE
      final response = await _supabase
          .from('business_hubs')
          .select('id, user_id, name, municipality, province')
          .eq('bhcode', bhcode)
          .maybeSingle();

      debugPrint('   • Business hub query result: ${response != null ? "Found" : "Not found"}');

      if (response == null) {
        debugPrint('   • No business hub found for BHCODE: $bhcode');
        return null; // Return null instead of throwing exception to allow fallback
      }

      debugPrint('   • Found business hub: ${response['name']} in ${response['municipality']}, ${response['province']}');
      debugPrint('   • Business hub ID: ${response['id']}');
      debugPrint('   • Associated user ID: ${response['user_id']}');

      // Step 2: Verify the Business Hub user is active with enhanced error handling
      try {
        final userResponse = await _supabase
            .from('users')
            .select('status, role, email, full_name')
            .eq('id', response['user_id'])
            .maybeSingle();

        debugPrint('   • User query result: ${userResponse != null ? "Found" : "Not found"}');

        if (userResponse == null) {
          debugPrint('   • ❌ Business hub user not found for hub: ${response['name']}');
          debugPrint('   • ❌ User ID ${response['user_id']} does not exist in users table');
          debugPrint('   • 🔧 Potential fix: Check if user exists or create missing user record');
          return null; // Return null instead of throwing exception
        }

        debugPrint('   • User details: ${userResponse['full_name']} (${userResponse['email']})');
        debugPrint('   • User status: ${userResponse['status']}, role: ${userResponse['role']}');

        // Enhanced validation with specific error messages
        if (userResponse['status'] != 'active') {
          debugPrint('   • ❌ Business hub user is not active: ${userResponse['status']}');
          debugPrint('   • 🔧 User needs to be activated by admin');
          return null; // Return null to allow fallback instead of throwing exception
        }

        if (userResponse['role'] != 'business_hub') {
          debugPrint('   • ❌ Invalid user role: ${userResponse['role']} (expected: business_hub)');
          debugPrint('   • 🔧 User role needs to be updated to business_hub');
          return null; // Return null instead of throwing exception
        }

        debugPrint('✅ [AUTH_SERVICE] Valid business hub found: ${response['id']}');
        debugPrint('   • All validations passed for BHCODE: $bhcode');
        return response['id'] as String;

      } catch (userQueryError) {
        debugPrint('   • ⚠️ User validation query failed (possibly RLS issue):');
        debugPrint('     Error: ${userQueryError.toString()}');
        debugPrint('   • 🔧 This might be an RLS policy issue - check if policies allow business hub validation');

        // Try alternative approach using active_business_hubs view
        debugPrint('   • 🔄 Attempting validation via active_business_hubs view...');
        try {
          final activeHubResponse = await _supabase
              .from('active_business_hubs')
              .select('id, user_status')
              .eq('bhcode', bhcode)
              .maybeSingle();

          if (activeHubResponse != null && activeHubResponse['user_status'] == 'active') {
            debugPrint('   • ✅ Validated via active_business_hubs view: ${activeHubResponse['id']}');
            return activeHubResponse['id'] as String;
          } else {
            debugPrint('   • ❌ Business hub not found in active_business_hubs view or user not active');
            return null;
          }
        } catch (viewError) {
          debugPrint('   • ❌ Alternative validation via view also failed: ${viewError.toString()}');
          return null;
        }
      }
    } catch (e, stackTrace) {
      debugPrint('💥 [AUTH_SERVICE] _findBusinessHubByCode() failed with exception:');
      debugPrint('   • Error type: ${e.runtimeType}');
      debugPrint('   • Error message: ${e.toString()}');
      debugPrint('   • BHCODE: $bhcode');
      debugPrint('   • Stack trace: $stackTrace');
      debugPrint('   • 🔧 Check database connectivity and RLS policies');
      return null; // Return null for any database errors to allow fallback
    }
  }

  // Find active business hub by municipality and province using database function
  Future<String?> _findActiveBusinessHub(String municipality, String province) async {
    debugPrint('🏢 [AUTH_SERVICE] _findActiveBusinessHub() called');
    debugPrint('   • Municipality: $municipality');
    debugPrint('   • Province: $province');

    // Method 1: Try database function first (most reliable)
    try {
      debugPrint('   • 🔄 Method 1: Calling database function get_active_business_hub');
      final response = await _supabase
          .rpc('get_active_business_hub', params: {
            'p_municipality': municipality,
            'p_province': province,
          });

      debugPrint('   • Database function response: ${response != null ? "Found" : "Null"}');

      if (response != null && response.isNotEmpty) {
        // The function returns a list, get the first (and should be only) result
        final hubData = response is List ? response.first : response;
        final hubId = hubData['id'] as String;
        debugPrint('✅ [AUTH_SERVICE] Active business hub found via database function: $hubId');
        return hubId;
      } else {
        debugPrint('   • No active business hub found via database function');
      }
    } catch (e) {
      debugPrint('⚠️ [AUTH_SERVICE] Database function failed:');
      debugPrint('   • Function error: ${e.toString()}');
    }

    // Method 2: Try active_business_hubs view (reliable, bypasses RLS)
    try {
      debugPrint('   • 🔄 Method 2: Querying active_business_hubs view');
      final viewResponse = await _supabase
          .from('active_business_hubs')
          .select('id, user_status, name')
          .eq('municipality', municipality)
          .eq('province', province)
          .eq('user_status', 'active');

      debugPrint('   • View query result: Found ${viewResponse.length} active business hubs');

      if (viewResponse.isNotEmpty) {
        final hubId = viewResponse.first['id'] as String;
        final hubName = viewResponse.first['name'] as String;
        debugPrint('✅ [AUTH_SERVICE] Active business hub found via view: $hubId ($hubName)');
        return hubId;
      } else {
        debugPrint('   • No active business hub found in view');
      }
    } catch (viewError) {
      debugPrint('⚠️ [AUTH_SERVICE] View query failed:');
      debugPrint('   • View error: ${viewError.toString()}');
    }

    // Method 3: Direct table query fallback (may be affected by RLS)
    try {
      debugPrint('   • 🔄 Method 3: Fallback to direct table queries');

      // First get business hubs in the municipality and province
      final hubResponse = await _supabase
          .from('business_hubs')
          .select('id, user_id, name')
          .eq('municipality', municipality)
          .eq('province', province);

      debugPrint('   • Direct query: Found ${hubResponse.length} business hubs in location');

      // Check each hub to see if its user is active
      for (final hub in hubResponse) {
        debugPrint('     - Checking hub: ${hub['name']} (${hub['id']})');

        try {
          final userResponse = await _supabase
              .from('users')
              .select('status, role')
              .eq('id', hub['user_id'])
              .eq('status', 'active')
              .eq('role', 'business_hub')
              .maybeSingle();

          if (userResponse != null) {
            debugPrint('✅ [AUTH_SERVICE] Active business hub found via direct query: ${hub['id']}');
            return hub['id'] as String;
          } else {
            debugPrint('     - Hub user not active or wrong role');
          }
        } catch (userQueryError) {
          debugPrint('     - User query failed for hub ${hub['name']}: ${userQueryError.toString()}');
          continue; // Try next hub
        }
      }

      debugPrint('❌ [AUTH_SERVICE] No active business hub found via direct queries');
    } catch (fallbackError) {
      debugPrint('💥 [AUTH_SERVICE] Direct query fallback also failed: $fallbackError');
    }

    // Method 4: Final attempt using business hub lookup by name pattern
    try {
      debugPrint('   • 🔄 Method 4: Final attempt - fuzzy matching by location');
      final fuzzyResponse = await _supabase
          .from('active_business_hubs')
          .select('id, name, municipality, province, user_status')
          .ilike('municipality', '%$municipality%')
          .ilike('province', '%$province%')
          .eq('user_status', 'active');

      if (fuzzyResponse.isNotEmpty) {
        final hubId = fuzzyResponse.first['id'] as String;
        final hubName = fuzzyResponse.first['name'] as String;
        debugPrint('✅ [AUTH_SERVICE] Active business hub found via fuzzy matching: $hubId ($hubName)');
        debugPrint('   • Matched: ${fuzzyResponse.first['municipality']}, ${fuzzyResponse.first['province']}');
        return hubId;
      }
    } catch (fuzzyError) {
      debugPrint('⚠️ [AUTH_SERVICE] Fuzzy matching failed: ${fuzzyError.toString()}');
    }

    debugPrint('❌ [AUTH_SERVICE] All methods failed - no active business hub found');
    debugPrint('   • Searched location: $municipality, $province');
    debugPrint('   • 🔧 Suggestion: Check if business hub exists and user is active');
    return null; // No active business hub found after all attempts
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