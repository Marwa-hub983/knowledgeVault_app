import 'package:equatable/equatable.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/get_document/document_response.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/post_document/post_document_response.dart';
import 'package:knowledge_vault_app/shared/app/enums/api_fetch_status.dart';

enum DocumentUploadStage {
  idle,
  uploading,
  processing,
  ready,
  failed,
}

class DocumentsState extends Equatable {
  final ApiFetchStatus? isDocuments;
  final List<Item>? documents;
  final String? errorMessage;

  final ApiFetchStatus? uploadStatus;
  final DocumentUploadStage uploadStage;
  final double uploadProgress;
  final String? uploadMessage;
  final String? uploadError;
  final PostDocumentResponse? uploadedDocument;

  const DocumentsState({
    this.isDocuments,
    this.documents,
    this.errorMessage,
    this.uploadStatus,
    this.uploadStage = DocumentUploadStage.idle,
    this.uploadProgress = 0.0,
    this.uploadMessage,
    this.uploadError,
    this.uploadedDocument,
  });

  DocumentsState copyWith({
    ApiFetchStatus? isDocuments,
    List<Item>? documents,
    String? errorMessage,
    ApiFetchStatus? uploadStatus,
    DocumentUploadStage? uploadStage,
    double? uploadProgress,
    String? uploadMessage,
    String? uploadError,
    PostDocumentResponse? uploadedDocument,
    bool clearUploadError = false,
    bool clearUploadMessage = false,
  }) {
    return DocumentsState(
      isDocuments: isDocuments ?? this.isDocuments,
      documents: documents ?? this.documents,
      errorMessage: errorMessage ?? this.errorMessage,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      uploadStage: uploadStage ?? this.uploadStage,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      uploadMessage:
          clearUploadMessage ? null : (uploadMessage ?? this.uploadMessage),
      uploadError: clearUploadError ? null : (uploadError ?? this.uploadError),
      uploadedDocument: uploadedDocument ?? this.uploadedDocument,
    );
  }

  @override
  List<Object?> get props => [
        isDocuments,
        documents,
        errorMessage,
        uploadStatus,
        uploadStage,
        uploadProgress,
        uploadMessage,
        uploadError,
        uploadedDocument,
      ];
}

class InitialDocumentState extends DocumentsState {}
