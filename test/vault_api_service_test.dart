// import 'dart:convert';
// import 'dart:typed_data';

// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:knowledge_vault_app/features/documents/domain/models/document_response.dart';
// import 'package:knowledge_vault_app/features/documents/screens/library_screen.dart';
// import 'package:knowledge_vault_app/features/documents/services/vault_api_service.dart';
// import 'package:knowledge_vault_app/features/main/screens/home_screen.dart';
// import 'package:knowledge_vault_app/shared/config/api_endpoints.dart';
// import 'package:knowledge_vault_app/shared/services/network_provider.dart';

// class _MockDioAdapter implements HttpClientAdapter {
//   final Future<ResponseBody> Function(RequestOptions options) onFetch;

//   _MockDioAdapter(this.onFetch);

//   @override
//   Future<ResponseBody> fetch(
//     RequestOptions options,
//     Stream<Uint8List>? requestStream,
//     Future<void>? cancelFuture,
//   ) =>
//       onFetch(options);

//   @override
//   void close({bool force = false}) {}
// }

// ResponseBody _jsonResponse(Object data, {int statusCode = 200}) {
//   return ResponseBody.fromString(
//     jsonEncode(data),
//     statusCode,
//     headers: {
//       Headers.contentTypeHeader: [Headers.jsonContentType],
//     },
//   );
// }

// void main() {
//   test(
//       'NetworkProvider attaches Firebase token and computes dashboard from /documents & /documents/folders',
//       () async {
//     String? capturedAuthHeader;
//     final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
//     dio.httpClientAdapter = _MockDioAdapter((options) async {
//       capturedAuthHeader = options.headers['Authorization']?.toString();
//       if (options.path == ApiEndpoints.documents) {
//         return _jsonResponse({
//           'documents': [
//             {
//               'id': 1,
//               'title': 'Backend Spec.pdf',
//               'mime_type': 'application/pdf',
//               'folder': 'Backend',
//               'status': 'ready',
//               'size_bytes': 1048576,
//               'created_at': '2026-12-09T10:00:00Z',
//             },
//           ],
//         });
//       }
//       if (options.path == ApiEndpoints.documentFolders) {
//         return _jsonResponse({
//           'folders': [
//             {'folder': 'Backend', 'count': 1},
//             {'folder': 'General', 'count': 0},
//           ],
//         });
//       }
//       return _jsonResponse({'error': 'Not found'}, statusCode: 404);
//     });

//     final service = VaultApiService(
//       network: NetworkProvider(
//         dio: dio,
//         tokenProvider: ({bool forceRefresh = false}) async =>
//             'test-firebase-token',
//         enableRetry: false,
//       ),
//     );

//     final dashboard = await service.fetchDashboard();

//     expect(capturedAuthHeader, 'Bearer test-firebase-token');
//     expect(dashboard.totalDocuments, 1);
//     expect(dashboard.totalFolders, 2);
//     expect(dashboard.storageUsedLabel, '1.0MB');
//     expect(dashboard.recentDocuments.length, 1);
//     expect(dashboard.recentDocuments.first.title, 'Backend Spec.pdf');
//     expect(dashboard.recentDocuments.first.type, DocumentType.pdf);
//   });

//   test('NetworkProvider sends x-dev-user header when no Firebase token exists',
//       () async {
//     String? capturedDevUser;
//     String? capturedAuth;
//     final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
//     dio.httpClientAdapter = _MockDioAdapter((options) async {
//       capturedDevUser = options.headers['x-dev-user']?.toString();
//       capturedAuth = options.headers['Authorization']?.toString();
//       return _jsonResponse([]);
//     });

//     final service = VaultApiService(
//       network: NetworkProvider(
//         dio: dio,
//         enableRetry: false,
//       ),
//     );

//     await service.fetchDocuments();
//     expect(capturedAuth, isNull);
//     expect(capturedDevUser, 'marwa');
//   });

//   test('NetworkProvider refreshes Firebase token on 401 and retries once',
//       () async {
//     int attempts = 0;
//     final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
//     dio.httpClientAdapter = _MockDioAdapter((options) async {
//       attempts++;
//       if (attempts == 1) {
//         expect(options.headers['Authorization'], 'Bearer expired-token');
//         return _jsonResponse({'error': 'Unauthorized'}, statusCode: 401);
//       }
//       expect(options.headers['Authorization'], 'Bearer fresh-token');
//       return _jsonResponse({'ok': true});
//     });

//     final network = NetworkProvider(
//       dio: dio,
//       tokenProvider: ({bool forceRefresh = false}) async =>
//           forceRefresh ? 'fresh-token' : 'expired-token',
//       enableRetry: false,
//     );

//     final res = await network.get(ApiEndpoints.health);
//     expect(attempts, 2);
//     expect(res['ok'], isTrue);
//   });

//   test('VaultApiService parses SSE stream from POST /ask', () async {
//     final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
//     dio.httpClientAdapter = _MockDioAdapter((options) async {
//       expect(options.path, ApiEndpoints.ask);
//       const ssePayload =
//           'event: meta\ndata: {"conversationId": 12, "citations": [{"chunkId": 5}]}\n\n'
//           'event: delta\ndata: {"text": "Hello "}\n\n'
//           'event: delta\ndata: {"text": "from vault"}\n\n'
//           'event: done\ndata: {"ok": true}\n\n';
//       return ResponseBody.fromString(
//         ssePayload,
//         200,
//         headers: {
//           Headers.contentTypeHeader: ['text/event-stream'],
//         },
//       );
//     });

//     final service = VaultApiService(
//       network: NetworkProvider(dio: dio, enableRetry: false),
//     );

//     final events = await service
//         .askAiStream(
//           question: 'What is in my vault?',
//           scope: {'type': 'all'},
//         )
//         .toList();

//     expect(events.length, 4);
//     expect(events[0].event, 'meta');
//     expect(events[0].data['conversationId'], 12);
//     expect(events[1].event, 'delta');
//     expect(events[1].data['text'], 'Hello ');
//     expect(events[2].event, 'delta');
//     expect(events[2].data['text'], 'from vault');
//     expect(events[3].event, 'done');
//   });

//   testWidgets('HomeScreen updates UI with backend /documents & /documents/folders',
//       (WidgetTester tester) async {
//     tester.view.physicalSize = const Size(1080, 2400);
//     tester.view.devicePixelRatio = 2.0;
//     addTearDown(tester.view.resetPhysicalSize);

//     final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
//     dio.httpClientAdapter = _MockDioAdapter((options) async {
//       if (options.path == ApiEndpoints.documents) {
//         return _jsonResponse([
//           {
//             'id': 10,
//             'title': 'Live Backend Guide.pdf',
//             'type': 'pdf',
//             'folder': 'Backend',
//             'status': 'ready',
//             'size_bytes': 512000,
//             'updated_at': '2026-12-09T10:00:00Z',
//           },
//         ]);
//       }
//       if (options.path == ApiEndpoints.documentFolders) {
//         return _jsonResponse([
//           {'folder': 'Backend', 'count': 1},
//         ]);
//       }
//       return _jsonResponse({'error': 'Not found'}, statusCode: 404);
//     });

//     final service = VaultApiService(
//       network: NetworkProvider(dio: dio, enableRetry: false),
//     );

//     await tester.pumpWidget(
//       MaterialApp(
//         home: HomeScreen(apiService: service),
//       ),
//     );
//     await tester.pumpAndSettle();

//     expect(find.text('1 items synced'), findsOneWidget);
//     expect(find.text('Live Backend Guide.pdf'), findsOneWidget);
//   });

//   testWidgets('LibraryScreen updates UI with backend documents',
//       (WidgetTester tester) async {
//     tester.view.physicalSize = const Size(1080, 2400);
//     tester.view.devicePixelRatio = 2.0;
//     addTearDown(tester.view.resetPhysicalSize);

//     final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));
//     dio.httpClientAdapter = _MockDioAdapter((options) async {
//       return _jsonResponse([
//         {
//           'id': 'lib-1',
//           'title': 'Backend API Contract.pdf',
//           'type': 'pdf',
//           'folder': 'API',
//           'dateDisplay': 'Today',
//           'tags': ['#rest'],
//           'status': 'ready',
//           'sizeInKb': 1024,
//           'updatedAt': '2026-12-09T10:00:00Z',
//         },
//       ]);
//     });

//     final service = VaultApiService(
//       network: NetworkProvider(dio: dio, enableRetry: false),
//     );

//     await tester.pumpWidget(
//       MaterialApp(
//         home: LibraryScreen(apiService: service),
//       ),
//     );
//     await tester.pumpAndSettle();

//     expect(find.text('Backend API Contract.pdf'), findsOneWidget);
//     expect(find.text('API'), findsOneWidget);
//   });
// }
