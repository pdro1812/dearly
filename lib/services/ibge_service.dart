import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ibge_location.dart';

/// Consulta a API de Localidades do IBGE (pública, sem chave):
/// https://servicodados.ibge.gov.br/api/docs/localidades
///
/// Só faz HTTP. Quem salva o correspondente é o CorrespondentService.
class IbgeService {
  static const _baseUrl = 'https://servicodados.ibge.gov.br/api/v1/localidades';
  static const _timeout = Duration(seconds: 10);

  // As listas quase nunca mudam, então ficam em memória enquanto o app está
  // aberto para não repetir a mesma consulta a cada vez que o formulário abre.
  static List<BrazilState>? _statesCache;
  static final Map<String, List<City>> _citiesCache = {};

  /// Operação 1: lista as 27 UFs em ordem alfabética.
  Future<List<BrazilState>> getStates() async {
    if (_statesCache != null) return _statesCache!;
    final data = await _get('$_baseUrl/estados?orderBy=nome');
    _statesCache = data
        .map((item) => BrazilState.fromJson(item as Map<String, dynamic>))
        .toList();
    return _statesCache!;
  }

  /// Operação 2: lista os municípios de uma UF em ordem alfabética.
  Future<List<City>> getCities(String uf) async {
    final cached = _citiesCache[uf];
    if (cached != null) return cached;
    final data = await _get('$_baseUrl/estados/$uf/municipios?orderBy=nome');
    final cities = data
        .map((item) => City.fromJson(item as Map<String, dynamic>))
        .toList();
    _citiesCache[uf] = cities;
    return cities;
  }

  Future<List<dynamic>> _get(String url) async {
    final response = await http.get(Uri.parse(url)).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('IBGE respondeu ${response.statusCode}');
    }
    // utf8.decode garante os acentos (São Paulo, Maceió...).
    return jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
  }
}
