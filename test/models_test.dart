import 'package:dearly/models/correspondent.dart';
import 'package:dearly/models/letter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Letter converte para JSON e volta', () {
    final letter = Letter(
      id: '1',
      correspondentId: 'c1',
      title: 'Carta de aniversário',
      date: DateTime(2026, 5, 10),
      status: LetterStatus.enviada,
    );
    final copy = Letter.fromJson(letter.toJson());
    expect(copy.title, letter.title);
    expect(copy.status, LetterStatus.enviada);
    expect(copy.date, letter.date);
  });

  test('status desconhecido vira rascunho', () {
    final letter = Letter.fromJson({
      'id': '1',
      'title': 'Teste',
      'status': 'xyz',
    });
    expect(letter.status, LetterStatus.rascunho);
  });

  test('Correspondent converte para JSON e volta', () {
    final c = Correspondent(
      id: '1',
      name: 'Ana',
      city: 'Recife',
      relation: 'Amizade',
    );
    final copy = Correspondent.fromJson(c.toJson());
    expect(copy.name, 'Ana');
    expect(copy.notes, isNull);
  });
}
