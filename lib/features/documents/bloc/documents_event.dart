import 'package:equatable/equatable.dart';

class DocumentsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchDocumentsEvent extends DocumentsEvent {}


class UploadDocumentEvent extends DocumentsEvent {
  final List<int> bytes;
  final String filename;
  final String? title;
  final String? folder;

  UploadDocumentEvent({
    required this.bytes,
    required this.filename,
    this.title,
    this.folder,
  });

  @override
  List<Object?> get props => [bytes, filename, title, folder];
}

class ResetUploadStateEvent extends DocumentsEvent {}

class DeleteDocumentEvent extends DocumentsEvent {
  final String id;

  DeleteDocumentEvent(this.id);

  @override
  List<Object?> get props => [id];
}
