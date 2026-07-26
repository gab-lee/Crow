# Crow — Guide

This folder scaffolds how Crow (the shared watch log app) gets built *and*
how you level up your iOS/Swift skills while doing it. It borrows the
*format* of a 42 project subject — numbered exercises, each a
self-contained mini-project with allowed/forbidden constructs and
concrete test cases — and applies it to Crow specifically, version by
version.

This is deliberately **not** an audit of what's already in `crow/`. Some
files already have working code in them; write each exercise fresh
anyway. The goal is proficiency through reps, not checking a box.

## Structure

- **This file** — overall structure and the version roadmap.
- **`V00.md`, `V01.md`, ...** — one file per version. Each is a numbered
  exercise sheet (`ex00`, `ex01`, ...) for that version's scope: file to
  turn in, function signature(s) required, spec, allowed/forbidden
  constructs, test cases (your self-graded moulinette), and a
  Swift-specific nuance.
- **`NEXT_STEPS.md`** — practical notes on actually doing the redo:
  suggested order, and pitfalls worth knowing about going in.

## Roadmap

| Version | Focus | Status |
|---|---|---|
| [V00](./V00.md) | Setting up the basic structure — models, TMDB search, Core Data persistence, and the search → detail → watchlist screen flow | 🚧 In progress |
| V01 | TBD — defined once V00's exercises all pass | Not started |

## How to use this

1. Open the current version's file (`V00.md`) and work through its
   exercises in order — don't start `ex10` until every `ex04` test case
   passes.
2. For each exercise, write the code, then run through its test cases
   yourself. All pass, or it's not done — no partial credit.
3. Once every exercise in the current version passes, add the next
   version's file and a new row to the roadmap above.
