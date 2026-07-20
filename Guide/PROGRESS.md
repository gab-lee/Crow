# Progress Snapshot

_Last updated: 2026-07-20_

## Stage: Ideation → early scaffold

`README.md` says "Ideation." That's accurate for the *logic* — the Xcode
project has been scaffolded with the intended MVVM architecture, but almost
every file is still an empty stub (just the Xcode header comment and an
`import Foundation`/`import SwiftUI`). Nothing is implemented yet.

## What exists

```
crow/crow.xcodeproj/            Xcode project, opens and builds
crow/crow/App/crowApp.swift     @main entry point, loads ContentView() — implemented
crow/crow/Models/
  Show.swift                    empty stub
  Entry.swift                   empty stub
crow/crow/ViewModels/
  HomeViewModel.swift           empty stub
  SearchViewModel.swift         empty stub
  ShowDetailViewModel.swift     empty stub
crow/crow/Views/
  ContentView.swift             empty stub
  HomeView.swift                empty stub
  SearchView.swift              empty stub
  WatchlistView.swift           empty stub
  ShowDetailViewModel.swift     stray duplicate filename — this is a View file
                                 named like a ViewModel; needs cleanup (see
                                 NEXT_STEPS.md)
crow/crow/Services/
  DataService.swift             empty stub
  CoreDataService.swift         empty stub
  TMDBService.swift             empty stub
crow/crow/Resources/Assets.xcassets/   default asset catalog only
approach.md                     empty
```

## What the architecture implies (from naming, not yet from code)

- **Data model**: a `Show` (a TV/movie the user has watched or wants to
  watch) and an `Entry` (probably a log record — when it was watched,
  rating, notes).
- **Networking**: `TMDBService` — this is going to call [The Movie Database
  API](https://www.themoviedb.org/documentation/api) for show/movie
  metadata and search.
- **Persistence**: `CoreDataService` — local storage, so the watchlist and
  watch history survive app restarts, offline-first.
- **`DataService`**: likely a facade combining `TMDBService` (remote) and
  `CoreDataService` (local) so ViewModels don't talk to either directly.
- **Screens**: Home (dashboard), Search (find a show/movie to add), Watch
  list (things not yet watched), Show Detail (per-show view + logging an
  entry).

## Known issues to clear before building further

- `crow/crow/Views/ShowDetailViewModel.swift` — filename collides with the
  real `ShowDetailViewModel` in `ViewModels/`. Confirm what this file is
  meant to be (likely `ShowDetailView.swift`) and rename it.
- `approach.md` at the repo root is empty — decide whether it's still
  needed now that `Guide/` exists, or fold its intent into `Guide/README.md`.
