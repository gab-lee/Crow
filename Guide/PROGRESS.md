# Progress Snapshot

_Last updated: 2026-07-20 (after "added persistence" / "added gitignore" /
"udpate" commits on `main`)_

## Stage: Ideation → ex00–ex09 mostly done, ex10–ex12 not started

The README's scope is now concrete: Crow is a **shared** watch log (you +
your wife) with search, quick logging of watched/queued shows, lightweight
rating/notes, and CoreData + CloudKit storage. Real, working code now
exists for search, persistence, and one full screen — this is well past
plain scaffolding.

## What's implemented

```
crow/crow/App/
  Config.swift                 reads TMDB_API_KEY from a bundled plist — implemented
  WatchStatus.swift             enum: queued / watching / paused / watched — implemented
  crowApp.swift                 @main entry point — implemented (unchanged)
crow/crow/Models/
  Show.swift                    Identifiable + Codable, snake_case CodingKeys — implemented
  Entry.swift                   still an empty stub — see "Open question" below
crow/crow/ViewModels/
  SearchViewModel.swift          query/results/isLoading, calls DataService — implemented
  ShowDetailViewModel.swift      show + watch status + save/fetch — implemented
                                 (this used to be misfiled under Views/ — fixed)
  HomeViewModel.swift            still an empty stub
crow/crow/Views/
  ContentView.swift              TabView: Home / Search / Watchlist — implemented
  SearchView.swift                live search field + results list — implemented
  ShowDetailView.swift            poster/title/overview + add-to-watchlist sheet — implemented,
                                  has a real bug (see below)
  HomeView.swift                  still "Hello, World!" placeholder
  WatchlistView.swift             still "Hello, World!" placeholder
crow/crow/Services/
  TMDBService.swift               URLSession-based search/multi call — implemented,
                                  has a real bug on failure (see below)
  CoreDataService.swift           save/fetch/delete/update on WatchlistEntry — implemented
  DataService.swift               composes TMDBService + CoreDataService — implemented
crow/crow/Persistence/
  PersistenceController.swift     NSPersistentContainer("CrowModel") — implemented,
                                  not yet CloudKit-backed (see below)
crow/crow/CrowModel.xcdatamodeld/ WatchlistEntry entity: id, title, mediaType, posterPath,
                                  status, rating, notes — implemented
```

Detailed per-exercise status (`ex00`–`ex12`: what's checked off, what's
not, and why) now lives in `LEARNING_PATH.md` — this file is the summary,
that file is the source of truth per exercise.

## Real bugs found while reviewing this push

1. **`ShowDetailView.swift`** — `.onAppear` assigns the fetched watchlist
   entry into a throwaway local `var` instead of `viewModel.watchlistEntry`
   (the actual `@Published` property the view reads). Net effect: the
   "already in your watchlist" state never renders, even for a show
   that's already saved. There's also a leftover duplicate "Add" button.
2. **`TMDBService.searchShows`** — on a failed request (no data, or an
   error), the function returns without ever calling `completion`. That
   leaves `SearchViewModel.isLoading` stuck at `true` forever with no
   error surfaced — a real user-visible bug (e.g. searching with no
   network just spins indefinitely).

## Open questions worth deciding soon

- **`Entry.swift`** is an empty stub. The "watched/queued" record is
  currently the Core Data entity `WatchlistEntry`, used directly by
  `CoreDataService`. Decide: keep `Entry.swift` as a lightweight
  Core-Data-independent struct (useful for previews/tests without a
  persistent store), or delete it since `WatchlistEntry` covers the need.
- **CloudKit.** The README commits to "CoreData + CloudKit for storage,"
  which is central to the shared-with-my-wife premise, but
  `PersistenceController` is a plain `NSPersistentContainer` today, not
  `NSPersistentCloudKitContainer` (ex12). Worth wiring up before ex11's UI
  goes much further, since CloudKit constrains the Core Data model
  (optional attributes, no non-optional relationships) and retrofitting
  is more painful than building it in.
- **`Config.swift`/`Config.plist` filename casing.** `Config.swift` asks
  `Bundle.main` for a resource named `config.plist` (lowercase `c`);
  `.gitignore` references `crow/crow/App/Config.plist` (capital `C`).
  Bundle resource lookups are case-sensitive at runtime — worth confirming
  the actual bundled filename matches exactly, or this is a
  `fatalError("Missing API Key")` waiting to happen on a case-sensitive
  build.

## Repo hygiene

- `.gitignore` currently only excludes `crow/crow/App/Config.plist`.
  `crow/.DS_Store`, `crow/crow/.DS_Store`, and
  `UserInterfaceState.xcuserstate` got committed in this push — none of
  those should be tracked (see `NEXT_STEPS.md`).
