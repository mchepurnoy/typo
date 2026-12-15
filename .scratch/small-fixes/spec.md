# Spec: small fixes picked from competitors

Status: needs-triage

Picked on 2026-12-15 from the Caramba review (`docs/research/0003-caramba-switcher.md`) and a look at Keyboop (github.com/iffuno/keyboop, MIT). Each is small, offline, and keeps to ADR 0003: nothing typed is stored.

## Problem

- **Typing the name blind.** Someone who types "typo" in Spotlight on the Russian layout gets `ензщ` and no app. Keyboop is found by its blind spelling; it fits a layout fixer to be found that way too.
- **A selection cannot be converted.** The hotkey converts the last word only. Text typed in an excluded app, while paused, or pasted from somewhere stays wrong. Competitors that convert a selection copy it through the clipboard, which overwrites what the user copied.
- **Punctuation typed by U.S. habit on the Russian layout.** The keys of `,` and `.` on U.S. type `б` and `ю` on Russian: `пирогб`, `рубю`. Typo leaves them, the spelling fix cannot help: the word is right, the last letter is not a letter at all.
- **Missing hyphen or space before a particle.** `почемуто`, `какнибудь`, `коекак`, `кембы`: no lexicon knows them, and no single slip explains them.
- **Two capitals.** Shift held a key too long: `HEllo`, `КОгда`.

## Decisions

1. **Found in Spotlight as `ензщ`** (01). `MDItemKeywords` in `Info.plist`: the visible name stays Typo. Also "раскладка", "layout", "switcher". No competitor names.
2. **The hotkey converts a selection, through Accessibility only** (02). With text selected in the focused field, the hotkey re-reads it under the other script's layout and writes it back with `kAXSelectedTextAttribute`. Where Accessibility gives no selection (many web and Electron fields), nothing happens: never the clipboard, never ⌘C. Not learned, not an exception; counted as a manual conversion.
3. **`б` and `ю` at the end of a Russian word become `,` and `.`** (03), when the word as typed is unknown and misspelled, and the word without that letter is a known one. Part of the spelling fix: the same setting, the same apps left alone, the same revert. Such a separation keeps every letter typed, so it beats a slip unless the slip's word is clearly (1 Zipf) more frequent.
4. **A missing hyphen or space before a particle** (04): `-то`, `-либо`, `-нибудь` after a question word (`почему`, `как`, `кто`, `какой`… in any form), `кое-` before one, and `бы`, `же`, `ли` after any known word, when the joined word is unknown and misspelled. Part of the spelling fix.
5. **Two capitals then lowercase become one capital** (05): `HEllo` → `Hello`, `КОгда` → `Когда`, also in a corrected word (`GHbdtn` → `Привет`). Only when the word is known in lowercase and at least two lowercase letters follow (`IDs`, `PRs`, `GHz` stay). No spell checker: it accepts `КОгда`. Part of the spelling fix. Known limit: a name spelled so on purpose (`AAron`) is lowered; Backspace keeps it.

Not in scope: changing the case of a selection (`телефон` ↔ `ТЕЛЕФОН`), conversion through the clipboard, other punctuation keys (`ж` for `;`), particles in other languages.

## Tickets

All independent. 03, 04 and 05 touch `Detector` and the boundary in `Engine`: one at a time.

- `issues/01-spotlight-blind-name.md`
- `issues/02-convert-selection.md`
- `issues/03-punctuation-typed-as-letters.md`
- `issues/04-hyphens-and-particles.md`
- `issues/05-two-capitals.md`
- `issues/06-holiday-icon.md`

Glossary: `CONTEXT.md`. Decisions: `docs/adr/0003-never-store-typed-text.md`.
