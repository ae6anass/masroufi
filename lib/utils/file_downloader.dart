import 'dart:typed_data';
import 'file_downloader_stub.dart'
    if (dart.library.js_interop) 'file_downloader_web.dart'
    if (dart.library.io) 'file_downloader_io.dart' as impl;

class FileSaveResult {
  final String fileName;
  final String? savedPath;
  final bool triggeredBrowserDownload;

  const FileSaveResult({
    required this.fileName,
    this.savedPath,
    this.triggeredBrowserDownload = false,
  });
}

/// Enregistre ou télécharge des octets (PDF / CSV) selon la plateforme.
Future<FileSaveResult> saveExportedFile({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) {
  return impl.saveExportedFileImpl(
    bytes: bytes,
    fileName: fileName,
    mimeType: mimeType,
  );
}
