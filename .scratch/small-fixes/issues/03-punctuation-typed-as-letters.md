# 03: `б` and `ю` typed for a comma and a full stop

**What to build:** On a Cyrillic layout, the keys where U.S. has `,` and `.` type `б` and `ю`. A Russian word ending in one of them becomes the word plus `,` or `.` (`пирогб` → `пирог,`, `рубю` → `руб.`, `Привет ю` stays), when the word as typed is in no lexicon and the spell checker calls it misspelled, while the word without that letter is a known one. When the spelling fix has a candidate too (`рубю` → `рублю`), this one wins unless the other word is clearly more frequent. Part of the spelling fix: off with it, left alone in the same apps, reverted by Backspace into an exception.

**Blocked by:** None

**Status:** done

- [x] `пирогб` → `пирог,`; `Пирогб` → `Пирог,`; `домю` → `дом.`
- [x] Known words stay: `любою`, `хлеб`, `делаю`; a word the spell checker accepts stays
- [x] An unknown word without its last letter stays (`абвгб`)
- [x] Only the last letter; `б` mid-word is never a comma
- [x] Off with the spelling fix and in its excluded apps; Backspace right after reverts and records an exception
- [x] Accuracy suites: no new false fixes on held-out Russian text

Spec: `.scratch/small-fixes/spec.md`.

## Comments

2026-12-15 — Implemented in `Detector.spellingFix` as a separation (`separations`): the last key is the one of U.S. `,` (43) or `.` (47), unshifted, on a Cyrillic layout, and the word without it is known with Zipf ≥ 3. A separation keeps every letter typed, so it wins unless a slip's word is more frequent by ≥ 1 Zipf: `рубю` → `руб.` (4.4) rather than `рублю` (3.35). The spelling fix now also takes a capitalised word for separations (`Пирогб` → `Пирог,`); slips stay lowercase only. `любою` is in no lexicon, so only the spell checker keeps it (macOS accepts it). Held-out RU and EN with a spell checker that rejects everything: 0 of 3,000 words split; the injected-typo suite is unchanged.
