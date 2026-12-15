import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_bloc.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_event.dart';
import 'package:knowledge_vault_app/features/documents/bloc/documents_state.dart';
import 'package:knowledge_vault_app/shared/constants/font_palette.dart';

class PickedUploadFile {
  final String name;
  final List<int> bytes;

  const PickedUploadFile({required this.name, required this.bytes});
}

class AddDocumentScreen extends StatefulWidget {
  final Future<PickedUploadFile?> Function()? filePicker;

  const AddDocumentScreen({
    super.key,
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

  String? _selectedFolder;
  PickedUploadFile? _selectedFile;
  String? _localErrorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeDocumentsBloc(context)?.add(ResetUploadStateEvent());
    });
  }

  DocumentsBloc? _maybeDocumentsBloc(BuildContext context) {
    try {
      return BlocProvider.of<DocumentsBloc>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _customFolderController.dispose();
    super.dispose();
  }

  Future<void> _pickFile(DocumentUploadStage stage) async {
    if (stage == DocumentUploadStage.uploading ||
        stage == DocumentUploadStage.processing) {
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
        _localErrorMessage =
            'File picker plugin is not registered yet. Stop the app and run a full rebuild (flutter run).';
      });
      return;
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _localErrorMessage = 'Could not open file picker: $e';
      });
      return;
    }

    if (picked == null || !mounted) return;
    _maybeDocumentsBloc(context)?.add(ResetUploadStateEvent());
    setState(() {
      _selectedFile = picked;
      _localErrorMessage = null;
      if (_titleController.text.trim().isEmpty) {
        final dotIndex = picked!.name.lastIndexOf('.');
        _titleController.text = dotIndex > 0
            ? picked.name.substring(0, dotIndex)
            : picked.name;
      }
    });
  }

  void _uploadDocument() {
    final file = _selectedFile;
    if (file == null) {
      setState(() {
        _localErrorMessage = 'Please select a .pdf, .txt, or .md file first.';
      });
      return;
    }

    if (file.bytes.length > 20 * 1024 * 1024) {
      setState(() {
        _localErrorMessage = 'File size exceeds the 20 MB limit.';
      });
      return;
    }

    final bloc = _maybeDocumentsBloc(context);
    if (bloc == null) {
      setState(() {
        _localErrorMessage = 'DocumentsBloc is not available in context.';
      });
      return;
    }

    final customFolder = _customFolderController.text.trim();
    final folder = customFolder.isNotEmpty ? customFolder : _selectedFolder;
    final rawTitle = _titleController.text.trim();
    final title = rawTitle.isNotEmpty ? rawTitle : null;

    setState(() {
      _localErrorMessage = null;
    });

    bloc.add(
      UploadDocumentEvent(
        bytes: file.bytes,
        filename: file.name,
        title: title,
        folder: folder,
      ),
    );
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
    final bloc = _maybeDocumentsBloc(context);

    Widget buildContent(DocumentsState docState) {
      final stage = docState.uploadStage;
      final isBusy = stage == DocumentUploadStage.uploading ||
          stage == DocumentUploadStage.processing;
      final errorMessage = _localErrorMessage ?? docState.uploadError;

      return SafeArea(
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
              _buildFilePickerCard(isBusy, stage),

              const SizedBox(height: 16),

              // Document Metadata Card
              _buildDetailsCard(isBusy),

              if (stage != DocumentUploadStage.idle) ...[
                const SizedBox(height: 16),
                _buildProgressCard(docState),
              ],

              if (errorMessage != null) ...[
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
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: Color(0xFFDC2626),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          errorMessage,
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
                      : (stage == DocumentUploadStage.ready
                            ? () => Navigator.of(context).maybePop(true)
                            : _uploadDocument),
                  icon: Icon(
                    stage == DocumentUploadStage.ready
                        ? Icons.check_circle_rounded
                        : Icons.cloud_upload_outlined,
                    size: 20,
                  ),
                  label: Text(
                    stage == DocumentUploadStage.ready
                        ? 'Done'
                        : isBusy
                        ? 'Uploading...'
                        : 'Upload to Vault',
                    style: FontPalette.hW700S14.copyWith(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: stage == DocumentUploadStage.ready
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
      );
    }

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
      body: bloc != null
          ? BlocBuilder<DocumentsBloc, DocumentsState>(
              bloc: bloc,
              builder: (context, state) => buildContent(state),
            )
          : buildContent(const DocumentsState()),
    );
  }

  Widget _buildFilePickerCard(bool isBusy, DocumentUploadStage stage) {
    final file = _selectedFile;
    return GestureDetector(
      onTap: isBusy ? null : () => _pickFile(stage),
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
                    onPressed: isBusy ? null : () => _pickFile(stage),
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
            'Document Title (Optional)',
            style: FontPalette.hW600S13.copyWith(
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _titleController,
            enabled: !isBusy,
            maxLength: 200,
            decoration: InputDecoration(
              hintText: 'Defaults to filename without extension',
              counterText: '',
              hintStyle: FontPalette.hW400S13.copyWith(
                color: const Color(0xFF94A3B8),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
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
            'Folder (Optional)',
            style: FontPalette.hW600S13.copyWith(
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _presetFolders.map((folder) {
              final isSelected =
                  _selectedFolder == folder &&
                  _customFolderController.text.trim().isEmpty;
              return ChoiceChip(
                label: Text(folder),
                selected: isSelected,
                onSelected: isBusy
                    ? null
                    : (_) {
                        setState(() {
                          _selectedFolder = isSelected ? null : folder;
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
            maxLength: 100,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Or type a custom folder name (optional)...',
              counterText: '',
              hintStyle: FontPalette.hW400S13.copyWith(
                color: const Color(0xFF94A3B8),
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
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

  Widget _buildProgressCard(DocumentsState docState) {
    final stage = docState.uploadStage;
    final percent = (docState.uploadProgress * 100).round();
    final isReady = stage == DocumentUploadStage.ready;
    final isFailed = stage == DocumentUploadStage.failed;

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
                  docState.uploadMessage ?? 'Uploading...',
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
              value: stage == DocumentUploadStage.processing
                  ? null
                  : docState.uploadProgress,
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
            done: stage == DocumentUploadStage.processing || isReady,
            active: stage == DocumentUploadStage.uploading,
          ),
          const SizedBox(height: 4),
          _buildStepRow(
            label: '2. Extract text & chunk content',
            done: isReady,
            active: stage == DocumentUploadStage.processing,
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
