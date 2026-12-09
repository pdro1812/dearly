enum LetterStatus {
  rascunho('Rascunho'),
  enviada('Enviada'),
  recebida('Recebida');

  const LetterStatus(this.label);
  final String label;
}

class Letter {
  final String id;
  final String correspondentId;
  final String title;
  final DateTime date;
  final LetterStatus status;
  final String? notes;
  final String? photoPath;

  Letter({
    required this.id,
    required this.correspondentId,
    required this.title,
    required this.date,
    required this.status,
    this.notes,
    this.photoPath,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'correspondentId': correspondentId,
    'title': title,
    'date': date.toIso8601String(),
    'status': status.name,
    'notes': notes,
    'photoPath': photoPath,
  };

  factory Letter.fromJson(Map<String, dynamic> json) => Letter(
    id: json['id'] as String,
    correspondentId: json['correspondentId'] as String? ?? '',
    title: json['title'] as String,
    date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
    // Um status desconhecido (dado antigo ou corrompido) vira rascunho em vez de quebrar a lista.
    status: LetterStatus.values.firstWhere(
      (s) => s.name == json['status'],
      orElse: () => LetterStatus.rascunho,
    ),
    notes: json['notes'] as String?,
    photoPath: json['photoPath'] as String?,
  );
}
