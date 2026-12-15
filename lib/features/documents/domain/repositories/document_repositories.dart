

import 'package:knowledge_vault_app/features/documents/domain/models/document_response.dart';
import 'package:knowledge_vault_app/shared/utils/response/result.dart';

abstract class DocumentRepositories {
  Future<ResponseResult<List<Item>>> getDocuments();
}