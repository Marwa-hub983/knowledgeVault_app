import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:knowledge_vault_app/features/auth/domain/services/auth_services.dart';
import 'package:knowledge_vault_app/features/auth/domain/services/auth_session_service.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_bloc.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_event.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_state.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/get_document/document_response.dart';
import 'package:knowledge_vault_app/features/documents/screens/add_document_screen.dart';
// import 'package:knowledge_vault_app/features/documents/screens/library_screen.dart';
import 'package:knowledge_vault_app/features/search&chat/screens/ask_ai_screen.dart';
import 'package:knowledge_vault_app/shared/app/enums/api_fetch_status.dart';
import 'package:knowledge_vault_app/shared/constants/font_palette.dart';
import 'package:knowledge_vault_app/shared/routes/routes.dart';

class HomeScreen extends StatefulWidget {
  final String? userName;
  final Future<void> Function()? onLogout;

  const HomeScreen({
    super.key,
    this.userName,
    this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentNavIndex = 0;
  bool _isLoggingOut = false;
  final TextEditingController _searchController = TextEditingController();
  String? _prefilledAiQuery;
  String _displayName = 'Marwa';
  String? _userEmail;

  static const List<String> _defaultSuggestedQuestions = [
    '"What were the key takeaways from Q3..."',
    '"Summarize engineering architecture..."',
    '"List action items from team sync"',
    '"Compare indexing latency across..."',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.userName != null && widget.userName!.trim().isNotEmpty) {
      _displayName = widget.userName!.trim();
    }
    _loadUserData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = _maybeDocumentsBloc(context);
      if (bloc != null && bloc.state.isDocuments == null) {
        bloc.add(FetchDocumentsEvent());
      }
    });
  }

  DocumentsBloc? _maybeDocumentsBloc(BuildContext context) {
    try {
      return BlocProvider.of<DocumentsBloc>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  Future<void> _onRefresh() async {
    final bloc = _maybeDocumentsBloc(context);
    if (bloc == null) return;
    bloc.add(FetchDocumentsEvent());
    await bloc.stream.firstWhere(
      (s) => s.isDocuments != ApiFetchStatus.loading,
    );
  }

  Future<void> _loadUserData() async {
    // 1. If widget explicitly passed a userName, use it
    if (widget.userName != null && widget.userName!.trim().isNotEmpty) {
      if (mounted) {
        setState(() {
          _displayName = widget.userName!.trim();
        });
      }
      return;
    }

    // 2. Try Firebase Auth currentUser first
    final firebaseUser = const AuthService().currentUser;
    String? name = firebaseUser?.displayName;
    String? email = firebaseUser?.email;

    // 3. Fall back to stored session info in SharedPreferences
    final info = await const AuthSessionService().getStoredUserInfo();
    if (name == null || name.trim().isEmpty) {
      name = info.displayName;
    }
    email ??= info.email;

    // 4. Fall back to email prefix if name is missing but email exists
    if ((name == null || name.trim().isEmpty) && email != null && email.isNotEmpty) {
      name = email.split('@').first;
    }

    if (mounted && name != null && name.trim().isNotEmpty) {
      setState(() {
        _displayName = name!.trim();
        _userEmail = email;
      });
    }
  }

  String get _greetingName {
    final trimmed = _displayName.trim();
    if (trimmed.isEmpty) return 'Marwa';
    final parts = trimmed.split(RegExp(r'\s+'));
    return parts.first;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onAddDocument() async {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      await router.push(addDocument);
    } else {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const AddDocumentScreen(),
        ),
      );
    }
  }

  void _onQuestionTap(String question) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Asking: $question'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Ask AI',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              _prefilledAiQuery =
                  question.replaceAll('"', '').replaceAll('...', '');
              _currentNavIndex = 2;
            });
          },
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // if (_currentNavIndex == 1) {
    //   return LibraryScreen(
    //     currentNavIndex: _currentNavIndex,
    //     onNavTap: (index) {
    //       setState(() {
    //         _currentNavIndex = index;
    //       });
    //     },
    //   );
    // }

    if (_currentNavIndex == 2) {
      final initialQuery = _prefilledAiQuery;
      _prefilledAiQuery = null;
      return AskAiScreen(
        initialQuery: initialQuery,
        currentNavIndex: _currentNavIndex,
        onNavTap: (index) {
          setState(() {
            _currentNavIndex = index;
          });
        },
      );
    }

    if (_currentNavIndex == 3) {
      return _buildSettingsScaffold();
    }

    final bloc = _maybeDocumentsBloc(context);
    Widget buildBody(DocumentsState? docState) {
      final items = docState?.documents;
      final summary = items != null
          ? _HomeSummary.fromItems(items)
          : _HomeSummary.initialFallback();
      final isLoading = docState?.isDocuments == ApiFetchStatus.loading;
      final isFailed = docState?.isDocuments == ApiFetchStatus.failed;

      return Stack(
        children: [
          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.only(
                  left: 18,
                  right: 18,
                  top: 10,
                  bottom: 100,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: LinearProgressIndicator(
                          minHeight: 2.5,
                          backgroundColor: Color(0xFFE2E8F0),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Color(0xFF4F46E5)),
                        ),
                      ),
                    if (isFailed)
                      _buildErrorBanner(
                        docState?.errorMessage ?? 'Could not sync documents',
                      ),

                    const SizedBox(height: 16),

                    // Greeting & Profile Row
                    _buildGreetingRow(summary),

                    const SizedBox(height: 16),

                    // AI Search Bar
                    _buildAiSearchBar(),

                    const SizedBox(height: 16),

                    // Metrics / Stats Row (Documents, Folders, Storage)
                    _buildMetricsRow(summary),

                    const SizedBox(height: 16),

                    // Processing Pipeline Card
                    _buildProcessingPipelineCard(summary),

                    const SizedBox(height: 20),

                    // Recent Documents Header & Carousel
                    _buildRecentDocumentsSection(summary),

                    const SizedBox(height: 22),

                    // Suggested Questions Section
                    _buildSuggestedQuestionsSection(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),

          // Floating "+ Add Document" Button
          Positioned(
            right: 18,
            bottom: 80,
            child: _buildAddDocumentButton(),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: bloc != null
          ? BlocBuilder<DocumentsBloc, DocumentsState>(
              bloc: bloc,
              builder: (context, state) => buildBody(state),
            )
          : buildBody(null),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  /// Top navigation bar with "Vault / Home" and header actions
  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vault',
              style: FontPalette.hW700S17.copyWith(
                color: const Color(0xFF0F172A),
              ),
            ),
            Text(
              'Home',
              style: FontPalette.hW500S12.copyWith(
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: _onAddDocument,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(
                    Icons.add_rounded,
                    size: 22,
                    color: Color(0xFF334155),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _buildAvatar(size: 32),
          ],
        ),
      ],
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: Color(0xFFDC2626),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: FontPalette.hW500S12.copyWith(
                color: const Color(0xFF991B1B),
              ),
            ),
          ),
          TextButton(
            onPressed: _onRefresh,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Retry',
              style: FontPalette.hW600S12.copyWith(
                color: const Color(0xFFDC2626),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Greeting "Good morning, User" with synced count and large avatar
  Widget _buildGreetingRow(_HomeSummary summary) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good morning, $_greetingName',
                style: FontPalette.hW700S22.copyWith(
                  color: const Color(0xFF0F172A),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Text(
                      'Personal Knowledge Vault',
                      style: FontPalette.hW400S12.copyWith(
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5),
                      child: Text(
                        '•',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Text(
                      '${summary.totalDocuments} items synced',
                      style: FontPalette.hW600S12.copyWith(
                        color: const Color(0xFF4F46E5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _buildAvatar(size: 46, showOnlineBadge: true),
      ],
    );
  }

  /// Interactive AI Search Bar with sparkle icon and mic
  Widget _buildAiSearchBar() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFF1F5F9),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          // Sparkle circular badge
          GestureDetector(
            onTap: () {
              setState(() {
                _prefilledAiQuery = _searchController.text.trim().isNotEmpty
                    ? _searchController.text.trim()
                    : null;
                _currentNavIndex = 2;
              });
            },
            child: Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: Color(0xFFEEF2FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 16,
                color: Color(0xFF6366F1),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (query) {
                if (query.trim().isNotEmpty) {
                  setState(() {
                    _prefilledAiQuery = query.trim();
                    _currentNavIndex = 2;
                  });
                }
              },
              style: FontPalette.hW500S13.copyWith(
                color: const Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                hintText: 'Ask your vault anything...',
                hintStyle: FontPalette.hW400S14.copyWith(
                  color: const Color(0xFF94A3B8),
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Listening for voice search...'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.mic_none_rounded,
                  size: 20,
                  color: Color(0xFF475569),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 3 Metric cards side-by-side: Documents, Folders, Storage
  Widget _buildMetricsRow(_HomeSummary summary) {
    return Row(
      children: [
        // Documents Card
        Expanded(
          child: _buildMetricCard(
            icon: Icons.description_outlined,
            iconColor: const Color(0xFF6366F1),
            iconBgColor: const Color(0xFFEEF2FF),
            topRightText: '+${summary.recentDelta}',
            topRightColor: const Color(0xFF0D9488),
            statValue: '${summary.totalDocuments}',
            label: 'Documents',
          ),
        ),
        const SizedBox(width: 10),

        // Folders Card
        Expanded(
          child: _buildMetricCard(
            icon: Icons.folder_outlined,
            iconColor: const Color(0xFF0D9488),
            iconBgColor: const Color(0xFFCCFBF1),
            topRightText: 'Tidy',
            topRightColor: const Color(0xFF475569),
            statValue: '${summary.totalFolders}',
            label: 'Folders',
          ),
        ),
        const SizedBox(width: 10),

        // Storage Card
        Expanded(
          child: _buildMetricCard(
            icon: Icons.cloud_outlined,
            iconColor: const Color(0xFF475569),
            iconBgColor: const Color(0xFFF1F5F9),
            topRightText: summary.storagePercentLabel,
            topRightColor: const Color(0xFF475569),
            statValue: summary.storageUsedLabel,
            label: summary.storageLimitLabel,
          ),
        ),
      ],
    );
  }

  /// Reusable Metric Card
  Widget _buildMetricCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String topRightText,
    required Color topRightColor,
    required String statValue,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF1F5F9),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: iconColor,
                ),
              ),
              Text(
                topRightText,
                style: FontPalette.hW600S11.copyWith(
                  color: topRightColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              statValue,
              style: FontPalette.hW700S20.copyWith(
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: FontPalette.hW500S12.copyWith(
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  /// Processing Pipeline banner card
  Widget _buildProcessingPipelineCard(_HomeSummary summary) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF1F5F9),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          color: Color(0xFFCCFBF1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.sync_rounded,
                          size: 18,
                          color: Color(0xFF0D9488),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        summary.processingCount > 0
                            ? '${summary.processingCount} documents processing'
                            : 'All documents indexed',
                        style: FontPalette.hW600S13.copyWith(
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCCFBF1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          summary.processingCount > 0 ? 'Active' : 'Ready',
                          style: FontPalette.hW600S11.copyWith(
                            color: const Color(0xFF0F766E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Opening document queue...'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: Text(
                  'Queue',
                  style: FontPalette.hW600S13.copyWith(
                    color: const Color(0xFF4F46E5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            summary.processingSubtitle,
            style: FontPalette.hW400S12.copyWith(
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: summary.processingProgress,
              minHeight: 5,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0D9488)),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Vector pipeline #104',
                style: FontPalette.hW400S11.copyWith(
                  color: const Color(0xFF64748B),
                ),
              ),
              Text(
                '${(summary.processingProgress * 100).round()}% complete',
                style: FontPalette.hW500S11.copyWith(
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Recent documents header and horizontal scrollable list
  Widget _buildRecentDocumentsSection(_HomeSummary summary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent documents',
              style: FontPalette.hW700S17.copyWith(
                color: const Color(0xFF0F172A),
              ),
            ),
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Viewing all documents...'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: Row(
                children: [
                  Text(
                    'See all',
                    style: FontPalette.hW600S12.copyWith(
                      color: const Color(0xFF4F46E5),
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: Color(0xFF4F46E5),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (summary.recentDocuments.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: Text(
              'No documents yet. Tap + Add Document to upload your first file.',
              style: FontPalette.hW400S13.copyWith(
                color: const Color(0xFF64748B),
              ),
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: summary.recentDocuments.map((item) {
                final title = (item.title != null && item.title!.trim().isNotEmpty)
                    ? item.title!
                    : (item.originalName ?? 'Untitled');
                final rawType = (item.type ?? '').toLowerCase();
                final lowerTitle = title.toLowerCase();

                final (fileType, iconColor, iconBgColor, icon) =
                    (rawType.contains('docx') ||
                            rawType.contains('word') ||
                            lowerTitle.endsWith('.docx'))
                        ? (
                            'DOC',
                            const Color(0xFF3B82F6),
                            const Color(0xFFDBEAFE),
                            Icons.article_outlined,
                          )
                        : (rawType.contains('txt') ||
                                rawType.contains('md') ||
                                rawType.contains('text') ||
                                lowerTitle.endsWith('.txt') ||
                                lowerTitle.endsWith('.md'))
                            ? (
                                'TXT',
                                const Color(0xFF475569),
                                const Color(0xFFF1F5F9),
                                Icons.description_outlined,
                              )
                            : (rawType == 'link')
                                ? (
                                    'LINK',
                                    const Color(0xFF0D9488),
                                    const Color(0xFFCCFBF1),
                                    Icons.link_rounded,
                                  )
                                : (
                                    'PDF',
                                    const Color(0xFFEF4444),
                                    const Color(0xFFFEE2E2),
                                    Icons.picture_as_pdf_outlined,
                                  );

                final subtitle = _HomeSummary.formatDate(
                  item.updatedAt ?? item.createdAt,
                );
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _buildDocumentCard(
                    fileType: fileType,
                    title: title,
                    subtitle: subtitle,
                    status: item.status ?? 'ready',
                    iconColor: iconColor,
                    iconBgColor: iconBgColor,
                    icon: icon,
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  /// Reusable Document card with status badge
  Widget _buildDocumentCard({
    required String fileType,
    required String title,
    required String subtitle,
    String status = 'ready',
    required Color iconColor,
    required Color iconBgColor,
    required IconData icon,
  }) {
    return Container(
      width: 215,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF1F5F9),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: iconColor,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: status.toLowerCase() == 'failed'
                      ? const Color(0xFFFEE2E2)
                      : status.toLowerCase() == 'processing' ||
                              status.toLowerCase() == 'uploaded'
                          ? const Color(0xFFFEF3C7)
                          : const Color(0xFFCCFBF1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      status.toLowerCase() == 'failed'
                          ? Icons.error_outline_rounded
                          : status.toLowerCase() == 'processing' ||
                                  status.toLowerCase() == 'uploaded'
                              ? Icons.hourglass_top_rounded
                              : Icons.check_circle_rounded,
                      size: 11,
                      color: status.toLowerCase() == 'failed'
                          ? const Color(0xFFDC2626)
                          : status.toLowerCase() == 'processing' ||
                                  status.toLowerCase() == 'uploaded'
                              ? const Color(0xFFD97706)
                              : const Color(0xFF0D9488),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      status.isEmpty
                          ? 'Ready'
                          : '${status[0].toUpperCase()}${status.substring(1).toLowerCase()}',
                      style: FontPalette.hW600S11.copyWith(
                        color: status.toLowerCase() == 'failed'
                            ? const Color(0xFF991B1B)
                            : status.toLowerCase() == 'processing' ||
                                    status.toLowerCase() == 'uploaded'
                                ? const Color(0xFFB45309)
                                : const Color(0xFF0F766E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FontPalette.hW600S13.copyWith(
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: FontPalette.hW400S11.copyWith(
              color: const Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }

  /// Suggested questions section
  Widget _buildSuggestedQuestionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.chevron_left_rounded,
              size: 20,
              color: Color(0xFF4F46E5),
            ),
            const SizedBox(width: 4),
            Text(
              'Suggested questions',
              style: FontPalette.hW700S16.copyWith(
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Column(
          children: _defaultSuggestedQuestions.map((question) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFF1F5F9),
                  width: 1.2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x060F172A),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _onQuestionTap(question),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            question,
                            style: FontPalette.hW500S13.copyWith(
                              color: const Color(0xFF334155),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.north_east_rounded,
                          size: 16,
                          color: Color(0xFF64748B),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Floating "+ Add Document" Button
  Widget _buildAddDocumentButton() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF3730A3),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x403730A3),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: _onAddDocument,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.add_rounded,
                  size: 20,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Text(
                  'Add Document',
                  style: FontPalette.hW700S14.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Bottom Navigation Bar: Home, Library, Ask AI, Settings
  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Color(0xFFF1F5F9),
            width: 1.2,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                icon: Icons.home_rounded,
                label: 'Home',
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.folder_outlined,
                label: 'Library',
              ),
              _buildNavItem(
                index: 2,
                icon: Icons.auto_awesome_outlined,
                label: 'Ask AI',
              ),
              _buildNavItem(
                index: 3,
                icon: Icons.tune_rounded,
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Bottom Navigation item
  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _currentNavIndex == index;
    final color = isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B);

    return InkWell(
      onTap: () {
        setState(() {
          _currentNavIndex = index;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 20,
            color: color,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: isSelected
                ? FontPalette.hW700S12.copyWith(
                    fontSize: 11,
                    color: color,
                  )
                : FontPalette.hW500S10.copyWith(
                    fontSize: 11,
                    color: color,
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _onLogout() async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);
    try {
      await (widget.onLogout?.call() ?? const AuthService().signOut());
      if (!mounted) return;
      GoRouter.maybeOf(context)?.go(login);
    } finally {
      if (mounted) {
        setState(() => _isLoggingOut = false);
      }
    }
  }

  Widget _buildSettingsScaffold() {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                style: FontPalette.hW700S22.copyWith(
                  color: const Color(0xFF0F172A),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Manage your Vault account and session',
                style: FontPalette.hW400S13.copyWith(
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 20),
              FutureBuilder<({String? email, String? displayName})>(
                future: const AuthSessionService().getStoredUserInfo(),
                builder: (context, snapshot) {
                  final displayName =
                      snapshot.data?.displayName ?? (_displayName.isNotEmpty ? _displayName : null);
                  final email = snapshot.data?.email ?? _userEmail;
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        _buildAvatar(size: 46, showOnlineBadge: true),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (displayName != null && displayName.isNotEmpty)
                                    ? displayName
                                    : 'Vault Member',
                                style: FontPalette.hW700S16.copyWith(
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              if (email != null && email.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  email,
                                  style: FontPalette.hW400S13.copyWith(
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _isLoggingOut ? null : _onLogout,
                  icon: _isLoggingOut
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(
                          Icons.logout_rounded,
                          color: Color(0xFFDC2626),
                          size: 20,
                        ),
                  label: Text(
                    _isLoggingOut ? 'Logging out...' : 'Log out',
                    style: FontPalette.hW700S14.copyWith(
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFECACA)),
                    backgroundColor: const Color(0xFFFEF2F2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  /// User avatar builder with graceful fallback and online indicator
  Widget _buildAvatar({required double size, bool showOnlineBadge = false}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF818CF8), Color(0xFF4F46E5)],
            ),
            border: Border.all(
              color: Colors.white,
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x140F172A),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.person_rounded,
              size: size * 0.62,
              color: Colors.white,
            ),
          ),
        ),
        if (showOnlineBadge)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                color: const Color(0xFF0D9488),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 1.8,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HomeSummary {
  final int totalDocuments;
  final int recentDelta;
  final int totalFolders;
  final String storageUsedLabel;
  final String storageLimitLabel;
  final String storagePercentLabel;
  final int processingCount;
  final double processingProgress;
  final String processingSubtitle;
  final List<Item> recentDocuments;

  const _HomeSummary({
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
  });

  factory _HomeSummary.initialFallback() {
    return _HomeSummary(
      totalDocuments: 24,
      recentDelta: 3,
      totalFolders: 6,
      storageUsedLabel: '120MB',
      storageLimitLabel: 'of 20 GB',
      storagePercentLabel: '0.6%',
      processingCount: 2,
      processingProgress: 0.65,
      processingSubtitle: 'Extracting text & generating vector emb...',
      recentDocuments: [
        Item(
          id: 1,
          title: 'Q3 Financial Summary.pdf',
          type: 'pdf',
          status: 'ready',
          updatedAt: DateTime.now(),
        ),
        Item(
          id: 2,
          title: 'Engineering Architecture.docx',
          type: 'docx',
          status: 'ready',
          updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ],
    );
  }

  factory _HomeSummary.fromItems(List<Item> items) {
    final totalBytes = items.fold<int>(0, (sum, item) => sum + (item.size ?? 0));
    final String storageUsedLabel;
    if (totalBytes >= 1024 * 1024) {
      storageUsedLabel =
          '${(totalBytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    } else if (totalBytes >= 1024) {
      storageUsedLabel = '${(totalBytes / 1024).toStringAsFixed(0)}KB';
    } else {
      storageUsedLabel = '${totalBytes}B';
    }

    const totalQuotaBytes = 20 * 1024 * 1024 * 1024;
    final percent = ((totalBytes / totalQuotaBytes) * 100).toStringAsFixed(1);

    final folderSet = items
        .map((item) => item.folder?.toString().trim() ?? '')
        .where((name) => name.isNotEmpty)
        .toSet();

    final now = DateTime.now();
    final recentDelta = items.where((item) {
      final dt = item.createdAt ?? item.updatedAt;
      return dt != null && now.difference(dt).inDays <= 7;
    }).length;

    final processingCount = items.where((item) {
      final s = (item.status ?? '').toLowerCase();
      return s == 'processing' || s == 'uploaded';
    }).length;

    final readyCount = items.where((item) {
      return (item.status ?? '').toLowerCase() == 'ready';
    }).length;

    final double processingProgress;
    if (items.isEmpty) {
      processingProgress = 0.0;
    } else if (processingCount == 0) {
      processingProgress = 1.0;
    } else {
      processingProgress = (readyCount / items.length).clamp(0.15, 0.95);
    }

    return _HomeSummary(
      totalDocuments: items.length,
      recentDelta: recentDelta,
      totalFolders: folderSet.length,
      storageUsedLabel: storageUsedLabel,
      storageLimitLabel: 'of 20 GB',
      storagePercentLabel: '$percent%',
      processingCount: processingCount,
      processingProgress: processingProgress,
      processingSubtitle: processingCount == 0
          ? (items.isEmpty
              ? 'No documents in your vault yet'
              : 'All documents indexed and ready')
          : 'Extracting text & generating vector emb...',
      recentDocuments: items.take(5).toList(),
    );
  }

  static String formatDate(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0 && date.day == now.day) {
      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';
      return 'Today, $hour:$minute $period';
    }
    if (diff.inDays <= 1 && now.day - date.day == 1) {
      return 'Yesterday';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    }
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
