# 03: Check words

**What to build:** `WordCheck` in the Engine: given the exceptions, the learned words and the enabled layouts, the words that look wrong, each with a reason (see the spec). Words are stored as typed strings, so each is turned back into keys on an enabled layout that types it. In Settings → Words a "Check Words…" button opens a sheet listing them with their conversion and reason, all ticked; "Remove" removes the ticked ones, "Cancel" nothing. With nothing to suggest, the sheet says so. The check runs off the main thread; the language models are shared with the settings once loaded.

**Blocked by:** 01, 02

**Status:** done

- [x] Exceptions `rfr`, `yt`, `jyb` are suggested (they stop a correction); `jwt`, `привет` are not
- [x] Exceptions `работае`, `дял` are suggested as typos; a real word as an exception is not
- [x] Learned `обновлять` is suggested; learned `ghbdtn`, `z`, `сш` are not
- [x] Learned `обновлять` and `j,yjdkznm` together: the older one is suggested
- [x] Interface strings translated (`scripts/localizations.py`)
- [ ] Manual: the sheet opens, unticking keeps a word, Remove removes the rest

Spec: `.scratch/clean-words/spec.md`.

## Comments

2026-12-01 — Implemented: `WordCheck` (Engine) turns each stored word back into keys on the first enabled layout of its script, then: an exception the retroactive rules would correct into a word of Zipf ≥ 3.5 stops a correction; else an exception `Detector.intendedWord` explains (one slip, or a cut-off by 1–2 letters into a word of Zipf ≥ 4) is a typo; a learned word `isRealWordTurnedUnknown` is a real word; of two words learned both ways the older goes. Settings → Words has "Check Words…", a sheet with all suggestions ticked and Remove (N); the check runs detached. On the maintainer's real lists (164 exceptions, 283 learned words, French as an extra language) it suggested 85 exceptions and 2 learned words; 82 + 2 were removed with their agreement (`шт`, `смы` kept). Left for a human: the manual check in `docs/qa-checklist.md` (the sheet could not be screenshotted here).
