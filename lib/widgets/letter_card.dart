import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/letter.dart';
import 'letter_photo.dart';
import 'status_chip.dart';

class LetterCard extends StatelessWidget {
  final Letter letter;
  final String correspondentName;
  final VoidCallback onTap;

  const LetterCard({
    super.key,
    required this.letter,
    required this.correspondentName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: _thumbnail(context),
        title: Text(letter.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '$correspondentName · ${DateFormat('dd/MM/yyyy').format(letter.date)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: StatusChip(status: letter.status),
      ),
    );
  }

  Widget _thumbnail(BuildContext context) {
    final icon = CircleAvatar(
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      child: const Icon(Icons.mail_outline),
    );
    if (letter.photoPath == null) return icon;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LetterPhoto(
        photo: letter.photoPath!,
        width: 48,
        height: 48,
        fallback: icon,
      ),
    );
  }
}
