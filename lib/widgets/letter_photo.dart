import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import '../services/photo_service.dart';

/// Mostra a foto de uma carta, seja um arquivo (Android) ou base64 (web).
class LetterPhoto extends StatelessWidget {
  final String photo;
  final double? width;
  final double? height;
  final Widget fallback;

  const LetterPhoto({
    super.key,
    required this.photo,
    this.width,
    this.height,
    this.fallback = const Text('Foto não encontrada'),
  });

  @override
  Widget build(BuildContext context) {
    Widget error(BuildContext c, Object e, StackTrace? s) => fallback;

    if (PhotoService.isInline(photo)) {
      final data = photo.substring(photo.indexOf(',') + 1);
      return Image.memory(
        base64Decode(data),
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: error,
      );
    }
    return Image.file(
      File(photo),
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: error,
    );
  }
}
