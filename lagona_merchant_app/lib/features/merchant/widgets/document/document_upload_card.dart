import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../models/enums/document_type.dart';
import '../../../../models/document/merchant_document_model.dart';
import '../../../../providers/document/document_provider.dart';

class DocumentUploadCard extends ConsumerWidget {
  final String merchantId;
  final DocumentType documentType;
  final MerchantDocumentModel? existingDocument;

  const DocumentUploadCard({
    super.key,
    required this.merchantId,
    required this.documentType,
    this.existingDocument,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uploadState = ref.watch(documentUploadNotifierProvider);

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: AppTheme.lagonaPureWhite,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: _getStatusColor(),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lagonaDeepBlack.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  _getDocumentIcon(),
                  color: _getStatusColor(),
                  size: 24.w,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        documentType.displayName,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lagonaDeepBlack,
                        ),
                      ),
                      if (documentType.isRequired)
                        Text(
                          'Required',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppTheme.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
                _buildStatusBadge(),
              ],
            ),

            SizedBox(height: 12.h),

            // Description
            Text(
              documentType.description,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppTheme.neutral600,
                height: 1.3,
              ),
            ),

            SizedBox(height: 16.h),

            // Document Preview or Upload Area
            if (existingDocument != null)
              _buildDocumentPreview(context, ref)
            else
              _buildUploadArea(context, ref, uploadState),

            // Upload Progress
            if (uploadState.isUploading && uploadState.progress != null)
              Column(
                children: [
                  SizedBox(height: 12.h),
                  LinearProgressIndicator(
                    value: uploadState.progress,
                    backgroundColor: AppTheme.neutral200,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.lagonaPrimaryOrange,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Uploading... ${(uploadState.progress! * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppTheme.neutral600,
                    ),
                  ),
                ],
              ),

            // Error Message
            if (uploadState.error != null)
              Column(
                children: [
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: AppTheme.error,
                          size: 16.w,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            uploadState.error!,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppTheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentPreview(BuildContext context, WidgetRef ref) {
    return Container(
      height: 120.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppTheme.neutral300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Stack(
          children: [
            CachedNetworkImage(
              imageUrl: existingDocument!.fileUrl,
              width: double.infinity,
              height: 120.h,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: AppTheme.neutral100,
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.lagonaPrimaryOrange,
                    ),
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: AppTheme.neutral100,
                child: Center(
                  child: Icon(
                    Icons.image_not_supported,
                    color: AppTheme.neutral500,
                    size: 32.w,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8.w,
              right: 8.w,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => _showImagePreview(context),
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lagonaDeepBlack.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Icon(
                        Icons.zoom_in,
                        color: AppTheme.lagonaPureWhite,
                        size: 16.w,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: () => _showReplaceDialog(context, ref),
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Icon(
                        Icons.edit,
                        color: AppTheme.lagonaPureWhite,
                        size: 16.w,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (existingDocument!.isExpired)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  color: AppTheme.error.withValues(alpha: 0.9),
                  child: Center(
                    child: Text(
                      'EXPIRED',
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: AppTheme.lagonaPureWhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadArea(BuildContext context, WidgetRef ref, DocumentUploadState uploadState) {
    return GestureDetector(
      onTap: uploadState.isUploading ? null : () => _showUploadDialog(context, ref),
      child: Container(
        height: 120.h,
        decoration: BoxDecoration(
          color: AppTheme.neutral50,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: AppTheme.neutral300,
            style: BorderStyle.solid,
          ),
        ),
        child: Center(
          child: uploadState.isUploading
              ? CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.lagonaPrimaryOrange,
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_upload_outlined,
                      color: AppTheme.neutral500,
                      size: 32.w,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Tap to upload document',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppTheme.neutral600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Camera or Gallery',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppTheme.neutral500,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    if (existingDocument == null) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: AppTheme.neutral200,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          'Not Uploaded',
          style: TextStyle(
            fontSize: 10.sp,
            color: AppTheme.neutral700,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    Color badgeColor;
    String badgeText;

    if (existingDocument!.isVerified) {
      badgeColor = AppTheme.success;
      badgeText = 'Verified';
    } else if (existingDocument!.isRejected) {
      badgeColor = AppTheme.error;
      badgeText = 'Rejected';
    } else {
      badgeColor = AppTheme.warning;
      badgeText = 'Pending';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        badgeText,
        style: TextStyle(
          fontSize: 10.sp,
          color: badgeColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getStatusColor() {
    if (existingDocument == null) {
      return documentType.isRequired ? AppTheme.error : AppTheme.neutral300;
    }

    if (existingDocument!.isVerified) return AppTheme.success;
    if (existingDocument!.isRejected) return AppTheme.error;
    return AppTheme.warning;
  }

  IconData _getDocumentIcon() {
    switch (documentType) {
      case DocumentType.dti:
        return Icons.business;
      case DocumentType.businessPermit:
        return Icons.location_city;
      case DocumentType.dohSanitary:
        return Icons.health_and_safety;
      case DocumentType.birRegistration:
        return Icons.account_balance;
      case DocumentType.businessLogo:
        return Icons.image;
      case DocumentType.gcashQr:
        return Icons.qr_code;
    }
  }

  void _showUploadDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lagonaPureWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Upload ${documentType.displayName}',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.lagonaDeepBlack,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            _buildUploadOption(
              context,
              ref,
              Icons.camera_alt,
              'Take Photo',
              'Use your camera to capture the document',
              ImageSource.camera,
            ),
            SizedBox(height: 16.h),
            _buildUploadOption(
              context,
              ref,
              Icons.photo_library,
              'Choose from Gallery',
              'Select an existing photo from your gallery',
              ImageSource.gallery,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadOption(
    BuildContext context,
    WidgetRef ref,
    IconData icon,
    String title,
    String subtitle,
    ImageSource source,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        _uploadDocument(ref, source);
      },
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.neutral300),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                icon,
                color: AppTheme.lagonaPrimaryOrange,
                size: 24.w,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lagonaDeepBlack,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppTheme.neutral600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: AppTheme.neutral500,
              size: 16.w,
            ),
          ],
        ),
      ),
    );
  }

  void _showReplaceDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Replace Document'),
        content: Text('Do you want to replace the existing ${documentType.displayName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showUploadDialog(context, ref);
            },
            child: const Text('Replace'),
          ),
        ],
      ),
    );
  }

  void _showImagePreview(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: CachedNetworkImage(
            imageUrl: existingDocument!.fileUrl,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  void _uploadDocument(WidgetRef ref, ImageSource source) {
    ref.read(documentUploadNotifierProvider.notifier).uploadDocument(
          merchantId: merchantId,
          documentType: documentType,
          source: source,
        );
  }
}