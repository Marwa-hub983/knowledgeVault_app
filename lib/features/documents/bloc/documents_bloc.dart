import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_event.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_state.dart';
import 'package:knowledge_vault_app/features/documents/domain/repositories/document_repositories.dart';
import 'package:knowledge_vault_app/shared/app/enums/api_fetch_status.dart';

@injectable
class DocumentsBloc extends Bloc<DocumentsEvent, DocumentsState> {
  final DocumentRepositories _documentRepositories;
  final Duration pollInterval;

  DocumentsBloc(this._documentRepositories)
      : pollInterval = const Duration(seconds: 2),
        super(InitialDocumentState()) {
    on<FetchDocumentsEvent>(_fetchDocument);
    on<UploadDocumentEvent>(_uploadDocument);
    on<ResetUploadStateEvent>(_resetUploadState);
    on<DeleteDocumentEvent>(_deleteDocument);
  }

  DocumentsBloc.withPollInterval(
    this._documentRepositories, {
    this.pollInterval = const Duration(seconds: 2),
  }) : super(InitialDocumentState()) {
    on<FetchDocumentsEvent>(_fetchDocument);
    on<UploadDocumentEvent>(_uploadDocument);
    on<ResetUploadStateEvent>(_resetUploadState);
    on<DeleteDocumentEvent>(_deleteDocument);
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

  Future<void> _uploadDocument(
    UploadDocumentEvent event,
    Emitter<DocumentsState> emit,
  ) async {
    emit(
      state.copyWith(
        uploadStatus: ApiFetchStatus.loading,
        uploadStage: DocumentUploadStage.uploading,
        uploadProgress: 0.0,
        uploadMessage: 'Uploading ${event.filename}...',
        clearUploadError: true,
      ),
    );

    try {
      final res = await _documentRepositories.uploadDocument(
        bytes: event.bytes,
        filename: event.filename,
        title: event.title,
        folder: event.folder,
        onSendProgress: (sent, total) {
          if (total <= 0 || emit.isDone) return;
          emit(
            state.copyWith(
              uploadProgress: (sent / total).clamp(0.0, 1.0),
            ),
          );
        },
      );

      if (!res.isSuccess || res.data == null) {
        emit(
          state.copyWith(
            uploadStatus: ApiFetchStatus.failed,
            uploadStage: DocumentUploadStage.failed,
            uploadError: res.error ?? 'Upload failed',
          ),
        );
        return;
      }

      final uploaded = res.data!;
      final serverStatus = (uploaded.status ?? '').toLowerCase();

      if (serverStatus == 'ready') {
        emit(
          state.copyWith(
            uploadStatus: ApiFetchStatus.success,
            uploadProgress: 1.0,
            uploadStage: DocumentUploadStage.ready,
            uploadMessage: 'Indexed and ready for AI search!',
            uploadedDocument: uploaded,
          ),
        );
        add(FetchDocumentsEvent());
        return;
      }

      emit(
        state.copyWith(
          uploadProgress: 1.0,
          uploadStage: DocumentUploadStage.processing,
          uploadMessage: 'Extracting text & generating embeddings...',
          uploadedDocument: uploaded,
        ),
      );

      // Refresh document list immediately after upload.
      add(FetchDocumentsEvent());

      if (uploaded.id != null) {
        for (var i = 0; i < 15; i++) {
          if (pollInterval > Duration.zero) {
            await Future.delayed(pollInterval);
          }
          if (emit.isDone) return;

          final statusRes =
              await _documentRepositories.getDocumentStatus('${uploaded.id}');
          final status = statusRes.data?.toLowerCase();

          if (status == 'ready') {
            add(FetchDocumentsEvent());
            emit(
              state.copyWith(
                uploadStatus: ApiFetchStatus.success,
                uploadStage: DocumentUploadStage.ready,
                uploadMessage: 'Indexed and ready for AI search!',
              ),
            );
            return;
          }
          if (status == 'failed') {
            emit(
              state.copyWith(
                uploadStatus: ApiFetchStatus.failed,
                uploadStage: DocumentUploadStage.failed,
                uploadError: 'Document indexing failed on the server.',
              ),
            );
            return;
          }
        }
      }

      add(FetchDocumentsEvent());
      emit(
        state.copyWith(
          uploadStatus: ApiFetchStatus.success,
          uploadStage: DocumentUploadStage.ready,
          uploadMessage: uploaded.id != null
              ? 'Uploaded! Indexing continues in the background.'
              : 'Document uploaded to your vault.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          uploadStatus: ApiFetchStatus.failed,
          uploadStage: DocumentUploadStage.failed,
          uploadError: e.toString(),
        ),
      );
    }
  }

  void _resetUploadState(
    ResetUploadStateEvent event,
    Emitter<DocumentsState> emit,
  ) {
    emit(
      state.copyWith(
        uploadStage: DocumentUploadStage.idle,
        uploadProgress: 0.0,
        clearUploadMessage: true,
        clearUploadError: true,
      ),
    );
  }

  Future<void> _deleteDocument(
    DeleteDocumentEvent event,
    Emitter<DocumentsState> emit,
  ) async {
    final currentDocs = state.documents ?? const [];
    final updated =
        currentDocs.where((doc) => '${doc.id}' != event.id).toList();
    emit(state.copyWith(documents: updated));

    final res = await _documentRepositories.deleteDocument(event.id);
    if (!res.isSuccess) {
      // Revert if delete failed on backend
      emit(
        state.copyWith(
          documents: currentDocs,
          errorMessage: res.error ?? 'Failed to delete document',
        ),
      );
    }
  }
}
