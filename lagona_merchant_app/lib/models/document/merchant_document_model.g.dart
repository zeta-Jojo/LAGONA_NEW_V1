// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'merchant_document_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MerchantDocumentModel _$MerchantDocumentModelFromJson(
        Map<String, dynamic> json) =>
    MerchantDocumentModel(
      id: json['id'] as String?,
      merchantId: json['merchant_id'] as String,
      documentType: json['document_type'] as String,
      fileUrl: json['file_url'] as String,
      uploadDate: DateTime.parse(json['upload_date'] as String),
      expiryDate: json['expiry_date'] == null
          ? null
          : DateTime.parse(json['expiry_date'] as String),
      verificationStatus: json['verification_status'] as String? ?? 'pending',
      verifiedBy: json['verified_by'] as String?,
      verifiedAt: json['verified_at'] == null
          ? null
          : DateTime.parse(json['verified_at'] as String),
      rejectionReason: json['rejection_reason'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$MerchantDocumentModelToJson(
        MerchantDocumentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'merchant_id': instance.merchantId,
      'document_type': instance.documentType,
      'file_url': instance.fileUrl,
      'upload_date': instance.uploadDate.toIso8601String(),
      'expiry_date': instance.expiryDate?.toIso8601String(),
      'verification_status': instance.verificationStatus,
      'verified_by': instance.verifiedBy,
      'verified_at': instance.verifiedAt?.toIso8601String(),
      'rejection_reason': instance.rejectionReason,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
