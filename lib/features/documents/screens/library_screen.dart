import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_bloc.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_event.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_state.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/get_document/document_response.dart';
import 'package:knowledge_vault_app/features/documents/screens/add_document_screen.dart';
import 'package:knowledge_vault_app/features/documents/widgets/document_card.dart';
import 'package:knowledge_vault_app/features/documents/widgets/empty_state_preview.dart';
import 'package:knowledge_vault_app/features/documents/widgets/filter_chips_bar.dart';
import 'package:knowledge_vault_app/shared/app/enums/api_fetch_status.dart';
import 'package:knowledge_vault_app/shared/constants/font_palette.dart';
import 'package:knowledge_vault_app/shared/routes/routes.dart';

class LibraryScreen extends StatefulWidget {
  final ValueChanged<int>? onNavTap;
  final int currentNavIndex;

  const LibraryScreen({
    super.key,
    this.onNavTap,
    this.currentNavIndex = 1,
  });

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late List<Item> _localDocuments;
  String _selectedFilter = 'All';
  bool _isGridView = false;
  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();
  String _sortOption = 'Date (Recent)';

  static List<Item> get _fallbackItems => [
        Item(
          id: 1,
          title: 'Q3 Financial Summary.pdf',
          type: 'pdf',
          folder: 'Financials',
          status: 'ready',
          size: 50 * 1024 * 1024,
          updatedAt: DateTime(2026, 10, 15, 9, 42),
        ),
        Item(
          id: 2,
          title: 'Engineering Architecture v2.docx',
          type: 'docx',
          folder: 'Engineering',
          status: 'processing',
          size: 48 * 1024 * 1024,
          updatedAt: DateTime(2026, 10, 14, 15, 20),
        ),
        Item(
          id: 3,
          title: 'Draft Notes - Oct 14.txt',
          type: 'txt',
          folder: 'General',
          status: 'uploaded',
          size: 20 * 1024 * 1024,
          updatedAt: DateTime(2026, 10, 14, 10, 0),
        ),
        Item(
          id: 4,
          title: 'API Reference - Auth.link',
          type: 'link',
          folder: 'Engineering',
          status: 'ready',
          size: 2 * 1024 * 1024,
          updatedAt: DateTime(2026, 10, 12, 11, 15),
        ),
      ];

  @override
  void initState() {
    super.initState();
    _localDocuments = List.from(_fallbackItems);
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Filtered and sorted documents based on active category, search query & sort option
  List<Item> _getFilteredDocuments(List<Item> source) {
    final filtered = source.where((doc) {
      if (_selectedFilter == 'PDF' && doc.normalizedType != 'pdf') {
        return false;
      }
      if (_selectedFilter == 'DOCX' && doc.normalizedType != 'docx') {
        return false;
      }
      if (_selectedFilter == 'Notes' && doc.normalizedType != 'txt') {
        return false;
      }
      if (_selectedFilter == 'Links' && doc.normalizedType != 'link') {
        return false;
      }

      final query = _searchController.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        final matchesTitle = doc.displayTitle.toLowerCase().contains(query);
        final matchesFolder = doc.displayFolder.toLowerCase().contains(query);
        final matchesType = doc.normalizedType.toLowerCase().contains(query);
        return matchesTitle || matchesFolder || matchesType;
      }

      return true;
    }).toList();

    if (_sortOption == 'Date (Recent)') {
      filtered.sort((a, b) => (b.updatedAt ?? b.createdAt ?? DateTime(0))
          .compareTo(a.updatedAt ?? a.createdAt ?? DateTime(0)));
    } else if (_sortOption == 'Date (Oldest)') {
      filtered.sort((a, b) => (a.updatedAt ?? a.createdAt ?? DateTime(0))
          .compareTo(b.updatedAt ?? b.createdAt ?? DateTime(0)));
    } else if (_sortOption == 'Name (A-Z)') {
      filtered.sort((a, b) =>
          a.displayTitle.toLowerCase().compareTo(b.displayTitle.toLowerCase()));
    } else if (_sortOption == 'File Size (Largest)') {
      filtered.sort((a, b) => (b.size ?? 0).compareTo(a.size ?? 0));
    }

    return filtered;
  }

  /// Dynamic filter counts
  List<FilterChipData> _getFilterChips(List<Item> source) {
    final pdfCount = source.where((d) => d.normalizedType == 'pdf').length;
    final docxCount = source.where((d) => d.normalizedType == 'docx').length;
    final notesCount = source.where((d) => d.normalizedType == 'txt').length;
    final linksCount = source.where((d) => d.normalizedType == 'link').length;

    return [
      FilterChipData(label: 'All', count: source.length),
      FilterChipData(label: 'PDF', count: pdfCount),
      FilterChipData(label: 'DOCX', count: docxCount),
      FilterChipData(label: 'Notes', count: notesCount),
      FilterChipData(label: 'Links', count: linksCount),
    ];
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

  void _deleteDocument(Item doc) {
    final bloc = _maybeDocumentsBloc(context);
    if (bloc != null && doc.id != null) {
      bloc.add(DeleteDocumentEvent('${doc.id}'));
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Deleted "${doc.displayTitle}"'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final index = _localDocuments.indexOf(doc);
    setState(() {
      _localDocuments.remove(doc);
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${doc.displayTitle}"'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        action: SnackBarAction(
          label: 'Undo',
          textColor: const Color(0xFF5EEAD4),
          onPressed: () {
            if (index >= 0) {
              setState(() {
                _localDocuments.insert(index, doc);
              });
            }
          },
        ),
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final options = [
          'Date (Recent)',
          'Date (Oldest)',
          'Name (A-Z)',
          'File Size (Largest)',
        ];

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Sort Documents',
                    style: FontPalette.hW700S17.copyWith(
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ...options.map((option) {
                  final isSelected = _sortOption == option;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    title: Text(
                      option,
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0xFF4F46E5)
                            : const Color(0xFF0F172A),
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_rounded,
                            color: Color(0xFF4F46E5),
                          )
                        : null,
                    onTap: () {
                      setState(() {
                        _sortOption = option;
                      });
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDocumentOptions(Item doc) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          doc.displayTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FontPalette.hW700S16.copyWith(
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.open_in_new_rounded,
                      color: Color(0xFF334155)),
                  title: const Text('Open document'),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Opening ${doc.displayTitle}...')),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.share_outlined,
                      color: Color(0xFF334155)),
                  title: const Text('Share'),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Sharing ${doc.displayTitle}')),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.drive_file_rename_outline_rounded,
                      color: Color(0xFF334155)),
                  title: const Text('Rename'),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded,
                      color: Color(0xFFDC2626)),
                  title: const Text(
                    'Delete',
                    style: TextStyle(color: Color(0xFFDC2626)),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteDocument(doc);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = _maybeDocumentsBloc(context);

    Widget buildBody(DocumentsState? docState) {
      final sourceDocs = docState != null
          ? (docState.documents ?? const <Item>[])
          : _localDocuments;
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
                  bottom: 110,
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
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF4F46E5),
                          ),
                        ),
                      ),
                    if (isFailed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          docState?.errorMessage ?? 'Could not load documents',
                          style: FontPalette.hW500S12.copyWith(
                            color: const Color(0xFFDC2626),
                          ),
                        ),
                      ),

                    // Top App Bar
                    _buildTopBar(),

                    const SizedBox(height: 18),

                    // Large Title & Right-side Controls
                    _buildTitleSection(),

                    // Expandable Search Bar
                    if (_isSearchVisible) ...[
                      const SizedBox(height: 14),
                      _buildSearchBar(),
                    ],

                    const SizedBox(height: 18),

                    // Horizontal Filter Chips
                    _buildFilterChips(sourceDocs),

                    const SizedBox(height: 14),

                    // Sort by & Document Count Row
                    _buildSortAndSummaryRow(sourceDocs),

                    const SizedBox(height: 12),

                    // Document List or Grid
                    _buildDocumentSection(sourceDocs),

                    const SizedBox(height: 12),

                    // Empty State Layout Preview
                    EmptyStatePreview(
                      initiallyExpanded: sourceDocs.isEmpty,
                      onAddDocument: _onAddDocument,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Floating "+ Add" Button
          Positioned(
            right: 18,
            bottom: 82,
            child: _buildAddPillButton(),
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

  /// Top App Bar: Vault Icon & Text + Add Button + Profile Picture
  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left: Vault Icon + Title
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                  width: 1.2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A0F172A),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.folder_copy_outlined,
                  size: 20,
                  color: Color(0xFF3B82F6),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vault',
                  style: FontPalette.hW700S17.copyWith(
                    color: const Color(0xFF0F172A),
                    fontSize: 16,
                  ),
                ),
                Text(
                  'Library',
                  style: FontPalette.hW500S12.copyWith(
                    color: const Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),

        // Right: Plus button + Circular Profile Picture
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
                    Icons.add,
                    size: 22,
                    color: Color(0xFF334155),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _buildProfileAvatar(size: 34),
          ],
        ),
      ],
    );
  }

  /// Profile Avatar matching the curly-haired user in the screenshot
  Widget _buildProfileAvatar({required double size}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: Container(
          color: const Color(0xFF6366F1),
          child: Center(
            child: Icon(
              Icons.person,
              size: size * 0.7,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  /// Title Section: "Library", Subtitle, Search button, List/Grid switch
  Widget _buildTitleSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Title & Subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Library',
                style: FontPalette.hW800S26.copyWith(
                  color: const Color(0xFF0F172A),
                  fontSize: 27,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Your synced personal repository',
                style: FontPalette.hW500S13.copyWith(
                  color: const Color(0xFF64748B),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),

        // Actions: Search + List/Grid toggle pill
        Row(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  setState(() {
                    _isSearchVisible = !_isSearchVisible;
                    if (!_isSearchVisible) {
                      _searchController.clear();
                    }
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    _isSearchVisible ? Icons.close_rounded : Icons.search,
                    size: 22,
                    color: const Color(0xFF475569),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            _buildViewTogglePill(),
          ],
        ),
      ],
    );
  }

  /// List/Grid View Switcher Pill
  Widget _buildViewTogglePill() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // List View Toggle Button
          GestureDetector(
            onTap: () {
              if (_isGridView) {
                setState(() => _isGridView = false);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
              decoration: BoxDecoration(
                color: !_isGridView ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: !_isGridView
                    ? const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                Icons.view_agenda_outlined,
                size: 16,
                color: !_isGridView
                    ? const Color(0xFF4F46E5)
                    : const Color(0xFF64748B),
              ),
            ),
          ),

          // Grid View Toggle Button
          GestureDetector(
            onTap: () {
              if (!_isGridView) {
                setState(() => _isGridView = true);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
              decoration: BoxDecoration(
                color: _isGridView ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: _isGridView
                    ? const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                Icons.grid_view_rounded,
                size: 16,
                color: _isGridView
                    ? const Color(0xFF4F46E5)
                    : const Color(0xFF64748B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Expandable Search Bar
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Search by title, folder or tag...',
          hintStyle: FontPalette.hW400S13.copyWith(
            color: const Color(0xFF94A3B8),
          ),
          prefixIcon: const Icon(
            Icons.search,
            size: 20,
            color: Color(0xFF94A3B8),
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  /// Horizontal category filter chips
  Widget _buildFilterChips(List<Item> source) {
    return SizedBox(
      height: 38,
      child: FilterChipsBar(
        filters: _getFilterChips(source),
        selectedFilter: _selectedFilter,
        onFilterSelected: (filter) {
          setState(() {
            _selectedFilter = filter;
          });
        },
      ),
    );
  }

  /// Sort and Summary Row: "Sorted by Date (Recent)" and "24 docs • 120 MB"
  Widget _buildSortAndSummaryRow(List<Item> source) {
    final totalBytes = source.fold<int>(0, (sum, d) => sum + (d.size ?? 0));
    final sizeLabel = totalBytes >= 1024 * 1024
        ? '${(totalBytes / (1024 * 1024)).round()} MB'
        : '${(totalBytes / 1024).ceil()} KB';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Sort Button
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: _showSortSheet,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Row(
                children: [
                  const Icon(
                    Icons.swap_vert_rounded,
                    size: 16,
                    color: Color(0xFF334155),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Sorted by $_sortOption',
                    style: FontPalette.hW600S12.copyWith(
                      color: const Color(0xFF334155),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: Color(0xFF64748B),
                  ),
                ],
              ),
            ),
          ),

          // Total docs and size
          Text(
            '${source.length} docs • $sizeLabel',
            style: FontPalette.hW500S12.copyWith(
              color: const Color(0xFF64748B),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// Document Section: List or Grid view
  Widget _buildDocumentSection(List<Item> source) {
    final docs = _getFilteredDocuments(source);

    if (docs.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        alignment: Alignment.center,
        child: Text(
          'No documents match your filter.',
          style: FontPalette.hW500S13.copyWith(
            color: const Color(0xFF64748B),
          ),
        ),
      );
    }

    if (_isGridView) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: docs.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.88,
        ),
        itemBuilder: (context, index) {
          final doc = docs[index];
          return _buildGridCard(doc);
        },
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        return DocumentCard(
          key: ValueKey(doc.id ?? doc.displayTitle),
          document: doc,
          isSwipedPreview: false,
          onDelete: () => _deleteDocument(doc),
          onMoreOptions: () => _showDocumentOptions(doc),
        );
      },
    );
  }

  /// Compact Grid Card for Grid View mode
  Widget _buildGridCard(Item doc) {
    final typeColor = switch (doc.normalizedType) {
      'docx' => const Color(0xFF3B82F6),
      'txt' => const Color(0xFF64748B),
      'link' => const Color(0xFF0D9488),
      _ => const Color(0xFFEF4444),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF1F5F9),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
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
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: doc.iconContainerBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: doc.iconContainerBorder,
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Icon(
                    doc.normalizedType == 'pdf'
                        ? Icons.insert_drive_file_outlined
                        : doc.normalizedType == 'docx'
                            ? Icons.description_outlined
                            : doc.normalizedType == 'txt'
                                ? Icons.sticky_note_2_outlined
                                : Icons.link_rounded,
                    size: 20,
                    color: typeColor,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_vert_rounded, size: 18),
                color: const Color(0xFF64748B),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => _showDocumentOptions(doc),
              ),
            ],
          ),
          const Spacer(),
          Text(
            doc.displayTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: FontPalette.hW700S14.copyWith(
              color: const Color(0xFF0F172A),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            doc.displayFolder,
            style: FontPalette.hW500S11.copyWith(
              color: const Color(0xFF0D9488),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            doc.dateDisplay,
            style: FontPalette.hW400S11.copyWith(
              color: const Color(0xFF94A3B8),
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }

  /// Floating "+ Add" pill button matching the screenshot
  Widget _buildAddPillButton() {
    return Material(
      color: const Color(0xFF4F46E5),
      borderRadius: BorderRadius.circular(28),
      elevation: 6,
      shadowColor: const Color(0x404F46E5),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: _onAddDocument,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.add_rounded,
                size: 22,
                color: Colors.white,
              ),
              const SizedBox(width: 5),
              Text(
                'Add',
                style: FontPalette.hW700S14.copyWith(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Bottom Navigation Bar with Home, Library (active), Ask AI, Settings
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
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Home',
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.folder_outlined,
                activeIcon: Icons.folder_rounded,
                label: 'Library',
              ),
              _buildNavItem(
                index: 2,
                icon: Icons.auto_awesome_outlined,
                activeIcon: Icons.auto_awesome_rounded,
                label: 'Ask AI',
              ),
              _buildNavItem(
                index: 3,
                icon: Icons.tune_rounded,
                activeIcon: Icons.tune_rounded,
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isSelected = widget.currentNavIndex == index;
    final color =
        isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B);

    return InkWell(
      onTap: () {
        if (widget.onNavTap != null) {
          widget.onNavTap!(index);
        } else {
          if (index == 0) context.go(home);
          if (index == 1) context.go(library);
          if (index == 2) context.go(askAi);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected ? activeIcon : icon,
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
}
