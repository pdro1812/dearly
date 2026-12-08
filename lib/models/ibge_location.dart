/// Unidade da federação, como devolvida por
/// GET /api/v1/localidades/estados
class BrazilState {
  final int id;
  final String acronym; // sigla, ex.: 'PR'
  final String name; // ex.: 'Paraná'

  BrazilState({required this.id, required this.acronym, required this.name});

  factory BrazilState.fromJson(Map<String, dynamic> json) => BrazilState(
    id: json['id'] as int,
    acronym: json['sigla'] as String,
    name: json['nome'] as String,
  );
}

/// Município, como devolvido por
/// GET /api/v1/localidades/estados/{UF}/municipios
class City {
  final int id;
  final String name;

  City({required this.id, required this.name});

  // Só lemos id e nome: alguns municípios vêm com "microrregiao" nulo na API.
  factory City.fromJson(Map<String, dynamic> json) =>
      City(id: json['id'] as int, name: json['nome'] as String);
}
