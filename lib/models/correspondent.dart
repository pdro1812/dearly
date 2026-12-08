class Correspondent {
  static const relations = ['Família', 'Amizade', 'Relacionamento', 'Outro'];

  final String id;
  final String name;
  final String city;
  final String relation;
  final String? notes;

  Correspondent({
    required this.id,
    required this.name,
    required this.city,
    required this.relation,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'city': city,
    'relation': relation,
    'notes': notes,
  };

  factory Correspondent.fromJson(Map<String, dynamic> json) => Correspondent(
    id: json['id'] as String,
    name: json['name'] as String,
    city: json['city'] as String? ?? '',
    relation: json['relation'] as String? ?? 'Outro',
    notes: json['notes'] as String?,
  );
}
