import 'package:dearly/models/correspondent.dart';
import 'package:dearly/models/ibge_location.dart';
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
    expect(copy.photoPath, isNull);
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

  test('Correspondent mostra cidade com UF e lê dados antigos sem UF', () {
    final c = Correspondent(
      id: '1',
      name: 'Ana',
      city: 'Recife',
      uf: 'PE',
      relation: 'Amizade',
    );
    expect(Correspondent.fromJson(c.toJson()).cityLabel, 'Recife - PE');

    final antigo = Correspondent.fromJson({
      'id': '2',
      'name': 'Bia',
      'city': 'Curitiba',
    });
    expect(antigo.uf, isNull);
    expect(antigo.cityLabel, 'Curitiba');
  });

  test('converte JSON do IBGE em BrazilState e City', () {
    final state = BrazilState.fromJson({
      'id': 41,
      'sigla': 'PR',
      'nome': 'Paraná',
      'regiao': {'id': 4, 'sigla': 'S', 'nome': 'Sul'},
    });
    expect(state.acronym, 'PR');
    final city = City.fromJson({
      'id': 4106902,
      'nome': 'Curitiba',
      'microrregiao': null,
    });
    expect(city.name, 'Curitiba');
  });
}
