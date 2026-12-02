# Spec: exceptions and learned words that stay clean

Status: done

Decided with the maintainer on 2026-12-01, after auditing a real profile after a couple of months of use. The examples below are illustrative, not taken from it.

## Problem

- **Exceptions block real corrections.** About a quarter of the exceptions were wrong-layout words whose conversion is a common word, such as `xnj` (что), `ntrcn` (текст), `cgfcb,j` (спасибо). Typo never fixes them again. With `f` and `rfr` as exceptions, `f rfr` stays half-fixed instead of becoming `а как`.
- **Exceptions full of typos and cut-off words**, about a third of them, such as `сегодн`, `скоор`, `чтоьы`.
- **Learned words that are real words as typed**, such as `сохранять`: it is turned into `cj[hfyznm` every time it is typed correctly.
- **Learned words both ways**: `сохранять` and `cj[hfyznm` both learned, so the word flips back and forth.

Most of it comes from one place: Backspace right after a rewrite takes it back **and records an exception at once**. But Backspace right after a word is also how people edit: add an ending after a Space typed mid-word (the spelling fix completes the cut-off word, Backspace takes it back, and the cut-off becomes an exception), remove the Space before `-то`, or fix a typo by hand. The rest comes from the manual-conversion hotkey pressed by accident on a correct word, which learns it.

## Decisions

1. **An exception is recorded once the user moves on** (01). Backspace still takes a rewrite back at once. The exception is recorded with the next event, unless that event erases (Backspace, ⌥⌫/⌘⌫): erasing right after a revert means the user was editing. A learned word the revert would forget is forgotten on the same terms. The hotkey revert is a deliberate "no" and records the exception at once, as before.
2. **Short words never become exceptions by a revert** (01). They are only corrected when the words around them say so, so a wrong guess is a guess in that context, not a word to give up on. They can still be added by hand.
3. **A manual conversion of a real word into gibberish is made but not learned** (02). Known in its own language's lexicon as typed, unknown in the target language: `сохранять` → `cj[hfyznm` converts once. Learning a word also forgets the learned word it converts to, so a pair never flips (02).
4. **Check words** (03). A button in Settings → Words lists the exceptions and learned words that look wrong, each with its reason, all ticked; "Remove" removes the ticked ones. Decided by the bundled language models, no LLM: the reasons must be explainable and the check instant and offline. Nothing is removed without the user. Reasons:
   - an exception that stops a correction (its conversion is a common word);
   - an exception that is a typo or a cut-off of a word (removing it only lets the spelling fix work again);
   - a learned word that is a real word as typed and converts into an unknown word;
   - a learned word whose conversion is learned too (the older one is suggested).
5. **A run of short words is corrected with the word after it** (04): `f yt ujnjd` → `а не готов`, up to three words back, instead of one.

Not in scope: counting how often each rule fires (would need an ADR 0003 amendment), an on-device LLM, remembering words the user chose to keep in a check (they are suggested again next time).

## Tickets

01 → 02 independent; 03 after 01 and 02 (it uses the same notion of a known word); 04 independent.

- `issues/01-confirmed-exceptions.md`
- `issues/02-learn-real-conversions-only.md`
- `issues/03-check-words.md`
- `issues/04-short-word-runs.md`

Glossary: `CONTEXT.md`. Decisions: `docs/adr/0003-never-store-typed-text.md`.
