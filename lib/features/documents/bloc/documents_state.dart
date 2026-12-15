import 'package:equatable/equatable.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/document_response.dart';
import 'package:knowledge_vault_app/shared/app/enums/api_fetch_status.dart';

class DocumentsState extends Equatable {
  final ApiFetchStatus? isDocuments;
  final List<Item>? documents;
  const DocumentsState({this.isDocuments, this.documents});
  DocumentsState copyWith({
    ApiFetchStatus? isDocuments,
    List<Item>? documents,
  }) {
    return DocumentsState(
      isDocuments: isDocuments ?? this.isDocuments,
      documents: documents ?? this.documents,
    );
  }

  @override
  List<Object?> get props => [isDocuments, documents];
}

class InitialDocumentState extends DocumentsState {}
