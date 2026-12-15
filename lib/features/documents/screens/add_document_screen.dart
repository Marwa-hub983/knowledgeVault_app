import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_bloc.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_event.dart';
import 'package:knowledge_vault_app/features/documents/domain/models/document_response.dart';
import 'package:knowledge_vault_app/shared/config/api_endpoints.dart';
import 'package:knowledge_vault_app/shared/constants/font_palette.dart';
import 'package:knowledge_vault_app/shared/services/network_provider.dart';

class PickedUploadFile {
  final String name;
  final List<int> bytes;

  const PickedUploadFile({required this.name, required this.bytes});
}

enum _UploadStage {
  idle,
  uploading,
  processing,
  ready,
  failed,
}

class AddDocumentScreen extends StatefulWidget {
  final NetworkProvider? networkProvider;
  final Future<PickedUploadFile?> Function()? filePicker;

  const AddDocumentScreen({
    super.key,
    this.networkProvider,
    this.filePicker,
  });

  @override
  State<AddDocumentScreen> createState() => _AddDocumentScreenState();
}

class _AddDocumentScreenState extends State<AddDocumentScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _customFolderController = TextEditingController();

  final List<String> _presetFolders = const [
    'General',
    'Financials',
    'Engineering',
    'Research',
  ];

  String _selectedFolder = 'General';
  PickedUploadFile? _selectedFile;
  _UploadStage _stage = _UploadStage.idle;
  double _uploadProgress = 0.0;
  String? _statusMessage;
  String? _errorMessage;

  late final NetworkProvider _network =
      widget.networkProvider ?? NetworkProvider();

  @override
  void dispose() {
    _titleController.dispose();
    _customFolderController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    if (_stage == _UploadStage.uploading || _stage == _UploadStage.processing) {
      return;
    }

    PickedUploadFile? picked;
    try {
      if (widget.filePicker != null) {
        picked = await widget.filePicker!();
      } else {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['pdf', 'txt', 'md'],
          withData: true,
        );
        if (result != null && result.files.isNotEmpty) {
          final file = result.files.first;
          if (file.bytes != null) {
            picked = PickedUploadFile(name: file.name, bytes: file.bytes!);
          }
        }
      }
    } on MissingPluginException {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'File picker plugin is not registered yet. Stop the app and run a full rebuild (flutter run).';
      });
      return;
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not open file picker: $e';
      });
      return;
    }

    if (picked == null || !mounted) return;
    setState(() {
      _selectedFile = picked;
      _errorMessage = null;
      _stage = _UploadStage.idle;
      _uploadProgress = 0.0;
      if (_titleController.text.trim().isEmpty) {
        _titleController.text = picked!.name;
      }
    });
  }

  Future<void> _uploadDocument() async {
    final file = _selectedFile;
    if (file == null) {
      setState(() {
        _errorMessage = 'Please select a .pdf, .txt, or .md file first.';
      });
      return;
    }

    final customFolder = _customFolderController.text.trim();
    final folder = customFolder.isNotEmpty ? customFolder : _selectedFolder;
    final title = _titleController.text.trim().isNotEmpty
        ? _titleController.text.trim()
        : file.name;

    setState(() {
      _stage = _UploadStage.uploading;
      _uploadProgress = 0.0;
      _statusMessage = 'Uploading ${file.name}...';
      _errorMessage = null;
    });

    try {
      final decoded = await _network.uploadFile(
        ApiEndpoints.documents,
        bytes: file.bytes,
        filename: file.name,
        fields: {
          'title': title,
          'folder': folder,
        },
        onSendProgress: (sent, total) {
          if (!mounted || total <= 0) return;
          setState(() {
            _uploadProgress = (sent / total).clamp(0.0, 1.0);
          });
        },
      );

      final Map<String, dynamic> docMap;
      if (decoded is Map<String, dynamic>) {
        docMap = decoded['document'] is Map<String, dynamic>
            ? decoded['document'] as Map<String, dynamic>
            : decoded;
      } else {
        throw const ApiException('Unexpected upload response format');
      }

      final uploadedItem = Item.fromJson(docMap);

      if (!mounted) return;
      setState(() {
        _uploadProgress = 1.0;
        _stage = _UploadStage.processing;
        _statusMessage = 'Extracting text & generating embeddings...';
      });

      // Refresh HomeScreen DocumentsBloc immediately so the new document appears.
      _refreshDocumentsBloc();

      // Poll ingestion status if backend returned a document ID.
      if (uploadedItem.id != null) {
        await _pollStatus('${uploadedItem.id}');
      } else {
        setState(() {
          _stage = _UploadStage.ready;
          _statusMessage = 'Document uploaded to your vault.';
        });
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _UploadStage.failed;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _UploadStage.failed;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _pollStatus(String docId) async {
    for (var i = 0; i < 15; i++) {
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      try {
        final res = await _network.get(ApiEndpoints.documentStatus(docId));
        final status = (res is Map<String, dynamic>
                ? res['status']?.toString()
                : null)
            ?.toLowerCase();

        if (status == 'ready') {
          _refreshDocumentsBloc();
          if (!mounted) return;
          setState(() {
            _stage = _UploadStage.ready;
            _statusMessage = 'Indexed and ready for AI search!';
          });
          return;
        }
        if (status == 'failed') {
          if (!mounted) return;
          setState(() {
            _stage = _UploadStage.failed;
            _errorMessage = 'Document indexing failed on the server.';
          });
          return;
        }
      } catch (_) {
        // Keep polling transiently if status endpoint is briefly busy.
      }
    }

    // If still processing after polling window, mark ready for user to return.
    _refreshDocumentsBloc();
    if (!mounted) return;
    setState(() {
      _stage = _UploadStage.ready;
      _statusMessage = 'Uploaded! Indexing continues in the background.';
    });
  }

  void _refreshDocumentsBloc() {
    try {
      BlocProvider.of<DocumentsBloc>(context, listen: false)
          .add(FetchDocumentsEvent());
    } catch (_) {
      // DocumentsBloc not present in standalone widget test.
    }
  }

  String _formatBytes(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '$bytes B';
  }

  @override
  Widget build(BuildContext context) {
    final isBusy =
        _stage == _UploadStage.uploading || _stage == _UploadStage.processing;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          'Add Document',
          style: FontPalette.hW700S17.copyWith(color: const Color(0xFF0F172A)),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upload PDF, TXT, or Markdown files to index into your Personal Knowledge Vault.',
                style: FontPalette.hW400S13.copyWith(
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 18),

              // File Picker Card
              _buildFilePickerCard(isBusy),

              const SizedBox(height: 16),

              // Document Metadata Card
              _buildDetailsCard(isBusy),

              if (_stage != _UploadStage.idle) ...[
                const SizedBox(height: 16),
                _buildProgressCard(),
              ],

              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded,
                          size: 18, color: Color(0xFFDC2626)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: FontPalette.hW500S12.copyWith(
                            color: const Color(0xFF991B1B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Primary CTA Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: isBusy
                      ? null
                      : (_stage == _UploadStage.ready
                          ? () => Navigator.of(context).maybePop(true)
                          : _uploadDocument),
                  icon: Icon(
                    _stage == _UploadStage.ready
                        ? Icons.check_circle_rounded
                        : Icons.cloud_upload_outlined,
                    size: 20,
                  ),
                  label: Text(
                    _stage == _UploadStage.ready
                        ? 'Done'
                        : isBusy
                            ? 'Uploading...'
                            : 'Upload to Vault',
                    style: FontPalette.hW700S14.copyWith(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _stage == _UploadStage.ready
                        ? const Color(0xFF0D9488)
                        : const Color(0xFF4F46E5),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFA5B4FC),
                    elevation: 0,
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
    );
  }

  Widget _buildFilePickerCard(bool isBusy) {
    final file = _selectedFile;
    return GestureDetector(
      onTap: isBusy ? null : _pickFile,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: file != null
                ? const Color(0xFF4F46E5)
                : const Color(0xFFE2E8F0),
            width: file != null ? 1.5 : 1.2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x080F172A),
              blurRadius: 12,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: file == null
            ? Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.upload_file_rounded,
                      size: 26,
                      color: Color(0xFF4F46E5),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tap to select a file',
                    style: FontPalette.hW700S16.copyWith(
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Supports .pdf, .txt, .md (up to 20 MB)',
                    style: FontPalette.hW400S12.copyWith(
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.insert_drive_file_outlined,
                      color: Color(0xFF4F46E5),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FontPalette.hW700S14.copyWith(
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _formatBytes(file.bytes.length),
                          style: FontPalette.hW400S12.copyWith(
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: isBusy ? null : _pickFile,
                    child: Text(
                      'Change',
                      style: FontPalette.hW600S13.copyWith(
                        color: const Color(0xFF4F46E5),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildDetailsCard(bool isBusy) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.2),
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
          Text(
            'Document Title',
            style: FontPalette.hW600S13.copyWith(
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _titleController,
            enabled: !isBusy,
            decoration: InputDecoration(
              hintText: 'e.g. Q4 Financial Report',
              hintStyle: FontPalette.hW400S13.copyWith(
                color: const Color(0xFF94A3B8),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Folder',
            style: FontPalette.hW600S13.copyWith(
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _presetFolders.map((folder) {
              final isSelected = _selectedFolder == folder &&
                  _customFolderController.text.trim().isEmpty;
              return ChoiceChip(
                label: Text(folder),
                selected: isSelected,
                onSelected: isBusy
                    ? null
                    : (_) {
                        setState(() {
                          _selectedFolder = folder;
                          _customFolderController.clear();
                        });
                      },
                selectedColor: const Color(0xFFEEF2FF),
                labelStyle: FontPalette.hW600S12.copyWith(
                  color: isSelected
                      ? const Color(0xFF4F46E5)
                      : const Color(0xFF475569),
                ),
                side: BorderSide(
                  color: isSelected
                      ? const Color(0xFF4F46E5)
                      : const Color(0xFFE2E8F0),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _customFolderController,
            enabled: !isBusy,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Or type a custom folder name...',
              hintStyle: FontPalette.hW400S13.copyWith(
                color: const Color(0xFF94A3B8),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
    final percent = (_uploadProgress * 100).round();
    final isReady = _stage == _UploadStage.ready;
    final isFailed = _stage == _UploadStage.failed;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isReady
              ? const Color(0xFF99F6E4)
              : isFailed
                  ? const Color(0xFFFECACA)
                  : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isReady
                    ? Icons.check_circle_rounded
                    : isFailed
                        ? Icons.error_outline_rounded
                        : Icons.sync_rounded,
                size: 18,
                color: isReady
                    ? const Color(0xFF0D9488)
                    : isFailed
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF4F46E5),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _statusMessage ?? 'Uploading...',
                  style: FontPalette.hW600S13.copyWith(
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: FontPalette.hW600S12.copyWith(
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _stage == _UploadStage.processing ? null : _uploadProgress,
              minHeight: 6,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: AlwaysStoppedAnimation<Color>(
                isReady
                    ? const Color(0xFF0D9488)
                    : isFailed
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF4F46E5),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildStepRow(
            label: '1. Upload file to Vault',
            done: _stage == _UploadStage.processing || isReady,
            active: _stage == _UploadStage.uploading,
          ),
          const SizedBox(height: 4),
          _buildStepRow(
            label: '2. Extract text & chunk content',
            done: isReady,
            active: _stage == _UploadStage.processing,
          ),
          const SizedBox(height: 4),
          _buildStepRow(
            label: '3. Vector indexing ready',
            done: isReady,
            active: false,
          ),
        ],
      ),
    );
  }

  Widget _buildStepRow({
    required String label,
    required bool done,
    required bool active,
  }) {
    return Row(
      children: [
        Icon(
          done
              ? Icons.check_circle_rounded
              : active
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
          size: 14,
          color: done
              ? const Color(0xFF0D9488)
              : active
                  ? const Color(0xFF4F46E5)
                  : const Color(0xFFCBD5E1),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: FontPalette.hW400S12.copyWith(
            color: done || active
                ? const Color(0xFF0F172A)
                : const Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }
}
