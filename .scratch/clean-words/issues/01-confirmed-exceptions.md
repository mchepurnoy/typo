# 01: Record an exception only once the user moves on

**What to build:** Backspace right after an automatic rewrite still takes it back at once. The exception (and forgetting a learned word that made the correction) is held in the Engine as pending and settled by the next event: Backspace or ⌥⌫/⌘⌫ drops it (the user was editing), anything else records it before that event is handled. A revert whose typed word is a short word (≤ 2 letters) records no exception at all. A hotkey revert records at once, as before.

**Blocked by:** None

**Status:** done

- [x] `rfr␣` → `как␣`, Backspace, next word: `rfr` becomes an exception with that next event
- [x] `работае␣` → `работает␣`, Backspace, Backspace: no exception
- [x] `yt ghbdtn␣` → `не привет␣`, Backspace: no exception (`yt` is short)
- [x] The hotkey right after a correction reverts it and records the exception at once
- [x] Pause, an app switch or a click right after a revert records the exception
- [x] Statistics still count the revert at the Backspace

Spec: `.scratch/clean-words/spec.md`.

## Comments

2026-12-01 — Implemented: `Engine.handle` settles a `pendingRevert` before handling each event: Backspace or ⌥⌫/⌘⌫ drops it, anything else (including a pause, an app switch, a click) records the exception and forgets the learned word, with those actions first in that event's response. `revert(_:confirmedLater:)` sets it for Backspace only; a typed word of ≤ 2 letters never records an exception (a learned short word is still forgotten). The hotkey revert records at once. Statistics are unchanged: the revert is reported with the Backspace. Tests updated in RevertTests, RetroactiveTests, ManualConversionTests and the accent, spelling, French, shared-word and extra-language suites.
