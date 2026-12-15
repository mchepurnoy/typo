# 05: Two capitals at the start of a word

**What to build:** A word typed with its first two letters capital and at least two lowercase letters after (`HEllo`, `КОгда`) gets only the first capital, when the word in lowercase is a known word. Also in the replacement of a layout correction (`GHbdtn` → `Привет`). Part of the spelling fix: off with it, left alone in the same apps, reverted by Backspace into an exception.

**Blocked by:** None

**Status:** done

- [x] `HEllo` → `Hello`, `КОгда` → `Когда`, `THis,` → `This,`
- [x] Stay: `IDs`, `PRs`, `GHz` (one lowercase letter), `URLs`, `HTML`, `iOS`, `OAuth`-like words unknown in lowercase (`DBeaver`)
- [x] `GHbdtn` → `Привет`
- [x] Off with the spelling fix and in its excluded apps; Backspace right after reverts and records an exception

Spec: `.scratch/small-fixes/spec.md`.

## Comments

2026-12-15 — Implemented: `Detector.twoCapitalsFix` for a word in the right layout, and `fixingTwoCapitals` in `Engine.polished` (was `accented`) for a correction's replacement. Needs no spell checker: the macOS Russian one accepts `КОгда` and `ПРивет`, the English one rejects `AAron`, so it would not help either way. `ВКонтакте` is spelled so on purpose and stays (`Detector.twoCapitalNames`).

Held-out text: 2 of 15,000 words have the shape, `ВКонтакте` (kept) and `AAron` (a Denver Post photographer who spells his name so): lowered, the known limit, kept in a test. The layout and shared-word accuracy suites now run with `fixesTypos: false`: they measure layout detection and accents, and spelling fixes never ran there anyway (no spell checker).
