import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/correspondent.dart';
import '../models/letter.dart';
import '../services/correspondent_service.dart';
import '../services/letter_service.dart';
import '../services/photo_service.dart';
import '../widgets/letter_photo.dart';
import 'correspondent_form_screen.dart';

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
  final _photoService = PhotoService();

  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late DateTime _date;
  late LetterStatus _status;
  String? _correspondentId;
  String? _photoPath;

  List<Correspondent> _correspondents = [];
  bool _loadingCorrespondents = true;
  bool _saving = false;
  bool _saved = false;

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
    _photoPath = letter?.photoPath;
    _loadCorrespondents();
  }

  @override
  void dispose() {
    // Se a pessoa tirou uma foto nova e saiu sem salvar, o arquivo não é usado por nenhuma carta.
    if (!_saved && _photoPath != widget.letter?.photoPath) {
      _photoService.deletePhoto(_photoPath);
    }
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadCorrespondents({String? select}) async {
    try {
      final list = await _correspondentService.getAll();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      if (!mounted) return;
      setState(() {
        _correspondents = list;
        if (select != null) _correspondentId = select;
        if (!list.any((c) => c.id == _correspondentId)) _correspondentId = null;
        _loadingCorrespondents = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingCorrespondents = false);
      _showMessage('Não foi possível carregar os correspondentes.');
    }
  }

  Future<void> _addCorrespondent() async {
    final created = await Navigator.push<Correspondent>(
      context,
      MaterialPageRoute(builder: (_) => const CorrespondentFormScreen()),
    );
    if (created != null) _loadCorrespondents(select: created.id);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickPhoto(bool fromCamera) async {
    try {
      final path = await _photoService.pickPhoto(fromCamera: fromCamera);
      if (path == null) return;
      _discardUnsavedPhoto();
      setState(() => _photoPath = path);
    } catch (e) {
      _showMessage('Não foi possível obter a foto.');
    }
  }

  void _removePhoto() {
    _discardUnsavedPhoto();
    setState(() => _photoPath = null);
  }

  // A foto original da carta só é apagada ao salvar; fotos novas descartadas são apagadas na hora.
  void _discardUnsavedPhoto() {
    if (_photoPath != widget.letter?.photoPath) {
      _photoService.deletePhoto(_photoPath);
    }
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
      photoPath: _photoPath,
    );

    try {
      await _letterService.save(letter);
      final oldPhoto = widget.letter?.photoPath;
      if (oldPhoto != _photoPath) await _photoService.deletePhoto(oldPhoto);
      _saved = true;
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
                        if (text.length < 3) {
                          return 'O título precisa ter pelo menos 3 caracteres';
                        }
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
                      maxLength: 300,
                      validator: (value) => (value?.length ?? 0) > 300
                          ? 'Use no máximo 300 caracteres'
                          : null,
                    ),
                    const SizedBox(height: 8),
                    _photoSection(),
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
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text(
                'Você ainda não cadastrou ninguém. Cadastre a pessoa com quem troca cartas para continuar.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: _addCorrespondent,
                child: const Text('Cadastrar correspondente'),
              ),
            ],
          ),
        ),
      );
    }
    return DropdownButtonFormField<String>(
      initialValue: _correspondentId,
      decoration: const InputDecoration(labelText: 'Correspondente'),
      // Ocupa só a largura da tela: nomes e cidades longos são cortados com "..."
      // em vez de estourar o layout em telas de celular.
      isExpanded: true,
      items: [
        for (final c in _correspondents)
          DropdownMenuItem(
            value: c.id,
            child: Text(
              '${c.name} (${c.cityLabel})',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (value) => setState(() => _correspondentId = value),
      validator: (value) => value == null ? 'Escolha um correspondente' : null,
    );
  }

  Widget _photoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Foto da carta', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        if (_photoPath != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LetterPhoto(
              photo: _photoPath!,
              height: 200,
              fallback: const SizedBox(
                height: 80,
                child: Center(child: Text('Foto não encontrada')),
              ),
            ),
          ),
          TextButton.icon(
            onPressed: _removePhoto,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Remover foto'),
          ),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickPhoto(true),
                icon: const Icon(Icons.photo_camera),
                label: const Text('Tirar foto'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickPhoto(false),
                icon: const Icon(Icons.photo_library),
                label: const Text('Galeria'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
