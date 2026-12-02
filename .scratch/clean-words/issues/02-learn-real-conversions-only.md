# 02: Learn only conversions that make sense

**What to build:** A manual conversion whose typed word is in a source lexicon and whose re-reading no target lexicon knows (`сохранять` → `cj[hfyznm`) is made, switches the layout as usual, and can be toggled back, but is not learned and leaves exceptions alone. When a word is learned (manual conversion or learning from retyping), the learned word it converts to, if any, is forgotten (`cj[hfyznm` learned forgets `сохранять`).

**Blocked by:** None

**Status:** done

- [x] Hotkey on `сохранять␣` converts it and records nothing
- [x] Hotkey on `ghbdtn` still learns `ghbdtn`
- [x] With `сохранять` learned, learning `cj[hfyznm` forgets `сохранять`
- [x] Toggling a not-learned conversion back restores the word and records nothing

Spec: `.scratch/clean-words/spec.md`.

## Comments

2026-12-01 — Implemented: `Detector.isRealWordTurnedUnknown` (typed word of ≥ 4 letters in a source lexicon, re-reading in no lexicon of the target script). `convertManually` skips learning for it and leaves exceptions alone; the toggle back then restores the word and records nothing. Learning (manual or from retyping) forgets the learned opposite (`forgetOpposite`), and the hotkey toggle learns it back. Short words are left out of the rule: `сш` → `ci` is a deliberate shortcut.
