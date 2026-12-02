# 01: Log what keeps keys waiting

**What to build:** On 2026-12-01 Backspace "stuck" for a while and worked again after a pause and resume. The log held no tap timeout and no lost fence, so the cause is unknown. Log, at `notice` level and without any typed text (ADR 0003), what could explain it next time: a key event that waited more than 100 ms for the main thread before typo saw it, an event that took typo more than 30 ms to handle, a fix whose fence took more than 150 ms to come back, and each Backspace swallowed to take a rewrite back. `docs/development.md` says how to read them (`log show --predicate 'subsystem == "app.typo.Typo"'`).

**Blocked by:** None

**Status:** done

- [x] The four entries are logged, with durations and kinds only
- [x] Nothing is logged in normal typing
- [x] Note in `docs/development.md`

Root cause: needs-info, until it happens again with these entries in the log. Suspects: Backspace right after a rewrite takes it back instead of erasing (looks like it did nothing); `NSSpellChecker` work on the main thread, which the event tap shares, delaying keys.

## Comments

2026-12-01 — Implemented in `KeyboardMonitor`: notices for a key that waited > 100 ms (the event's timestamp, read as mach ticks or uptime nanoseconds, whichever fits), handling > 30 ms, a fence back after > 150 ms (with the number of held events), and each Backspace that took a rewrite back. Durations and rewrite kinds only. `docs/development.md` → "When keys feel stuck". Root cause stays needs-info until it happens again.
