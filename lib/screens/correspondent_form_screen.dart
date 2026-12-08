import 'package:flutter/material.dart';

import '../models/correspondent.dart';
import '../services/correspondent_service.dart';

class CorrespondentFormScreen extends StatefulWidget {
  final Correspondent? correspondent;

  const CorrespondentFormScreen({super.key, this.correspondent});

  @override
  State<CorrespondentFormScreen> createState() =>
      _CorrespondentFormScreenState();
}

class _CorrespondentFormScreenState extends State<CorrespondentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = CorrespondentService();

  late final TextEditingController _nameController;
  late final TextEditingController _cityController;
  late final TextEditingController _notesController;
  String? _relation;
  bool _saving = false;

  bool get _isEditing => widget.correspondent != null;

  @override
  void initState() {
    super.initState();
    final c = widget.correspondent;
    _nameController = TextEditingController(text: c?.name ?? '');
    _cityController = TextEditingController(text: c?.city ?? '');
    _notesController = TextEditingController(text: c?.notes ?? '');
    _relation = c?.relation;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final notes = _notesController.text.trim();
    final correspondent = Correspondent(
      id:
          widget.correspondent?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      city: _cityController.text.trim(),
      relation: _relation!,
      notes: notes.isEmpty ? null : notes,
    );

    try {
      await _service.save(correspondent);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Correspondente salvo')));
      Navigator.pop(context, correspondent);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao salvar. Tente novamente.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Editar correspondente' : 'Novo correspondente',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nome'),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Informe o nome';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(labelText: 'Cidade'),
                textCapitalization: TextCapitalization.words,
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? 'Informe a cidade'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _relation,
                decoration: const InputDecoration(labelText: 'Relação'),
                items: [
                  for (final r in Correspondent.relations)
                    DropdownMenuItem(value: r, child: Text(r)),
                ],
                onChanged: (value) => setState(() => _relation = value),
                validator: (value) =>
                    value == null ? 'Escolha a relação' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Observações (opcional)',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'O Dearly não guarda endereços. Combine o envio diretamente com a pessoa.',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(_saving ? 'Salvando...' : 'Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
