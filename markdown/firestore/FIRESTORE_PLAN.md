# Firestore Integration & Queue/Browse Plan

## 📌 Overview
This document defines the Firestore data structure and UI interaction flow between the **Queue** display and the **Browse** display inside `lib/views/queue/queue_view.dart`.

Currently, the app operates on local dummy data in `QueueRepository` without Firestore SDK dependencies (`cloud_firestore` is not wired up yet). All models, repositories, ViewModels, and views are structured to match the target Firestore schema so Firestore can be plugged in seamlessly in the next phase.

---

## 🗄️ Firestore Database Schema

### 1. Global Song Catalog (`songs` collection)
- **Path**: `songs/{videoId}`
- **Document ID**: Uses the YouTube `videoId` directly (e.g., `"IbfDM9YecOQ"`) instead of an auto-generated Firestore `documentId`.
- **Fields**:
  - `videoId`: `String` (Document ID, e.g. `"IbfDM9YecOQ"`)
  - `title`: `String` (e.g. `"Bohemian Rhapsody (Karaoke Version)"`)
  - `artist`: `String` (e.g. `"Queen"`)
  - `channelTitle`: `String` (e.g. `"Sing King Karaoke"`)
  - `channelUrl`: `String` (e.g. `"https://www.youtube.com/@SingKingKaraoke"`)
  - `thumbnailUrl`: `String`
  - `duration`: `String` (e.g. `"05:55"`)

### 2. Per-User Karaoke Queue (`users > documentId > queue > videoId`)
- **Path**: `users/{documentId}/queue/{videoId}`
- **User Document ID (`documentId`)**: Unique user / karaoke session document ID (e.g., `"ZhXtSvcYCO4nBcwbIxW4"`, connected via QR/ID in `SettingsViewModel.karaokeId`).
- **Queue Subcollection (`queue`)**: Each document inside `queue` uses `videoId` as its document ID (e.g., `"IbfDM9YecOQ"`).
- **Fields inside `users/{documentId}/queue/{videoId}`**:
  - `videoId`: `String` (matches document ID)
  - `title`: `String`
  - `artist`: `String`
  - `channelTitle`: `String`
  - `channelUrl`: `String`
  - `thumbnailUrl`: `String`
  - `duration`: `String`
  - `addedAt`: `Timestamp` (stored as `DateTime` / ISO-8601 string in local model)

> **Why per-user subcollections?**
> Storing queued songs under `users/{documentId}/queue/{videoId}` ensures each user (`documentId`) has an isolated queue and displays only their own list of `videoId` documents.

---

## 🔄 UI & Interaction Flow (`QueueView`)

1. **AppBar Action Toggle Button (`lib/views/queue/queue_view.dart`)**:
   - Replaces the previous refresh `IconButton` with a **blue button** (`Color(0xFF2196F3)`).
   - **Default State (Queue Mode)**:
     - Button text: **`"Browse"`**
     - Body displays the user's queued songs from `users/{documentId}/queue/{videoId}`.
   - **Toggled State (Browse Mode)**:
     - Clicking **`"Browse"`** changes the button text to **`"Queue"`** and switches the display to the **Browse** list from the `songs` collection (`songs/{videoId}`).
     - Clicking **`"Queue"`** switches the button text back to **`"Browse"`** and restores the **Queue** display.

2. **Selecting Songs from Browse**:
   - In the Browse display, tapping a song (or its Add action) selects that song from `songs/{videoId}` and saves its metadata (`title`, `artist`, `channelTitle`, `channelUrl`, `thumbnailUrl`, `duration`, `addedAt`) into `users/{documentId}/queue/{videoId}`.
   - Because each queue entry is keyed by `videoId`, duplicate entries for the same `videoId` are avoided, and the user receives visual confirmation (`SnackBar` + queued indicator).

---

## 🧩 Current Implementation (Dummy Data Phase)

- **Model (`lib/data/models/queue_item.dart`)**:
  - `SongItem` (with `typedef QueueItem = SongItem`) models both `songs/{videoId}` and `users/{documentId}/queue/{videoId}` with `fromMap` / `toMap` serialization.
- **Repository (`lib/data/repositories/queue_repository.dart`)**:
  - `fetchQueueItems()`: Returns dummy items representing `users/{documentId}/queue/{videoId}`.
  - `fetchSongs()`: Returns dummy items representing the `songs/{videoId}` collection.
- **ViewModel (`lib/viewmodels/queue_viewmodel.dart`)**:
  - Manages `isBrowseMode`, `toggleBrowseMode()`, `items` (queue), `songs` (catalog), `addSongToQueue(SongItem song)`, and `removeItem(String videoId)`.
- **Widgets & Views**:
  - `lib/views/queue/queue_view.dart`: Blue `"Browse"` / `"Queue"` toggle button and conditional Queue / Browse list rendering.
  - `lib/widgets/queue_item_card.dart`: Queue item card keyed by `videoId`.
  - `lib/widgets/song_browse_card.dart`: Browse catalog song card with queued state and tap-to-add support.

---

## 🚀 Future Firestore Implementation Checklist

1. Add `firebase_core` and `cloud_firestore` to `pubspec.yaml` and initialize Firebase in `main.dart`.
2. Pass the active `documentId` (from `SettingsViewModel.karaokeId`) into `QueueRepository` / `QueueViewModel`.
3. Update `QueueRepository`:
   - `watchQueueItems(String documentId)` -> `FirebaseFirestore.instance.collection('users').doc(documentId).collection('queue').orderBy('addedAt').snapshots()` using `SongItem.fromMap(doc.data(), doc.id)`.
   - `fetchSongs()` -> `FirebaseFirestore.instance.collection('songs').get()` using `SongItem.fromMap(doc.data(), doc.id)`.
   - `addSongToQueue(String documentId, SongItem song)` -> `.collection('users').doc(documentId).collection('queue').doc(song.videoId).set(song.toMap())`.
   - `removeQueueItem(String documentId, String videoId)` -> `.collection('users').doc(documentId).collection('queue').doc(videoId).delete()`.
4. Add Firestore security rules restricting `users/{documentId}/queue/{videoId}` read/write access and read-only public access for `songs/{videoId}`.
