# Learning Path

Modeled on 42's circle structure: each circle is a small, self-contained
project. You don't move to the next circle until the current one's
self-check passes — same discipline as the Moulinette, just self-applied
since there's no peer/grader here. No lectures, no tutorials to follow
step-by-step — the goal at each circle is a working deliverable, and you
look things up (Apple docs, Swift docs) as you hit blockers, the way you'd
pull curriculum PDFs at 42 only when stuck.

Each circle lists: **Goal**, **Concepts you'll pick up**, **Swift
nuances** (language-specific gotchas that matter at that stage — Swift
has a lot of these, and they're the kind of thing that's obvious in
hindsight but costs an afternoon the first time), **Deliverable**
(something you can actually run and show), and **Self-check** (don't
advance until every box is true).

---

## Circle 0 — Foundations & clean scaffold

**Goal:** the project builds, runs on a simulator, and the file layout
matches what's actually in it (no stray/misnamed files).

**Concepts:** Xcode project structure, SwiftUI app lifecycle (`@main`,
`Scene`, `WindowGroup`), Swift file/module conventions.

**Swift nuances:**
- `@main` on a `struct` conforming to `App` is the whole entry point —
  there's no `AppDelegate` class by default like UIKit. It's a Scene
  builder, not a lifecycle callback host, which trips people coming from
  other platforms.
- Swift does **not** enforce filename == type name (unlike Java). That's
  exactly how `Views/ShowDetailViewModel.swift` ended up misnamed — the
  compiler is silent about it, so this class of bug is caught by
  convention/discipline, not the toolchain.
- Access control defaults to `internal` (visible anywhere in the app
  target, invisible outside it). Doesn't matter with one target today, but
  it's the first thing that bites you if Crow ever splits into a shared
  package.

**Deliverable:** `crow` target builds and launches to a blank screen with
no warnings.

**Self-check:**
- [ ] Fresh clone builds with zero errors, zero warnings — not yet
      verified in this environment (no Xcode/simulator here); verify on
      your Mac.
- [x] `Views/ShowDetailViewModel.swift` naming collision resolved — the
      file is now `Views/ShowDetailView.swift`, and `ShowDetailViewModel`
      correctly lives in `ViewModels/`.
- [x] `approach.md` removed — the README was rewritten with real project
      scope instead.

> **Status (as of the latest push):** Circle 0 is essentially done. One
> new hygiene gap: `.gitignore` only excludes `Config.plist` —
> `crow/.DS_Store`, `crow/crow/.DS_Store`, and
> `UserInterfaceState.xcuserstate` all got committed. None of those
> should be tracked (see `NEXT_STEPS.md`).

---

## Circle 1 — Data layer: models first

**Goal:** define `Show` and `Entry` as real Swift types before touching UI
or networking. This is deliberate — 42 projects are graded on correctness
of the core logic, not the polish, and the same applies here: get the data
shape right first.

**Concepts:** `struct` vs `class` for models, `Codable` (for decoding TMDB
JSON later), `Identifiable` (for SwiftUI lists), value semantics.

**Swift nuances:**
- `struct` = value type (copied on assignment/pass), `class` = reference
  type (shared). Models like `Show`/`Entry` should almost always be
  structs — but Core Data's managed objects (Circle 3) are classes. That
  mismatch is deliberate and you'll need explicit mapping code between the
  two later, not a shared type.
- `Codable`'s auto-synthesis only works when property names line up with
  JSON keys. TMDB's JSON is snake_case (`poster_path`, `first_air_date`);
  without `CodingKeys` or a `.convertFromSnakeCase` decoding strategy,
  those fields silently fail to decode instead of throwing — you get
  `nil`, not a crash, which is easy to miss.
- Every `Optional` (`String?`) in a model is a decision you're making
  about what "missing" means for that field (no poster image? no
  air date yet?) — don't reach for `!` to make the type-checker happy;
  that's deferring the decision to a future crash.
- `Identifiable`'s `id` needs to be genuinely stable. If it's ever backed
  by something TMDB could reuse or that changes between requests, SwiftUI
  list diffing (Circle 4) will misbehave in ways that look like UI bugs
  but are actually model bugs.

**Deliverable:** `Show` and `Entry` structs with the fields Crow actually
needs (e.g. `Show`: id, title, poster URL, overview; `Entry`: show
reference, watched date, rating/notes), plus a small `#Preview` or unit
test that constructs one of each and prints it.

**Self-check:**
- [x] `Show` compiles and conforms to `Identifiable` + `Codable`, with
      `CodingKeys` mapping TMDB's snake_case (`poster_path`, `media_type`)
      — exactly the nuance flagged above, handled correctly.
- [ ] `Entry` — sidestepped rather than resolved. `Models/Entry.swift` is
      still an empty stub; the "watched/queued" record is instead the
      Core Data entity `WatchlistEntry` (see Circle 3), used directly by
      `CoreDataService`/`DataService`. That's a legitimate design choice,
      but it means there's no plain-Swift-struct view of an entry
      independent of Core Data — worth a deliberate decision (see
      `NEXT_STEPS.md`) rather than leaving `Entry.swift` stale.
- [x] `Show` is exercised in a `#Preview` (`ShowDetailView.swift`).

---

## Circle 2 — Networking: TMDBService

**Goal:** fetch real data from TMDB and decode it into `Show`.

**Concepts:** `URLSession`, `async`/`await`, `Codable` decoding of nested
JSON, API keys and not committing them to git, error handling with
`Result`/`throws`.

**Swift nuances:**
- `async`/`await` runs under structured concurrency, and a `Task` inherits
  its caller's actor context. Kick off a network call from a SwiftUI View
  without thinking about this and you can end up updating `@Published`
  state off the main actor — Swift's newer strict-concurrency checking
  will flag it, older code just does it silently and sometimes glitches.
- `throws` in Swift is basically "one bucket" — there's no built-in typed
  distinction between "no internet," "bad JSON," and "TMDB returned a
  401." You have to define your own error enum (e.g. `TMDBError`) if you
  want the UI to react differently to each case, or every failure looks
  the same to the caller.
- `URL(string: "...")!` on a hand-built query string is everywhere in
  tutorials and is a real crash risk — a show title with an unescaped
  character in a search query can make the initializer return `nil`.
  Percent-encode user input and handle the `nil` case instead of forcing.

**Deliverable:** `TMDBService.searchShows(query:)` (or similar) that hits
the real TMDB API and returns `[Show]`, callable from a scratch/test
target or a temporary debug button.

**Self-check:**
- [x] A real network call returns real decoded `Show` values —
      `TMDBService.searchShows` hits `search/multi` and decodes into
      `[Show]` via `TMDBResponse`.
- [x] API key is read from a git-ignored config (`Config.swift` reads
      `TMDB_API_KEY` from a bundled plist, and that plist is git-ignored)
      — but double check the exact filename: `Config.swift` looks for a
      bundle resource named `config.plist` (lowercase), while
      `.gitignore` lists `crow/crow/App/Config.plist` (capital C).
      Resource lookups are case-sensitive at runtime even when your
      filesystem isn't — confirm the actual file in Xcode matches what
      `Bundle.main.url(forResource:)` is asking for.
- [ ] Network failures are **not yet handled** — this is the exact
      "one throws bucket" nuance above, but worse: in
      `TMDBService.searchShows`, both `guard let data = data else { return }`
      and `guard error == nil else { return }` return *without calling
      `completion`*. On a failed request, `SearchViewModel.isLoading`
      never flips back to `false` — the UI is stuck "loading" forever
      with no error shown. Real, reproducible bug (turn off networking
      and search) — see `NEXT_STEPS.md`.

---

## Circle 3 — Persistence: CoreDataService

**Goal:** entries and watchlist survive an app relaunch.

**Concepts:** Core Data stack setup (`NSPersistentContainer`), mapping
`Show`/`Entry` structs to managed objects, basic CRUD, why persistence is
usually wrapped behind a service rather than called straight from views.

**Swift nuances:**
- `NSManagedObject` subclasses are classes with implicit mutability and
  thread affinity tied to the `NSManagedObjectContext` that created them —
  a real clash with the value-type `Show`/`Entry` structs from Circle 1.
  You need explicit two-way mapping functions between them; don't be
  tempted to make `Show` itself a managed object just to avoid writing
  the mapping code, or your model layer becomes tied to Core Data forever.
- Contexts aren't safe to share across threads. A background fetch/save
  needs its own context (`container.performBackgroundTask { ... }`) —
  skip this and the classic symptom is "I saved it but the UI doesn't
  show it" because the main context doesn't know about the change yet.
- Core Data errors from `save()` are easy to silently swallow with
  `try?`. Do that during Circle 3 and a full disk or a model migration
  failure just... does nothing, with no signal to the user.

**Deliverable:** add a `Show` to a watchlist, kill the app, relaunch, watch
list still shows it.

**Self-check:**
- [x] Save/fetch/delete/update all go through `CoreDataService`
      (`saveShow`, `fetchWatchlistEntries`, `deleteWatchlistEntry`,
      `updateWatchlistEntry`) — no ad hoc context calls elsewhere.
- [ ] Data surviving a full relaunch is implemented but not yet verified
      by actually killing and reopening the app.
- [x] `DataService` composes `TMDBService` + `CoreDataService` correctly —
      ViewModels only ever call `DataService`.

> **Gap worth flagging now, not later:** the README promises "CoreData +
> CloudKit for storage," which matters a lot here since Crow's whole
> premise is a *shared* log between two people. `PersistenceController`
> currently uses a plain `NSPersistentContainer`, not
> `NSPersistentCloudKitContainer` — there's no sync wired up yet. That's a
> Circle 3/4 boundary decision, not a bug, but it's the kind of thing
> that's much cheaper to add now (matching `WatchlistEntry`'s Core Data
> model to CloudKit's constraints — e.g. all attributes must be optional
> or have defaults, no non-optional relationships) than after Circle 4's
> UI is built on top of it.

---

## Circle 4 — UI & state: wire the screens

**Goal:** Home, Search, Watchlist, and Show Detail are real, navigable
screens backed by their ViewModels and `DataService`.

**Concepts:** `@StateObject`/`@ObservedObject`, `ObservableObject` +
`@Published`, SwiftUI navigation (`NavigationStack`), passing data between
views, MVVM data flow (View → ViewModel → DataService → back).

**Swift nuances:**
- `@StateObject` vs `@ObservedObject` is an ownership question, not a
  style choice: use `@StateObject` in the view that *creates* the
  ViewModel, `@ObservedObject` in views that just *receive* one. Get it
  backwards and SwiftUI can silently recreate your ViewModel on every
  re-render, quietly resetting state (a search field that keeps clearing
  itself is the classic symptom).
- `@Published` only guarantees the update happens on the view side
  correctly if the mutation itself happens on the main actor. Combined
  with Circle 2's `async` networking, mark ViewModels `@MainActor` (or
  explicitly hop back with `await MainActor.run { ... }`) so a background
  network callback doesn't touch `@Published` state off-thread.
- SwiftUI views are structs, recreated constantly and cheaply — that's
  the model, not a performance bug. Coming from UIKit (or most other UI
  frameworks) where views are long-lived objects, this is the single
  biggest mental shift in Circle 4.

**Deliverable:** end-to-end flow — search a show, view its detail, add it
to the watchlist or log an entry, see it reflected on Home.

**Self-check:**
- [ ] No unit tests exist yet for any ViewModel (no test target in the
      project so far).
- [x] Navigation is real, not previews-only: `ContentView`'s `TabView`
      wires Home/Search/Watchlist, and `SearchView` → `ShowDetailView` via
      `NavigationLink`. Note `HomeView` and `WatchlistView` are still
      literally "Hello, World!" placeholders — reachable, not built.
- [ ] Loading/empty states are not handled yet: `SearchViewModel.isLoading`
      exists but `SearchView` never reads it (no spinner/empty-results
      state), and `WatchlistView` has no content at all yet.

> **Two real bugs found in `ShowDetailView.swift` while reviewing this
> circle** — good examples of the `@Published`/ownership nuances above,
> not hypothetical ones:
> 1. `.onAppear { var watchlistEntry = viewModel.fetchWatchlistEntry() }`
>    assigns into a **local** `var`, not `viewModel.watchlistEntry` (the
>    actual `@Published` property the view reads below). The fetch result
>    is discarded — so the "already in your watchlist" branch can never
>    render, even for a show you've already added. Should be
>    `viewModel.watchlistEntry = viewModel.fetchWatchlistEntry()`.
> 2. There are two "Add" buttons: one inside the
>    `if let entry = viewModel.watchlistEntry { ... } else { Button("Add") ... }`
>    block, and a second, unconditional `Button("Add")` right below it
>    that opens the same status-picker sheet. Looks like leftover code
>    from before the conditional was added — worth deleting one.
>
> Also worth noting: `SearchViewModel`/`TMDBService` use a completion-
> handler + manual `DispatchQueue.main.async` rather than `async`/`await`
> — a perfectly valid alternative to the pattern described in Circle 2's
> nuances, just flagging that the code took the callback route, so the
> "mark ViewModels `@MainActor`" advice above doesn't directly apply here
> (the manual dispatch is doing that job instead).

---

## Circle 5 — Polish, tests, and ship-readiness

**Goal:** the app is something you'd actually put on your own phone daily.

**Concepts:** unit tests for ViewModels/services, SwiftUI previews for
every screen state, basic accessibility (Dynamic Type, VoiceOver labels),
app icon/launch screen, TestFlight basics.

**Swift nuances:**
- Force-unwraps (`!`), `try!`, and `as!` are exactly what a ship-readiness
  pass should grep for. Swift makes unsafe operations opt-in and
  syntactically visible (unlike languages with implicit null) — so this
  audit is a literal text search across the codebase, not a vague "look
  for bugs" pass.
- XCTest shares Core Data's persistent store across test methods unless
  you explicitly point tests at an in-memory store
  (`NSPersistentContainer` with `/dev/null` or `.inMemory` type). Skip
  this and tests pass/fail depending on run order — a classic false lead
  when a test "randomly" starts failing.
- Dynamic Type and VoiceOver aren't optional extras bolted on at the end —
  SwiftUI gives you most of it for free (`Text`, `Label`, semantic colors)
  *if* you used those instead of hardcoded fonts/sizes/colors back in
  Circle 4. This is the circle where you find out which shortcuts from
  earlier now cost you.

**Deliverable:** installed via TestFlight (or a personal device build) and
used for a real week of tracking what you watch.

**Self-check:**
- [ ] Core flows have test coverage.
- [ ] No force-unwraps left on paths that can realistically fail (network,
      Core Data, user input).
- [ ] You've dogfooded it for at least a few days without opening Xcode to
      fix a crash.

---

## After Circle 5

Treat this like finishing tronc commun — you've got a working project and
a much better sense of what you don't know. From here it's your call:
richer features (stats, recommendations, sharing), App Store submission,
or folding lessons learned back into how you approach the next 42 project.
