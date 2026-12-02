# 04: Correct a run of short words with the word after it

**What to build:** The retroactive correction looks at up to three words before the corrected one, not one: each left alone, each followed by exactly one Space, nearest first, stopping at the first that would not be corrected (`f yt ujnjd` → `а не готов`, `herb f rfr` → `herb а как`). The words are kept in memory only, like the one word before today.

**Blocked by:** None

**Status:** done

- [x] `f yt ujnjd` → `а не готов`; `z yt ghbdtn` → `я не привет`
- [x] A known longer word stops the run: `herb f rfr` → `herb а как`
- [x] Anything but one Space between the words stops the run
- [x] Accuracy suites do not lose corrections or gain false ones

Spec: `.scratch/clean-words/spec.md`.

## Comments

2026-12-01 — Implemented: `previousWords` keeps up to 3 words left alone, each followed by one Space; a correction takes them along nearest first and stops at the first that stays. Accuracy output is identical before and after (recall, false corrections, retroactive 562/570).
