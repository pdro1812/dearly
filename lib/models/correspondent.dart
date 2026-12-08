class Correspondent {
  static const relations = ['Família', 'Amizade', 'Relacionamento', 'Outro'];

  final String id;
  final String name;

  /// Nome do município exatamente como vem da API do IBGE.
  final String city;

  /// Sigla da UF (ex.: 'PR'). Pode ser nula em cadastros feitos antes da
  /// integração com o IBGE, quando a cidade era digitada livremente.
  final String? uf;
  final String relation;
  final String? notes;

  Correspondent({
    required this.id,
    required this.name,
    required this.city,
    this.uf,
    required this.relation,
    this.notes,
  });

  /// Cidade pronta para exibir: "Curitiba - PR".
  String get cityLabel => uf == null ? city : '$city - $uf';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'city': city,
    'uf': uf,
    'relation': relation,
    'notes': notes,
  };

  factory Correspondent.fromJson(Map<String, dynamic> json) => Correspondent(
    id: json['id'] as String,
    name: json['name'] as String,
    city: json['city'] as String? ?? '',
    uf: json['uf'] as String?,
    relation: json['relation'] as String? ?? 'Outro',
    notes: json['notes'] as String?,
  );
}
