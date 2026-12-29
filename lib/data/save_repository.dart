import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/save_data.dart';

/// Where the game keeps its save.
abstract interface class SaveRepository {
  SaveData load();
  void save(SaveData data);
}

class PrefsSaveRepository implements SaveRepository {
  PrefsSaveRepository(this._prefs);
  static const _key = 'ttt.save.v1';
  final SharedPreferences _prefs;

  @override
  SaveData load() {
    try {
      final json = jsonDecode(_prefs.getString(_key) ?? 'null');
      return json is Json ? SaveData.fromJson(json) : const SaveData();
    } catch (_) {
      return const SaveData(); // a damaged save starts fresh
    }
  }

  @override
  void save(SaveData data) => _prefs.setString(_key, jsonEncode(data.toJson()));
}

class MemorySaveRepository implements SaveRepository {
  MemorySaveRepository([this.data = const SaveData()]);
  SaveData data;
  @override
  SaveData load() => data;
  @override
  void save(SaveData d) => data = d;
}
