# 04: A missing hyphen or space before a particle

**What to build:** A Russian word no lexicon knows and the spell checker calls misspelled is split where a particle was joined on:

- `-то`, `-либо`, `-нибудь` after a question word in any form (`кто`, `что`, `какой`, `чей`, `где`, `куда`, `откуда`, `когда`, `как`, `почему`, `зачем`, `сколько`): `почемуто` → `почему-то`, `какуюнибудь` → `какую-нибудь`;
- `кое-` before one: `коекак` → `кое-как`, `коечто` → `кое-что`;
- `бы`, `же`, `ли` after a known word: `кембы` → `кем бы`, `тыже` → `ты же`, `естьли` → `есть ли`.

Case is kept (`Почемуто` → `Почему-то`). Part of the spelling fix: off with it, left alone in the same apps, reverted by Backspace into an exception.

**Blocked by:** None

**Status:** needs-triage

- [ ] The examples above
- [ ] Known joined words stay: `чтобы`, `тоже`, `также`, `зачем`, `были`, `болото`
- [ ] `-то` after a word that is not a question word stays (`делото`)
- [ ] Off with the spelling fix and in its excluded apps; Backspace right after reverts
- [ ] Accuracy suites: no new false fixes on held-out Russian text

Spec: `.scratch/small-fixes/spec.md`.
