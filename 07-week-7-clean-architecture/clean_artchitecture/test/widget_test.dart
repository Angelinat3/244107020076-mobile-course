import 'package:flutter_test/flutter_test.dart';
import 'package:clean_artchitecture/core/failures.dart';
import 'package:clean_artchitecture/features/notes/domain/entities/note.dart';
import 'package:clean_artchitecture/features/notes/domain/repositories/note_repository.dart';
import 'package:clean_artchitecture/features/notes/domain/usecases/get_notes.dart';

class FakeNoteRepository implements NoteRepository {
  FakeNoteRepository({this.items = const [], this.fail = false});

  final List<Note> items;
  final bool fail;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async {
    if (fail) {
      return (
        notes: const <Note>[],
        failure: const LocalFailure('simulated read failure'),
      );
    }
    return (notes: items, failure: null);
  }

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async {
    return (
      note: Note(
        id: 1,
        title: title,
        body: body,
        updatedAt: DateTime(2026, 12, 1),
        dirty: true,
      ),
      failure: null,
    );
  }
}

void main() {
  test('GetNotes returns notes from repository on success', () async {
    final repo = FakeNoteRepository(
      items: [
        Note(id: 1, title: 'Architecture', updatedAt: DateTime(2026, 12, 1)),
      ],
    );

    final result = await GetNotes(repo).call();

    expect(result.failure, isNull);
    expect(result.notes.length, 1);
    expect(result.notes.first.title, 'Architecture');
  });

  test('GetNotes returns LocalFailure cleanly when repository fails', () async {
    final repo = FakeNoteRepository(fail: true);

    final result = await GetNotes(repo).call();

    expect(result.failure, isA<LocalFailure>());
    expect(result.notes, isEmpty);
  });
}
