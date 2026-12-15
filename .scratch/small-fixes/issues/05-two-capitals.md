# 05: Two capitals at the start of a word

**What to build:** A word typed with its first two letters capital and at least two lowercase letters after (`HEllo`, `КОгда`) gets only the first capital, when the word in lowercase is a known word. Also in the replacement of a layout correction (`GHbdtn` → `Привет`). Part of the spelling fix: off with it, left alone in the same apps, reverted by Backspace into an exception.

**Blocked by:** None

**Status:** needs-triage

- [ ] `HEllo` → `Hello`, `КОгда` → `Когда`, `THe,` → `The,`
- [ ] Stay: `IDs`, `PRs`, `GHz` (one lowercase letter), `URLs`, `HTML`, `iOS`, `OAuth`-like words unknown in lowercase (`DBeaver`)
- [ ] `GHbdtn` → `Привет`
- [ ] Off with the spelling fix and in its excluded apps; Backspace right after reverts and records an exception

Spec: `.scratch/small-fixes/spec.md`.
