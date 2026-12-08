import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/letter.dart';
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
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: const Icon(Icons.mail_outline),
        ),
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
}
