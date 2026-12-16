import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_bloc.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/get_document/document_response.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/post_document/post_document_response.dart';
import 'package:knowledge_vault_app/features/documents/domain/repositories/document_repositories.dart';
import 'package:knowledge_vault_app/features/documents/screens/add_document_screen.dart';
import 'package:knowledge_vault_app/shared/utils/response/result.dart';

class _FakeUploadRepository implements DocumentRepositories {
  bool uploaded = false;
  bool polledStatus = false;
  bool fetchedAfterUpload = false;
  String? capturedTitle;
  String? capturedFolder;

  @override
  Future<ResponseResult<List<Item>>> getDocuments() async {
    fetchedAfterUpload = true;
    return ResponseResult.success([
      const Item(
        id: 42,
        title: 'notes',
        originalName: 'notes.pdf',
        type: 'pdf',
        status: 'ready',
      ),
    ]);
  }

  @override
  Future<ResponseResult<PostDocumentResponse>> uploadDocument({
    required List<int> bytes,
    required String filename,
    String? title,
    String? folder,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    uploaded = true;
    capturedTitle = title;
    capturedFolder = folder;
    onSendProgress?.call(bytes.length, bytes.length);
    return ResponseResult.success(
      const PostDocumentResponse(
        id: 42,
        title: 'notes',
        originalName: 'notes.pdf',
        type: 'pdf',
        folder: null,
        status: 'uploaded',
      ),
    );
  }

  @override
  Future<ResponseResult<String>> getDocumentStatus(String id) async {
    polledStatus = true;
    return ResponseResult.success('ready');
  }

  @override
  Future<ResponseResult<bool>> deleteDocument(String id) async =>
      ResponseResult.success(true);
}

void main() {
  testWidgets(
      'AddDocumentScreen picks file, dispatches UploadDocumentEvent with PostDocumentResponse, and refreshes DocumentsBloc',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final repo = _FakeUploadRepository();
    final bloc = DocumentsBloc.withPollInterval(
      repo,
      pollInterval: Duration.zero,
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(
      BlocProvider<DocumentsBloc>.value(
        value: bloc,
        child: MaterialApp(
          home: AddDocumentScreen(
            filePicker: () async => const PickedUploadFile(
              name: 'notes.pdf',
              bytes: [1, 2, 3, 4],
            ),
          ),
        ),
      ));

      expect(find.text('Add Document'), findsOneWidget);
      expect(find.text('Tap to select a file'), findsOneWidget);
      expect(find.text('Upload to Vault'), findsOneWidget);

    // Select a file
    await tester.tap(find.text('Tap to select a file'));
    await tester.pump();

    expect(find.text('notes.pdf'), findsOneWidget);
    // Title defaults to filename without extension
    expect(find.text('notes'), findsOneWidget);

    // Tap Upload to Vault without selecting a folder (folder defaults to null)
    await tester.tap(find.text('Upload to Vault'));
    await tester.pumpAndSettle();

    expect(repo.uploaded, isTrue);
    expect(repo.capturedTitle, 'notes');
    expect(repo.capturedFolder, isNull);
    expect(repo.polledStatus, isTrue);
    expect(repo.fetchedAfterUpload, isTrue);
    expect(bloc.state.uploadedDocument?.id, 42);
    expect(find.text('Indexed and ready for AI search!'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });
}
