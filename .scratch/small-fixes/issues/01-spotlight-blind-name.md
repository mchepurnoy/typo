# 01: Found in Spotlight when typed on the wrong layout

**What to build:** Spotlight finds Typo by `ензщ` ("typo" typed on Russian) and by "раскладка", "layout", "switcher". `MDItemKeywords` in `Support/Info.plist`; the visible name does not change. It survives code signing, notarization and Sparkle updates, as any `Info.plist` key does.

**Blocked by:** None

**Status:** done

- [x] `MDItemKeywords` in `Support/Info.plist`, kept by the dev build
- [x] `mdimport -t -d2` on a bundle with this `Info.plist` lists the keywords
- [ ] Manual: Spotlight finds Typo by `ензщ`

Spec: `.scratch/small-fixes/spec.md`.

## Comments

2026-12-15 — `MDItemKeywords` is one comma-separated string: as an array of strings the importer read nothing (`kMDItemKeywords` empty), as a string it lists all five. Spotlight does not index the scratch folder, so the search itself is checked by hand on an installed build.
