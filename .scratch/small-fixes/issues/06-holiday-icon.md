# 06: A Santa hat on the icon over the holidays

**What to build:** From 20 December to 8 January the menu-bar icon wears a small Santa hat, one colour like the rest of the icon, and the app icon in Typo's own windows (About, the update window) wears a red one. Settings → General → "Dress up the icon for holidays", on by default, turns it off. The app icon in Finder, Launchpad and Spotlight stays as it is: changing it would break the app's signature. Each holiday is a span of days, the same every year, and a drawing; more holidays can follow.

**Blocked by:** None

**Status:** ready-for-human

- [x] `Holiday` in Engine: the span of days, in the user's time zone, Gregorian whatever calendar the Mac uses; tests
- [x] The hat on the menu-bar icon (normal, flash, dimmed) and on the app icon in About
- [x] Follows the date while Typo runs (`NSCalendarDayChanged`) and the setting at once
- [x] `defaults write app.typo.Typo.dev previewHoliday newYear` shows it on any day, for checking a drawing
- [ ] Manual: the hat on light and dark menu bars, in About, and gone with the setting off

Spec: `.scratch/small-fixes/spec.md`.

## Comments

2026-12-15 — The outlined hat the user sent as a reference did not read at 18 points (it looked like a padlock), nor did its tail down the side (hidden by the brim). A filled hat whose tip droops to the right with the pompom on it reads at once; the crown is rounder after the reference.
