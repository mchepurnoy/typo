# 04: A missing hyphen or space before a particle

**What to build:** A Russian word no lexicon knows and the spell checker calls misspelled is split where a particle was joined on:

- `-то`, `-либо`, `-нибудь` after a question word in any form (`кто`, `что`, `какой`, `чей`, `где`, `куда`, `откуда`, `когда`, `как`, `почему`, `зачем`, `сколько`): `почемуто` → `почему-то`, `какуюнибудь` → `какую-нибудь`;
- `кое-` before one: `коекак` → `кое-как`, `коечто` → `кое-что`;
- `бы`, `же`, `ли` after a known word: `кембы` → `кем бы`, `тыже` → `ты же`, `естьли` → `есть ли`.

Case is kept (`Почемуто` → `Почему-то`). Part of the spelling fix: off with it, left alone in the same apps, reverted by Backspace into an exception.

**Blocked by:** None

**Status:** done

- [x] The examples above
- [x] Known joined words stay: `чтобы`, `тоже`, `также`, `зачем`, `были`, `болото`
- [x] `-то` after a word that is not a question word stays (`делото`)
- [x] Off with the spelling fix and in its excluded apps; Backspace right after reverts
- [x] Accuracy suites: no new false fixes on held-out Russian text

Spec: `.scratch/small-fixes/spec.md`.

## Comments

2026-12-15 — Implemented in `Detector.separations`. The lexicon knows many hyphenated words (`почему-то` 4.2, `кое-как` 3.06, `из-за` 5.95), so a missing hyphen is found in any language by looking the word up with one; question words (`Detector.questionWords`, all forms) cover `-то`, `-либо`, `-нибудь` and `кое-` the lexicon lacks (`как-нибудь`). `бы`, `же`, `ли` after a word of Zipf ≥ 3.5. `тыже` is `ты же`, not the slip `тоже` (5.5 vs 5.28: within 1 Zipf, the separation wins). Held-out RU and EN with a spell checker that rejects everything: 0 of 3,000 words split.
