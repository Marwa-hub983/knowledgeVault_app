import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:knowledge_vault_app/features/documents/models/document_item.dart';
import 'package:knowledge_vault_app/features/documents/screens/library_screen.dart';
import 'package:knowledge_vault_app/features/documents/services/vault_api_service.dart';
import 'package:knowledge_vault_app/features/main/screens/home_screen.dart';
import 'package:knowledge_vault_app/shared/services/api_client.dart';

void main() {
  test('VaultApiService attaches auth header and computes dashboard from /documents & /documents/folders',
      () async {
    String? capturedAuthHeader;
    final mockClient = MockClient((request) async {
      capturedAuthHeader = request.headers['Authorization'];
      if (request.url.path == '/documents') {
        return http.Response(
          jsonEncode({
            'documents': [
              {
                'id': 1,
                'title': 'Backend Spec.pdf',
                'mime_type': 'application/pdf',
                'folder': 'Backend',
                'status': 'ready',
                'size_bytes': 1048576,
                'created_at': '2026-12-09T10:00:00Z',
              },
            ],
          }),
          200,
        );
      }
      if (request.url.path == '/documents/folders') {
        return http.Response(
          jsonEncode({
            'folders': [
              {'folder': 'Backend', 'count': 1},
              {'folder': 'General', 'count': 0},
            ],
          }),
          200,
        );
      }
      return http.Response('Not found', 404);
    });

    final service = VaultApiService(
      client: ApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:3000',
        tokenProvider: () async => 'test-firebase-token',
      ),
    );

    final dashboard = await service.fetchDashboard();

    expect(capturedAuthHeader, 'Bearer test-firebase-token');
    expect(dashboard.totalDocuments, 1);
    expect(dashboard.totalFolders, 2);
    expect(dashboard.storageUsedLabel, '1.0MB');
    expect(dashboard.recentDocuments.length, 1);
    expect(dashboard.recentDocuments.first.title, 'Backend Spec.pdf');
    expect(dashboard.recentDocuments.first.type, DocumentType.pdf);
  });

  test('ApiClient sends x-dev-user header when no Firebase token is available',
      () async {
    String? capturedDevUser;
    String? capturedAuth;
    final mockClient = MockClient((request) async {
      capturedDevUser = request.headers['x-dev-user'];
      capturedAuth = request.headers['Authorization'];
      return http.Response(jsonEncode([]), 200);
    });

    final service = VaultApiService(
      client: ApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:3000',
      ),
    );

    await service.fetchDocuments();
    expect(capturedAuth, isNull);
    expect(capturedDevUser, 'marwa');
  });

  test('VaultApiService parses SSE stream from POST /ask', () async {
    final mockClient = MockClient.streaming((request, bodyStream) async {
      expect(request.url.path, '/ask');
      const ssePayload =
          'event: meta\ndata: {"conversationId": 12, "citations": [{"chunkId": 5}]}\n\n'
          'event: delta\ndata: {"text": "Hello "}\n\n'
          'event: delta\ndata: {"text": "from vault"}\n\n'
          'event: done\ndata: {"ok": true}\n\n';
      return http.StreamedResponse(
        Stream.value(utf8.encode(ssePayload)),
        200,
        headers: {'content-type': 'text/event-stream'},
      );
    });

    final service = VaultApiService(
      client: ApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:3000',
      ),
    );

    final events = await service
        .askAiStream(
          question: 'What is in my vault?',
          scope: {'type': 'all'},
        )
        .toList();

    expect(events.length, 4);
    expect(events[0].event, 'meta');
    expect(events[0].data['conversationId'], 12);
    expect(events[1].event, 'delta');
    expect(events[1].data['text'], 'Hello ');
    expect(events[2].event, 'delta');
    expect(events[2].data['text'], 'from vault');
    expect(events[3].event, 'done');
  });

  testWidgets('HomeScreen updates UI with backend /documents & /documents/folders',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockClient = MockClient((request) async {
      if (request.url.path == '/documents') {
        return http.Response(
          jsonEncode([
            {
              'id': 10,
              'title': 'Live Backend Guide.pdf',
              'type': 'pdf',
              'folder': 'Backend',
              'status': 'ready',
              'size_bytes': 512000,
              'updated_at': '2026-12-09T10:00:00Z',
            },
          ]),
          200,
        );
      }
      if (request.url.path == '/documents/folders') {
        return http.Response(
          jsonEncode([
            {'folder': 'Backend', 'count': 1},
          ]),
          200,
        );
      }
      return http.Response('Not found', 404);
    });

    final service = VaultApiService(
      client: ApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:3000',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(apiService: service),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 items synced'), findsOneWidget);
    expect(find.text('Live Backend Guide.pdf'), findsOneWidget);
  });

  testWidgets('LibraryScreen updates UI with backend documents',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode([
          {
            'id': 'lib-1',
            'title': 'Backend API Contract.pdf',
            'type': 'pdf',
            'folder': 'API',
            'dateDisplay': 'Today',
            'tags': ['#rest'],
            'status': 'ready',
            'sizeInKb': 1024,
            'updatedAt': '2026-12-09T10:00:00Z',
          },
        ]),
        200,
      );
    });

    final service = VaultApiService(
      client: ApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:3000',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: LibraryScreen(apiService: service),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Backend API Contract.pdf'), findsOneWidget);
    expect(find.text('API'), findsOneWidget);
  });
}
