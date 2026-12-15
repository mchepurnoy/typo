# 03: `б` and `ю` typed for a comma and a full stop

**What to build:** On a Cyrillic layout, the keys where U.S. has `,` and `.` type `б` and `ю`. A Russian word ending in one of them becomes the word plus `,` or `.` (`пирогб` → `пирог,`, `рубю` → `руб.`, `Привет ю` stays), when the word as typed is in no lexicon and the spell checker calls it misspelled, while the word without that letter is a known one. When the spelling fix has a candidate too (`рубю` → `рублю`), the more frequent reading wins. Part of the spelling fix: off with it, left alone in the same apps, reverted by Backspace into an exception.

**Blocked by:** None

**Status:** needs-triage

- [ ] `пирогб` → `пирог,`; `Пирогб` → `Пирог,`; `домю` → `дом.`
- [ ] Known words stay: `любою`, `хлеб`, `делаю`; a word the spell checker accepts stays
- [ ] An unknown word without its last letter stays (`абвгб`)
- [ ] Only the last letter; `б` mid-word is never a comma
- [ ] Off with the spelling fix and in its excluded apps; Backspace right after reverts and records an exception
- [ ] Accuracy suites: no new false fixes on held-out Russian text

Spec: `.scratch/small-fixes/spec.md`.
