import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/data/local/note.dart';
import 'package:week5_offline_notes/data/repositories/note_repository.dart';
import 'package:week5_offline_notes/providers/notes_providers.dart';

class FakeNoteRepository extends NoteRepository {
  final List<Note> _items = [];
  int _nextId = 1;

  @override
  Future<List<Note>> fetchNotes() async {
    final sorted = List<Note>.from(_items)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sorted;
  }

  @override
  Future<Note> addNote({required String title, String body = ''}) async {
    final note = Note(
      id: _nextId++,
      title: title,
      body: body,
      updatedAt: DateTime.now(),
      dirty: true,
    );
    _items.add(note);
    return note;
  }

  @override
  Future<int> countDirty() async {
    return _items.where((n) => n.dirty).length;
  }

  @override
  Future<void> markAllSynced() async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(dirty: false);
    }
  }
}

void main() {
  test('Note serialization preserves dirty flag and updatedAt', () {
    final timestamp = DateTime.parse('2026-11-27T10:00:00.000Z');
    final original = Note(
      id: 1,
      title: 'Offline Draft',
      body: 'Saved locally',
      updatedAt: timestamp,
      dirty: true,
    );

    final restored = Note.fromMap(original.toMap());

    expect(restored.id, 1);
    expect(restored.title, 'Offline Draft');
    expect(restored.body, 'Saved locally');
    expect(restored.updatedAt, timestamp);
    expect(restored.dirty, isTrue);
  });

  test('NotesNotifier tracks dirty state offline and resets after syncNow',
      () async {
    final fakeRepo = FakeNoteRepository();
    final container = ProviderContainer(
      overrides: [
        noteRepositoryProvider.overrideWithValue(fakeRepo),
      ],
    );
    addTearDown(container.dispose);

    await container.read(notesProvider.future);
    await container
        .read(notesProvider.notifier)
        .addNote(title: 'Offline Item', body: 'Pending sync');

    expect(await container.read(dirtyCountProvider.future), 1);

    final syncedCount = await container.read(notesProvider.notifier).syncNow();
    expect(syncedCount, 1);
    expect(await container.read(dirtyCountProvider.future), 0);
  });
}