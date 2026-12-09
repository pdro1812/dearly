import 'package:flutter/material.dart';

import '../models/correspondent.dart';
import '../models/ibge_location.dart';
import '../services/correspondent_service.dart';
import '../services/ibge_service.dart';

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
  final _ibge = IbgeService();

  late final TextEditingController _nameController;
  late final TextEditingController _notesController;
  String? _relation;
  bool _saving = false;

  // Localização vinda do IBGE
  List<BrazilState> _states = [];
  bool _loadingStates = true;
  String? _statesError;
  String? _uf;

  List<City> _cities = [];
  bool _loadingCities = false;
  String? _citiesError;

  // O Autocomplete cria o próprio controller; guardamos a referência para ler e limpar o texto.
  TextEditingController? _cityController;
  late String _initialCity;

  bool get _isEditing => widget.correspondent != null;

  @override
  void initState() {
    super.initState();
    final c = widget.correspondent;
    _nameController = TextEditingController(text: c?.name ?? '');
    _notesController = TextEditingController(text: c?.notes ?? '');
    _relation = c?.relation;
    _uf = c?.uf;
    _initialCity = c?.city ?? '';
    _loadStates();
  }

  Future<void> _loadStates() async {
    setState(() {
      _loadingStates = true;
      _statesError = null;
    });
    try {
      final states = await _ibge.getStates();
      if (!mounted) return;
      setState(() {
        _states = states;
        _loadingStates = false;
      });
      if (_uf != null) _loadCities(_uf!);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingStates = false;
        _statesError = 'Não foi possível carregar os estados do IBGE.';
      });
    }
  }

  Future<void> _loadCities(String uf) async {
    setState(() {
      _loadingCities = true;
      _citiesError = null;
      _cities = [];
    });
    try {
      final cities = await _ibge.getCities(uf);
      // Se a pessoa trocou de UF enquanto carregava, ignora a resposta antiga.
      if (!mounted || uf != _uf) return;
      setState(() {
        _cities = cities;
        _loadingCities = false;
      });
    } catch (e) {
      if (!mounted || uf != _uf) return;
      setState(() {
        _loadingCities = false;
        _citiesError = 'Não foi possível carregar as cidades do IBGE.';
      });
    }
  }

  void _onUfChanged(String? uf) {
    if (uf == null || uf == _uf) return;
    setState(() => _uf = uf);
    _cityController?.clear();
    _loadCities(uf);
  }

  /// Remove acentos e maiúsculas para "sao paulo" encontrar "São Paulo".
  static String _normalize(String text) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
    const to = 'aaaaaeeeeiiiiooooouuuucn';
    final lower = text.toLowerCase().trim();
    final buffer = StringBuffer();
    for (final ch in lower.split('')) {
      final i = from.indexOf(ch);
      buffer.write(i >= 0 ? to[i] : ch);
    }
    return buffer.toString();
  }

  /// Só aceita uma cidade que exista na lista do IBGE para a UF escolhida.
  City? _findCity(String text) {
    final wanted = _normalize(text);
    for (final city in _cities) {
      if (_normalize(city.name) == wanted) return city;
    }
    return null;
  }

  @override
  void dispose() {
    _nameController.dispose();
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
      // Salva o nome oficial do IBGE (com acentos), não o que foi digitado.
      city: _findCity(_cityController?.text ?? '')!.name,
      uf: _uf,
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
                  if (text.length < 3) {
                    return 'O nome precisa ter pelo menos 3 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _stateField(),
              const SizedBox(height: 16),
              _cityField(),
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
                maxLength: 300,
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

  Widget _stateField() {
    if (_loadingStates) {
      return const InputDecorator(
        decoration: InputDecoration(labelText: 'Estado (UF)'),
        child: LinearProgressIndicator(),
      );
    }
    if (_statesError != null) {
      return _LoadError(message: _statesError!, onRetry: _loadStates);
    }
    return DropdownButtonFormField<String>(
      initialValue: _uf,
      decoration: const InputDecoration(labelText: 'Estado (UF)'),
      isExpanded: true,
      items: [
        for (final s in _states)
          DropdownMenuItem(
            value: s.acronym,
            child: Text('${s.name} (${s.acronym})'),
          ),
      ],
      onChanged: _onUfChanged,
      validator: (value) => value == null ? 'Escolha o estado' : null,
    );
  }

  Widget _cityField() {
    if (_citiesError != null) {
      return _LoadError(
        message: _citiesError!,
        onRetry: () => _loadCities(_uf!),
      );
    }
    return Autocomplete<City>(
      initialValue: TextEditingValue(text: _initialCity),
      displayStringForOption: (city) => city.name,
      optionsBuilder: (value) {
        final query = _normalize(value.text);
        if (query.isEmpty) return const Iterable<City>.empty();
        return _cities
            .where((c) => _normalize(c.name).contains(query))
            .take(20);
      },
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
        _cityController = controller;
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          enabled: _uf != null && !_loadingCities,
          decoration: InputDecoration(
            labelText: 'Cidade',
            hintText: _uf == null
                ? 'Escolha o estado primeiro'
                : 'Digite e escolha na lista',
            suffixIcon: _loadingCities
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : const Icon(Icons.location_city),
          ),
          validator: (value) {
            final text = value?.trim() ?? '';
            if (_uf == null) return 'Escolha o estado primeiro';
            if (text.isEmpty) return 'Informe a cidade';
            if (_findCity(text) == null) {
              return 'Cidade não encontrada em $_uf. Escolha uma da lista.';
            }
            return null;
          },
          onFieldSubmitted: (_) => onSubmitted(),
        );
      },
    );
  }
}

/// Mensagem de erro de carregamento com botão para tentar de novo.
class _LoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _LoadError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.wifi_off, color: Theme.of(context).colorScheme.error),
        const SizedBox(width: 8),
        Expanded(child: Text(message)),
        TextButton(onPressed: onRetry, child: const Text('Tentar de novo')),
      ],
    );
  }
}
