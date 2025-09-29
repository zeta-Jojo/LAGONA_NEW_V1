import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/enums/document_type.dart';
import '../../../providers/document/document_provider.dart';
import '../../../providers/merchant/merchant_provider.dart';
import '../../../shared/widgets/widgets.dart';
import '../widgets/document/document_upload_card.dart';

class DocumentScreen extends ConsumerStatefulWidget {
  const DocumentScreen({super.key});

  @override
  ConsumerState<DocumentScreen> createState() => _DocumentScreenState();
}

class _DocumentScreenState extends ConsumerState<DocumentScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDocuments();
    });
  }

  void _loadDocuments() {
    final merchantState = ref.read(merchantNotifierProvider);
    if (merchantState.merchant?.id != null) {
      ref.read(documentNotifierProvider.notifier)
          .loadDocuments(merchantState.merchant!.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final documentState = ref.watch(documentNotifierProvider);
    final merchantState = ref.watch(merchantNotifierProvider);

    if (merchantState.merchant?.id == null) {
      return Scaffold(
        backgroundColor: AppTheme.neutral50,
        appBar: AppBar(
          title: const Text('Documents'),
          backgroundColor: AppTheme.lagonaPureWhite,
          foregroundColor: AppTheme.lagonaDeepBlack,
          elevation: 0,
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64.w,
                color: AppTheme.error,
              ),
              SizedBox(height: 16.h),
              Text(
                'Merchant profile not found',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lagonaDeepBlack,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Please complete your registration first',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppTheme.neutral600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.neutral50,
      appBar: AppBar(
        title: const Text('Document Management'),
        backgroundColor: AppTheme.lagonaPureWhite,
        foregroundColor: AppTheme.lagonaDeepBlack,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _loadDocuments,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: documentState.isLoading
          ? const Center(child: LagonaLoading())
          : RefreshIndicator(
              onRefresh: () async => _loadDocuments(),
              color: AppTheme.lagonaPrimaryOrange,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status Overview Card
                    _buildStatusOverview(documentState),
                    SizedBox(height: 24.h),

                    // Required Documents Section
                    _buildSectionHeader('Required Documents'),
                    SizedBox(height: 12.h),
                    ...DocumentType.values
                        .where((type) => type.isRequired)
                        .map((type) => DocumentUploadCard(
                              merchantId: merchantState.merchant!.id!,
                              documentType: type,
                              existingDocument: _getExistingDocument(
                                documentState,
                                type,
                              ),
                            )),

                    SizedBox(height: 24.h),

                    // Optional Documents Section
                    _buildSectionHeader('Optional Documents'),
                    SizedBox(height: 12.h),
                    ...DocumentType.values
                        .where((type) => !type.isRequired)
                        .map((type) => DocumentUploadCard(
                              merchantId: merchantState.merchant!.id!,
                              documentType: type,
                              existingDocument: _getExistingDocument(
                                documentState,
                                type,
                              ),
                            )),

                    // Error Message
                    if (documentState.error != null)
                      Container(
                        margin: EdgeInsets.only(top: 16.h),
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: AppTheme.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: AppTheme.error,
                              size: 20.w,
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                documentState.error!,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: AppTheme.error,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => ref
                                  .read(documentNotifierProvider.notifier)
                                  .clearError(),
                              icon: Icon(
                                Icons.close,
                                color: AppTheme.error,
                                size: 18.w,
                              ),
                            ),
                          ],
                        ),
                      ),

                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatusOverview(DocumentState state) {
    final status = state.status;
    if (status == null) return const SizedBox.shrink();

    final totalRequired = status['total_required'] as int;
    final uploadedCount = status['uploaded_count'] as int;
    final verifiedCount = status['verified_count'] as int;
    final allUploaded = status['all_uploaded'] as bool;
    final allVerified = status['all_verified'] as bool;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: allVerified
            ? LinearGradient(
                colors: [AppTheme.success.withValues(alpha: 0.1), AppTheme.success.withValues(alpha: 0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : allUploaded
                ? LinearGradient(
                    colors: [AppTheme.warning.withValues(alpha: 0.1), AppTheme.warning.withValues(alpha: 0.05)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: [AppTheme.error.withValues(alpha: 0.1), AppTheme.error.withValues(alpha: 0.05)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: allVerified
              ? AppTheme.success.withValues(alpha: 0.3)
              : allUploaded
                  ? AppTheme.warning.withValues(alpha: 0.3)
                  : AppTheme.error.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: allVerified
                      ? AppTheme.success.withValues(alpha: 0.2)
                      : allUploaded
                          ? AppTheme.warning.withValues(alpha: 0.2)
                          : AppTheme.error.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  allVerified
                      ? Icons.verified
                      : allUploaded
                          ? Icons.pending
                          : Icons.warning,
                  color: allVerified
                      ? AppTheme.success
                      : allUploaded
                          ? AppTheme.warning
                          : AppTheme.error,
                  size: 24.w,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      allVerified
                          ? 'All Documents Verified'
                          : allUploaded
                              ? 'Documents Under Review'
                              : 'Documents Required',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.lagonaDeepBlack,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      allVerified
                          ? 'Your merchant account is fully verified'
                          : allUploaded
                              ? 'Please wait for admin verification'
                              : 'Upload all required documents to continue',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppTheme.neutral600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _buildStatusMetric(
                  'Uploaded',
                  '$uploadedCount/$totalRequired',
                  uploadedCount == totalRequired ? AppTheme.success : AppTheme.neutral600,
                ),
              ),
              Container(
                width: 1,
                height: 32.h,
                color: AppTheme.neutral300,
              ),
              Expanded(
                child: _buildStatusMetric(
                  'Verified',
                  '$verifiedCount/$totalRequired',
                  verifiedCount == totalRequired ? AppTheme.success : AppTheme.neutral600,
                ),
              ),
              Container(
                width: 1,
                height: 32.h,
                color: AppTheme.neutral300,
              ),
              Expanded(
                child: _buildStatusMetric(
                  'Progress',
                  '${((uploadedCount / totalRequired) * 100).toInt()}%',
                  uploadedCount == totalRequired ? AppTheme.success : AppTheme.lagonaPrimaryOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusMetric(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: AppTheme.neutral600,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
        color: AppTheme.lagonaDeepBlack,
      ),
    );
  }

  dynamic _getExistingDocument(DocumentState state, DocumentType type) {
    if (state.status == null) return null;
    final documents = state.status!['documents'] as Map<DocumentType, dynamic>?;
    return documents?[type];
  }
}