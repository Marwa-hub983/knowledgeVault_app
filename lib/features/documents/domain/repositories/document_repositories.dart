import 'package:knowledge_vault_app/features/documents/domain/models/get_document/document_response.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/post_document/post_document_response.dart';
import 'package:knowledge_vault_app/shared/utils/response/result.dart';

abstract class DocumentRepositories {
  Future<ResponseResult<List<Item>>> getDocuments();

  Future<ResponseResult<PostDocumentResponse>> uploadDocument({
    required List<int> bytes,
    required String filename,
    String? title,
    String? folder,
    void Function(int sent, int total)? onSendProgress,
  });

  Future<ResponseResult<String>> getDocumentStatus(String id);

  Future<ResponseResult<bool>> deleteDocument(String id);
}
