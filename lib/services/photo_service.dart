import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class PhotoService {
  final _picker = ImagePicker();

  /// Devolve o valor a ser salvo em `Letter.photoPath`:
  /// - no Android: o caminho do arquivo copiado para a pasta de documentos do app;
  /// - no Flutter Web: a própria imagem em base64 (`data:image/...`), porque o
  ///   navegador não tem sistema de arquivos e o `path_provider` não funciona lá.
  Future<String?> pickPhoto({bool fromCamera = true}) async {
    final picked = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      // No web a imagem vai para o localStorage (limite de ~5 MB), então ela é menor.
      maxWidth: kIsWeb ? 1000 : 1600,
      imageQuality: kIsWeb ? 70 : 80,
    );
    if (picked == null) return null;

    if (kIsWeb) {
      final bytes = await picked.readAsBytes();
      final mime = picked.mimeType ?? 'image/jpeg';
      return 'data:$mime;base64,${base64Encode(bytes)}';
    }

    // A foto é copiada para a pasta de documentos do app porque o arquivo
    // devolvido pelo image_picker fica no cache e pode ser apagado pelo Android.
    final dir = await getApplicationDocumentsDirectory();
    final path =
        '${dir.path}/carta_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(picked.path).copy(path);
    return path;
  }

  Future<void> deletePhoto(String? path) async {
    // Fotos em base64 (web) ficam dentro da carta: somem junto com ela.
    if (path == null || isInline(path)) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  static bool isInline(String photo) => photo.startsWith('data:');
}
