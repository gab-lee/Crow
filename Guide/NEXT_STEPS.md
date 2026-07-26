# Next Steps

Updated after the "added persistence" / "added gitignore" / "udpate"
commits. `LEARNING_PATH.md` is now a numbered exercise sheet (`ex00`–`ex12`);
this list is the same work, ordered for doing rather than for reading.
See `PROGRESS.md` for the full state.

## Fix first (real bugs, small diffs)

1. **ex10 — `ShowDetailView.swift`** — in `.onAppear`, change
   `var watchlistEntry = viewModel.fetchWatchlistEntry()` to
   `viewModel.watchlistEntry = viewModel.fetchWatchlistEntry()` so the
   "already in watchlist" branch actually renders. Also remove the
   duplicate, unconditional second "Add" button.
2. **ex04 — `TMDBService.searchShows`** — the `guard let data = data else { return }`
   and `guard error == nil else { return }` branches need to call
   `completion([])` (or a proper error type once you introduce one)
   before returning, otherwise `SearchViewModel.isLoading` never resets
   on failure.
3. **ex00 — Confirm the `Config.plist` filename casing** matches exactly
   what `Bundle.main.url(forResource: "config", withExtension: "plist")`
   is asking for — rename one side so they agree, before this becomes a
   `fatalError` on a machine with different case-sensitivity behavior.

## Repo hygiene

4. Add `*.DS_Store`, `xcuserdata/`, and `*.xcuserstate` to `.gitignore`,
   then `git rm --cached` the already-tracked `crow/.DS_Store`,
   `crow/crow/.DS_Store`, and `UserInterfaceState.xcuserstate`.

## Decide, then act

5. **`Entry.swift`** — decide whether it stays (as a Core-Data-independent
   struct, useful for previews/tests) or goes (since `WatchlistEntry`
   already covers the record). Either way, stop leaving it as a dangling
   empty stub. Not its own numbered exercise since it's a decision, not a
   function to write.
6. **ex12 — CloudKit.** The README commits to CoreData + CloudKit, which
   matters for the shared-log premise. Migrate `PersistenceController`
   from `NSPersistentContainer` to `NSPersistentCloudKitContainer`, and
   check the `WatchlistEntry` model against CloudKit's constraints
   (attributes need defaults/optionality) before ex11's UI is built out
   further on top of the current local-only store.

## ex01 / ex02 (quick wins)

7. Add `Show.displayTitle` and `WatchStatus.displayLabel` (ex01, ex02) —
   small, and they immediately remove the duplicated title-fallback logic
   in `SearchView.swift`/`ShowDetailView.swift` and the raw-rawValue
   status text in `ShowDetailView.swift`.

## ex11 (continue)

8. Build out `HomeView`/`HomeViewModel` and `WatchlistView` for real —
   both are still "Hello, World!" placeholders. `WatchlistView` should
   read from `DataService.fetchWatchlistEntries()`.
9. Wire `SearchViewModel.isLoading` into `SearchView` (a spinner) and add
   an empty-results state; `WatchlistView` needs an empty-watchlist state
   too.
10. Once Home/Watchlist are real, re-check ex11's status in
    `LEARNING_PATH.md` — should read ✅.

## After ex12

11. No test target exists yet. Once ex11/ex12 settle, add one and start
    with `SearchViewModel`/`ShowDetailViewModel` (ex08/ex09) — they're
    pure logic with an injectable `DataService`, straightforward to test
    in isolation.

## Housekeeping

- Keep `PROGRESS.md` no more than a session or two stale — it's the
  written record for exactly the kind of drift this update just went
  through (Guide said "empty stub," code had already moved to
  persistence + a working search screen).
