import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/letter.dart';

// As cartas ficam salvas como uma única lista JSON na chave 'letters'.
class LetterService {
  static const _key = 'letters';

  Future<List<Letter>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => Letter.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Letter?> getById(String id) async {
    final letters = await getAll();
    for (final letter in letters) {
      if (letter.id == id) return letter;
    }
    return null;
  }

  Future<void> save(Letter letter) async {
    final letters = await getAll();
    final index = letters.indexWhere((l) => l.id == letter.id);
    if (index >= 0) {
      letters[index] = letter;
    } else {
      letters.add(letter);
    }
    await _saveAll(letters);
  }

  Future<void> delete(String id) async {
    final letters = await getAll();
    letters.removeWhere((l) => l.id == id);
    await _saveAll(letters);
  }

  Future<void> _saveAll(List<Letter> letters) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(letters.map((l) => l.toJson()).toList()),
    );
  }
}
