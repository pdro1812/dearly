import 'package:flutter/material.dart';

import '../models/correspondent.dart';
import '../services/correspondent_service.dart';
import '../services/letter_service.dart';
import '../widgets/empty_message.dart';
import 'correspondent_form_screen.dart';

class CorrespondentsScreen extends StatefulWidget {
  const CorrespondentsScreen({super.key});

  @override
  State<CorrespondentsScreen> createState() => _CorrespondentsScreenState();
}

class _CorrespondentsScreenState extends State<CorrespondentsScreen> {
  final _correspondentService = CorrespondentService();
  final _letterService = LetterService();

  List<Correspondent> _correspondents = [];
  Map<String, int> _letterCount = {};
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
      final correspondents = await _correspondentService.getAll();
      final letters = await _letterService.getAll();
      correspondents.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      if (!mounted) return;
      setState(() {
        _correspondents = correspondents;
        _letterCount = {
          for (final c in correspondents)
            c.id: letters.where((l) => l.correspondentId == c.id).length,
        };
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Não foi possível carregar os correspondentes.';
        _loading = false;
      });
    }
  }

  Future<void> _openForm([Correspondent? correspondent]) async {
    final saved = await Navigator.push<Correspondent>(
      context,
      MaterialPageRoute(
        builder: (_) => CorrespondentFormScreen(correspondent: correspondent),
      ),
    );
    if (saved != null) _load();
  }

  // Não deixamos excluir quem ainda tem cartas, para nenhuma carta ficar sem dono.
  Future<void> _delete(Correspondent correspondent) async {
    final count = _letterCount[correspondent.id] ?? 0;
    if (count > 0) {
      _showMessage(
        '${correspondent.name} tem $count carta(s). Exclua as cartas antes.',
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir correspondente'),
        content: Text('Deseja excluir ${correspondent.name}?'),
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

    try {
      await _correspondentService.delete(correspondent.id);
      _showMessage('Correspondente excluído');
      _load();
    } catch (e) {
      _showMessage('Erro ao excluir o correspondente.');
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Correspondentes')),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        tooltip: 'Novo correspondente',
        child: const Icon(Icons.person_add_alt),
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
    if (_correspondents.isEmpty) {
      return EmptyMessage(
        icon: Icons.people_outline,
        message:
            'Nenhum correspondente cadastrado.\nCom quem você troca cartas?',
        actionLabel: 'Cadastrar',
        onAction: () => _openForm(),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 88),
      itemCount: _correspondents.length,
      itemBuilder: (context, index) {
        final c = _correspondents[index];
        final count = _letterCount[c.id] ?? 0;
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: ListTile(
            onTap: () => _openForm(c),
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Text(c.name[0].toUpperCase()),
            ),
            title: Text(c.name),
            subtitle: Text(
              '${c.cityLabel} · ${c.relation} · $count ${count == 1 ? 'carta' : 'cartas'}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Excluir',
              onPressed: () => _delete(c),
            ),
          ),
        );
      },
    );
  }
}
