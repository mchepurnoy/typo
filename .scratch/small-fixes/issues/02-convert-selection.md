# 02: The hotkey converts selected text, without the clipboard

**What to build:** When the manual-conversion hotkey is pressed and the focused field has selected text, typo re-reads the selection under the other script's layout and writes it back through Accessibility (`kAXSelectedTextAttribute`), then switches to that layout. The direction comes from the script most of the selection's letters are in; characters the source layout cannot type stay as they are. A conversion right after (the hotkey again, with the converted text still selected) converts back. Where Accessibility reports no selection, the hotkey does what it does today. The clipboard is never read or written.

Not learned and never an exception: a selection is many words, picked by hand. Counted in statistics as a manual conversion.

**Blocked by:** None

**Status:** ready-for-human

- [x] Engine: converting text (characters, not keys) to the other script, keeping case, punctuation of the source layout and anything it cannot type (`Ghbdtn? vbh!` → `Привет, мир!`, `привет 123` → `ghbdtn 123`)
- [x] App: the hotkey reads the selection of the focused element; with one, converts it and selects the result
- [x] No selection, or Accessibility says nothing: the hotkey converts the last word, as before
- [x] Nothing touches `NSPasteboard`
- [ ] Manual: TextEdit, Notes, Safari text field, Mail; Telegram and VS Code as fields that may not answer

Spec: `.scratch/small-fixes/spec.md`.

## Comments

2026-12-15 — Implemented. Engine: `Engine.convertSelection` and `SelectionConversion.make`, each character through the key that types it on the source layout (`Layout.keysByCharacter`, moved from the app). Key-faithful, as typing it again would be: `Ghbdtn, vbh!` gives `Приветб мир!`, since `,` is the `б` key; the ticket's example was wrong. App: the hotkey goes to the Engine first, as before; only when it has nothing to convert (a selection always resets the word) the selection is read, after the tap returns, with `FocusedSelection` (`kAXSelectedTextAttribute`, 0.25 s timeout, never in a password field). Written back through Accessibility and re-selected; when the field refuses, or still shows the old selection afterwards, the result is typed over the selection instead. No `NSPasteboard` anywhere in `Sources`. Status `ready-for-human`: the manual checks need a build with Accessibility granted (`docs/qa-checklist.md` → Manual conversion).
