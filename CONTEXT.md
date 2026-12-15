# typo

A macOS menu-bar utility that notices when a word was typed in the wrong keyboard layout and re-types it in the right one.

## Language

**Layout**:
A keyboard input source the user has enabled in macOS (e.g. U.S., Russian – PC). Any enabled layout can take part, not a fixed pair.
_Avoid_: keyboard, language (a layout is not a language)

**Supported language**:
A language typo ships a language model for (English, Russian, German, Spanish, French). Layouts whose language is unsupported never take part in corrections.

**Extra language**:
A supported language the user writes on a layout of another language of the same script (Spanish on U.S.), chosen in Settings. It judges typed words like the language of an enabled layout, but is never a correction's target.

**Language model**:
Per-language data that judges how plausible a word is in that language; added as data, not code.
_Avoid_: dictionary (it is more than a word list), AI

**Word**:
The physical keys pressed since the last word boundary, kept as keys rather than characters so it can be re-read under any layout.
_Avoid_: token, buffer

**Script**:
The alphabet a layout produces (Latin, Cyrillic). Corrections only ever cross scripts; layouts sharing a script are interchangeable for correction.

**Correction**:
Automatic replacement of a just-finished word with the same keys re-read under another layout, triggered at the word boundary, only when the original word is implausible in every supported language and the re-read one is clearly plausible.
_Avoid_: fix, switch, conversion

**Spelling fix**:
Replacing a misspelled word with the intended word in the same layout (e.g. `teh` → `the`). Also a word glued to what should stand apart (`пирогб` → `пирог,`, `почемуто` → `почему-то`, `кембы` → `кем бы`), and a second capital from Shift held too long (`HEllo` → `Hello`). A separate feature from correction; correction itself must still recognise wrong-layout words that also contain a typo.
_Avoid_: typo correction, autocorrect

**Short word**:
A word of at most two keys; corrected automatically only when the previous word was corrected in the same direction, or along with the word after it (a run of up to three: `f yt ujnjd` → `а не готов`). Never becomes an exception by a revert.

**Skipped word**:
A word never considered for correction because it looks technical: contains a digit, `@`, `/`, `_`, mixes scripts, or is camelCase.

**Manual conversion**:
A correction the user forces with a hotkey on the last word, regardless of what detection decided. With text selected (and no word to convert), the hotkey converts the selection instead, through Accessibility, never the clipboard; that is not learned.
_Avoid_: force switch

**Revert**:
Undoing a correction by pressing Backspace or the manual-conversion hotkey immediately after it; restores the original word and records an exception. After Backspace the exception is recorded only once the user moves on: erasing on right away means they were editing, and nothing is recorded. Pressing the hotkey again right after a manual conversion undoes it exactly instead, recording nothing.
_Avoid_: undo, rollback

**Exception**:
A word that is never corrected again, recorded by a revert or added by hand; the user can review and remove them.
_Avoid_: whitelist entry, ignore rule

**Learned word**:
A word the user converted manually; from then on its keys are corrected automatically, whatever detection says. The opposite of an exception. A real word converted into one no lexicon knows is not learned, and learning a word forgets the learned word it converts into.
_Avoid_: rule, custom correction

**Word check**:
Settings → Words → Check Words: lists the exceptions and learned words that look wrong (an exception that stops a common correction or looks like a typo, a learned real word, words learned both ways), for the user to remove. Judged by the language models; nothing is removed without the user.
_Avoid_: cleanup, audit

**Layout switch**:
Changing the active macOS layout, done only after several consecutive corrections in the same direction (default two), so a single foreign term does not flip the layout.
_Avoid_: auto-switch

**Excluded app**:
An app the user has told typo to ignore entirely; the list starts empty.
_Avoid_: blacklist

**Pause**:
A global off switch that stops all corrections until resumed: in the menu bar, or with a shortcut (⌃⌘ pressed together and released, by default; the user can change or clear it), e.g. to type a password and resume.

**Statistics**:
Per-day counts of the words typo fixed and an estimate of the time that saved, kept for 8 weeks and shown for today, 7 and 30 days; never the words themselves.
_Avoid_: analytics, telemetry (nothing leaves the Mac)
