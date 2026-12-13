import 'package:knowledge_vault_app/features/documents/models/document_item.dart';

class VaultDashboardData {
  final int totalDocuments;
  final int recentDelta;
  final int totalFolders;
  final String storageUsedLabel;
  final String storageLimitLabel;
  final String storagePercentLabel;
  final int processingCount;
  final double processingProgress;
  final String processingSubtitle;
  final List<DocumentItem> recentDocuments;
  final List<String> suggestedQuestions;

  const VaultDashboardData({
    required this.totalDocuments,
    required this.recentDelta,
    required this.totalFolders,
    required this.storageUsedLabel,
    required this.storageLimitLabel,
    required this.storagePercentLabel,
    required this.processingCount,
    required this.processingProgress,
    required this.processingSubtitle,
    required this.recentDocuments,
    required this.suggestedQuestions,
  });

  factory VaultDashboardData.initialFallback() {
    return VaultDashboardData(
      totalDocuments: 24,
      recentDelta: 3,
      totalFolders: 6,
      storageUsedLabel: '120MB',
      storageLimitLabel: 'of 20 GB',
      storagePercentLabel: '0.6%',
      processingCount: 2,
      processingProgress: 0.65,
      processingSubtitle: 'Extracting text & generating vector emb...',
      recentDocuments: DocumentItem.initialDocuments.take(2).toList(),
      suggestedQuestions: const [
        '"What were the key takeaways from Q3..."',
        '"Summarize engineering architecture..."',
        '"List action items from team sync"',
        '"Compare indexing latency across..."',
      ],
    );
  }

  factory VaultDashboardData.fromJson(Map<String, dynamic> json) {
    final rawDocs =
        json['recentDocuments'] ?? json['recent_documents'] ?? const [];
    final recentDocuments = rawDocs is List
        ? rawDocs
            .whereType<Map<String, dynamic>>()
            .map(DocumentItem.fromJson)
            .toList()
        : <DocumentItem>[];

    final rawQuestions =
        json['suggestedQuestions'] ?? json['suggested_questions'] ?? const [];
    final suggestedQuestions = rawQuestions is List
        ? rawQuestions.map((q) => q.toString()).toList()
        : <String>[];

    int toInt(dynamic v, int fallback) =>
        v is int ? v : int.tryParse('$v') ?? fallback;

    double toDouble(dynamic v, double fallback) =>
        v is num ? v.toDouble() : double.tryParse('$v') ?? fallback;

    return VaultDashboardData(
      totalDocuments:
          toInt(json['totalDocuments'] ?? json['total_documents'], 0),
      recentDelta: toInt(json['recentDelta'] ?? json['recent_delta'], 0),
      totalFolders: toInt(json['totalFolders'] ?? json['total_folders'], 0),
      storageUsedLabel:
          (json['storageUsedLabel'] ?? json['storage_used_label'] ?? '0 MB')
              .toString(),
      storageLimitLabel:
          (json['storageLimitLabel'] ?? json['storage_limit_label'] ?? 'of 20 GB')
              .toString(),
      storagePercentLabel:
          (json['storagePercentLabel'] ?? json['storage_percent_label'] ?? '0%')
              .toString(),
      processingCount:
          toInt(json['processingCount'] ?? json['processing_count'], 0),
      processingProgress:
          toDouble(json['processingProgress'] ?? json['processing_progress'], 0.0)
              .clamp(0.0, 1.0),
      processingSubtitle: (json['processingSubtitle'] ??
              json['processing_subtitle'] ??
              'Extracting text & generating vector emb...')
          .toString(),
      recentDocuments: recentDocuments,
      suggestedQuestions: suggestedQuestions,
    );
  }
}
