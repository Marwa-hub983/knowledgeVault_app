import 'package:equatable/equatable.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/document_response.dart';
import 'package:knowledge_vault_app/shared/app/enums/api_fetch_status.dart';

class DocumentsState extends Equatable {
  final ApiFetchStatus? isDocuments;
  final List<Item>? documents;
  final String? errorMessage;

  const DocumentsState({
    this.isDocuments,
    this.documents,
    this.errorMessage,
  });

  DocumentsState copyWith({
    ApiFetchStatus? isDocuments,
    List<Item>? documents,
    String? errorMessage,
  }) {
    return DocumentsState(
      isDocuments: isDocuments ?? this.isDocuments,
      documents: documents ?? this.documents,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [isDocuments, documents, errorMessage];
}

class InitialDocumentState extends DocumentsState {}
