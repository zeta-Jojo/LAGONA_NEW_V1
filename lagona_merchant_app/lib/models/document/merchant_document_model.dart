import 'package:json_annotation/json_annotation.dart';
import '../enums/document_type.dart';

part 'merchant_document_model.g.dart';

@JsonSerializable(explicitToJson: true)
class MerchantDocumentModel {
  final String? id;
  @JsonKey(name: 'merchant_id')
  final String merchantId;
  @JsonKey(name: 'document_type')
  final String documentType;
  @JsonKey(name: 'file_url')
  final String fileUrl;
  @JsonKey(name: 'upload_date')
  final DateTime uploadDate;
  @JsonKey(name: 'expiry_date')
  final DateTime? expiryDate;
  @JsonKey(name: 'verification_status')
  final String verificationStatus;
  @JsonKey(name: 'verified_by')
  final String? verifiedBy;
  @JsonKey(name: 'verified_at')
  final DateTime? verifiedAt;
  @JsonKey(name: 'rejection_reason')
  final String? rejectionReason;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  MerchantDocumentModel({
    this.id,
    required this.merchantId,
    required this.documentType,
    required this.fileUrl,
    required this.uploadDate,
    this.expiryDate,
    this.verificationStatus = 'pending',
    this.verifiedBy,
    this.verifiedAt,
    this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MerchantDocumentModel.fromJson(Map<String, dynamic> json) =>
      _$MerchantDocumentModelFromJson(json);

  Map<String, dynamic> toJson() => _$MerchantDocumentModelToJson(this);

  DocumentType get documentTypeEnum => DocumentType.fromDbValue(documentType);

  bool get isVerified => verificationStatus == 'approved';
  bool get isPending => verificationStatus == 'pending';
  bool get isRejected => verificationStatus == 'rejected';

  bool get isExpired {
    if (expiryDate == null) return false;
    return DateTime.now().isAfter(expiryDate!);
  }

  MerchantDocumentModel copyWith({
    String? id,
    String? merchantId,
    String? documentType,
    String? fileUrl,
    DateTime? uploadDate,
    DateTime? expiryDate,
    String? verificationStatus,
    String? verifiedBy,
    DateTime? verifiedAt,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MerchantDocumentModel(
      id: id ?? this.id,
      merchantId: merchantId ?? this.merchantId,
      documentType: documentType ?? this.documentType,
      fileUrl: fileUrl ?? this.fileUrl,
      uploadDate: uploadDate ?? this.uploadDate,
      expiryDate: expiryDate ?? this.expiryDate,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}