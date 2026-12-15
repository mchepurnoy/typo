# 02: The hotkey converts selected text, without the clipboard

**What to build:** When the manual-conversion hotkey is pressed and the focused field has selected text, typo re-reads the selection under the other script's layout and writes it back through Accessibility (`kAXSelectedTextAttribute`), then switches to that layout. The direction comes from the script most of the selection's letters are in; characters the source layout cannot type stay as they are. A conversion right after (the hotkey again, with the converted text still selected) converts back. Where Accessibility reports no selection, the hotkey does what it does today. The clipboard is never read or written.

Not learned and never an exception: a selection is many words, picked by hand. Counted in statistics as a manual conversion.

**Blocked by:** None

**Status:** needs-triage

- [ ] Engine: converting text (characters, not keys) to the other script, keeping case, punctuation of the source layout and anything it cannot type (`Ghbdtn, vbh!` → `Привет, мир!`, `привет 123` → `ghbdtn 123`)
- [ ] App: the hotkey reads the selection of the focused element; with one, converts it and selects the result
- [ ] No selection, or Accessibility says nothing: the hotkey converts the last word, as before
- [ ] Nothing touches `NSPasteboard`
- [ ] Manual: TextEdit, Notes, Safari text field, Mail; Telegram and VS Code as fields that may not answer

Spec: `.scratch/small-fixes/spec.md`.
