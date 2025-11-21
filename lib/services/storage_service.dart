import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/note.dart';

class StorageService {
  static const String key = 'notes_list';

  Future<List<Note>> getNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);

    if (raw == null) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! List) {
        print("⚠️ Unexpected JSON format, resetting notes.");
        return [];
      }

      return decoded
          .map((json) => Note.fromJson(json))
          .toList()
          .cast<Note>();
    } catch (e) {
      print("⚠️ Failed to decode notes: $e");
      return [];
    }
  }

  Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final encoded =
      jsonEncode(notes.map((note) => note.toJson()).toList());
      await prefs.setString(key, encoded);
    } catch (e) {
      print("⚠️ Failed to save notes: $e");
    }
  }
}