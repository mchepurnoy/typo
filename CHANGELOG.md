# Changelog

Each release's notes: `scripts/package-release.sh` publishes the section headed with the version from `Support/Info.plist` on GitHub Releases and in the update window. Write them for people who use Typo.

## 0.6.0

- **Convert a selection.** Select text typed in the wrong layout and double-tap Shift: `Ghbdtn? vbh!` becomes `Привет, мир!`, and the layout switches. Your clipboard stays untouched. Some apps (many web and Electron editors) do not show Typo their selection; there nothing happens.
- **More typos fixed**, as part of "Fix typos in the right layout"; Backspace right after takes any of them back:
  - punctuation typed out of U.S. habit on the Russian layout: `пирогб` → `пирог,`, `рубю` → `руб.`
  - a missing hyphen or space: `почемуто` → `почему-то`, `коекак` → `кое-как`, `кембы` → `кем бы`
  - Shift held a key too long: `HEllo` → `Hello`, `КОгда` → `Когда`, also in a word fixed from the wrong layout (`GHbdtn` → `Привет`)
- From 20 December to 8 January the icon wears a Santa hat. Settings → General → "Dress up the icon for holidays" takes it off.
- Spotlight finds Typo when its name is typed on the Russian layout: `ензщ`.

## 0.5.1

- **Check Words.** Settings → Words → **Check Words…** lists the exceptions and learned words that look wrong, with the reason for each: an exception that stops Typo from fixing a common word (`rfr` → `как`, `yt` → `не`), an exception that is just a typo (`сегодн`, `скоор`), a real word learned by mistake (`сохранять` → `cj[hfyznm`), or two words learned both ways. Untick what you want to keep and press Remove.
- Backspace right after a fix still takes it back, but Typo now remembers the word as an exception only once you type on. If you keep erasing, you were editing, and nothing is remembered. Short words like `f` or `yt` never become exceptions this way.
- Converting a real word with the hotkey (`сохранять` → `cj[hfyznm`) now converts it just this once instead of doing it every time. Learning a word also forgets the opposite rule, so a word no longer flips back and forth.
- A run of short words is fixed together with the word after it: `f yt ujnjd` → `а не готов`, up to three words back.
- If keys ever feel stuck, Typo now logs how long they waited (never what you typed), to help find the cause.

## 0.5.0

- Accents without a layout. If you write Spanish, German or French on the U.S. layout, tick the language in Settings → Layouts → **Languages without a layout**: `ninos` becomes `niños`, `konnen` becomes `können`, `francais` becomes `français`. Typo also stops treating that language's words as typos. Languages from your macOS Preferred Languages start ticked.
- Words that exist in English too (`nino`, `mas`, `ano`, `fur`, `uber`) now get their accent when the words before them are Spanish or German. Typed alone or in English text they stay as they are.
- French is supported: words typed on a French layout instead of a Russian one, and the other way round, are corrected, and French accents are restored (`deja` → `déjà`, `coeur` → `cœur`, `l'ecole` → `l'école`). Words with `é`, `è`, `ç` or `à` typed on a Russian layout are not corrected yet: those keys type digits there.
- As before, a pair where both spellings are words (`esta`/`está`, `ou`/`où`) is left alone, Backspace right after a change takes it back, and "Add ё, umlauts and accents where certain" in Settings → General turns all of this off.

## 0.4.0

- Typo updates itself from GitHub Releases. On the second launch it asks whether to check automatically, once a day; Settings → General can turn that on or off, and **Check for Updates…** in the menu checks at once.
- The update window appears on its own only right after launch; later on, the menu offers **Install Typo …**, so it never takes the keyboard mid-sentence.
