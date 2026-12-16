import 'package:injectable/injectable.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/get_document/document_response.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/post_document/post_document_response.dart';
import 'package:knowledge_vault_app/features/documents/domain/repositories/document_repositories.dart';
import 'package:knowledge_vault_app/shared/config/api_endpoints.dart';
import 'package:knowledge_vault_app/shared/services/network_provider.dart';
import 'package:knowledge_vault_app/shared/utils/response/result.dart';

@LazySingleton(as: DocumentRepositories)
class DocumentServices implements DocumentRepositories {
  final NetworkProvider _networkProvider;

  static const int maxUploadBytes = 20 * 1024 * 1024; // 20 MB
  static const List<String> allowedExtensions = ['.pdf', '.txt', '.md'];

  @factoryMethod
  DocumentServices() : _networkProvider = NetworkProvider();

  DocumentServices.withProvider(this._networkProvider);

  @override
  Future<ResponseResult<List<Item>>> getDocuments() async {
    try {
      final res = await _networkProvider.request<dynamic>(
        'GET',
        ApiEndpoints.documents,
      );

      switch (res.statusCode) {
        case 200:
          final data = res.data;
          if (data is Map<String, dynamic>) {
            final parsed = DocumentResponse.fromJson(data);
            return ResponseResult.success(parsed.items ?? const []);
          }
          if (data is List) {
            final items = data
                .whereType<Map<String, dynamic>>()
                .map(Item.fromJson)
                .toList();
            return ResponseResult.success(items);
          }
          return ResponseResult.failure(
            message: 'Unexpected response format',
            code: res.statusCode,
          );
        default:
          return ResponseResult.failure(
            message: 'Failed to load documents',
            code: res.statusCode,
          );
      }
    } on ApiException catch (e) {
      return ResponseResult.failure(message: e.message, code: e.statusCode);
    } catch (e) {
      return ResponseResult.failure(message: e.toString());
    }
  }

  @override
  Future<ResponseResult<PostDocumentResponse>> uploadDocument({
    required List<int> bytes,
    required String filename,
    String? title,
    String? folder,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final lowerName = filename.toLowerCase();
    final hasAllowedExt = allowedExtensions.any(lowerName.endsWith);
    if (!hasAllowedExt) {
      return ResponseResult.failure(
        message: 'Only .pdf, .txt, or .md files are supported.',
      );
    }
    if (bytes.length > maxUploadBytes) {
      return ResponseResult.failure(
        message: 'File size exceeds the 20 MB limit.',
      );
    }

    final normalizedTitle = _normalizeTitle(title, filename);
    final normalizedFolder = _normalizeFolder(folder);

    try {
      final decoded = await _networkProvider.uploadFile(
        ApiEndpoints.documents,
        bytes: bytes,
        filename: filename,
        fileField: 'file',
        fields: {
          'title': ?normalizedTitle,
          'folder': ?normalizedFolder,
        },
        onSendProgress: onSendProgress,
      );

      if (decoded is Map<String, dynamic>) {
        final docMap = decoded['document'] is Map<String, dynamic>
            ? decoded['document'] as Map<String, dynamic>
            : decoded;
        return ResponseResult.success(PostDocumentResponse.fromJson(docMap));
      }
      return ResponseResult.failure(
        message: 'Unexpected upload response format',
      );
    } on ApiException catch (e) {
      return ResponseResult.failure(
        message: e.message,
        code: e.statusCode,
      );
    } catch (e) {
      return ResponseResult.failure(message: e.toString());
    }
  }

  String? _normalizeTitle(String? title, String filename) {
    final trimmed = title?.trim() ?? '';
    final fallback = _filenameWithoutExtension(filename);
    final effective = trimmed.isNotEmpty ? trimmed : fallback;
    if (effective.isEmpty) return null;
    return effective.length > 200 ? effective.substring(0, 200) : effective;
  }

  String? _normalizeFolder(String? folder) {
    final trimmed = folder?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return trimmed.length > 100 ? trimmed.substring(0, 100) : trimmed;
  }

  String _filenameWithoutExtension(String filename) {
    final dotIndex = filename.lastIndexOf('.');
    if (dotIndex <= 0) return filename;
    return filename.substring(0, dotIndex);
  }

  @override
  Future<ResponseResult<String>> getDocumentStatus(String id) async {
    try {
      final decoded = await _networkProvider.get(
        ApiEndpoints.documentStatus(id),
      );
      if (decoded is Map<String, dynamic> && decoded['status'] != null) {
        return ResponseResult.success(decoded['status'].toString());
      }
      return ResponseResult.failure(
        message: 'Unexpected status response format',
      );
    } on ApiException catch (e) {
      return ResponseResult.failure(
        message: e.message,
        code: e.statusCode,
      );
    } catch (e) {
      return ResponseResult.failure(message: e.toString());
    }
  }

  @override
  Future<ResponseResult<bool>> deleteDocument(String id) async {
    try {
      await _networkProvider.delete(ApiEndpoints.documentById(id));
      return ResponseResult.success(true);
    } on ApiException catch (e) {
      return ResponseResult.failure(
        message: e.message,
        code: e.statusCode,
      );
    } catch (e) {
      return ResponseResult.failure(message: e.toString());
    }
  }
}
