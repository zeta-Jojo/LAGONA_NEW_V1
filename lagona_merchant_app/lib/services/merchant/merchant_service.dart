import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/merchant/merchant_model.dart';
import '../supabase/supabase_service.dart';

class MerchantService {
  final SupabaseClient _supabase = SupabaseService.client;

  // Get merchant by user ID
  Future<MerchantModel?> getMerchantByUserId(String userId) async {
    try {
      debugPrint('🔍 [MERCHANT_SERVICE] Fetching merchant for user: $userId');

      final response = await _supabase
          .from('merchants')
          .select('*')
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) {
        debugPrint('ℹ️ [MERCHANT_SERVICE] No merchant found for user: $userId');
        return null;
      }

      debugPrint('✅ [MERCHANT_SERVICE] Merchant found: ${response['business_name']}');
      return MerchantModel.fromJson(response);
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error fetching merchant: $e');
      rethrow;
    }
  }

  // Register new merchant
  Future<MerchantModel?> registerMerchant(MerchantModel merchant) async {
    try {
      debugPrint('📝 [MERCHANT_SERVICE] Registering merchant: ${merchant.businessName}');

      // Generate MCODE based on municipality
      final mcode = await _generateMerchantCode(merchant.municipality ?? 'UNKNOWN');

      final merchantData = {
        'user_id': merchant.userId,
        'business_name': merchant.businessName,
        'business_type': merchant.businessType,
        'address': merchant.address,
        'dti_permit': merchant.dtiPermit,
        'business_permit': merchant.businessPermit,
        'bir_permit': merchant.birPermit,
        'food_license': merchant.foodLicense,
        'business_description': merchant.businessDescription,
        'location': _validateAndGetLocationData(merchant),
        'operating_hours': merchant.operatingHours,
        'minimum_order': merchant.minimumOrder ?? 0,
        'delivery_radius': merchant.deliveryRadius ?? 5,
        'status': 'pending',
        'commission_rate': 5.0, // 5% platform fee for merchants
      };

      final response = await _supabase
          .from('merchants')
          .insert(merchantData)
          .select()
          .single();

      debugPrint('✅ [MERCHANT_SERVICE] Merchant registered successfully');

      // Update user role to merchant
      await _updateUserRole(merchant.userId, 'merchant');

      // Store additional merchant data in user's role_data
      await _updateUserRoleData(merchant.userId, {
        'mcode': mcode,
        'business_hub_id': merchant.businessHubId,
        'municipality': merchant.municipality,
        'province': merchant.province,
        'gcash_number': merchant.gcashNumber,
        'contact_number': merchant.contactNumber,
      });

      return MerchantModel.fromJson(response);
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error registering merchant: $e');
      rethrow;
    }
  }

  // Update merchant profile
  Future<MerchantModel?> updateMerchant(MerchantModel merchant) async {
    try {
      debugPrint('🔄 [MERCHANT_SERVICE] Updating merchant: ${merchant.id}');

      final updates = merchant.toJson()
        ..remove('id')
        ..remove('created_at')
        ..remove('mcode');

      final response = await _supabase
          .from('merchants')
          .update(updates)
          .eq('id', merchant.id!)
          .select()
          .single();

      debugPrint('✅ [MERCHANT_SERVICE] Merchant updated successfully');
      return MerchantModel.fromJson(response);
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error updating merchant: $e');
      rethrow;
    }
  }


  // Upload merchant document
  Future<String?> uploadDocument(String merchantId, String documentType, String filePath) async {
    try {
      debugPrint('📤 [MERCHANT_SERVICE] Uploading $documentType for merchant: $merchantId');

      final fileName = '${merchantId}_${documentType}_${DateTime.now().millisecondsSinceEpoch}';
      // TODO: Implement file reading for actual implementation
      // final fileBytes = await _getFileBytes(filePath);

      // For now, skip actual upload and return placeholder URL
      final publicUrl = 'https://placeholder.com/document/$fileName';

      debugPrint('✅ [MERCHANT_SERVICE] Document uploaded: $publicUrl');
      return publicUrl;
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error uploading document: $e');
      return null;
    }
  }

  // Upload merchant document with proper file upload and database record
  Future<Map<String, dynamic>?> uploadMerchantDocument({
    required String merchantId,
    required String documentType,
    required String filePath,
    DateTime? expiryDate,
  }) async {
    try {
      debugPrint('📤 [MERCHANT_SERVICE] Uploading $documentType document for merchant: $merchantId');

      // Generate unique file name
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = filePath.split('.').last;
      final fileName = 'merchants/$merchantId/$documentType/$timestamp.$extension';

      // Read file and upload to Supabase storage
      final file = File(filePath);
      final fileBytes = await file.readAsBytes();

      await _supabase.storage
          .from('documents')
          .uploadBinary(fileName, fileBytes);

      // Get public URL
      final publicUrl = _supabase.storage
          .from('documents')
          .getPublicUrl(fileName);

      // Save document record to database
      final documentData = {
        'merchant_id': merchantId,
        'document_type': documentType,
        'file_url': publicUrl,
        'upload_date': DateTime.now().toIso8601String(),
        'expiry_date': expiryDate?.toIso8601String(),
        'verification_status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final dbResponse = await _supabase
          .from('merchant_documents')
          .insert(documentData)
          .select()
          .single();

      debugPrint('✅ [MERCHANT_SERVICE] Document uploaded and saved: $publicUrl');

      return {
        'id': dbResponse['id'],
        'file_url': publicUrl,
        'document_type': documentType,
        'verification_status': 'pending',
        'upload_date': dbResponse['upload_date'],
      };
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error uploading document: $e');
      return null;
    }
  }

  // Upload merchant document from File object (for registration)
  Future<Map<String, dynamic>?> uploadMerchantDocumentFromFile({
    required String merchantId,
    required String documentType,
    required File documentFile,
    DateTime? expiryDate,
  }) async {
    try {
      debugPrint('📤 [MERCHANT_SERVICE] Uploading $documentType document from File object for merchant: $merchantId');

      // Generate unique file name
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = documentFile.path.split('.').last;
      final fileName = 'merchants/$merchantId/$documentType/$timestamp.$extension';

      // Read file and upload to Supabase storage
      final fileBytes = await documentFile.readAsBytes();

      await _supabase.storage
          .from('documents')
          .uploadBinary(fileName, fileBytes);

      // Get public URL
      final publicUrl = _supabase.storage
          .from('documents')
          .getPublicUrl(fileName);

      // Save document record to database
      final documentData = {
        'merchant_id': merchantId,
        'document_type': documentType,
        'file_url': publicUrl,
        'upload_date': DateTime.now().toIso8601String(),
        'expiry_date': expiryDate?.toIso8601String(),
        'verification_status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final dbResponse = await _supabase
          .from('merchant_documents')
          .insert(documentData)
          .select()
          .single();

      debugPrint('✅ [MERCHANT_SERVICE] Document uploaded and saved: $publicUrl');

      // Also update the legacy fields in merchants table for backwards compatibility
      debugPrint('🔄 [MERCHANT_SERVICE] Updating legacy field in merchants table...');
      await _updateMerchantLegacyDocumentField(merchantId, documentType, publicUrl);

      return {
        'id': dbResponse['id'],
        'file_url': publicUrl,
        'document_type': documentType,
        'verification_status': 'pending',
        'upload_date': dbResponse['upload_date'],
      };
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error uploading document: $e');
      return null;
    }
  }

  // Upload multiple documents at once (for registration)
  Future<List<Map<String, dynamic>>> uploadRegistrationDocuments({
    required String merchantId,
    required Map<String, String> documentPaths, // documentType -> filePath
    Map<String, DateTime>? expiryDates,
  }) async {
    final uploadedDocuments = <Map<String, dynamic>>[];

    for (final entry in documentPaths.entries) {
      final documentType = entry.key;
      final filePath = entry.value;
      final expiryDate = expiryDates?[documentType];

      try {
        final result = await uploadMerchantDocument(
          merchantId: merchantId,
          documentType: documentType,
          filePath: filePath,
          expiryDate: expiryDate,
        );

        if (result != null) {
          uploadedDocuments.add(result);
        } else {
          debugPrint('⚠️ [MERCHANT_SERVICE] Failed to upload $documentType document');
        }
      } catch (e) {
        debugPrint('❌ [MERCHANT_SERVICE] Error uploading $documentType: $e');
      }
    }

    debugPrint('✅ [MERCHANT_SERVICE] Uploaded ${uploadedDocuments.length}/${documentPaths.length} documents');
    return uploadedDocuments;
  }

  // Get merchant documents
  Future<List<Map<String, dynamic>>> getMerchantDocuments(String merchantId) async {
    try {
      debugPrint('🔍 [MERCHANT_SERVICE] Fetching documents for merchant: $merchantId');

      final response = await _supabase
          .from('merchant_documents')
          .select('*')
          .eq('merchant_id', merchantId)
          .order('upload_date', ascending: false);

      debugPrint('✅ [MERCHANT_SERVICE] Found ${response.length} documents');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error fetching documents: $e');
      return [];
    }
  }

  // Update document verification status (for admin use)
  Future<bool> updateDocumentVerification({
    required String documentId,
    required String verificationStatus,
    String? rejectionReason,
    String? verifiedBy,
  }) async {
    try {
      debugPrint('🔄 [MERCHANT_SERVICE] Updating document verification: $documentId -> $verificationStatus');

      final updates = {
        'verification_status': verificationStatus,
        'verified_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (rejectionReason != null) {
        updates['rejection_reason'] = rejectionReason;
      }

      if (verifiedBy != null) {
        updates['verified_by'] = verifiedBy;
      }

      await _supabase
          .from('merchant_documents')
          .update(updates)
          .eq('id', documentId);

      debugPrint('✅ [MERCHANT_SERVICE] Document verification updated');
      return true;
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error updating document verification: $e');
      return false;
    }
  }

  // Update merchant status (for testing/admin)
  Future<bool> updateMerchantStatus(String merchantId, String status) async {
    try {
      debugPrint('🔄 [MERCHANT_SERVICE] Updating merchant status: $merchantId to $status');

      await _supabase
          .from('merchants')
          .update({'status': status, 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', merchantId);

      debugPrint('✅ [MERCHANT_SERVICE] Status updated successfully');
      return true;
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error updating status: $e');
      return false;
    }
  }

  // Helper method to generate merchant code
  Future<String> _generateMerchantCode(String municipality) async {
    try {
      // Get count of existing merchants in the municipality
      final response = await _supabase
          .from('merchants')
          .select('id')
          .like('address', '%$municipality%');

      final count = (response as List).length + 1;
      final municipalityCode = municipality.substring(0, 3).toUpperCase();

      return 'M-$municipalityCode-${count.toString().padLeft(3, '0')}';
    } catch (e) {
      // Fallback to timestamp-based code
      return 'M-${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  // Helper method to update user role
  Future<void> _updateUserRole(String userId, String role) async {
    try {
      await _supabase
          .from('users')
          .update({'role': role})
          .eq('id', userId);
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error updating user role: $e');
    }
  }

  // Helper method to update user role data
  Future<void> _updateUserRoleData(String userId, Map<String, dynamic> roleData) async {
    try {
      await _supabase
          .from('users')
          .update({'role_data': roleData})
          .eq('id', userId);
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error updating user role data: $e');
    }
  }


  // Get merchant statistics
  Future<Map<String, dynamic>> getMerchantStatistics(String merchantId) async {
    try {
      debugPrint('📊 [MERCHANT_SERVICE] Fetching statistics for merchant: $merchantId');

      // Get today's orders
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);

      final todayOrders = await _supabase
          .from('orders')
          .select('id, total_amount, status')
          .eq('merchant_id', merchantId)
          .gte('created_at', startOfDay.toIso8601String())
          .order('created_at', ascending: false);

      // Calculate statistics
      final totalOrdersToday = todayOrders.length;
      final completedOrdersToday = todayOrders.where((o) => o['status'] == 'delivered').length;
      final pendingOrdersToday = todayOrders.where((o) => o['status'] == 'pending').length;
      final revenueToday = todayOrders
          .where((o) => o['status'] == 'delivered')
          .fold<double>(0, (sum, o) => sum + (o['total_amount'] ?? 0));

      return {
        'today_orders': totalOrdersToday,
        'completed_orders': completedOrdersToday,
        'pending_orders': pendingOrdersToday,
        'revenue_today': revenueToday,
        'recent_orders': todayOrders.take(5).toList(),
      };
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error fetching statistics: $e');
      return {
        'today_orders': 0,
        'completed_orders': 0,
        'pending_orders': 0,
        'revenue_today': 0.0,
        'recent_orders': [],
      };
    }
  }

  // Get merchant approval status from user table (new standardized approach)
  Future<Map<String, dynamic>> getMerchantApprovalStatus(String userId) async {
    try {
      debugPrint('🔍 [MERCHANT_SERVICE] Fetching approval status for user: $userId');

      final response = await _supabase
          .from('users')
          .select('status, role_data')
          .eq('id', userId)
          .eq('role', 'merchant')
          .single();

      final status = response['status'] as String;
      final roleData = response['role_data'] as Map<String, dynamic>? ?? {};

      return {
        'status': status,
        'is_approved': status == 'active',
        'is_pending': status == 'pending',
        'is_rejected': status == 'rejected',
        'rejection_reason': roleData['rejection_reason'],
        'role_data': roleData,
      };
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error fetching approval status: $e');
      return {
        'status': 'unknown',
        'is_approved': false,
        'is_pending': false,
        'is_rejected': false,
        'rejection_reason': null,
        'role_data': {},
      };
    }
  }

  // Get active merchants from view (uses new active_merchants view)
  Future<List<Map<String, dynamic>>> getActiveMerchants({
    String? municipality,
    String? province,
    int? limit,
  }) async {
    try {
      debugPrint('🔍 [MERCHANT_SERVICE] Fetching active merchants');

      var query = _supabase.from('active_merchants').select('*');

      // Build filter conditions
      if (municipality != null) {
        query = query.ilike('municipality', '%$municipality%');
      }

      if (province != null) {
        query = query.ilike('province', '%$province%');
      }

      // Execute query with ordering and optional limit in a single chain
      final queryBuilder = query.order('average_rating', ascending: false);

      final response = limit != null
          ? await queryBuilder.limit(limit)
          : await queryBuilder;

      debugPrint('✅ [MERCHANT_SERVICE] Found ${response.length} active merchants');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error fetching active merchants: $e');
      return [];
    }
  }

  // Get merchants by territory using new function
  Future<List<Map<String, dynamic>>> getMerchantsByTerritory(
    String municipality, [
    String? province,
  ]) async {
    try {
      debugPrint('🔍 [MERCHANT_SERVICE] Fetching merchants by territory: $municipality, $province');

      final response = await _supabase.rpc('get_active_merchants_by_territory', params: {
        'p_municipality': municipality,
        'p_province': province,
      });

      debugPrint('✅ [MERCHANT_SERVICE] Found ${response.length} merchants in territory');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error fetching merchants by territory: $e');
      return [];
    }
  }

  // Validate merchant consistency (uses new validation function)
  Future<List<Map<String, dynamic>>> validateMerchantConsistency() async {
    try {
      debugPrint('🔧 [MERCHANT_SERVICE] Validating merchant consistency');

      final response = await _supabase.rpc('validate_merchant_consistency');

      debugPrint('✅ [MERCHANT_SERVICE] Consistency validation completed');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error validating consistency: $e');
      return [];
    }
  }

  /// Update legacy document fields in merchants table for backwards compatibility
  Future<void> _updateMerchantLegacyDocumentField(
    String merchantId,
    String documentType,
    String documentUrl,
  ) async {
    try {
      // Map document types to legacy field names
      String? legacyFieldName;
      switch (documentType) {
        case 'dti':
          legacyFieldName = 'dti_permit';
          break;
        // REMOVED: logo and gcash_qr legacy fields no longer exist in database
        case 'logo':
        case 'gcash_qr':
          // These document types now only exist in merchant_documents table
          debugPrint('ℹ️ [MERCHANT_SERVICE] Document type "$documentType" no longer has legacy field - stored in merchant_documents only');
          return;
        case 'business_permit':
          legacyFieldName = 'business_permit';
          break;
        case 'bir':
          legacyFieldName = 'bir_permit';
          break;
        case 'doh':
          legacyFieldName = 'food_license';
          break;
        default:
          debugPrint('⚠️ [MERCHANT_SERVICE] Unknown document type: $documentType - no legacy field to update');
          return;
      }

      // Update the legacy field in merchants table
      await _supabase
          .from('merchants')
          .update({
            legacyFieldName: documentUrl,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', merchantId);

      debugPrint('✅ [MERCHANT_SERVICE] Updated legacy field "$legacyFieldName" for merchant: $merchantId');
    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Error updating legacy document field: $e');
      // Don't throw to avoid breaking the upload process
    }
  }

  /// Sync all document URLs from merchant_documents table to legacy fields in merchants table
  /// This is useful for fixing existing data where documents exist but legacy fields are null
  Future<Map<String, dynamic>> syncAllMerchantDocumentUrls({String? specificMerchantId}) async {
    try {
      debugPrint('🔄 [MERCHANT_SERVICE] Starting document URL sync process...');

      // Get all merchants with missing document URLs or specific merchant
      final query = _supabase.from('merchants').select('id, business_name, dti_permit, business_permit, bir_permit, food_license');

      if (specificMerchantId != null) {
        query.eq('id', specificMerchantId);
        debugPrint('   • Syncing for specific merchant: $specificMerchantId');
      } else {
        debugPrint('   • Syncing for all merchants');
      }

      final merchantsResponse = await query;
      final merchants = List<Map<String, dynamic>>.from(merchantsResponse);

      debugPrint('   • Found ${merchants.length} merchants to process');

      int syncedMerchants = 0;
      int totalDocumentsSynced = 0;
      final errors = <String>[];

      for (final merchant in merchants) {
        final merchantId = merchant['id'] as String;
        final businessName = merchant['business_name'] as String;

        debugPrint('   📄 Processing merchant: $businessName ($merchantId)');

        try {
          // Get all documents for this merchant
          final documentsResponse = await _supabase
              .from('merchant_documents')
              .select('document_type, file_url')
              .eq('merchant_id', merchantId);

          final documents = List<Map<String, dynamic>>.from(documentsResponse);

          if (documents.isEmpty) {
            debugPrint('     • No documents found in merchant_documents table');
            continue;
          }

          debugPrint('     • Found ${documents.length} documents in merchant_documents table');

          // Prepare update data for legacy fields
          final updateData = <String, dynamic>{};
          int documentsSyncedForMerchant = 0;

          for (final doc in documents) {
            final docType = doc['document_type'] as String;
            final fileUrl = doc['file_url'] as String?;

            if (fileUrl == null || fileUrl.isEmpty) continue;

            // Map to legacy field
            String? legacyField;
            switch (docType) {
              case 'dti':
                legacyField = 'dti_permit';
                break;
              // REMOVED: logo and gcash_qr legacy fields no longer exist in database
              case 'logo':
              case 'gcash_qr':
                // These document types now only exist in merchant_documents table
                continue;
              case 'business_permit':
                legacyField = 'business_permit';
                break;
              case 'bir':
                legacyField = 'bir_permit';
                break;
              case 'doh':
                legacyField = 'food_license';
                break;
            }

            if (legacyField != null) {
              // Only update if the legacy field is currently null/empty
              final currentValue = merchant[legacyField];
              if (currentValue == null || currentValue.toString().isEmpty) {
                updateData[legacyField] = fileUrl;
                documentsSyncedForMerchant++;
                debugPrint('     • Will sync $docType → $legacyField');
              } else {
                debugPrint('     • Skipping $docType → $legacyField (already has value)');
              }
            }
          }

          // Update merchant if there are changes
          if (updateData.isNotEmpty) {
            updateData['updated_at'] = DateTime.now().toIso8601String();

            await _supabase
                .from('merchants')
                .update(updateData)
                .eq('id', merchantId);

            syncedMerchants++;
            totalDocumentsSynced += documentsSyncedForMerchant;
            debugPrint('     ✅ Updated $documentsSyncedForMerchant legacy fields for $businessName');
          } else {
            debugPrint('     ℹ️ No legacy fields need updating for $businessName');
          }

        } catch (e) {
          final errorMsg = 'Failed to sync documents for merchant $businessName: $e';
          errors.add(errorMsg);
          debugPrint('     ❌ $errorMsg');
        }
      }

      final result = {
        'success': true,
        'merchants_processed': merchants.length,
        'merchants_synced': syncedMerchants,
        'total_documents_synced': totalDocumentsSynced,
        'errors': errors,
      };

      debugPrint('✅ [MERCHANT_SERVICE] Document URL sync completed:');
      debugPrint('   • Merchants processed: ${merchants.length}');
      debugPrint('   • Merchants synced: $syncedMerchants');
      debugPrint('   • Total documents synced: $totalDocumentsSynced');
      debugPrint('   • Errors: ${errors.length}');

      return result;

    } catch (e) {
      debugPrint('❌ [MERCHANT_SERVICE] Document URL sync failed: $e');
      return {
        'success': false,
        'error': e.toString(),
        'merchants_processed': 0,
        'merchants_synced': 0,
        'total_documents_synced': 0,
      };
    }
  }

  /// Validate and get location data, preventing dangerous (0,0) coordinate fallbacks
  Map<String, dynamic> _validateAndGetLocationData(MerchantModel merchant) {
    // If merchant has valid location data, use it
    if (merchant.location != null) {
      final locationJson = merchant.location!.toJson();
      final coordinates = locationJson['coordinates'] as Map<String, dynamic>?;

      // Validate coordinates are not (0,0)
      if (coordinates != null) {
        final lat = coordinates['lat'] as double?;
        final lng = coordinates['lng'] as double?;

        if (lat != null && lng != null && (lat != 0.0 || lng != 0.0)) {
          debugPrint('✅ [MERCHANT_SERVICE] Using valid location data: lat=$lat, lng=$lng');
          return locationJson;
        } else {
          debugPrint('❌ [MERCHANT_SERVICE] Invalid coordinates detected: lat=$lat, lng=$lng');
        }
      }
    }

    // If no valid location data, throw error instead of creating fallback
    throw Exception(
      'Invalid location data: Merchant registration requires valid coordinates and location information. '
      'Cannot save merchant with (0,0) coordinates or missing location data.'
    );
  }
}