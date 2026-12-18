# KaraokayRemote — Fully Functional Remote Plan (v2)

Status: **Decisions confirmed — ready for implementation pending final go-ahead.**

---

## 1. Goal

Turn `karaokay-remote` into a public Flutter app (Android/iOS) that acts as a remote control for one `karaokeapp` host instance:

- A KaraokeApp user signs in and has a Firebase Auth UID (example: `00G0ul8Z4sXglATyLKRaAlKB5Pv2`).
- Multiple KaraokayRemote users can pair to that UID at the same time (party scenario: 1 host + up to 7 remotes).
- After pairing, remote users can:
  - Search the shared song catalog (`songs` collection) with Firestore autocomplete and **reserve** songs to the host queue.
  - View the full queue.
  - Delete or skip **only** queue items they added (`addedBy == their remoteUid`).
- KaraokeApp remains the playback authority: it owns the local queue, plays songs, optionally connects to a Smart TV, and mirrors/syncs queue state to Firestore.
- KaraokeApp is independent: remote app is optional for guests who prefer to use the host device directly.

---

## 2. Confirmed decisions

1. **Queue document ID:** Firestore auto-ID per queue entry (`users/{karaokeUid}/queue/{queueItemId}`). Store `videoId` as a field. This allows the same song to be queued more than once and preserves per-entry ownership.
2. **Skip vs delete:**
   - **Delete** = remove a queued (not yet playing) item from `users/{karaokeUid}/queue`.
   - **Skip** = skip the **currently playing** song via `users/{karaokeUid}/remoteCommands`. When a song is skipped, KaraokeApp also deletes its queue doc from Firestore.
   - Queue UI rule: if `status == 'playing'` show **only Skip** (no delete); otherwise show **Delete** for owned items.
3. **Permissions:** No KaraokeApp approval needed for delete/skip. A remote user may delete/skip only items where `addedBy == remoteUid`. Host-added items (`addedBy == 'karaoke'` or host UID) are read-only for remotes.
4. **Pairing:** Two input options — manual UID entry or QR scan. QR payload = **plain UID string**. For now KaraokeApp **auto-accepts** pairing (no accept/reject dialog); accept/reject UI comes later.
5. **Auth:**
   - Reserving songs to the queue works **without visible sign-in** using anonymous Firebase Auth UID for ownership (`addedBy`).
   - The FAB in `BrowseView` is for **adding songs to the Firestore `songs` catalog** (different from reserving). It requires explicit sign-in (Google recommended). Use `linkWithCredential` to preserve the anonymous UID when possible.
   - Two search functions exist in the remote app: (a) Firestore `songs` search for reserving, (b) YouTube-backed add-to-catalog flow for missing songs.
6. **KaraokeApp changes are in scope.** KaraokeApp is already published; remote app is not yet on stores. Implement KaraokeApp queue sync/pairing/auto-accept now so it is ready when remote ships.
7. **Catalog scope:** Show **all** documents in `songs` (the collection contains only karaoke songs).
8. **Playing item:** No delete icon; only skip icon. Skipped songs are deleted from Firestore queue as well.
9. **Offline host:** Acceptable that remote writes wait until KaraokeApp reconnects/syncs.
10. **Topology:** Multiple remotes → one host. One remote connects to one host at a time (switch by disconnect/reconnect).

---

## 3. Current state findings

### KaraokayRemote (`/Users/karaokay/develop/karaokay/karaokay-remote`)

- Flutter app name/package: `remote`; Android `applicationId = com.karaoke.remote`; iOS bundle `com.karaoke.remote`.
- Firebase project `karaokay-778af` is already configured:
  - `lib/firebase_options.dart` exists.
  - `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist` exist.
  - `android/app/build.gradle.kts` applies `com.google.gms.google-services`.
- **Not initialized yet:** `lib/main.dart` does not call `Firebase.initializeApp`; `pubspec.yaml` lacks `firebase_core`, `cloud_firestore`, `firebase_auth`, `cloud_functions`, `shared_preferences`, `google_sign_in`.
- Current UI is dummy/local:
  - `lib/data/repositories/queue_repository.dart` returns hardcoded lists.
  - `lib/viewmodels/queue_viewmodel.dart` mutates in-memory lists; `addDummyItem`/`removeItem` are local only.
  - `lib/views/search/search_view.dart` is a placeholder `BrowseView` with an empty FAB.
  - `lib/views/queue/queue_view.dart` has a dummy "Add Song" bottom sheet and an internal Browse toggle.
  - `lib/views/gate/connect_gate_view.dart` and `lib/views/settings/settings_view.dart` accept any ID without validation.
  - `lib/viewmodels/settings_viewmodel.dart` stores `karaokeId` in memory and simulates Google sign-in.
- Keep/reuse:
  - `lib/widgets/custom_bottom_nav_bar.dart`, `lib/views/main_navigation_view.dart` (center action → `BrowseView`).
  - `lib/widgets/queue_item_card.dart`, `lib/widgets/song_browse_card.dart` (adapt for ownership/actions).
  - `lib/views/settings/qr_scanner_view.dart` (`mobile_scanner`).
  - `lib/core/utils/responsive.dart` (`ResponsiveContentContainer`).

### KaraokeApp (`/Users/karaokay/develop/karaokay/karaokeapp`)

- Playback queue is **local only**: `mobile_homepage.dart` keeps `_titleList`, `_urlList`, `_channelList` in SharedPreferences. `_urlList` stores YouTube video IDs.
- No Firestore `users/{uid}/queue`, no pairing/auto-accept, no remote command listener yet.
- Song catalog search already uses Firestore `searchKeywords` autocomplete (`_searchByKeywords` in `implement_firebase_remote_datasource.dart`).
- `songs` docs observed in production include: `videoId` (doc ID), `title`, `titleLowercase`, `channelTitle`, `channelId`, `duration` ISO-8601 (`PT4M23S`), `thumbnails` (single URL string), `languageName`, `searchKeywords`, `isKaraoke`, `uploadedBy`, `created`, `publishedAt`, `isEmbedded`, `batchAndNextToken`. `artist`/`channelUrl` may be absent.
- `functions/index.js` currently only exposes `getApiKeys` (returns YouTube + Algolia keys). It uses `firebase-functions` v2 `onCall` and secrets.
- `YoutubeService` already validates videos via YouTube Data API v3 (`videos.list`): embeddable/public, category Music/Entertainment, title/description/tags contain karaoke/instrumental/sing-along, duration 30s–20m, horizontal.
- `_addFirestoreSongFromUser` writes `songs/{videoId}` with `searchKeywords` built by `SearchKeywordService` and enforces `users/{uid}/songCounts/{date}` daily limit (100/day).

---

## 4. Firestore schema

### 4.1 Song catalog (existing)

- Path: `songs/{videoId}` (document ID = YouTube video ID).
- Remote reads only for reserving. Catalog additions go through a callable function (admin SDK) — see §7.
- Relevant fields: `videoId`, `title`, `channelTitle`, `channelId`, `duration` (`PT4M23S`), `thumbnails` (URL), `artist?`, `languageName?`, `isKaraoke?`, `searchKeywords`, `uploadedBy`, `created`, `publishedAt`.

### 4.2 Karaoke queue (new)

- Path: `users/{karaokeUid}/queue/{queueItemId}` where `queueItemId` is a Firestore auto-ID.
- Fields:

```json
{
  "queueItemId": "j8n2kOuUfblkdbrcIQQ2",
  "videoId": "--3TDAUh4dE",
  "title": "Fernando - KARAOKE VERSION - as popularized by ABBA",
  "channelTitle": "Pinoy Videoke Tambayan",
  "channelId": "...",
  "artist": "ABBA",
  "thumbnailUrl": "https://i.ytimg.com/vi/--3TDAUh4dE/mqdefault.jpg",
  "duration": "PT4M23S",
  "durationDisplay": "4:23",
  "addedAt": "<serverTimestamp>",
  "addedBy": "<remoteUid or 'karaoke'>",
  "addedByName": "Guest",
  "source": "remote | karaoke",
  "status": "queued | playing | done | cancelled",
  "queueOrder": 3
}
```

- Ordering: KaraokeApp is authoritative. It maintains `queueOrder` = index in local `_urlList`. Remote sorts by `queueOrder` when present, else `addedAt`.
- Ownership:
  - `addedBy == 'karaoke'` or host UID → host-added; remotes view only.
  - `addedBy == <remoteUid>` → that remote may delete/skip.
- Duplicate policy: remote UI disables Add when `videoId` already exists anywhere in queue; KaraokeApp also dedupes by `videoId` when merging remote docs.

### 4.3 Pairing handshake (new)

- `users/{karaokeUid}/remoteRequests/{remoteUid}`
  - Doc ID = remote Firebase Auth UID (idempotent).
  - Fields: `remoteUid`, `remoteName`, `deviceId?`, `status` (`pending | approved | rejected | revoked`), `createdAt`, `updatedAt`, `approvedAt?`, `lastSeenAt?`.
  - Remote creates/listens to its own doc. KaraokeApp auto-approves for now (later: accept/reject dialog).
- `users/{karaokeUid}/remoteDevices/{remoteUid}`
  - Approved-device mirror used by security rules.
  - Fields: `remoteUid`, `remoteName`, `approvedAt`, `lastSeenAt?`, `revokedAt?`.
  - KaraokeApp writes on auto-accept; deletes/marks revoked on disconnect.

### 4.4 Remote commands (new)

- Path: `users/{karaokeUid}/remoteCommands/{commandId}`
- Fields:

```json
{
  "type": "skip",
  "targetQueueItemId": "<queueItemId currently playing>",
  "requestedBy": "<remoteUid>",
  "requestedByName": "Guest",
  "createdAt": "<serverTimestamp>",
  "status": "pending | done | failed"
}
```

- KaraokeApp listens for pending commands, verifies `targetQueueItem.addedBy == requestedBy` and `status == 'playing'`, calls `_skipVideo()`, deletes the queue doc, then marks command `done`.

---

## 5. Authentication & identity

- KaraokeApp host: already authenticated; remote only needs host UID (manual/QR).
- KaraokayRemote:
  - Always anonymous sign-in on first launch → stable `remoteUid` for queue ownership and rules.
  - Optional Google sign-in for catalog contribution. Prefer `linkWithCredential` to preserve UID. If linking is impossible (account exists), sign-in may produce a different UID; previously anonymous-added songs remain owned by the old UID (edge case, acceptable for v1).
  - `addedByName`: "Guest" for anonymous; display name/email after Google link.
- Persist locally (SharedPreferences): `karaokeUid`, `remoteUid`, `remoteName`, `isDarkMode`, catalog sign-in state.

---

## 6. YouTube catalog-add recommendation

**Recommendation: do NOT browse/search YouTube inside KaraokayRemote by default. Use Firestore `songs` as the primary catalog, and add missing songs by YouTube URL/ID through a server-side callable.**

Why:

- YouTube Data API `search.list` costs **100 quota units** per call; `videos.list` costs **1 unit** (up to 50 IDs). Default quota is ~10,000 units/day project-wide → only ~100 searches/day. With a public remote app and party usage, search browsing will exhaust quota quickly.
- Web scraping YouTube is against ToS and fragile; the official Data API is the legal path.
- KaraokeApp already validates YouTube videos (`videos.list`) and writes `songs/{videoId}` with `searchKeywords`; reuse that logic server-side.

Proposed implementation:

1. **Primary:** Remote `BrowseView` searches Firestore `songs` with the same `searchKeywords` autocomplete as KaraokeApp. All results are karaoke songs.
2. **Missing song:** FAB → "Add to catalog" sheet:
   - Require sign-in (Google).
   - **Phase 1 (recommended):** "Paste YouTube URL or ID" → callable `addYoutubeSongByUrl`.
   - **Phase 2 (optional, quota-guarded):** "Search YouTube" → callable `searchYoutubeKaraoke` with Firestore cache + per-user daily limit. Defer until URL-add proves insufficient.
3. **Callable `addYoutubeSongByUrl`** (in `karaokeapp/functions/index.js`):
   - Requires `request.auth` (signed-in remote).
   - Extracts `videoId` from URL/ID.
   - Calls `videos.list?part=snippet,contentDetails,status&id=...` (1 unit).
   - Validates: embeddable + public, duration 30s–20m, horizontal, karaoke-ish (title/description/tags contain karaoke/instrumental/sing-along, or category Music/Entertainment with user confirmation).
   - Builds `searchKeywords` with the same rules as `SearchKeywordService` (port to JS).
   - Writes `songs/{videoId}` with `uploadedBy` = auth email/uid, `isKaraoke = true`, `isEmbedded = true`, `batchAndNextToken = 'usersUpload'`.
   - Enforces daily limit via `users/{uid}/songCounts/{date}` (same 100/day as KaraokeApp) in a transaction.
   - Returns the created song JSON; remote then shows it in search results and can reserve it.
4. **Legal/ToS:** Using YouTube Data API is official; displaying titles/thumbnails/durations with attribution is allowed. Do not download videos or bypass player restrictions. Keep the API key server-side in callable secrets — never ship it in KaraokayRemote.
5. **UI copy:** Show "Powered by YouTube" attribution near YouTube-sourced results if Phase 2 search is added.

---

## 7. Implementation plan — KaraokayRemote

### R0 — Dependencies & bootstrap

- Add to `pubspec.yaml`: `firebase_core`, `cloud_firestore`, `firebase_auth`, `cloud_functions`, `shared_preferences`, `google_sign_in`.
- `lib/main.dart`: `WidgetsFlutterBinding.ensureInitialized()`, `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`, anonymous sign-in, providers: `ConnectionViewModel`, `QueueViewModel`, `SearchViewModel`, `CatalogViewModel`, `SettingsViewModel`.

### R1 — Constants, models, utilities

- `lib/core/constants/app_constants.dart`: Firestore paths/fields (`users`, `queue`, `songs`, `remoteRequests`, `remoteDevices`, `remoteCommands`, `songCounts`, `youtubeSearchCache`).
- Refactor `lib/data/models/queue_item.dart`:
  - `SongItem` = catalog song (from `songs`).
  - `QueueItem` = queue entry (from `users/{uid}/queue`) with `queueItemId`, `videoId`, `addedBy`, `addedByName`, `source`, `status`, `queueOrder`, `addedAt`.
  - `fromFirestore`/`toFirestore` helpers; handle missing `artist`/`channelUrl`; parse ISO-8601 duration to `mm:ss`.
- `lib/data/services/search_keyword_service.dart`: port `SearchKeywordService` (normalize, diacritics, words, buildSearchKeywords, queryTokens).
- `lib/data/services/duration_formatter.dart`: `PT4M23S` → `4:23`.

### R2 — Repositories

- `lib/data/repositories/firestore_song_repository.dart`
  - `searchSongs(query)`: tokenize → anchor token → `songs.where('searchKeywords', arrayContains: anchor).limit(50)` → client filter all tokens → rank (title×3 + artist×2 + channelTitle) → top 15.
  - `watchQueueVideoIds(karaokeUid)`: expose set of queued `videoId`s for "Queued" state.
- `lib/data/repositories/firestore_queue_repository.dart`
  - `watchQueue(karaokeUid)`: `users/{karaokeUid}/queue.orderBy('queueOrder').snapshots()` (fallback `addedAt`).
  - `reserveSong(karaokeUid, SongItem)`: create auto-ID doc with `addedBy = remoteUid`, `source='remote'`, `status='queued'`, `addedAt=serverTimestamp`, `addedByName`.
  - `deleteQueueItem(karaokeUid, queueItemId)`: delete own queued item.
  - `requestSkip(karaokeUid, queueItem)`: create `remoteCommands` doc type `skip`.
- `lib/data/repositories/pairing_repository.dart`
  - `createOrGetRequest(karaokeUid, remoteUid, remoteName)`.
  - `watchApproval(karaokeUid, remoteUid)`: stream `remoteDevices/{remoteUid}` (or request status) until approved.
  - `disconnect(karaokeUid, remoteUid)`: mark request `revoked` (KaraokeApp may also delete device).
- `lib/data/repositories/catalog_repository.dart`
  - `addYoutubeSongByUrl(urlOrId)`: call callable `addYoutubeSongByUrl`.
  - `searchYoutubeKaraoke(query)` (Phase 2, optional): call callable `searchYoutubeKaraoke`.

### R3 — ViewModels

- `ConnectionViewModel`: states `idle | connecting | approved | rejected | revoked | error`; `connect(karaokeUid)`, `disconnect()`, `retry()`; persists `karaokeUid`.
- `QueueViewModel` (rewrite): depends on connection + repositories; streams queue; exposes `items`, `isLoading`, `error`, `remoteUid`; `reserveSong`, `deleteItem`, `skipItem`; helpers `canDelete(item)`, `canSkip(item)`, `isPlaying(item)`, `isQueuedVideoId(videoId)`.
- `SearchViewModel`: debounced Firestore `songs` search; results; `reserveSong` delegates to `QueueViewModel`.
- `CatalogViewModel`: sign-in state for catalog contribution; `addYoutubeSongByUrl`; optional YouTube search.
- `SettingsViewModel`: real auth state, persistence, connect/disconnect delegation.

### R4 — UI

- `ConnectGateView`: manual UID or QR (plain UID) → create pairing request → auto-approved state → enter main nav. Keep Play Store fallback.
- `BrowseView` (`search_view.dart`):
  - Search field with debounce → Firestore `songs` autocomplete results (`SongBrowseCard` with Add/Queued).
  - FAB → "Add to catalog" sheet: sign-in gate → paste YouTube URL/ID → callable add → result appears in search.
- `QueueView`: queue-only (remove dummy add sheet and internal browse toggle, or keep toggle but wire to `SearchViewModel`). Render `QueueItemCard` with ownership actions.
- `QueueItemCard`: show `addedByName`/source badge; if `status=='playing'` show Skip only (owner); else show Delete (owner). Host items show no actions for remotes.
- `SettingsView`: connected host UID, remote UID/name, catalog sign-in status, disconnect/revoke.

### R5 — Security rules (Firestore)

Deploy rules covering:

- `songs/{id}`: keep existing client rules for KaraokeApp; remote catalog adds go through callable (admin SDK bypasses rules).
- `users/{karaokeUid}`: owner read/write.
- `users/{karaokeUid}/queue/{itemId}`:
  - read: owner OR approved remote.
  - create: approved remote only, `addedBy == request.auth.uid`, `source == 'remote'`.
  - update/delete: owner OR (approved remote AND `resource.data.addedBy == request.auth.uid`).
- `users/{karaokeUid}/remoteRequests/{remoteUid}`: create self; read owner/self; update owner only.
- `users/{karaokeUid}/remoteDevices/{remoteUid}`: read owner/self; write owner only.
- `users/{karaokeUid}/remoteCommands/{id}`: create approved remote with `requestedBy == request.auth.uid`; read owner/approved; update/delete owner only.
- `users/{uid}/songCounts/{date}`: owner write (for callable path admin bypasses; keep for KaraokeApp compatibility).

Rules sketch (validate in emulator before deploy):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /songs/{songId} {
      allow read: if true;
      allow write: if false; // catalog writes via callable/admin or existing KaraokeApp rules
    }
    match /users/{karaokeUid} {
      allow read, write: if request.auth != null && request.auth.uid == karaokeUid;
      function isApprovedRemote() {
        return request.auth != null &&
          exists(/databases/$(database)/documents/users/$(karaokeUid)/remoteDevices/$(request.auth.uid));
      }
      match /queue/{queueItemId} {
        allow read: if request.auth != null &&
          (request.auth.uid == karaokeUid || isApprovedRemote());
        allow create: if isApprovedRemote() &&
          request.resource.data.addedBy == request.auth.uid &&
          request.resource.data.source == 'remote';
        allow update, delete: if request.auth != null &&
          (request.auth.uid == karaokeUid ||
           (isApprovedRemote() && resource.data.addedBy == request.auth.uid));
      }
      match /remoteRequests/{remoteUid} {
        allow create: if request.auth != null && request.auth.uid == remoteUid;
        allow read: if request.auth != null &&
          (request.auth.uid == karaokeUid || request.auth.uid == remoteUid);
        allow update: if request.auth != null && request.auth.uid == karaokeUid;
      }
      match /remoteDevices/{remoteUid} {
        allow read: if request.auth != null &&
          (request.auth.uid == karaokeUid || request.auth.uid == remoteUid);
        allow write: if request.auth != null && request.auth.uid == karaokeUid;
      }
      match /remoteCommands/{commandId} {
        allow create: if isApprovedRemote() &&
          request.resource.data.requestedBy == request.auth.uid;
        allow read: if request.auth != null &&
          (request.auth.uid == karaokeUid || isApprovedRemote());
        allow update, delete: if request.auth != null && request.auth.uid == karaokeUid;
      }
    }
  }
}
```

---

## 8. Implementation plan — KaraokeApp prerequisites

### K0 — Remote sync service

- New `lib/data/services/remote_queue_sync_service.dart`:
  - Mirror local `_titleList/_urlList/_channelList` to `users/{uid}/queue` on every change.
  - Local host songs: `addedBy = 'karaoke'` (or host UID), `source='karaoke'`, `status` per position (`playing` for index 0, `queued` for rest).
  - Preserve remote docs; do not overwrite `addedBy`.
  - Maintain `queueOrder` = index.
- Listen to `users/{uid}/queue`:
  - New remote docs (`source=='remote'`) → append `videoId/title/channelTitle` to local lists + SharedPreferences (dedupe by `videoId`).
  - Deleted docs → remove matching `videoId` from local lists (if currently playing, treat as skip).
  - `status` changes → update local "Now Playing" UI if needed.

### K1 — Pairing auto-accept

- Listen to `users/{uid}/remoteRequests` where `status == 'pending'`.
- Auto-accept: write `remoteDevices/{remoteUid}` `{remoteUid, remoteName, approvedAt}` and set request `status='approved'`, `approvedAt`.
- Later: replace with accept/reject dialog.
- Show host UID/QR (plain UID) in KaraokeApp settings/remote section for guests to connect.

### K2 — Remote commands

- Listen to `users/{uid}/remoteCommands` where `status == 'pending'` and `type == 'skip'`.
- Verify target queue doc `addedBy == requestedBy` and `status == 'playing'`.
- Call `_skipVideo()`; sync deletes the queue doc; mark command `done`.

### K3 — Callable functions (`karaokeapp/functions/index.js`)

- Add `addYoutubeSongByUrl` (Phase 1) and optional `searchYoutubeKaraoke` (Phase 2, quota-guarded with cache + daily limit).
- Port `SearchKeywordService.buildSearchKeywords` to JS.
- Use `firebase-admin` Firestore for writes; enforce `songCounts` daily limit.
- Keep `getApiKeys` for KaraokeApp compatibility.

### K4 — Rules & rollout

- Deploy Firestore rules after emulator tests.
- KaraokeApp can ship queue sync/pairing before remote app is public; remote functionality stays hidden until remote app releases.

---

## 9. File-by-file change list

### KaraokayRemote

- `pubspec.yaml` — add Firebase/Firestore/Auth/Functions/SharedPreferences/GoogleSignIn deps.
- `lib/main.dart` — Firebase init, anonymous auth, providers.
- `lib/core/constants/app_constants.dart` — new.
- `lib/data/models/queue_item.dart` — split `SongItem`/`QueueItem`, Firestore mapping.
- `lib/data/services/search_keyword_service.dart` — new.
- `lib/data/services/duration_formatter.dart` — new.
- `lib/data/repositories/firestore_song_repository.dart` — new.
- `lib/data/repositories/firestore_queue_repository.dart` — new.
- `lib/data/repositories/pairing_repository.dart` — new.
- `lib/data/repositories/catalog_repository.dart` — new.
- `lib/viewmodels/connection_viewmodel.dart` — new.
- `lib/viewmodels/search_viewmodel.dart` — new.
- `lib/viewmodels/catalog_viewmodel.dart` — new.
- `lib/viewmodels/queue_viewmodel.dart` — rewrite.
- `lib/viewmodels/settings_viewmodel.dart` — real persistence/auth.
- `lib/views/gate/connect_gate_view.dart` — async pairing flow.
- `lib/views/search/search_view.dart` — Firestore search + FAB add-to-catalog.
- `lib/views/queue/queue_view.dart` — real queue UI, remove dummy add.
- `lib/widgets/queue_item_card.dart` — ownership actions (skip/delete).
- `lib/widgets/song_browse_card.dart` — search result card tweaks.
- `lib/views/settings/settings_view.dart` — connection/catalog status.
- `test/` — update/add tests.

### KaraokeApp

- `lib/data/services/remote_queue_sync_service.dart` — new.
- `lib/data/services/remote_pairing_service.dart` — new.
- `lib/presentation/ui/mobile/mobile_homepage.dart` — init listeners, show host UID/QR, handle remote adds/deletes/skips.
- `lib/presentation/ui/settings_page.dart` (or relevant settings UI) — host UID/QR display.
- `functions/index.js` — add `addYoutubeSongByUrl`, optional `searchYoutubeKaraoke`.
- `functions/search_keywords.js` — JS port of keyword builder (or inline).
- `pubspec.yaml` — add `qr_flutter` if QR generation is needed.
- Firestore rules — deploy updated rules.

---

## 10. Testing & rollout

- Unit tests: `SearchKeywordService`, duration parser, model mapping, keyword ranking.
- Widget tests: ownership-based action visibility, search debounce, add-to-catalog sign-in gate.
- Callable tests: `addYoutubeSongByUrl` validation/quota/duplicate handling (functions-test or manual).
- Firestore rules tests in emulator.
- Manual E2E: host + 2 remotes; pair → reserve → host plays → owner skips own playing song → owner deletes own queued song → non-owner cannot modify host song → offline host queues remote adds.
- Rollout: ship KaraokeApp sync/pairing first (hidden), then remote app to stores; enable catalog-add callable after remote sign-in flow is stable.

---

## 11. Definition of done

- Remote user can pair via UID/QR (auto-accepted) and reserve songs from Firestore `songs` search.
- Remote user sees full queue with ownership labels; can delete/skip only own items; playing item shows Skip only.
- Skipped songs are removed from Firestore queue by KaraokeApp.
- Signed-in remote user can add a missing YouTube karaoke song to `songs` via callable; it becomes searchable/reservable.
- KaraokeApp plays remote-added songs, mirrors queue to Firestore, auto-accepts pairings, and executes skip commands.
- Firestore rules deployed and tested; `flutter analyze` and tests pass for both apps.
