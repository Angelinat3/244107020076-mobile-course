import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local/note.dart';
import '../data/prefs.dart';
import '../data/repositories/note_repository.dart';
import '../data/sync.dart';

final prefsRepositoryProvider = Provider<PrefsRepository>((ref) {
  return PrefsRepository();
});

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepository();
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    notesRepo: ref.watch(noteRepositoryProvider),
    prefsRepo: ref.watch(prefsRepositoryProvider),
  );
});

class ForceOfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOffline(bool value) => state = value;
}

final forceOfflineProvider = NotifierProvider<ForceOfflineNotifier, bool>(
  ForceOfflineNotifier.new,
);

class DarkModeNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    return ref.watch(prefsRepositoryProvider).getDarkMode();
  }

  Future<void> toggle() async {
    final current = state.value ?? false;
    final next = !current;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(prefsRepositoryProvider).setDarkMode(next);
      return next;
    });
  }
}

final darkModeProvider = AsyncNotifierProvider<DarkModeNotifier, bool>(
  DarkModeNotifier.new,
);

class NotesNotifier extends AsyncNotifier<List<Note>> {
  @override
  Future<List<Note>> build() async {
    return ref.watch(noteRepositoryProvider).fetchNotes();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(noteRepositoryProvider).fetchNotes(),
    );
  }

  Future<void> addNote({required String title, String body = ''}) async {
    await ref.read(noteRepositoryProvider).addNote(title: title, body: body);
    await refresh();
    ref.invalidate(dirtyCountProvider);
  }

  Future<void> updateNote(Note note) async {
    await ref.read(noteRepositoryProvider).updateNote(note);
    await refresh();
    ref.invalidate(dirtyCountProvider);
  }

  Future<void> deleteNote(int id) async {
    await ref.read(noteRepositoryProvider).deleteNote(id);
    await refresh();
    ref.invalidate(dirtyCountProvider);
  }

  Future<int> syncNow() async {
    final syncedCount = await ref.read(syncServiceProvider).syncNotes();
    await refresh();
    ref.invalidate(dirtyCountProvider);
    return syncedCount;
  }
}

final notesProvider = AsyncNotifierProvider<NotesNotifier, List<Note>>(
  NotesNotifier.new,
);

final dirtyCountProvider = FutureProvider<int>((ref) async {
  ref.watch(notesProvider);
  return ref.watch(noteRepositoryProvider).countDirty();
});

final cachedPostsProvider =
    FutureProvider<List> ((ref) async {
  final forceOffline = ref.watch(forceOfflineProvider);
  return ref
      .watch(syncServiceProvider)
      .loadPostsCacheFirst(forceOffline: forceOffline);
});