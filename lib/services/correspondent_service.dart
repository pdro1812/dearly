import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/correspondent.dart';

// O Dearly não guarda endereço: só nome, cidade e relação com a pessoa.
class CorrespondentService {
  static const _key = 'correspondents';

  Future<List<Correspondent>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => Correspondent.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(Correspondent correspondent) async {
    final all = await getAll();
    final index = all.indexWhere((c) => c.id == correspondent.id);
    if (index >= 0) {
      all[index] = correspondent;
    } else {
      all.add(correspondent);
    }
    await _saveAll(all);
  }

  Future<void> delete(String id) async {
    final all = await getAll();
    all.removeWhere((c) => c.id == id);
    await _saveAll(all);
  }

  Future<void> _saveAll(List<Correspondent> all) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(all.map((c) => c.toJson()).toList()),
    );
  }
}
