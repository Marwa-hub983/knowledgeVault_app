/// Centralized API route paths for `vault-server`.
class ApiEndpoints {
  const ApiEndpoints._();

  // Health & Auth
  static const String health = '/health';
  static const String authVerify = '/auth/verify';
  static const String account = '/account';

  // Documents
  static const String documents = '/documents';
  static const String documentFolders = '/documents/folders';
  static String documentById(String id) => '/documents/$id';
  static String documentStatus(String id) => '/documents/$id/status';
  static String documentChunks(String id) => '/documents/$id/chunks';
  static String documentReindex(String id) => '/documents/$id/reindex';

  // Chunks & Q&A
  static String chunkById(String id) => '/chunks/$id';
  static const String ask = '/ask';

  // Conversations
  static const String conversations = '/conversations';
  static String conversationById(String id) => '/conversations/$id';
  static String conversationMessages(String id) => '/conversations/$id/messages';
}
