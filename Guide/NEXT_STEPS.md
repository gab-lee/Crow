# Next Steps

Practical notes for actually doing the V00 redo — not a to-do list to
check off against existing code, since the point of `V00.md` is writing
everything fresh.

## Before you start: protect your existing work

`crow/` already has a working implementation of most of `ex00`–`ex09`.
Before you start overwriting files exercise by exercise, keep a reference
copy so you're never at risk of losing it and can compare against it
*after* you've made your own attempt (not before — no peeking mid-exercise):

```
git branch reference/pre-redo
```

That's a static snapshot you can diff against later; it doesn't affect
your working branch at all.

## Suggested order

Work `V00.md` top to bottom — `ex00` → `ex11`. A few are naturally
independent if you want to reorder within a session:

- `ex00`–`ex02` (Config, `Show`, `WatchStatus`) have no dependencies on
  each other — fine to do in any order, or even in one sitting.
- `ex03`/`ex04` (TMDB URL + search) depend on `ex00` (the API key) but not
  on each other's internals beyond `urlBuilder` being called from
  `searchShows`.
- `ex05`/`ex06` (Core Data stack + CRUD) depend on nothing before them
  except `ex01` (`Show`, for `saveShow`'s signature).
- `ex07` (`DataService`) needs `ex04` and `ex06` both done first — it
  composes them.
- `ex08`/`ex09` (ViewModels) need `ex07`.
- `ex10` needs `ex09`. `ex11` needs `ex07` and, per its own spec, a Core
  Data model change before "recent activity" can mean anything.

## Pitfalls worth knowing about going in

These are real mistakes a previous pass at this app made — not
hypothetical. Worth having in mind while you write your own version, so
you catch yourself if you're about to repeat one:

- **Completion handlers that don't always complete.** It's easy to write
  a `guard let data = data else { return }` in a network call that
  compiles fine but silently drops the callback on a failure path,
  leaving a loading state stuck forever. `ex04`'s test case 4 exists
  specifically to catch this — actually trace every return path, don't
  just eyeball it.
- **A local variable that shadows nothing.** `var x = viewModel.fetch()`
  inside a SwiftUI `.onAppear` is a completely legal, silently-wrong way
  to forget `viewModel.x = viewModel.fetch()`. Swift gives you zero
  warning. `ex10` is exactly this trap.
- **Displaying `.rawValue` instead of a display property.** Works by
  accident until the raw values stop being presentable. `ex02` exists so
  there's exactly one place status text is decided.
- **Duplicated fallback logic.** The same `a ?? b ?? "Unknown"` pattern
  written out by hand in two different Views instead of once as a
  computed property. `ex01`'s `displayTitle` is the fix.
- **"Recent" without a timestamp.** `ex11` needs to sort by time, but
  nothing in the Core Data model tracks *when* an entry was created or
  updated. This one isn't a bug to avoid so much as a gap to notice
  before you're halfway through building `HomeView` and stuck.

## Also worth doing (not part of V00's exercises)

- **Repo hygiene:** add `*.DS_Store`, `xcuserdata/`, and `*.xcuserstate`
  to `.gitignore`, then `git rm --cached` any of those already tracked.
- **`Entry.swift`:** decide whether it stays (a Core-Data-independent
  struct, useful for previews/tests) or goes, now that `WatchlistEntry`
  covers the actual record. Don't leave it as a dangling empty stub
  either way.

## Once V00 passes

Add a test target and put `ex08`/`ex09`'s test cases in it for real —
they're pure logic behind an injectable `DataService`, the easiest place
to start with XCTest.
