import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'note.dart';

class NotesStorageException implements Exception {
  final String message;
  const NotesStorageException(this.message);

  @override
  String toString() => 'NotesStorageException: $message';
}

class NotesRepository {
  static const String _fileName = 'notes.json';
  final Future<Directory> Function()? _directoryProvider;

  NotesRepository({this._directoryProvider});

  Future<File> _getFile() async {
    final dir = await (_directoryProvider?.call() ?? getApplicationDocumentsDirectory());
    return File('${dir.path}/$_fileName');
  }

  Future<List<Note>> load() async {
    final file = await _getFile();
    if (!await file.exists()) {
      return [];
    }

    try {
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return [];

      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw const NotesStorageException('Некоректний формат файлу: очікувався JSON-масив.');
      }

      return decoded
          .map((item) => Note.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } on FormatException {
      throw const NotesStorageException('Файл нотаток пошкоджено (невалідний JSON).');
    } on TypeError {
      throw const NotesStorageException('Порушена структура даних нотаток у файлі.');
    }
  }

  Future<void> _writeAll(List<Note> notes) async {
    final file = await _getFile();
    final jsonString = jsonEncode(notes.map((n) => n.toJson()).toList());
    await file.writeAsString(jsonString, flush: true);
  }

  Future<void> save(Note note) async {
    final notes = await load();
    final index = notes.indexWhere((n) => n.id == note.id);

    if (index >= 0) {
      notes[index] = note;
    } else {
      notes.add(note);
    }

    await _writeAll(notes);
  }

  Future<void> delete(String id) async {
    final notes = await load();
    notes.removeWhere((n) => n.id == id);
    await _writeAll(notes);
  }
}
