# Next Steps

Concrete, in order, starting from where `crow/` actually sits today (all
files scaffolded, none implemented — see `PROGRESS.md`). This is Circle 0
and the start of Circle 1 from `LEARNING_PATH.md`.

## Right now

1. **Resolve the `ShowDetailViewModel.swift` naming collision** in
   `crow/crow/Views/`. Open it, confirm it's actually a View, rename the
   file to `ShowDetailView.swift` (and the type inside it, if it's also
   misnamed).
2. **Decide `approach.md`'s fate.** It's empty at the repo root now that
   `Guide/` exists as the source of truth. Either delete it or repurpose
   it as a short pointer (`See Guide/README.md`).
3. **Get a TMDB API key** (free, from themoviedb.org) and add a
   git-ignored config for it now, before any networking code exists —
   easier to build the habit than retrofit it. Add the config file/pattern
   to `.gitignore` in the same commit.

## Circle 1 (data models)

4. Define `Show` in `Models/Show.swift`: fields you actually need (id,
   title, poster path/URL, overview, release/air date) — check the real
   TMDB API response shape first rather than guessing.
5. Define `Entry` in `Models/Entry.swift`: how a watch is logged (which
   show, when watched, rating/notes — whatever Crow's core loop needs).
6. Add a quick SwiftUI `#Preview` or a unit test target that constructs
   one of each and confirms they compile and hold data correctly.

## After that

Move to Circle 2 in `LEARNING_PATH.md` (networking via `TMDBService`).
Don't start Circle 2 until Circle 1's self-check in `LEARNING_PATH.md` is
fully checked off.

## Housekeeping

- No `Guide/PROGRESS.md` update should be more than a session or two
  stale — update it whenever a circle's deliverable lands.
- If TMDB API scope/pricing/rate limits turn out to be a blocker, note it
  here before working around it, so the constraint is visible next time
  this file is read.
