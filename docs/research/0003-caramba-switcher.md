# 0003 — Competitor: Caramba Switcher

- Date: 2026-12-14
- Scope: what Caramba Switcher (caramba-switcher.com) is, does and charges; how it handles privacy; what typo should take from it, in the product and on the upcoming landing page (`site/`).
- Pages read (all fetched on 2026-12-14): the home page in Russian and English, `/update/` (RU and EN), `/blog/` and its five posts, `/help/secure-input/`, `/eula/`, `/mac/eula/` (which holds the macOS privacy policy), `/book/`, the Mac App Store listing (US and RU storefronts), the Russian Wikipedia article and a few press pieces. `/privacy/` redirects to `/eula/`, `/mac/` redirects to `/`, and `/support/mac` redirects to `/#contacts`. `/faq/`, `/pricing/`, `/help/` and `/macos/` return 404. The site has no separate features, pricing, FAQ, docs or download pages: almost everything is on the one home page.
- Not read: the Telegram channel posts (t.me), the YouTube videos and the app itself. Nothing was installed or run.
- Evidence labels:
  - **[V]** verified on the linked page on 2026-12-14.
  - **[I]** inference or opinion by the author.
  - **[U]** could not verify; treat as a lead, not a fact.

Short names for the sources cited most often:

| Short name | URL |
|---|---|
| Home (RU) | https://caramba-switcher.com/ |
| Home (EN) | https://caramba-switcher.com/en/ |
| Updates | https://caramba-switcher.com/en/update/ |
| Tricks post | https://caramba-switcher.com/en/blog/macos-typing-corrections/ |
| Double Shift post | https://caramba-switcher.com/en/blog/why-double-shift/ |
| Text Replacements post | https://caramba-switcher.com/en/blog/text-replacements-macos/ |
| Secure input help | https://caramba-switcher.com/help/secure-input/ |
| EULA | https://caramba-switcher.com/eula/ |
| Mac EULA + privacy | https://caramba-switcher.com/mac/eula/ |
| App Store (US) | https://apps.apple.com/us/app/caramba-switcher-pro/id1565826179 |
| App Store (RU) | https://apps.apple.com/ru/app/id1565826179 |
| Wikipedia | https://ru.wikipedia.org/wiki/Caramba_Switcher |

---

## TL;DR

1. **Caramba is typo's most direct commercial rival on the Mac.** It is closed-source, runs on Windows and macOS, comes from Sergey Moskalev (the author of Punto Switcher), and since September 2026 sells a "Pro" subscription. The site says **$4.99 / 499 ₽ a year after a 3-day trial**. The Mac App Store lists the subscription at **$6.99 a year** [V: Home (EN), App Store (US)]. On the Mac it is sold only through the App Store [V: `download.caramba-switcher.com/macos` serves the App Store page].
2. **It is narrower than typo in languages.** It supports Russian and English only, on the U.S., Russian and Russian – PC layouts. Its own site says it "does not understand words that use umlauts" [V: Home (EN)].
3. **Its typo fixing goes deeper, but only for Russian.** It adds hyphens (`почемуто` → `почему-то`), fixes punctuation typed from the other layout (`пирогб` → `пирог,`), parentheses typed without Shift (`9хорошо` → `(хорошо`), double capitals (`HEllo`), capitals on proper names, and ё [V: Tricks post, Home (EN), App Store (US) version history].
4. **Its privacy story is weak, and that is typo's opening.**
   - The site has no privacy page; `/privacy/` redirects to the EULA.
   - The macOS policy says it does not collect personal data. The same policy says it **downloads dictionary updates** and **"may record and send over the Internet technical error reports and summaries of successful or unsuccessful operation"** [V: Mac EULA + privacy].
   - The App Store label says it collects **Identifiers → Device ID** [V: App Store (US)].
   - One release note says "we've been getting a lot of exception words in Uzbek and Kazakh lately" [V: App Store (US), version 2026.05.27]. That suggests user exception words reach the developer [I/U].
   - The no-network build is a separate "Corporate" Windows edition, sold in packs of 20+ licences [V: Home (EN)].
5. **Top ideas for typo:**
   - Show when secure input is blocking typo, and name the app that holds it.
   - Convert selected text.
   - Fix the Russian slips Caramba fixes: missing hyphens, `б`/`ю` typed for `,`/`.`, and double capitals.
   - Make Return safer in chat apps.
   - Add a drag-the-icon step to the permissions setup.

   Reject anything that needs telemetry, model downloads outside app updates, a subscription or the App Store.
6. **Landing page:**
   - Copy their interactive "with vs without" typing race and the price-under-the-button pattern.
   - Copy their honest "what it cannot do" list.
   - Avoid their clutter (30+ press items, many unrelated to the product, plus a novel in the nav), their unbacked superlatives, their pricing that disagrees between pages, and their missing privacy page.

---

## 1. What Caramba Switcher is

### 1.1 Product, platforms, history

- **What it says it is:** "the world's first professional tool for instant automatic layout switching and on-the-fly typo correction. A high-precision algorithm from the author of Punto Switcher … saving up to three working days a year" [V: Home (EN)].
- **Platforms:** Windows and macOS [V: Home (EN)].
  - The macOS app needs **macOS 12.0 or later** and is **7 MB** [V: App Store (US)].
  - Its interface is in English and Russian [V: App Store (US)].
  - It is written in C++, Rust, Swift and Objective-C [V: Wikipedia].
- **History:**
  - Punto Switcher launched in 2001 and was bought by Yandex in 2007 or 2008. The App Store text says 2007 and the vc.ru quote on the home page says 2008.
  - Caramba for Windows came out in 2018 [V: App Store (US), Home (EN) press section, Wikipedia].
  - The macOS version entered open beta in June 2019, then supporting macOS 10.9+ [V: [Lifehacker, 2019-06-19](https://lifehacker.ru/caramba-switcher-vyshel-na-macos/)].
  - The Mac version became a paid subscription in July 2021 [V: dates of App Store (RU) reviews about the switch to paid].
  - The Windows version had more than 210,000 users by August 2021 [V: Wikipedia].
- **Team:** Sergey Moskalev (founder and developer) and Ivan Moskalev (developer and site designer, formerly at Yandex Translate) [V: Home (EN)].
- **Release cadence:** frequent.
  - The Mac App Store history shows about 20 releases between December 2025 and October 2026 [V: App Store (US)].
  - The Windows Classic build is dated 2026.12.05 [V: Updates].
  - The site promises "weekly additions to the language model" ("Rules") [V: Home (EN)].

### 1.2 Pricing and business model

| Edition | Platform | Price | Source |
|---|---|---|---|
| Pro (main version since Sept 2026) | Windows | 3 days free, then $4.99 / 499 ₽ per year | [V] Home (EN), Home (RU) |
| Pro | macOS (App Store only) | Site: 3 days free, then $4.99 / 499 ₽ per year. App Store (US): "Annual Subscription $6.99", Family Sharing. Mac EULA: a **14-day** trial | [V] Home (EN), App Store (US), Mac EULA |
| Classic (free) | Windows only: auto-switching, single Shift and double Shift, nothing else | Free | [V] Home (EN) "we are keeping the free Classic version"; download link `download.caramba-switcher.com/windows/classic` serves `CarambaSwitcherClassicSetup.exe` |
| Corporate | Windows; "never connects to the internet — the entire networking component has been removed" | Packs of 20+ licences via allsoft.ru; price not shown | [V] Home (EN) |

- **Conflicting terms:** the site, the App Store and the Mac EULA disagree on the trial length (3 vs 14 days) and on the price ($4.99 vs $6.99). The general EULA still says the licence is granted "free of charge" (безвозмездно, §2.1) [V: EULA]. [I] This looks like documents that were never updated, not a deliberate offer.
- **How users took the subscription:**
  - The App Store (RU) reviews from July and August 2021 are about it: "Ну какая годовая подписка на переключатель клавиатуры?!" ("An annual subscription for a keyboard switcher?!").
  - The developer's sharp replies drew one-star reviews of their own ("1* из-за разраба", "one star because of the developer") [V: App Store (RU)].
  - The storefront currently shows no rating summary ("too few ratings") [V: App Store (US), App Store (RU)].
  - Corporate references named on the site: MTS, the Moscow Exchange, the SPB Exchange, SberTech, SberMarketing, OTP Bank, Sportmaster, SOGAZ and others [V: Home (RU) logo strip].

### 1.3 Languages and layouts

- **Russian and English only**, on the layouts "English (US) — Russian and Russian PC" [V: Home (EN)]. The App Store (RU) description says the same ("works only with the standard Russian and English layouts") [V: App Store (RU)].
- German was supported on Windows at launch: "it finally supports several languages (Russian, English and German for now)" (addmeto quote on the home page) [V: Home (EN)]. Wikipedia still lists Russian, English and German [V: Wikipedia]. Whether German works in the current Mac app is **[U]**.
- **Its own list of limitations** [V: Home (EN)]:
  - It "does not understand words that use umlauts".
  - It "does not handle the artificial languages used in programming or engineering".
  - It "cannot work over RDP".
  - It does not know "all 500,000 Russian and Latin abbreviations — especially when typed in lower case".
  - It does not understand deliberately stretched words ("woooord").

### 1.4 Key claims

- **Saves time:** about 1 s per manual switch and "several" seconds per retyped word. That adds up to "around five minutes a day … roughly two hours a month … three working days a year". The figures are the company's own estimate ("by our count"), with no method given [V: Home (EN)].
- **Protects the train of thought:** "seeing text on screen in the wrong layout breaks your train of thought" [V: Home (EN)].
- **Learns, with almost no settings:** "learns as you work — you never have to stop and open the Caramba Switcher interface to add a rule or an exception" [V: Home (EN)].
  - The home page still says that deleting and retyping a wrongly switched word removes the mistaken rule [V: Home (EN)].
  - **But** the 2026.09.22 Mac release "removed automatic exception creation when retyping a word — it was triggering incorrectly too often. You now choose which words to add in Exceptions" [V: App Store (US)]. So the landing page and the Mac app disagree. [I] That is the same problem typo 0.5.1 tackled with deferred exceptions and Check Words (see CHANGELOG).

### 1.5 Privacy, network and AI

| Question | Answer | Evidence |
|---|---|---|
| Privacy policy page? | None of its own. `/privacy/` redirects to `/eula/`. The macOS policy is a short block at the end of `/mac/eula/`, **in Russian only**; the English EULA page says "This document exists only in Russian" | [V] curl of `/privacy/`; Mac EULA + privacy; https://caramba-switcher.com/en/eula/ |
| Collects personal data? | Says no: "не собирает и не обрабатывает какие-либо персональные данные" ("does not collect or process any personal data") | [V] Mac EULA + privacy, EULA §4.1 |
| Network use (Mac) | (1) Periodically downloads dictionary updates from `cdn.caramba-switcher.com`. (2) Checks the licence with the App Store. (3) "может записывать и отправлять через Интернет технические отчёты об ошибках и сводки об успешном или неуспешном функционировании программы" ("may record and send over the Internet technical error reports and summaries of successful or unsuccessful operation") | [V] Mac EULA + privacy |
| App Store privacy label | "Data Not Linked to You: Identifiers — Device ID", used for app functionality | [V] App Store (US) |
| Does typed text or exception words leave the Mac? | Not stated. One release note says "We've been getting a lot of exception words in Uzbek and Kazakh lately" (2026.05.27). That implies the developer sees users' exception words, through telemetry or support mail. **Unverified** | [V] the quote; [U] what it implies |
| Data-collecting builds | The EULA defines a "Caramba Switcher Lab" edition "with extended functionality for collecting technical and other information about how the software works", for volunteers | [V] EULA §1.2.2 |
| Offline build | Only "Corporate" for Windows, with the networking component removed | [V] Home (EN) |
| Password handling | When macOS secure input is on it stops and shows a red badge (help page). It also **auto-switches password-like strings** ("longer than six characters … lowercase letters, capitals, digits or symbols") to English | [V] Secure input help, Home (EN) |
| AI | The site says "language model", "rules" and "statistical methods" (2026.08 release note). It makes no claim of cloud AI or LLMs. One 2020 press quote on the home page says "Caramba Switcher is built on neural networks" | [V] Home (EN), App Store (US) |
| Open source | No. The EULA forbids decompiling and modifying, and Russian law applies | [V] EULA §5.1, Mac EULA §10.1 |

[I] Summary: Caramba is not a privacy-hostile product. But it **cannot promise** what typo promises:
- it makes network calls by default;
- it may send error and usage reports;
- it declares a device identifier;
- its privacy policy is three sentences, in Russian only;
- its code cannot be audited.

The selling point of its Corporate edition is "no network". typo is that by default, for everyone, for free.

---

## 2. Feature comparison

Legend: **Yes** / **No** / **Partial**. For typo, the source is the repo (README.md, CHANGELOG.md, CONTEXT.md, `Sources/`).

| Feature | Caramba (Pro, macOS unless noted) | typo 0.5.1 | Caramba source |
|---|---|---|---|
| Fix wrong-layout words on the fly | Yes | Yes | Home (EN) |
| Switch the layout after wrong-layout words | Yes (implied by "automatic layout switching") | Yes (after two in a row) | Home (EN) |
| Languages | RU/EN only (German on Windows at launch; current state [U]) | RU/EN/DE/ES/FR | Home (EN), Wikipedia |
| Layouts | U.S., Russian, Russian – PC only | Any enabled layout of a supported language | Home (EN) |
| Umlauts and accents | **No** ("does not understand words that use umlauts") | Yes, including restoring them on U.S. (`konnen` → `können`) | Home (EN) |
| ё restoration ("Yoficator") | Yes; a word added to exceptions keeps its е | Yes, "where certain" (`еще` → `ещё`) | Home (EN), App Store (US) 2026.07 |
| Spelling fixes in the right layout | Yes, RU and EN (Pro only) | Yes | Home (EN), Updates |
| Double capitals (`HEllo` → `Hello`, `ПРивет`) | Yes | **No** | Home (EN) |
| All-caps or case toggling rules | Yes ("revised the rules for toggling the case of words typed in all caps"); exact behaviour [U] | No | App Store (US) 2026.07–08 |
| Missing hyphens and split particles (`почемуто` → `почему-то`, `кембы` → `кем бы`) | Yes | **No** | Tricks post |
| Punctuation from the other layout (`пирогб` → `пирог,`, `рубю` → `руб.`) | Yes | **No** as a rule (typo reads punctuation keys at word edges for layout correction, not this case) [I] | Tricks post |
| Missing Shift: `привет1` → `привет!`, `9хорошо` → `(хорошо`, `(хорошо0` → `(хорошо)` | Yes | **No** (words with digits are skipped on purpose) | Tricks post |
| Splitting run-together words (`сонатуБаха` → `сонату Баха`) | Yes | **No** (camelCase is skipped on purpose) | Tricks post |
| Capitalising proper names (cities, countries, 500+ rivers, streets, first names) | Yes, and it asks users to email names to add | No | App Store (US) 2026.02–03 |
| Lowercase abbreviations | Heavy, ongoing work | Partial: technical words are handled, abbreviations are not specifically | Updates, App Store (US) |
| Convert the last word by hotkey | Yes, double Shift (Pause Break on Windows) | Yes, double Shift, and typo learns the word | Home (EN), Double Shift post |
| Convert **selected text** | Yes, Alt+Shift (iguides quote; per the Double Shift post, Shift also "converts selected text") | **No** | Home (EN) press section, Double Shift post |
| Undo a fix | Double Shift | Backspace, or double Shift | Home (EN) |
| Learn from undo | It did once; the Mac version **removed** automatic exceptions in Sept 2026 | Yes, deferred until you type on; short words never; Check Words | App Store (US) 2026.09.22 |
| Editable exceptions list | Yes; the most common words and single letters cannot be added | Yes, plus learned words and Check Words | Home (EN) |
| Single Shift switches the input source | Yes | No | Home (EN) |
| Excluded apps | Yes; IDEs and games pre-excluded, "Games" folder; can re-enable an IDE | Yes; the list starts empty, and typo stays on in terminals and IDEs with tech-word handling | Home (EN), App Store (US) 2026.03.18 |
| Pause | Double Shift is suggested for captchas [U: whether double Shift really toggles automation] | ⌃⌘ toggle, configurable; menu-bar Pause | Home (EN) |
| Password handling | Stops in secure input, with a red badge and a help page. Converts password-like strings to English | Stops in secure input (no badge). Also stays silent in password fields that don't turn on secure input (asks Accessibility) | Secure input help, Home (EN) |
| Sounds | Yes, separate sounds for layout switch and typo fix | Partial: one optional sound for every fix | Home (EN) |
| Statistics / time saved | A marketing estimate only (5 min a day) | Yes, per-day counts and an estimate of time saved, on the Mac | Home (EN) |
| Language model updates | Weekly "Rules" from a CDN | Ship with app updates | Home (EN), Mac EULA + privacy |
| Updates | Mac App Store; Windows from the site, with a rollback link | Sparkle-style updater from GitHub Releases, opt-in | Updates |
| Price | Subscription ($4.99–6.99 a year), free Classic on Windows only | Free, GPLv3 | Home (EN), App Store (US) |
| Telemetry | Error reports and success/failure summaries; Device ID | None | Mac EULA + privacy, App Store (US) |
| Open source | No | Yes | EULA |
| Organisation edition | Corporate (Windows, offline, 20+ licences) | Not needed: the one build is offline | Home (EN) |
| Windows | Yes | No | Home (EN) |
| Minimum macOS | 12 | 14 | App Store (US) |
| Setup help | Drag the app icon into the Accessibility list | A Set Up window with buttons that open System Settings | App Store (US) 2026.01–05 notes |

---

## 3. Ideas for typo

Effort: **S** is a day or less, **M** a few days, **L** a week or more. Everything below must stay offline and keep [ADR 0003](../adr/0003-never-store-typed-text.md) intact.

### High

1. **Show when secure input is blocking typo, and name the culprit.**
   - **What:** Caramba puts a red badge on its icon and keeps a help page for this, because users think the app broke when 1Password or a browser tab leaves secure input on [V: Secure input help]. typo already polls `IsSecureEventInputEnabled()` every 0.5 s and resets (`Sources/Typo/KeyboardMonitor.swift`), but it shows the user nothing.
   - **Proposal:** dim or badge the menu-bar icon and add a menu line, "Paused by secure input in ‹App›". The app holding it can be found locally: the PID is exposed as `kCGSSessionSecureInputPID` in the IORegistry, as `ioreg -l -w 0` shows [U: check on macOS 14 to 27]. Add a FAQ entry too.
   - **Why it fits:** local only; no typed text involved; turns a "typo is broken" report into a one-line explanation.
   - **Effort:** S–M.
2. **Convert selected text.**
   - **What:** select text, press a hotkey, and it is re-read in the other layout. This is a Punto-era staple that Caramba keeps [V: Double Shift post, home page iguides quote]. typo has no answer for a sentence typed blind in the wrong layout, or for pasted gibberish.
   - **Proposal:** read the selection through Accessibility (`kAXSelectedTextAttribute`) and retype it with the same synthetic events typo already uses. Do **not** go through the clipboard; Keyboop markets exactly that ([iguides, 2026-08-03](https://www.iguides.ru/main/other/zabudte_pro_punto_i_caramba_nashli_besplatnyy_umnyy_pereklyuchatel_raskladki_dlya_macos/)). Double Shift with a non-empty selection is the natural trigger [I].
   - **Why it fits:** the text is chosen by the user, handled in memory and forgotten, so it is consistent with ADR 0003 [I].
   - **Effort:** M. Apps without AX selection support, such as some Electron apps and terminals, need a fallback or a clear "not supported here".
3. **Russian punctuation typed from the other layout.**
   - **What:** `пирогб` → `пирог,` and `рубю` → `руб.` [V: Tricks post]. Typing `,` or `.` on the U.S. key position while the Russian layout is active is one of the most common Russian slips. It is also a gap in typo: `пирогб` is in the right script, so layout correction never fires.
   - **Proposal:** at a word boundary, if the word ends in `б` or `ю`, the word without it is a known word, and the word with it is not (`люблю`, `хлеб` and `дуб` stay), then replace the letter with `,` or `.`. The same works for `ж` → `;` and `э` → `'` [I]. The lexicon already exists.
   - **Why it fits:** deterministic and local; Backspace undo covers mistakes.
   - **Effort:** S–M, plus an accuracy test on held-out text like the other detectors.
4. **Hyphens and split particles in Russian.**
   - **What:** `почемуто` → `почему-то`, `чтото` → `что-то`, `кембы` → `кем бы`, `хорошобы` → `хорошо бы` [V: Tricks post].
   - **Proposal:** a table of particles (`-то`, `-либо`, `-нибудь`, `кое-`, and `бы`/`ли`/`же` split off) applied only when the joined form is not in the lexicon and the parts are. It fits the spelling-fix pipeline (`.scratch/spelling-fix-improvements/`).
   - **Why it fits:** cheap, offline, high hit rate in chat.
   - **Effort:** S.
5. **Double capitals.**
   - **What:** `HEllo` → `Hello`, `ПРивет` → `Привет` [V: Home (EN)]. macOS does not do this system-wide [I].
   - **Proposal:** fix when the first two letters are capitals, the rest (at least 2 letters) are lowercase, and the lowercased word is a known word. Leave words with digits, all-caps and mixed case like `IDs` or `ВрИО` alone.
   - **Why it fits:** a deterministic rule.
   - **Effort:** S.
6. **Make Return safer in chat apps.**
   - **What:** a Caramba App Store review: "it constantly converts the last word AND sends it immediately" in messengers [V: App Store (US), review 04/06/2025]. typo has the same exposure. It holds Return and replays it after the fix (`Sources/Typo/KeyboardMonitor.swift`, `replayBoundary`), so a *wrong* fix is sent before Backspace can undo it.
   - **Options:** a stricter threshold on Return, which already-sent messages need more than Space does; or a setting such as "Fix on Return" with a per-app default; or never fixing on Return and leaving the word to the next word's retroactive correction [I].
   - **Why it fits:** accuracy and trust are typo's core promise.
   - **Effort:** S.

### Medium

7. **Drag-to-grant in Set Up.** Caramba's release notes keep reminding users that they can drag the app icon into the Accessibility list [V: App Store (US), 2026.01–05]. A draggable Typo.app icon next to each "Open System Settings" button saves a file-picker trip. Local, no privacy impact. **S.**
8. **Pause automatically in full-screen games.**
   - Caramba pre-excludes games and IDEs and keeps a "Games" folder [V: Home (EN)].
   - typo should **not** pre-exclude IDEs: its tech-word handling is the reason to keep it on there.
   - Pausing while a full-screen app whose `LSApplicationCategoryType` is `public.app-category.*-games` is frontmost avoids WASD chaos. The check is local metadata only. **S.**
9. **Distinct feedback for typo fixes and layout corrections.** Caramba sets separate sounds for each [V: Home (EN)]. This is already `.scratch/spelling-fix-improvements/issues/07`; Caramba is evidence that users want it. **S.**
10. **Accidental Caps Lock words** (`hELLO` → `Hello`). Caramba ships "rules for toggling the case of words typed in all caps" [V: App Store (US)], but its exact behaviour is [U]. For typo: fix inverted-case words whose inverted form is a known word, and optionally turn Caps Lock off. Make sure all-caps words like `NASA` or `СРОЧНО` stay. **M.**
11. **Shift missed on edge punctuation:** `привет1` → `привет!`, `9хорошо` → `(хорошо`, `хорошо0` → `хорошо)` [V: Tricks post].
    - The rule: only a single digit at the word edge, and the rest a known word, in a prose context.
    - It conflicts with the rule that words with digits are skipped (`CONTEXT.md`, "Skipped word"). That rule exists to protect `v2`, `h264` and `3d`, so put this behind a narrow allow-list of `1 9 0` at an edge only [I].
    - **M**, medium risk.
12. **Notes for organisations.**
    - Caramba sells offline-ness to banks as a separate SKU [V: Home (EN)]. typo can say in one section that the normal build already is offline, and document a managed preference that turns update checks off (and how to deploy the app).
    - Whether MDM can pre-approve Input Monitoring is **[U]**. My understanding is that a PPPC profile can deny ListenEvent but not allow it; check Apple's PPPC docs before writing anything.
    - **S** (docs).

### Low

13. **Capitalise proper names** (`смоленск` → `Смоленск`) [V: App Store (US) 2026.02].
    - The corpus could supply "almost always capitalised" words.
    - But chat users often lowercase on purpose, and Caramba itself needs per-word exceptions (`индия` stays, as a chemical element).
    - At most opt-in, off by default. **M.**
14. **Community polls for features.** Caramba puts every feature to a vote on Telegram and social media [V: Home (EN)]. GitHub Discussions polls would cost nothing and fit an open-source project. **S.**
15. **"Previous version" link on the release notes.** Caramba offers a rollback link on its update page [V: Updates]. GitHub Releases already keeps every version; linking to them from the landing FAQ is enough. **S.**

### Not for us

- **Weekly "Rules" downloaded from a CDN.** This would be a second network channel next to updates, needing its own ADR and infrastructure, for little gain when releases are cheap ([ADR 0005](../adr/0005-updates-from-github-releases.md)). Ship models inside releases.
- **Error reports, "usage summaries", Device ID, a "Lab" data-collecting build** [V: Mac EULA + privacy, App Store (US), EULA]. These directly contradict ADR 0003, and typo's "no telemetry" claim is its strongest point against Caramba. If diagnostics are ever needed: a local, user-initiated "Copy diagnostics" with no words in it, like the stuck-key logging in 0.5.1.
- **Learning from users' exception words centrally** (the "Uzbek and Kazakh" note) [U]. This needs the words to leave the Mac. No.
- **Auto-switching "password-like" strings to English** [V: Home (EN)]. typo's rule is to stay silent in password fields and remember nothing. Spotting passwords means analysing the very strings typo promises to ignore, and the heuristic (6+ characters, mixed classes) matches ordinary text such as `iPhone15`.
- **Splitting run-together words at a lower-to-upper boundary** (`сонатуБаха`) [V: Tricks post]. It collides with typo's camelCase skip (`getUserName` must never become `get User Name`). It could be considered in prose-only apps someday, but it is not worth the risk now.
- **Single Shift switches the layout** [V: Home (EN)]. macOS already offers Caps Lock, Globe/Fn or ⌃Space. A lone Shift tap would fire by accident while selecting text with the keyboard or after a cancelled shortcut.
- **Subscription, trial, App Store distribution, Apple ID licence binding.** These contradict [ADR 0001](../adr/0001-distribute-outside-app-store.md) and [ADR 0002](../adr/0002-gplv3-license.md). An App Store build would also be sandboxed, which typo's design rules out (`docs/research/macos-layout-autofix-apis.md`).
- **A separate "Corporate" edition.** The one build is already what Corporate sells.
- **Turning off corrections on Tab** (Caramba did this in Oct 2026 [V: App Store (US)]). typo holds Tab and replays it after the fix, so field navigation is safe. Keep Tab, but add a form-filling check to `docs/qa-checklist.md`.

### Lessons from Caramba's user complaints (QA, not features)

From App Store (US) and App Store (RU) reviews [V]:
- **It blocks shutdown** with a quit prompt. typo must never delay logout.
- **It converts text already in Spotlight** when Spotlight is reopened (2022). Their 2026.10 notes still mention Spotlight and the Apps panel fixes. Add "reopen Spotlight with old text" to the QA checklist.
- **It opens in the Dock instead of the menu bar** when launched again while running. Make sure a second launch of typo only opens Settings.
- **Exceptions register "when it wants" and some words keep converting.** typo's deferred exceptions plus Check Words answer this; say so on the landing page.
- **Tone matters.** Rude replies to reviews produced one-star reviews of their own. For an open-source project, a friendly issue template and a public changelog do this job.

---

## 4. Landing page takeaways

Observed on Home (EN) and Home (RU) on 2026-12-14 with a desktop browser at 1280 px. The order of sections:
1. Header with nav (About, For organisations, Press, From the creators, Contact, Blog, Book, Wikipedia) and social icons.
2. Hero: a huge "Caramba Switcher **Pro**" wordmark, a one-paragraph pitch, and two orange "Download for Windows / macOS" buttons with "3 days free, then $4.99 per year" under each, beside a Suprematist painting.
3. A "Pro can do" list.
4. **An interactive "How Caramba Switcher saves time" race.**
5. Three columns: It understands / It saves time / Almost no settings.
6. "What it cannot do".
7. Corporate.
8. Logo wall.
9. 30+ press items.
10. Founders.
11. Contact.
12. "Alternative switchers".
13. Footer.

A sticky download bar appears once you scroll past the hero [V: screenshots].

### What works, and how to adapt it

1. **The interactive race is the best thing on the page.**
   - Two macOS-style windows, "With Caramba Switcher" and "Without Caramba Switcher", type the same sentence. The "without" one stops, erases and retypes; each has a live timer (7.7 s green vs 10.1 s red, then "Caramba has saved 2.4 s" and a Replay button).
   - It explains the product in five seconds with no words.
   - For typo: a two-pane race where `ghbdtn rfr ltkf` turns into `привет как дела` on each Space on one side, while the other side stops, erases, switches the layout and retypes.
   - It is pure client-side JS and needs no tracking.
   - The draft `site/index.html` already has a per-word demo; make it a race with timers.
2. **Price right under the button.** "3 days free, then $4.99 per year" leaves no doubt. typo's equivalent under the button: "Free · open source · macOS 14+ · Apple silicon and Intel". The draft already has this; keep it at the button, not in the footer.
3. **A sticky download bar** after the hero. Cheap and effective on a long page.
4. **"What it cannot do" as its own section.**
   - Listing limits (RDP, umlauts, programming languages, lowercase abbreviations) reads as honest and heads off support mail.
   - typo should have one too:
     - French AZERTY words with `é è ç à` typed on Russian are left alone;
     - typo can't see password prompts in terminals;
     - it doesn't work over remote desktop [U for typo: needs testing];
     - it needs both permissions.
5. **A concrete time model.** "1 s per switch, several seconds per retype → 5 min a day → 3 working days a year" sticks.
   - typo can do better than an estimate: point to **Settings → Statistics**, which measures your own savings on your Mac.
   - Quote the measured accuracy (>99% fixed, <1 in 10,000 touched) with a link to how it was measured.
6. **One-key mechanics explained.** The Double Shift post argues for one finger, one key that is the same everywhere, works with either hand and types no character. That is a good mini-essay to borrow for typo's "Use" section.
7. **A help page for the one confusing failure** (secure input), with a picture of the icon state. typo needs the same as an FAQ entry once idea 1 ships.
8. **"See the difference" on the update page.** The Pro and Classic lines type the same message (`Hello! I recieved the files. Reply tomorow , pleaes !` vs the fixed one) [V: Updates]. It is a neat static before/after for typo fixing.
9. **A distinctive visual identity.** The Suprematist art makes the site recognisable. typo should pick one strong visual idea (for example the keycap motif from the app icon) rather than generic gradients.
10. **Bilingual with Russian as an equal.** The site is RU-first with `/en/` and `og:locale:alternate`. typo's audience is the same, so `site/ru/` should be a full translation, not a stub.

### What to avoid

- **Clutter and off-topic content.**
  - The press section has 30+ items, many about the founder's views on dolphins, teleportation, Asimov or cities, not the app.
  - The nav promotes the founder's novel ("Book") and Wikipedia.
  - Keep typo's page about typing.
- **Unbacked superlatives.** "World's first professional tool" and "high-precision algorithm" come with no numbers. typo has numbers; lead with them.
- **Inconsistent facts.** $4.99 on the site vs $6.99 on the App Store; a 3-day vs 14-day trial; an EULA that still says "free"; a landing page saying retyping creates exceptions while the app removed that. Generate the landing page facts (version, requirements, languages) from the same source as README and CHANGELOG, or check them at release.
- **Privacy as an afterthought.**
  - There is no privacy page, the policy is in Russian only, and it is three sentences at the bottom of a EULA.
  - For an app that sees every keystroke, privacy should be a first-class section with a link to the code and to ADR 0003. typo's draft does this ("It sees every key. It keeps one word.").
- **Jargon in feature names.** «Rules», «Yoficator» and «Exceptions» appear in quotes as menu names. Describe outcomes (`еще` → `ещё`) instead.
- **A wall of competitor links** ("Alternative switchers"). This is generous, but it sends visitors away mid-page. If typo lists alternatives, put them in the FAQ.
- **Fake or borrowed social proof.** typo has no press or logos yet; don't imitate a logo wall. GitHub stars, the release count and real user quotes, once they exist, are enough.

---

## 5. Where typo is clearly stronger

Use these for positioning against Caramba without naming it, or in a "vs Punto and Caramba" FAQ answer:

1. **Free with no trial or subscription.** Caramba Pro is $4.99–6.99 a year on Mac after a 3–14-day trial, and the free Classic is Windows-only [V: Home (EN), App Store (US)].
2. **Private by construction, and auditable.**
   - typo makes no network calls except an opt-in update check, has no telemetry, no identifiers, and is open source.
   - Caramba downloads dictionaries, may send error and usage reports, and declares a Device ID. It is closed-source, and its offline build is a paid Windows-only enterprise edition [V: Mac EULA + privacy, App Store (US), Home (EN)].
3. **Five languages against two.** typo covers RU, EN, DE, ES and FR on any layout of those languages. Caramba covers RU and EN on three fixed layouts and "does not understand words that use umlauts" [V: Home (EN)].
4. **Accents without a layout.** `ninos` → `niños` and `konnen` → `können` on U.S. Caramba has nothing like it.
5. **Works in terminals and IDEs.** typo keeps `nginx` Latin inside Russian text and skips paths, links and camelCase. Caramba "does not handle the artificial languages used in programming" and turns itself off in IDEs [V: Home (EN)].
6. **Published, measured accuracy** (>99% fixed, <1 in 10,000 touched, on unseen news text), against "high-precision" with no numbers.
7. **Undo and learning you can trust.**
   - Backspace undo only creates an exception once you type on, short words never become exceptions, and Check Words finds bad entries.
   - Caramba gave up on automatic exceptions in Sept 2026 because "it was triggering incorrectly too often" [V: App Store (US)].
8. **Real statistics, not a marketing estimate.** typo counts your own fixes on your Mac.
9. **Password fields without secure input are also skipped.** typo checks the focused field through Accessibility.
10. **No App Store lock-in.** typo runs without an Apple ID licence check or a payment system. Caramba's 2026 release notes mention payment problems that left users' licences expired [V: App Store (US) 2026.05–06].
11. **Clipboard untouched.** typo types replacements as synthetic key events (`keyboardSetUnicodeString`) and never uses the pasteboard. Caramba's method is **[U]**.

Where Caramba is stronger (be honest about these internally):
- It runs on Windows.
- It supports macOS 12–13.
- It carries the Punto Switcher brand and corporate references.
- It has deeper Russian rules: hyphens, punctuation, proper-name capitals, lowercase abbreviations.
- It can convert selected text.
- It ships frequent model updates.

The first two are out of scope for typo. The rules and selection conversion are ideas 2–5 above.

---

## Other competitors seen along the way (not studied)

- **Keyboop** (macOS 13+/14+). Free and open source, local processing, no clipboard use; it adds local voice dictation and snippets [V: [iguides, 2026-08-03](https://www.iguides.ru/main/other/zabudte_pro_punto_i_caramba_nashli_besplatnyy_umnyy_pereklyuchatel_raskladki_dlya_macos/)]. It competes on the same "free, open, offline" message as typo, so it deserves its own research note.
- **RuSwitcher.** Open source, marketed as "zero telemetry" [V: [Habr](https://habr.com/ru/articles/1050394/), title]; nothing else read.
- **Caramba's own "Alternative switchers" list:** Punto Switcher, Alt Switcher, LangOver, Arum Switcher, dotSwitcher, Mahou, Lang Switcher, EveryLang [V: Home (EN)].

## Sources

- https://caramba-switcher.com/ and https://caramba-switcher.com/en/ (home, RU and EN)
- https://caramba-switcher.com/update/, https://caramba-switcher.com/en/update/
- https://caramba-switcher.com/en/blog/ and posts: `/en/blog/macos-typing-corrections/`, `/en/blog/why-double-shift/`, `/en/blog/text-replacements-macos/`, `/en/blog/small-actions-add-up/`, `/en/blog/keep-your-train-of-thought/`
- https://caramba-switcher.com/help/secure-input/
- https://caramba-switcher.com/eula/, https://caramba-switcher.com/en/eula/, https://caramba-switcher.com/mac/eula/ (macOS privacy policy at the end)
- https://caramba-switcher.com/book/ (the founder's novel; not product-related)
- https://download.caramba-switcher.com/macos (serves the Mac App Store page), `/windows/pro`, `/windows/classic` (serve `.exe` installers)
- https://apps.apple.com/us/app/caramba-switcher-pro/id1565826179, https://apps.apple.com/ru/app/id1565826179
- https://ru.wikipedia.org/wiki/Caramba_Switcher
- https://lifehacker.ru/caramba-switcher-vyshel-na-macos/ (2019-06-19)
- https://www.iguides.ru/main/other/zabudte_pro_punto_i_caramba_nashli_besplatnyy_umnyy_pereklyuchatel_raskladki_dlya_macos/ (2026-08-03)
- https://habr.com/ru/articles/1050394/
