# week5_offline_notes

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

![alt text](image.png)

# AI Challenge — Week 5 Local Storage & Offline First

## Prompt
Design an offline-first Flutter notes application using Riverpod, SharedPreferences for user preferences, and sqflite for persistent notes and cached posts, including cache-first reads, dirty-flag sync with last-write-wins conflict handling, and unit/provider tests.

## Storage Comparison

| Option | Role in Assignment | Pros | Cons |
| :--- | :--- | :--- | :--- |
| `SharedPreferences` | `dark_mode` & `last_opened_at` | Simple key-value persistence for small flags/timestamps | No SQL queries, sorting by `updated_at`, or large collection scaling |
| `sqflite` | `notes` table & `cached_posts` cache | Structured tables, `ORDER BY updated_at DESC`, dirty-flag queries | Requires SQL schema setup and async database calls |
| `dio` (REST API) | Fetching external posts & syncing | Remote source of truth when online | Fails or times out when offline |

## Final Decision & Technical Reasons
- Keep `SharedPreferences` strictly for primitive settings (`dark_mode`, `last_opened_at`).
- Store notes and cached posts in SQLite (`sqflite`) via `NoteRepository` and `SyncService` so reads succeed offline (`loadPostsCacheFirst`) and local writes mark `dirty = 1` until `syncNotes()` runs.
- Use **last-write-wins** based on `updated_at` (`DateTime` comparison) to resolve concurrent modifications deterministically before clearing dirty flags.

Why must the note list not be stored in SharedPreferences? What breaks if this rule is violated?SharedPreferences is designed for small, flat key-value settings (bool, int, double, String, StringList), not structured collections or queryable records. If you store a note list there, every read or write must serialize and deserialize the entire list in memory, ordering by updated_at or filtering unsynced items becomes manual and slow as notes grow, partial or concurrent writes risk data loss or bloated preference files, and app settings get mixed with domain data.

When is cache-first enough, and when do you need another strategy (e.g. network-first for real-time prices)?
Cache-first is enough when fast startup, offline readability, and tolerating slightly stale data matter more than immediate freshness—such as reading cached posts, reference articles, or browsing non-critical feeds. You need another strategy such as network-first (falling back to cache only when offline or timed out) when stale data causes real harm, such as live market or commodity prices, real-time seat/inventory availability, balances, or current permission/session states.

How does a dirty flag become a sync queue without blocking the UI? When does a separate queue (outbox table) become necessary?
Marking records with dirty = 1 turns modified rows into a pending set that a background or async sync routine (syncNotes()) queries off the UI build/frame path, sending updates and clearing dirty only after confirmation while Riverpod updates state asynchronously. A separate outbox table becomes necessary when you need to record deletions (since a deleted row is no longer in notes), preserve strict operation ordering across multiple entities, track per-item retry counts/errors/backoff, or store distinct mutation payloads.

Which part of the AI recommendation did you reject, and why?
You can reject keeping note collections in key-value preferences or adding heavy sync middleware/outbox tables for a small single-user notes app, because keeping preferences in SharedPreferences, structured notes and cached posts in sqflite, and sync centered on a dirty flag with last-write-wins on updated_at keeps the architecture clean, testable, and aligned with the assignment scope.