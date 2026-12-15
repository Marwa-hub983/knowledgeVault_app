import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_event.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_state.dart';
import 'package:knowledge_vault_app/features/documents/domain/repositories/document_repositories.dart';
import 'package:knowledge_vault_app/shared/app/enums/api_fetch_status.dart';

@injectable
class DocumentsBloc extends Bloc<DocumentsEvent, DocumentsState> {
  final DocumentRepositories _documentRepositories;
  DocumentsBloc(this._documentRepositories) : super(InitialDocumentState()) {
    on<FetchDocumentsEvent>(_fetchDocument);
  }
  Future<void> _fetchDocument(
    FetchDocumentsEvent event,
    Emitter<DocumentsState> emit,
  ) async {
    try {
      emit(state.copyWith(isDocuments: ApiFetchStatus.loading));
      final res = await _documentRepositories.getDocuments();
      if (res.isSuccess) {
        emit(
          state.copyWith(
            isDocuments: ApiFetchStatus.success,
            documents: res.data ?? const [],
          ),
        );
      } else {
        emit(
          state.copyWith(
            isDocuments: ApiFetchStatus.failed,
            errorMessage: res.error ?? 'Failed to load documents',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isDocuments: ApiFetchStatus.failed,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
