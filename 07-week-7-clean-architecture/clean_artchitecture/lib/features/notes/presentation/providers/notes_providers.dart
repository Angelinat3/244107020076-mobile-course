import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:clean_artchitecture/core/failures.dart';
import 'package:clean_artchitecture/features/notes/data/datasources/notes_db.dart';
import 'package:clean_artchitecture/features/notes/data/repositories/note_repository_impl.dart';
import 'package:clean_artchitecture/features/notes/domain/entities/note.dart';
import 'package:clean_artchitecture/features/notes/domain/repositories/note_repository.dart';
import 'package:clean_artchitecture/features/notes/domain/usecases/get_notes.dart';

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepositoryImpl(openDb: openNotesDb);
});

final getNotesProvider = Provider<GetNotes>((ref) {
  return GetNotes(ref.watch(noteRepositoryProvider));
});

final notesProvider = FutureProvider<List<Note>>((ref) async {
  final result = await ref.watch(getNotesProvider).call();
  if (result.failure != null) {
    throw Exception(result.failure!.message);
  }
  return result.notes;
});

Future<({Note? note, Failure? failure})> createNote(
  WidgetRef ref, {
  required String title,
  String body = '',
}) async {
  final repo = ref.read(noteRepositoryProvider);
  final res = await repo.addNote(title: title, body: body);
  if (res.failure == null) {
    ref.invalidate(notesProvider);
  }
  return res;
}
