import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/document/merchant_document_model.dart';
import '../../models/enums/document_type.dart';
import '../../services/document/document_service.dart';

part 'document_provider.g.dart';

// Document State Classes
class DocumentState {
  final List<MerchantDocumentModel> documents;
  final Map<String, dynamic>? status;
  final bool isLoading;
  final String? error;

  DocumentState({
    this.documents = const [],
    this.status,
    this.isLoading = false,
    this.error,
  });

  DocumentState copyWith({
    List<MerchantDocumentModel>? documents,
    Map<String, dynamic>? status,
    bool? isLoading,
    String? error,
  }) {
    return DocumentState(
      documents: documents ?? this.documents,
      status: status ?? this.status,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class DocumentUploadState {
  final bool isUploading;
  final double? progress;
  final String? error;

  DocumentUploadState({
    this.isUploading = false,
    this.progress,
    this.error,
  });

  DocumentUploadState copyWith({
    bool? isUploading,
    double? progress,
    String? error,
  }) {
    return DocumentUploadState(
      isUploading: isUploading ?? this.isUploading,
      progress: progress ?? this.progress,
      error: error ?? this.error,
    );
  }
}

// Main Document Provider
@riverpod
class DocumentNotifier extends _$DocumentNotifier {
  late final DocumentService _documentService;

  @override
  DocumentState build() {
    _documentService = ref.watch(documentServiceProvider);
    return DocumentState();
  }

  /// Load documents for a merchant
  Future<void> loadDocuments(String merchantId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final documents = await _documentService.getDocuments(merchantId);
      final status = await _documentService.getDocumentStatus(merchantId);

      state = state.copyWith(
        documents: documents,
        status: status,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Refresh document status
  Future<void> refreshStatus(String merchantId) async {
    try {
      final status = await _documentService.getDocumentStatus(merchantId);
      state = state.copyWith(status: status);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Get document by type
  MerchantDocumentModel? getDocumentByType(DocumentType type) {
    return state.documents.cast<MerchantDocumentModel?>().firstWhere(
      (doc) => doc?.documentTypeEnum == type,
      orElse: () => null,
    );
  }

  /// Clear error state
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Document Upload Provider
@riverpod
class DocumentUploadNotifier extends _$DocumentUploadNotifier {
  late final DocumentService _documentService;

  @override
  DocumentUploadState build() {
    _documentService = ref.watch(documentServiceProvider);
    return DocumentUploadState();
  }

  /// Upload document from camera or gallery
  Future<bool> uploadDocument({
    required String merchantId,
    required DocumentType documentType,
    required ImageSource source,
    DateTime? expiryDate,
  }) async {
    state = state.copyWith(isUploading: true, error: null, progress: 0.0);

    try {
      // Simulate progress updates
      state = state.copyWith(progress: 0.2);

      await _documentService.uploadDocument(
        merchantId: merchantId,
        documentType: documentType,
        source: source,
        expiryDate: expiryDate,
      );

      state = state.copyWith(progress: 1.0);

      // Refresh the main document list
      ref.read(documentNotifierProvider.notifier).loadDocuments(merchantId);

      state = state.copyWith(isUploading: false, progress: null);
      return true;
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        progress: null,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Delete document
  Future<bool> deleteDocument(String documentId, String merchantId) async {
    state = state.copyWith(isUploading: true, error: null);

    try {
      await _documentService.deleteDocument(documentId);

      // Refresh the main document list
      ref.read(documentNotifierProvider.notifier).loadDocuments(merchantId);

      state = state.copyWith(isUploading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Clear upload state
  void clearState() {
    state = DocumentUploadState();
  }
}