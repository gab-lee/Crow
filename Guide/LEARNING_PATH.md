# Learning Path — Exercises

Structured like a 42 project subject: a sequence of numbered exercises
(`ex00`, `ex01`, ...), each turning in one file and requiring one or more
specific functions with a fixed signature. No lectures — you look things
up (Apple docs, Swift docs) when you hit a wall on a given exercise, the
way you'd pull curriculum PDFs at 42 only when stuck. You don't move to
the next exercise until the current one's **Status** would honestly read
✅.

Each exercise lists: **Turn in** (the real file in `crow/`), **Function(s)
required** (exact signature(s) to implement), **Spec** (what it must do),
**Constraints**, **Swift nuance** (a language-specific gotcha that bites
you specifically on this exercise), and **Status** (✅ done / ⚠️ partially
done / ⬜ not started, checked against the actual code as of this update).

---

## ex00 — API key loader

**Turn in:** `crow/crow/App/Config.swift`

**Function required:**
```swift
static func loadAPIKey(bundle: Bundle) -> String
```

**Spec:** Look up a bundled plist resource, extract `TMDB_API_KEY`, return
it as a `String`.

**Constraints:** no API key hardcoded in source; the plist must be
git-ignored; fail loudly (don't silently return `""`) if the key is
missing.

**Swift nuance:** `Bundle.main.url(forResource:withExtension:)` does a
case-sensitive lookup at runtime even on a case-insensitive filesystem —
`"config"` and `"Config"` are not guaranteed interchangeable.

**Status:** ⚠️ Partially done — exists as `Config.apiKey`, a static
computed property rather than a standalone function, but the logic
matches the spec. Double-check: the code asks for `config.plist`
(lowercase), while `.gitignore` lists `Config.plist` (capital `C`) —
confirm the real bundled filename matches what `Bundle.main` is asked for.

---

## ex01 — `Show` model

**Turn in:** `crow/crow/Models/Show.swift`

**Functions required:**
```swift
struct Show: Identifiable, Codable { ... }
var displayTitle: String { get }
```

**Spec:** Decode a TMDB search result (movie or TV, hence both `title`
and `name` being optional) into `Show`, mapping TMDB's snake_case JSON
keys (`poster_path`, `media_type`) via `CodingKeys`. Add a `displayTitle`
computed property returning `title ?? name ?? "Unknown"`.

**Constraints:** exactly one implementation of the title-fallback logic —
it should not be hand-written again anywhere else in the app.

**Swift nuance:** `Codable` auto-synthesis silently fails a single field
to `nil` on a key mismatch instead of throwing — it won't tell you which
field, so a wrong `CodingKeys` case reads as "the API just doesn't return
that," not as a compile-time or even runtime error.

**Status:** ⚠️ Partially done — `Show` itself is fully implemented and
correctly decodes. `displayTitle` doesn't exist yet: `show.title ?? show.name ?? "Unknown"`
is currently hand-written twice — in `SearchView.swift` and
`ShowDetailView.swift` — which is exactly the duplication this exercise
exists to remove.

---

## ex02 — `WatchStatus` enum

**Turn in:** `crow/crow/App/WatchStatus.swift`

**Functions required:**
```swift
enum WatchStatus: String, CaseIterable { ... }
var displayLabel: String { get }
```

**Spec:** Four cases — `queued`, `watching`, `paused`, `watched`. Add a
`displayLabel` computed property returning a UI-friendly, capitalized
string for each case.

**Swift nuance:** a `String`-backed enum's `.rawValue` is a serialization
detail, not a display value — printing `.rawValue` directly to the UI
(which is what happens today) works by accident only because the raw
values happen to look presentable lowercase.

**Status:** ⚠️ Partially done — the enum is implemented; `displayLabel`
doesn't exist. `ShowDetailView.swift`'s status picker currently renders
raw `status.rawValue` strings (`"queued"`, not `"Queued"`).

---

## ex03 — TMDB URL builder

**Turn in:** `crow/crow/Services/TMDBService.swift`

**Function required:**
```swift
private func urlBuilder(query: String, service: String) -> URL?
```

**Spec:** Build a percent-encoded TMDB API URL from a base URL, an
endpoint path (e.g. `"search/multi"`), the API key, and a query string.

**Constraints:** no force-unwrapped `URL(string:)!` — return `nil` on a
malformed URL instead of crashing.

**Swift nuance:** `.addingPercentEncoding(withAllowedCharacters:)` returns
an `Optional` for a reason — some character sets genuinely can't encode
certain input; falling back to `""` (as the current code does) silently
sends a broken query instead of failing visibly.

**Status:** ✅ Done — implemented, percent-encodes the query, returns
`URL?` without force-unwrapping.

---

## ex04 — TMDB search call

**Turn in:** `crow/crow/Services/TMDBService.swift`

**Function required:**
```swift
func searchShows(query: String, completion: @escaping (Result<[Show], Error>) -> Void)
```

**Spec:** Call `search/multi`, decode the response into `[Show]`. Define
a small `TMDBError` enum (e.g. `.network(Error)`, `.decoding(Error)`,
`.badURL`) instead of swallowing failures as a bare `print`.

**Constraints:** `completion` is called **exactly once**, on every single
path through the function — success, decode failure, and network failure
all included. No path may return without calling it.

**Swift nuance:** `throws`/`Result` in Swift doesn't force you to handle
every failure mode the way a sum-type-checked language might — it's
entirely possible (and, in the current code, actually happening) to write
a `guard ... else { return }` that compiles cleanly but drops the
completion callback on the floor.

**Status:** ⚠️ Partially done — implemented with a plain
`([Show]) -> Void` completion (not yet `Result`-based), and per
`PROGRESS.md` it currently returns without calling `completion` at all on
a failed request or decode error. That's the real bug behind
`SearchViewModel.isLoading` getting stuck `true` — this exercise is the
fix.

---

## ex05 — Core Data stack

**Turn in:** `crow/crow/Persistence/PersistenceController.swift`

**Function required:**
```swift
init()
```

**Spec:** Stand up the Core Data stack — load an `NSPersistentContainer`
named `"CrowModel"` and load its persistent store, failing loudly
(`fatalError`) if the store can't load.

**Swift nuance:** `NSPersistentContainer` is a reference type wrapped in a
`struct` here (`PersistenceController`) — fine, since you're only ever
handing out the one `shared` instance, but worth noticing: the struct
itself has no real value semantics, it's just a namespace around a class.

**Status:** ✅ Done — implemented exactly to spec. Not yet CloudKit-backed
(see ex12).

---

## ex06 — Core Data CRUD

**Turn in:** `crow/crow/Services/CoreDataService.swift`

**Functions required:**
```swift
func saveShow(show: Show, status: WatchStatus)
func fetchWatchlistEntries() -> [WatchlistEntry]
func deleteWatchlistEntry(watchlistEntry: WatchlistEntry)
func updateWatchlistEntry(watchlistEntry: WatchlistEntry, status: String?, rating: Double?)
```

**Spec:** All four operate on `PersistenceController.shared.container.viewContext`.
Every `context.save()` call is wrapped in `do/catch`.

**Swift nuance:** `WatchlistEntry` is an `NSManagedObject` subclass — a
class, with thread affinity to the context that created it — while
`Show`/`Entry` (ex01) are structs. `saveShow` is the seam where that
mapping happens; don't be tempted to make `Show` itself a managed object
to avoid writing it.

**Status:** ✅ Done — all four implemented, and only ever called through
`DataService` (ex07), never ad hoc.

---

## ex07 — `DataService` facade

**Turn in:** `crow/crow/Services/DataService.swift`

**Functions required:**
```swift
func searchShows(query: String, completion: @escaping ([Show]) -> Void)
func saveShow(show: Show, status: WatchStatus)
func fetchWatchlistEntries() -> [WatchlistEntry]
func fetchWatchlistEntry(for show: Show) -> WatchlistEntry?
```

**Spec:** The only object ViewModels are allowed to talk to — composes
`TMDBService` (remote) and `CoreDataService` (local) behind one interface.

**Constraints:** no ViewModel may import or call `TMDBService`/
`CoreDataService` directly.

**Status:** ✅ Done.

---

## ex08 — `SearchViewModel`

**Turn in:** `crow/crow/ViewModels/SearchViewModel.swift`

**Function required:**
```swift
func searchShows()
```

**Spec:** `@Published var query`, `results`, `isLoading`. Calling
`searchShows()` sets `isLoading = true`, calls `DataService.searchShows`,
and — on **every** completion path — sets `isLoading = false` back on the
main thread.

**Swift nuance:** `@Published` updates must land on the main actor for
SwiftUI to pick them up reliably; the manual `DispatchQueue.main.async`
here is doing that job in place of `@MainActor`, which is a legitimate
alternative — just note it's manual, so it's only as safe as every call
site remembering to wrap it.

**Status:** ⚠️ Partially done — implemented correctly, but inherits ex04's
bug: since `TMDBService.searchShows` doesn't always call its completion,
`isLoading` can get stuck `true` with no way for this ViewModel to know.

---

## ex09 — `ShowDetailViewModel`

**Turn in:** `crow/crow/ViewModels/ShowDetailViewModel.swift`

**Functions required:**
```swift
func saveShow()
func fetchWatchlistEntry() -> WatchlistEntry?
func isShowInWatchlist(show: Show) -> Bool
```

**Spec:** `@Published var watchlistEntry`, `@Published var status`.
`fetchWatchlistEntry()` looks up whether the current `show` is already
saved.

**Status:** ✅ Done in the ViewModel itself — see ex10 for why it's not
fully working end to end yet.

---

## ex10 — Wire `ShowDetailView` to its ViewModel

**Turn in:** `crow/crow/Views/ShowDetailView.swift`

**Function required:**
```swift
.onAppear { viewModel.watchlistEntry = viewModel.fetchWatchlistEntry() }
```

**Spec:** On appear, the view must assign the result of
`fetchWatchlistEntry()` into the ViewModel's `@Published var watchlistEntry`
so the "already in your watchlist" branch renders correctly. Exactly one
"Add" button/sheet, not two.

**Swift nuance:** `var watchlistEntry = viewModel.fetchWatchlistEntry()`
inside `.onAppear` declares a **new local variable** that shadows nothing
and is discarded at the end of the closure — Swift won't warn you that
you probably meant to write `viewModel.watchlistEntry = ...`, because
declaring an unused local is completely legal.

**Status:** ⬜ Not started — this is the real bug from `PROGRESS.md`: the
current code does exactly the local-`var` mistake described above, so the
"already saved" state never renders, and there's a duplicate,
unconditional second "Add" button left over below the correct one.

---

## ex11 — `HomeView` / `WatchlistView`

**Turn in:** `crow/crow/Views/HomeView.swift`, `crow/crow/Views/WatchlistView.swift`,
`crow/crow/ViewModels/HomeViewModel.swift`

**Functions required:**
```swift
// HomeViewModel
func loadRecentActivity() -> [WatchlistEntry]

// a ViewModel backing WatchlistView (doesn't exist yet — create one)
func loadWatchlist() -> [WatchlistEntry]
```

**Spec:** Both screens currently render literal `"Hello, World!"`. Replace
with real data pulled through `DataService.fetchWatchlistEntries()`, with
an explicit empty-state (no entries yet) rather than a blank screen.

**Status:** ⬜ Not started.

---

## ex12 (bonus) — CloudKit sync

**Turn in:** `crow/crow/Persistence/PersistenceController.swift`

**Function required:**
```swift
init() // migrated to NSPersistentCloudKitContainer
```

**Spec:** Swap `NSPersistentContainer` for `NSPersistentCloudKitContainer`
so the watchlist actually syncs between you and your wife, per the
README's stated storage plan. Verify the `WatchlistEntry` Core Data model
satisfies CloudKit's constraints first (every attribute optional or has a
default; no non-optional relationships) — check before changing the
container type, not after.

**Status:** ⬜ Not started — flagged as a gap in `PROGRESS.md`: the README
promises CloudKit, the code doesn't have it yet.

---

## After ex12

Same as finishing tronc commun: you've got a working, mostly-passing
project and a much clearer sense of what's still soft (no tests, no
accessibility pass). From here: add exercises for test coverage and
polish as you hit them, or fold what this taught you back into how you
approach the next 42 project.
