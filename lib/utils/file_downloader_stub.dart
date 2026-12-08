import 'dart:typed_data';
import 'file_downloader.dart';

Future<FileSaveResult> saveExportedFileImpl({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) {
  throw UnsupportedError('Export non supporté sur cette plateforme.');
}
