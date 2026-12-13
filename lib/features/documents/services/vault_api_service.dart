import 'package:http/http.dart' as http;
import 'package:knowledge_vault_app/features/documents/models/document_item.dart';
import 'package:knowledge_vault_app/features/documents/models/vault_dashboard_data.dart';
import 'package:knowledge_vault_app/shared/services/api_client.dart';

class VaultApiService {
  final ApiClient _client;

  VaultApiService({ApiClient? client}) : _client = client ?? ApiClient();

  /// `GET /health`
  Future<bool> checkHealth() async {
    final decoded = await _client.get('/health');
    return decoded is Map<String, dynamic> && decoded['ok'] == true;
  }

  /// `POST /auth/verify`
  Future<Map<String, dynamic>> verifyAuth() async {
    final decoded = await _client.post('/auth/verify');
    if (decoded is Map<String, dynamic>) return decoded;
    throw const ApiException('Unexpected auth verify response format');
  }

  /// `DELETE /account`
  Future<void> deleteAccount() async {
    await _client.delete('/account');
  }

  /// Computes Home dashboard stats from `GET /documents` and `GET /documents/folders`.
  Future<VaultDashboardData> fetchDashboard() async {
    final results = await Future.wait([
      fetchDocuments(limit: 50, offset: 0),
      fetchFolders(),
    ]);

    final docs = results[0] as List<DocumentItem>;
    final folders = results[1] as List<Map<String, dynamic>>;

    final totalKb = docs.fold<int>(0, (sum, d) => sum + d.sizeInKb);
    final storageUsedLabel = totalKb >= 1024
        ? '${(totalKb / 1024).toStringAsFixed(1)}MB'
        : '${totalKb}KB';
    final percent = ((totalKb / (20 * 1024 * 1024)) * 100).toStringAsFixed(1);

    final processingDocs = docs
        .where((d) =>
            d.status == DocumentStatus.processing ||
            d.status == DocumentStatus.uploaded)
        .toList();

    return VaultDashboardData(
      totalDocuments: docs.length,
      recentDelta: docs.length,
      totalFolders: folders.isNotEmpty
          ? folders.length
          : docs.map((d) => d.folder).toSet().length,
      storageUsedLabel: storageUsedLabel,
      storageLimitLabel: 'of 20 GB',
      storagePercentLabel: '$percent%',
      processingCount: processingDocs.length,
      processingProgress: processingDocs.isEmpty ? 1.0 : 0.65,
      processingSubtitle: processingDocs.isEmpty
          ? 'All documents indexed and ready'
          : 'Extracting text & generating vector emb...',
      recentDocuments: docs.take(5).toList(),
      suggestedQuestions: VaultDashboardData.initialFallback().suggestedQuestions,
    );
  }

  /// `GET /documents?folder=&status=&q=&limit=50&offset=0`
  Future<List<DocumentItem>> fetchDocuments({
    String? folder,
    String? status,
    String? query,
    int limit = 50,
    int offset = 0,
  }) async {
    final params = <String, String>{
      'limit': '$limit',
      'offset': '$offset',
    };
    if (folder != null && folder.isNotEmpty) {
      params['folder'] = folder;
    }
    if (status != null && status.isNotEmpty) {
      params['status'] = status;
    }
    if (query != null && query.trim().isNotEmpty) {
      params['q'] = query.trim();
    }

    final decoded = await _client.get('/documents', queryParameters: params);

    final List<dynamic> items;
    if (decoded is List) {
      items = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final candidate =
          decoded['documents'] ?? decoded['items'] ?? decoded['data'];
      items = candidate is List ? candidate : const [];
    } else {
      throw const ApiException('Unexpected documents response format');
    }

    return items
        .whereType<Map<String, dynamic>>()
        .map(DocumentItem.fromJson)
        .toList();
  }

  /// `GET /documents/folders`
  Future<List<Map<String, dynamic>>> fetchFolders() async {
    final decoded = await _client.get('/documents/folders');
    if (decoded is List) {
      return decoded.whereType<Map<String, dynamic>>().toList();
    }
    if (decoded is Map<String, dynamic>) {
      final candidate = decoded['folders'] ?? decoded['data'];
      if (candidate is List) {
        return candidate.whereType<Map<String, dynamic>>().toList();
      }
    }
    return const [];
  }

  /// `POST /documents` (`multipart/form-data`: `file`, `title?`, `folder?`)
  Future<DocumentItem> uploadDocumentBytes({
    required List<int> bytes,
    required String filename,
    String? title,
    String? folder,
  }) async {
    final decoded = await _client.postMultipart(
      '/documents',
      files: [
        http.MultipartFile.fromBytes('file', bytes, filename: filename),
      ],
      fields: {
        if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
        if (folder != null && folder.trim().isNotEmpty) 'folder': folder.trim(),
      },
    );

    if (decoded is Map<String, dynamic>) {
      final payload = decoded['document'] is Map<String, dynamic>
          ? decoded['document'] as Map<String, dynamic>
          : decoded;
      return DocumentItem.fromJson(payload);
    }
    throw const ApiException('Unexpected upload response format');
  }

  /// `GET /documents/:id`
  Future<DocumentItem> getDocument(String id) async {
    final decoded = await _client.get('/documents/$id');
    if (decoded is Map<String, dynamic>) {
      final payload = decoded['document'] is Map<String, dynamic>
          ? decoded['document'] as Map<String, dynamic>
          : decoded;
      return DocumentItem.fromJson(payload);
    }
    throw const ApiException('Unexpected document response format');
  }

  /// `GET /documents/:id/status`
  Future<String> getDocumentStatus(String id) async {
    final decoded = await _client.get('/documents/$id/status');
    if (decoded is Map<String, dynamic> && decoded['status'] != null) {
      return decoded['status'].toString();
    }
    throw const ApiException('Unexpected status response format');
  }

  /// `GET /documents/:id/chunks?limit=50&offset=0`
  Future<List<Map<String, dynamic>>> getDocumentChunks(
    String id, {
    int limit = 50,
    int offset = 0,
  }) async {
    final decoded = await _client.get(
      '/documents/$id/chunks',
      queryParameters: {'limit': '$limit', 'offset': '$offset'},
    );
    if (decoded is List) {
      return decoded.whereType<Map<String, dynamic>>().toList();
    }
    if (decoded is Map<String, dynamic>) {
      final candidate = decoded['chunks'] ?? decoded['data'];
      if (candidate is List) {
        return candidate.whereType<Map<String, dynamic>>().toList();
      }
    }
    return const [];
  }

  /// `POST /documents/:id/reindex`
  Future<void> reindexDocument(String id) async {
    await _client.post('/documents/$id/reindex');
  }

  /// `DELETE /documents/:id`
  Future<void> deleteDocument(String id) async {
    await _client.delete('/documents/$id');
  }

  /// `GET /chunks/:id` (Source Viewer)
  Future<Map<String, dynamic>> fetchChunk(String id) async {
    final decoded = await _client.get('/chunks/$id');
    if (decoded is Map<String, dynamic>) return decoded;
    throw const ApiException('Unexpected chunk response format');
  }

  /// `POST /ask` (SSE stream: `meta` -> `delta` -> `done` / `error`)
  ///
  /// Valid `scope` values:
  /// - `{'type': 'all'}`
  /// - `{'type': 'folder', 'value': '<name>'}`
  /// - `{'type': 'document', 'value': <id>}`
  Stream<SseEvent> askAiStream({
    required String question,
    String? conversationId,
    Map<String, dynamic>? scope,
  }) {
    return _client.postSse(
      '/ask',
      body: {
        'question': question,
        'conversationId': ?conversationId,
        'scope': ?scope,
      },
    );
  }

  /// `GET /conversations?limit=50&offset=0`
  Future<List<Map<String, dynamic>>> fetchConversations({
    int limit = 50,
    int offset = 0,
  }) async {
    final decoded = await _client.get(
      '/conversations',
      queryParameters: {'limit': '$limit', 'offset': '$offset'},
    );
    if (decoded is List) {
      return decoded.whereType<Map<String, dynamic>>().toList();
    }
    if (decoded is Map<String, dynamic>) {
      final candidate = decoded['conversations'] ?? decoded['data'];
      if (candidate is List) {
        return candidate.whereType<Map<String, dynamic>>().toList();
      }
    }
    return const [];
  }

  /// `GET /conversations/:id/messages`
  Future<List<Map<String, dynamic>>> fetchConversationMessages(String id) async {
    final decoded = await _client.get('/conversations/$id/messages');
    if (decoded is List) {
      return decoded.whereType<Map<String, dynamic>>().toList();
    }
    if (decoded is Map<String, dynamic>) {
      final candidate = decoded['messages'] ?? decoded['data'];
      if (candidate is List) {
        return candidate.whereType<Map<String, dynamic>>().toList();
      }
    }
    return const [];
  }

  /// `DELETE /conversations/:id`
  Future<void> deleteConversation(String id) async {
    await _client.delete('/conversations/$id');
  }
}
