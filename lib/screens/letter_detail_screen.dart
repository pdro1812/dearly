import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/correspondent.dart';
import '../models/letter.dart';
import '../services/correspondent_service.dart';
import '../services/letter_service.dart';
import '../services/photo_service.dart';
import '../widgets/empty_message.dart';
import '../widgets/letter_photo.dart';
import '../widgets/status_chip.dart';
import 'letter_form_screen.dart';

class LetterDetailScreen extends StatefulWidget {
  final String letterId;

  const LetterDetailScreen({super.key, required this.letterId});

  @override
  State<LetterDetailScreen> createState() => _LetterDetailScreenState();
}

class _LetterDetailScreenState extends State<LetterDetailScreen> {
  final _letterService = LetterService();
  final _correspondentService = CorrespondentService();
  final _photoService = PhotoService();

  Letter? _letter;
  Correspondent? _correspondent;
  bool _loading = true;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final letter = await _letterService.getById(widget.letterId);
      final correspondents = await _correspondentService.getAll();
      if (!mounted) return;
      setState(() {
        _letter = letter;
        _correspondent = correspondents
            .where((c) => c.id == letter?.correspondentId)
            .firstOrNull;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showMessage('Não foi possível carregar a carta.');
    }
  }

  Future<void> _edit() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => LetterFormScreen(letter: _letter)),
    );
    if (saved == true) _load();
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir carta'),
        content: Text(
          'Deseja excluir "${_letter!.title}"? Essa ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _deleting = true);
    try {
      await _letterService.delete(_letter!.id);
      await _photoService.deletePhoto(_letter!.photoPath);
      if (!mounted) return;
      _showMessage('Carta excluída');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _deleting = false);
      _showMessage('Erro ao excluir a carta.');
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Carta')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final letter = _letter;
    if (letter == null) {
      return const EmptyMessage(
        icon: Icons.mail_outline,
        message: 'Carta não encontrada. Ela pode ter sido excluída.',
      );
    }

    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (letter.photoPath != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LetterPhoto(
                  photo: letter.photoPath!,
                  width: double.infinity,
                  fallback: const Text(
                    'A foto desta carta não foi encontrada.',
                  ),
                ),
              ),
            ),
          Text(letter.title, style: textTheme.headlineSmall),
          const SizedBox(height: 8),
          StatusChip(status: letter.status),
          const SizedBox(height: 16),
          _infoRow(
            Icons.person_outline,
            _correspondent == null
                ? 'Correspondente removido'
                : '${_correspondent!.name} · ${_correspondent!.cityLabel}',
          ),
          _infoRow(
            Icons.calendar_today,
            DateFormat('dd/MM/yyyy').format(letter.date),
          ),
          const SizedBox(height: 16),
          Text('Observações', style: textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(letter.notes ?? 'Sem observações.'),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _edit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _deleting ? null : _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Excluir'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
