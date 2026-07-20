# Next Steps

Updated after the "added persistence" / "added gitignore" / "udpate"
commits. Circle 0 and most of Circle 1–3 landed for real; this list picks
up from there. See `PROGRESS.md` for the full state and `LEARNING_PATH.md`
for the per-circle checklists these map to.

## Fix first (real bugs, small diffs)

1. **`ShowDetailView.swift`** — in `.onAppear`, change
   `var watchlistEntry = viewModel.fetchWatchlistEntry()` to
   `viewModel.watchlistEntry = viewModel.fetchWatchlistEntry()` so the
   "already in watchlist" branch actually renders. Also remove the
   duplicate, unconditional second "Add" button.
2. **`TMDBService.searchShows`** — the `guard let data = data else { return }`
   and `guard error == nil else { return }` branches need to call
   `completion([])` (or a proper error type once you introduce one)
   before returning, otherwise `SearchViewModel.isLoading` never resets
   on failure.
3. **Confirm the `Config.plist` filename casing** matches exactly what
   `Bundle.main.url(forResource: "config", withExtension: "plist")` is
   asking for — rename one side so they agree, before this becomes a
   `fatalError` on a machine with different case-sensitivity behavior.

## Repo hygiene

4. Add `*.DS_Store`, `xcuserdata/`, and `*.xcuserstate` to `.gitignore`,
   then `git rm --cached` the already-tracked `crow/.DS_Store`,
   `crow/crow/.DS_Store`, and `UserInterfaceState.xcuserstate`.

## Decide, then act

5. **`Entry.swift`** — decide whether it stays (as a Core-Data-independent
   struct, useful for previews/tests) or goes (since `WatchlistEntry`
   already covers the record). Either way, stop leaving it as a dangling
   empty stub.
6. **CloudKit.** The README commits to CoreData + CloudKit, which matters
   for the shared-log premise. Migrate `PersistenceController` from
   `NSPersistentContainer` to `NSPersistentCloudKitContainer`, and check
   the `WatchlistEntry` model against CloudKit's constraints (attributes
   need defaults/optionality) before Circle 4's UI is built out further
   on top of the current local-only store.

## Circle 4 (continue)

7. Build out `HomeView`/`HomeViewModel` and `WatchlistView` for real —
   both are still "Hello, World!" placeholders. `WatchlistView` should
   read from `DataService.fetchWatchlistEntries()`.
8. Wire `SearchViewModel.isLoading` into `SearchView` (a spinner) and add
   an empty-results state; `WatchlistView` needs an empty-watchlist state
   too.
9. Once Home/Watchlist are real, re-run Circle 4's self-check in
   `LEARNING_PATH.md` — most of it should be close.

## Circle 5 (not started)

10. No test target exists yet. Once Circle 4 settles, add one and start
    with `SearchViewModel`/`ShowDetailViewModel` — they're pure logic with
    an injectable `DataService`, straightforward to test in isolation.

## Housekeeping

- Keep `PROGRESS.md` no more than a session or two stale — it's the
  written record for exactly the kind of drift this update just went
  through (Guide said "empty stub," code had already moved to
  persistence + a working search screen).
