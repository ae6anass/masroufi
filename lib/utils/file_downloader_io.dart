import 'dart:io';
import 'dart:typed_data';
import 'file_downloader.dart';

Future<FileSaveResult> saveExportedFileImpl({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) async {
  final dir = _resolveTargetDirectory();
  final file = File('${dir.path}${Platform.pathSeparator}$fileName');
  await file.writeAsBytes(bytes, flush: true);
  return FileSaveResult(
    fileName: fileName,
    savedPath: file.path,
  );
}

Directory _resolveTargetDirectory() {
  final candidates = <String>[
    if (Platform.isAndroid) '/storage/emulated/0/Download',
    if (Platform.environment['HOME'] != null)
      '${Platform.environment['HOME']}${Platform.pathSeparator}Downloads',
    if (Platform.environment['USERPROFILE'] != null)
      '${Platform.environment['USERPROFILE']}${Platform.pathSeparator}Downloads',
  ];

  for (final path in candidates) {
    final dir = Directory(path);
    if (dir.existsSync()) {
      try {
        final probe = File(
          '${dir.path}${Platform.pathSeparator}.masroufi_write_probe',
        );
        probe.writeAsBytesSync(const []);
        probe.deleteSync();
        return dir;
      } catch (_) {
        // Passer au dossier suivant si non accessible en écriture.
      }
    }
  }
  return Directory.systemTemp;
}
