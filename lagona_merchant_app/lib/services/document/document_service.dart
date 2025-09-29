import 'dart:io';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/document/merchant_document_model.dart';
import '../../models/enums/document_type.dart';
import '../supabase/supabase_service.dart';

part 'document_service.g.dart';

@riverpod
DocumentService documentService(Ref ref) {
  return DocumentService(ref.watch(supabaseServiceProvider));
}

class DocumentService {
  final SupabaseClient _client;
  final ImagePicker _picker = ImagePicker();

  DocumentService(this._client);

  /// Upload document from camera or gallery
  Future<MerchantDocumentModel> uploadDocument({
    required String merchantId,
    required DocumentType documentType,
    required ImageSource source,
    DateTime? expiryDate,
  }) async {
    try {
      // Pick image
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image == null) {
        throw Exception('No image selected');
      }

      // Validate file size (max 10MB as per constants)
      final File file = File(image.path);
      final int fileSizeInBytes = await file.length();
      const int maxSizeInBytes = 10 * 1024 * 1024; // 10MB

      if (fileSizeInBytes > maxSizeInBytes) {
        throw Exception('File size must be less than 10MB');
      }

      // Generate unique filename
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String fileName = '${merchantId}_${documentType.dbValue}_$timestamp.jpg';
      final String storagePath = 'merchant_documents/$merchantId/$fileName';

      // Upload to Supabase Storage
      await _client.storage
          .from('documents')
          .upload(storagePath, file);

      // Get public URL
      final String publicUrl = _client.storage
          .from('documents')
          .getPublicUrl(storagePath);

      // Save document record to database
      final now = DateTime.now();
      final Map<String, dynamic> documentData = {
        'merchant_id': merchantId,
        'document_type': documentType.dbValue,
        'file_url': publicUrl,
        'upload_date': now.toIso8601String(),
        'expiry_date': expiryDate?.toIso8601String(),
        'verification_status': 'pending',
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };

      final response = await _client
          .from('merchant_documents')
          .insert(documentData)
          .select()
          .single();

      return MerchantDocumentModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to upload document: ${e.toString()}');
    }
  }

  /// Get all documents for a merchant
  Future<List<MerchantDocumentModel>> getDocuments(String merchantId) async {
    try {
      final response = await _client
          .from('merchant_documents')
          .select()
          .eq('merchant_id', merchantId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((doc) => MerchantDocumentModel.fromJson(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch documents: ${e.toString()}');
    }
  }

  /// Get specific document by type
  Future<MerchantDocumentModel?> getDocumentByType(
    String merchantId,
    DocumentType documentType,
  ) async {
    try {
      final response = await _client
          .from('merchant_documents')
          .select()
          .eq('merchant_id', merchantId)
          .eq('document_type', documentType.dbValue)
          .maybeSingle();

      if (response == null) return null;
      return MerchantDocumentModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch document: ${e.toString()}');
    }
  }

  /// Delete a document
  Future<void> deleteDocument(String documentId) async {
    try {
      await _client
          .from('merchant_documents')
          .delete()
          .eq('id', documentId);
    } catch (e) {
      throw Exception('Failed to delete document: ${e.toString()}');
    }
  }

  /// Update document expiry date
  Future<MerchantDocumentModel> updateDocument({
    required String documentId,
    DateTime? expiryDate,
    String? verificationStatus,
  }) async {
    try {
      final Map<String, dynamic> updateData = {
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (expiryDate != null) {
        updateData['expiry_date'] = expiryDate.toIso8601String();
      }

      if (verificationStatus != null) {
        updateData['verification_status'] = verificationStatus;
      }

      final response = await _client
          .from('merchant_documents')
          .update(updateData)
          .eq('id', documentId)
          .select()
          .single();

      return MerchantDocumentModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update document: ${e.toString()}');
    }
  }

  /// Check if all required documents are uploaded and verified
  Future<Map<String, dynamic>> getDocumentStatus(String merchantId) async {
    final documents = await getDocuments(merchantId);

    final Map<DocumentType, MerchantDocumentModel?> docMap = {};
    for (final doc in documents) {
      docMap[doc.documentTypeEnum] = doc;
    }

    final requiredTypes = DocumentType.values.where((type) => type.isRequired);

    bool allUploaded = true;
    bool allVerified = true;
    int uploadedCount = 0;
    int verifiedCount = 0;

    for (final type in requiredTypes) {
      final doc = docMap[type];
      if (doc == null) {
        allUploaded = false;
      } else {
        uploadedCount++;
        if (doc.isVerified) {
          verifiedCount++;
        } else {
          allVerified = false;
        }
      }
    }

    return {
      'all_uploaded': allUploaded,
      'all_verified': allVerified,
      'uploaded_count': uploadedCount,
      'verified_count': verifiedCount,
      'total_required': requiredTypes.length,
      'documents': docMap,
    };
  }
}