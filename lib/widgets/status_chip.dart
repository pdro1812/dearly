import 'package:flutter/material.dart';

import '../models/letter.dart';

class StatusChip extends StatelessWidget {
  final LetterStatus status;

  const StatusChip({super.key, required this.status});

  Color get _color => switch (status) {
    LetterStatus.rascunho => Colors.grey.shade600,
    LetterStatus.enviada => const Color(0xFF8B0000),
    LetterStatus.recebida => Colors.green.shade700,
  };

  IconData get _icon => switch (status) {
    LetterStatus.rascunho => Icons.edit_note,
    LetterStatus.enviada => Icons.send,
    LetterStatus.recebida => Icons.mark_email_read,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 14, color: _color),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: _color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
