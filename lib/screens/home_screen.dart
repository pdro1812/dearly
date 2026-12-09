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
  final _searchController = TextEditingController();

  List<Letter> _letters = [];
  Map<String, String> _names = {};
  bool _loading = true;
  String? _error;
  LetterStatus? _filter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  List<Letter> get _visibleLetters {
    final query = _searchController.text.trim().toLowerCase();
    final result = _letters
        .where((l) => _filter == null || l.status == _filter)
        .where(
          (l) =>
              query.isEmpty ||
              l.title.toLowerCase().contains(query) ||
              _nameOf(l).toLowerCase().contains(query),
        )
        .toList();
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  String get _summary {
    int count(LetterStatus s) => _letters.where((l) => l.status == s).length;
    return '${count(LetterStatus.enviada)} enviadas · '
        '${count(LetterStatus.recebida)} recebidas · '
        '${count(LetterStatus.rascunho)} rascunhos';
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

    final letters = _visibleLetters;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Pesquisar por título ou pessoa',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _filterChip('Todas', null),
              for (final status in LetterStatus.values)
                _filterChip(status.label, status),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(_summary, style: Theme.of(context).textTheme.bodySmall),
          ),
        ),
        Expanded(
          child: letters.isEmpty
              ? const EmptyMessage(
                  icon: Icons.search_off,
                  message: 'Nenhuma carta encontrada.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: letters.length,
                  itemBuilder: (context, index) {
                    final letter = letters[index];
                    return LetterCard(
                      letter: letter,
                      correspondentName: _nameOf(letter),
                      onTap: () => _openDetail(letter),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _filterChip(String label, LetterStatus? status) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == status,
        onSelected: (_) => setState(() => _filter = status),
      ),
    );
  }
}
