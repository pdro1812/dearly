import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/correspondent.dart';
import '../models/letter.dart';
import '../services/correspondent_service.dart';
import '../services/letter_service.dart';

class LetterFormScreen extends StatefulWidget {
  final Letter? letter;

  const LetterFormScreen({super.key, this.letter});

  @override
  State<LetterFormScreen> createState() => _LetterFormScreenState();
}

class _LetterFormScreenState extends State<LetterFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _letterService = LetterService();
  final _correspondentService = CorrespondentService();

  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late DateTime _date;
  late LetterStatus _status;
  String? _correspondentId;

  List<Correspondent> _correspondents = [];
  bool _loadingCorrespondents = true;
  bool _saving = false;

  bool get _isEditing => widget.letter != null;

  @override
  void initState() {
    super.initState();
    final letter = widget.letter;
    _titleController = TextEditingController(text: letter?.title ?? '');
    _notesController = TextEditingController(text: letter?.notes ?? '');
    _date = letter?.date ?? DateTime.now();
    _status = letter?.status ?? LetterStatus.rascunho;
    _correspondentId = letter?.correspondentId;
    _loadCorrespondents();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadCorrespondents() async {
    try {
      final list = await _correspondentService.getAll();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      if (!mounted) return;
      setState(() {
        _correspondents = list;
        if (!list.any((c) => c.id == _correspondentId)) _correspondentId = null;
        _loadingCorrespondents = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingCorrespondents = false);
      _showMessage('Não foi possível carregar os correspondentes.');
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final notes = _notesController.text.trim();
    final letter = Letter(
      id: widget.letter?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      correspondentId: _correspondentId!,
      title: _titleController.text.trim(),
      date: _date,
      status: _status,
      notes: notes.isEmpty ? null : notes,
    );

    try {
      await _letterService.save(letter);
      if (!mounted) return;
      _showMessage('Carta salva');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage('Erro ao salvar a carta. Tente novamente.');
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar carta' : 'Nova carta')),
      body: _loadingCorrespondents
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _correspondentField(),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Título'),
                      textCapitalization: TextCapitalization.sentences,
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return 'Informe um título';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        'Data: ${DateFormat('dd/MM/yyyy').format(_date)}',
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<LetterStatus>(
                      initialValue: _status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: [
                        for (final s in LetterStatus.values)
                          DropdownMenuItem(value: s, child: Text(s.label)),
                      ],
                      onChanged: (value) => setState(() => _status = value!),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Observações (opcional)',
                      ),
                      maxLines: 4,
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

  Widget _correspondentField() {
    if (_correspondents.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Você ainda não cadastrou ninguém. Use o ícone de pessoas na tela inicial para cadastrar a pessoa com quem troca cartas.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return DropdownButtonFormField<String>(
      initialValue: _correspondentId,
      decoration: const InputDecoration(labelText: 'Correspondente'),
      items: [
        for (final c in _correspondents)
          DropdownMenuItem(
            value: c.id,
            child: Text('${c.name} (${c.cityLabel})'),
          ),
      ],
      onChanged: (value) => setState(() => _correspondentId = value),
      validator: (value) => value == null ? 'Escolha um correspondente' : null,
    );
  }
}
