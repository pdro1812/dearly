import 'package:flutter/material.dart';

import '../models/letter.dart';
import '../services/correspondent_service.dart';
import '../services/letter_service.dart';
import '../widgets/empty_message.dart';
import '../widgets/letter_card.dart';
import 'correspondents_screen.dart';
import 'letter_detail_screen.dart';
import 'letter_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _letterService = LetterService();
  final _correspondentService = CorrespondentService();

  List<Letter> _letters = [];
  Map<String, String> _names = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final letters = await _letterService.getAll();
      final correspondents = await _correspondentService.getAll();
      if (!mounted) return;
      setState(() {
        _letters = letters;
        _names = {for (final c in correspondents) c.id: c.name};
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Não foi possível carregar suas cartas.';
        _loading = false;
      });
    }
  }

  String _nameOf(Letter letter) =>
      _names[letter.correspondentId] ?? 'Sem correspondente';

  List<Letter> get _sortedLetters {
    final result = [..._letters];
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  Future<void> _openForm() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const LetterFormScreen()),
    );
    if (saved == true) _load();
  }

  Future<void> _openDetail(Letter letter) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LetterDetailScreen(letterId: letter.id),
      ),
    );
    _load();
  }

  Future<void> _openCorrespondents() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CorrespondentsScreen()),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dearly'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people_outline),
            tooltip: 'Correspondentes',
            onPressed: _openCorrespondents,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        tooltip: 'Nova carta',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return EmptyMessage(
        icon: Icons.error_outline,
        message: _error!,
        actionLabel: 'Tentar novamente',
        onAction: _load,
      );
    }
    if (_letters.isEmpty) {
      return const EmptyMessage(
        icon: Icons.mail_outline,
        message: 'Nenhuma carta ainda.\nUma mensagem passa, uma carta fica.',
      );
    }

    final letters = _sortedLetters;
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 88),
      itemCount: letters.length,
      itemBuilder: (context, index) {
        final letter = letters[index];
        return LetterCard(
          letter: letter,
          correspondentName: _nameOf(letter),
          onTap: () => _openDetail(letter),
        );
      },
    );
  }
}
