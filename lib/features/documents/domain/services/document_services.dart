import 'package:injectable/injectable.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/document_response.dart';
import 'package:knowledge_vault_app/features/documents/domain/repositories/document_repositories.dart';
import 'package:knowledge_vault_app/shared/config/api_endpoints.dart';
import 'package:knowledge_vault_app/shared/services/network_provider.dart';
import 'package:knowledge_vault_app/shared/utils/response/result.dart';

@LazySingleton(as: DocumentRepositories)
class DocumentServices implements DocumentRepositories {
  final NetworkProvider _networkProvider;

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
      return ResponseResult.failure(
        message: e.message,
        code: e.statusCode,
      );
    } catch (e) {
      return ResponseResult.failure(message: e.toString());
    }
  }
}
