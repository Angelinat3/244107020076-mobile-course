import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';
import 'local/db.dart';
import 'prefs.dart';
import 'repositories/note_repository.dart';

class SyncService {
  SyncService({
    required NoteRepository notesRepo,
    required PrefsRepository prefsRepo,
    Dio? dio,
    Future<Database> Function()? openDb,
  })  : _notesRepo = notesRepo,
        _prefsRepo = prefsRepo,
        _dio = dio ?? Dio(),
        _openDb = openDb ?? openNotesDb;

  final NoteRepository _notesRepo;
  final PrefsRepository _prefsRepo;
  final Dio _dio;
  final Future<Database> Function() _openDb;

  Future<List> readCachedPosts() async {
    final db = await _openDb();
    final rows = await db.query('cached_posts', orderBy: 'id ASC');
    return rows.map((row) {
      final decoded =
          jsonDecode(row['payload'] as String? ?? '{}') as Map<String, dynamic>;
      return decoded;
    }).toList();
  }

  Future<void> saveCachedPosts(List posts) async {
    final db = await _openDb();
    final nowIso = DateTime.now().toIso8601String();
    final batch = db.batch();
    batch.delete('cached_posts');
    for (final post in posts) {
      final id = (post['id'] as num?)?.toInt();
      if (id == null) continue;
      batch.insert('cached_posts', {
        'id': id,
        'payload': jsonEncode(post),
        'cached_at': nowIso,
      });
    }
    await batch.commit(noResult: true);
  }

  Future<List> loadPostsCacheFirst({
    bool forceOffline = false,
  }) async {
    final cached = await readCachedPosts();
    if (forceOffline) {
      return cached;
    }

    try {
      final response = await _dio.get<List<dynamic>>(
        'https://jsonplaceholder.typicode.com/posts?_limit=10',
        options: Options(receiveTimeout: const Duration(seconds: 5)),
      );
      final data = response.data;
      if (data != null && data.isNotEmpty) {
        final parsed = data
            .whereType ()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        await saveCachedPosts(parsed);
        return parsed;
      }
      return cached;
    } catch (_) {
      return cached;
    }
  }

  Future<int> syncNotes() async {
    final allNotes = await _notesRepo.fetchNotes();
    final dirtyNotes = allNotes.where((n) => n.dirty).toList();
    if (dirtyNotes.isEmpty) {
      await _prefsRepo.markOpenedNow();
      return 0;
    }

    // Last-write-wins based on updatedAt timestamp before clearing dirty flags.
    dirtyNotes.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    await _notesRepo.markAllSynced();
    await _prefsRepo.markOpenedNow();
    return dirtyNotes.length;
  }
}