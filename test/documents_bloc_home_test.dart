import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_bloc.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_event.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/get_document/document_response.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/post_document/post_document_response.dart';
import 'package:knowledge_vault_app/features/documents/domain/repositories/document_repositories.dart';
import 'package:knowledge_vault_app/features/main/screens/home_screen.dart';
import 'package:knowledge_vault_app/shared/app/enums/api_fetch_status.dart';
import 'package:knowledge_vault_app/shared/utils/response/result.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDocumentRepository implements DocumentRepositories {
  final ResponseResult<List<Item>> result;

  _FakeDocumentRepository(this.result);

  @override
  Future<ResponseResult<List<Item>>> getDocuments() async => result;

  @override
  Future<ResponseResult<PostDocumentResponse>> uploadDocument({
    required List<int> bytes,
    required String filename,
    String? title,
    String? folder,
    void Function(int sent, int total)? onSendProgress,
  }) async => ResponseResult.failure(message: 'Not used');

  @override
  Future<ResponseResult<String>> getDocumentStatus(String id) async =>
      ResponseResult.success('ready');

  @override
  Future<ResponseResult<bool>> deleteDocument(String id) async =>
      ResponseResult.success(true);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'DocumentsBloc emits success with items when repository succeeds',
    () async {
      final items = [
        Item(
          id: 1,
          title: 'Design Doc.pdf',
          type: 'pdf',
          size: 1024 * 1024,
          folder: 'Engineering',
          status: 'ready',
          updatedAt: DateTime.now(),
        ),
      ];
      final bloc = DocumentsBloc(
        _FakeDocumentRepository(ResponseResult.success(items)),
      );

      bloc.add(FetchDocumentsEvent());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate(
            (s) => (s as dynamic).isDocuments == ApiFetchStatus.loading,
          ),
          predicate(
            (s) =>
                (s as dynamic).isDocuments == ApiFetchStatus.success &&
                ((s as dynamic).documents as List<Item>).length == 1,
          ),
        ]),
      );
      await bloc.close();
    },
  );

  test('DocumentsBloc emits failed when repository returns failure', () async {
    final bloc = DocumentsBloc(
      _FakeDocumentRepository(
        ResponseResult.failure(message: 'Unauthorized', code: 401),
      ),
    );

    bloc.add(FetchDocumentsEvent());
    await expectLater(
      bloc.stream,
      emitsInOrder([
        predicate((s) => (s as dynamic).isDocuments == ApiFetchStatus.loading),
        predicate(
          (s) =>
              (s as dynamic).isDocuments == ApiFetchStatus.failed &&
              (s as dynamic).errorMessage == 'Unauthorized',
        ),
      ]),
    );
    await bloc.close();
  });

  testWidgets('HomeScreen renders metrics & recent docs from DocumentsBloc', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final items = [
      Item(
        id: 101,
        title: 'Backend API Spec.pdf',
        type: 'pdf',
        size: 2 * 1024 * 1024,
        folder: 'Backend',
        status: 'ready',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Item(
        id: 102,
        title: 'Architecture Notes.txt',
        type: 'txt',
        size: 512 * 1024,
        folder: 'Engineering',
        status: 'processing',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];

    final bloc = DocumentsBloc(
      _FakeDocumentRepository(ResponseResult.success(items)),
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(
      BlocProvider<DocumentsBloc>.value(
        value: bloc,
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('2 items synced'), findsOneWidget);
    expect(find.text('2'), findsNWidgets(2)); // 2 documents & 2 folders
    expect(find.text('2.5MB'), findsOneWidget);
    expect(find.text('1 documents processing'), findsOneWidget);
    expect(find.text('Backend API Spec.pdf'), findsOneWidget);
    expect(find.text('Architecture Notes.txt'), findsOneWidget);
  });
}
