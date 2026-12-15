import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:knowledge_vault_app/features/documents/screens/add_document_screen.dart';
import 'package:knowledge_vault_app/shared/config/api_endpoints.dart';
import 'package:knowledge_vault_app/shared/services/network_provider.dart';

class _MockDioAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  _MockDioAdapter(this.onFetch);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      onFetch(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Object data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  testWidgets('AddDocumentScreen picks file, uploads to /documents, and polls status',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    bool uploaded = false;
    bool polledStatus = false;

    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
    dio.httpClientAdapter = _MockDioAdapter((options) async {
      if (options.method == 'POST' && options.path == ApiEndpoints.documents) {
        uploaded = true;
        return _jsonResponse({
          'document': {
            'id': 42,
            'title': 'notes.pdf',
            'type': 'pdf',
            'status': 'uploaded',
          },
        });
      }
      if (options.method == 'GET' &&
          options.path == ApiEndpoints.documentStatus('42')) {
        polledStatus = true;
        return _jsonResponse({'status': 'ready'});
      }
      return _jsonResponse({'error': 'Not found'}, statusCode: 404);
    });

    await tester.pumpWidget(
      MaterialApp(
        home: AddDocumentScreen(
          networkProvider: NetworkProvider(dio: dio, enableRetry: false),
          filePicker: () async => const PickedUploadFile(
            name: 'notes.pdf',
            bytes: [1, 2, 3, 4],
          ),
        ),
      ),
    );

    expect(find.text('Add Document'), findsOneWidget);
    expect(find.text('Tap to select a file'), findsOneWidget);
    expect(find.text('Upload to Vault'), findsOneWidget);

    // Select a file
    await tester.tap(find.text('Tap to select a file'));
    await tester.pumpAndSettle();

    expect(find.text('notes.pdf'), findsWidgets);

    // Tap Upload to Vault
    await tester.tap(find.text('Upload to Vault'));
    await tester.pump();
    // Advance past the 2-second status poll delay
    await tester.pump(const Duration(seconds: 3));

    expect(uploaded, isTrue);
    expect(polledStatus, isTrue);
    expect(find.text('Indexed and ready for AI search!'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });
}
