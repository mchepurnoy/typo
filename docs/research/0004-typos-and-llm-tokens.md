# 0004: Typos, wrong-layout text and LLMs (token cost and answer quality)

- Date: 2026-12-14
- Question: can the landing page honestly say that typos and wrong-layout gibberish cost more tokens and get worse answers from LLMs (ChatGPT, Claude, Copilot, …), so fixing them as you type matters?
- Evidence labels, as in [0001](0001-language-data-and-local-ai.md):
  - **[V]**: verified against the source linked next to it. I opened the page or paper and checked the number.
  - **[M]**: measured locally for this note (tiktoken 0.14.0, Python 3.11). The script is in the appendix.
  - **[I]**: inference or judgement by the author.
  - **[U]**: unverified or uncertain. Do not use it on the landing page.

---

## TL;DR

1. **Typos do make text longer in tokens, but only in proportion to how many words are wrong.** A misspelled word breaks into more subword pieces (`the` = 1 token, `teh` = 2; `authentication` = 1, `authetnication` = 4) [M]. Across a whole text the increase is modest and roughly linear in the typo rate:
   - Our measurement on 3,000 words of English news: **+3% tokens with 2.5% of words misspelled, +8% at 5.8%, +15–16% at 11.6%** [M].
   - An independent repo found **+3.5–3.8% at 5%, +14–15% at 15%, +31–34% at 30%** [V: mis-token].
   - Blog claims of "2–4× more tokens" are true for single words only, not for whole prompts.
2. **Russian typed in the wrong layout roughly doubles the token count on OpenAI's current tokenizer:**
   - On `o200k_base` (GPT-4o / GPT-5-class), 3,000 words of Russian news went from 5,157 to 10,746 tokens, **+108%** [M].
   - On the older `cl100k_base` (GPT-4) the increase is only **+17%**, because that tokenizer already splits Cyrillic into small pieces [M].
   - We could not measure Claude's tokenizer. Claude Opus 5 reportedly encodes Russian at about 1 character per token [V: donseo/Habr], so wrong-layout Latin may cost *no more* there. This is an open question.
3. **Typos measurably lower answer quality, but frontier models with reasoning are fairly robust to light typos:**
   - Typos in just 5% of words cut MMLU accuracy for GPT-4o mini from **82.10% to 74.85%**, for GPT-5-thinking-nano from **91.26% to 86.45%**, and for Llama 3.1 8B from **66.7% to 51.01%** [V: Suresh et al. 2026].
   - A 2026 study of realistic keyboard typos found an average drop of only **−3.0 points**. Accuracy stayed flat until about 12% of words had errors [V: HIVE].
   - In that study, turning on thinking mostly recovers the loss: −6.8 → −1.8 points for keyboard-neighbour typos on Qwen3-8B [V: HIVE].
   - Big drops reported in PromptBench and in Gan et al. come from *adversarially chosen* typos, which are worst cases.
4. **The money argument is weak for a single prompt; the quality and "wasted turn" arguments are stronger.** [I]
   - A few extra input tokens cost a tiny fraction of a cent.
   - What costs more is a model spending output and reasoning tokens to decode gibberish. In one anecdotal test (a local model, 3 phrases), a wrong-layout message used **336–2,356 tokens against 66–84** for the same message typed correctly [V: DmNep/Habr; the author also built a competing layout switcher].
   - The other cost is a worse answer that leads to a retry.
5. **Russian already costs more tokens than English**, so Russian speakers start at a disadvantage:
   - Premium relative to English on FLORES-200: **2.49× on cl100k_base** and **5.74× on GPT-2/r50k** [V: Petrov et al., NeurIPS 2023].
   - A 2026 measurement: **1.19× on o200k** and **2.96× on Claude Opus 5** [V: donseo/Habr, small corpus].
   - This is context, not a typo effect.

---

## Sources

Strength key:
- **A**: peer-reviewed, or a large systematic study.
- **B**: preprint, or a careful but small measurement.
- **C**: anecdote or blog, unreviewed.
- **D**: assertion with no method shown. Do not cite.

### Tokenization of typos and wrong-layout text

| Title | Authors / outlet | Year | URL | Key finding (exact numbers) | Strength / relevance |
|---|---|---|---|---|---|
| mis-token: "Typos: bad for accuracy (proven). Bad for your token bill? Let's find out." | autumninthecloud (GitHub) | 2026 [U: the repo shows no date] | https://github.com/autumninthecloud/mis-token | 20 prompts with QWERTY-adjacent typo injection; mean input tokens [V]. **cl100k_base:** 11.85 clean → +3.8% (5% of words), +15.1% (15%), +34.3% (30%). **o200k_base:** 11.65 → +3.5%, +13.8%, +31.5%. Author: "roughly linear in typo rate." The stated % don't exactly match ratios of the means (12.35/11.85 = +4.2%); they are probably per-prompt averages. Input tokens only. | B/C. Small and unreviewed, but the method is open and our measurement agrees. **High relevance.** |
| "Сколько реально стоит опечатка в раскладке, если считать в токенах LLM" | DmNep, Habr | Shown as "13 ноя" with no year [U]; likely 2026 | https://habr.com/ru/articles/1107666/ | Local model (named "Qwen3.8-Flash-Next"), one message, no system prompt [V]: "Умничка)" 70 tokens vs wrong-layout 2,356 tokens / 148 s, **not decoded**; "Спасибо, то что нужно!" 84 vs 440; "Погнали" 66 vs 336. The same wrong-layout message: 2,298 tokens with no context, 495 with a "we speak Russian" system prompt, 344 after one prior Russian message. The article doesn't say whether counts are input, output or total; they clearly include generated text (the model "ушла перебирать ROT13 и шифр Цезаря"). | C. n = 3, single runs, a local model. **The author develops a competing layout switcher (Зябра).** The only source that measures wrong-layout text against an LLM directly. **High relevance, weak evidence.** |
| "Human Typing Habits and Token Counts" | Pankaj Pipada (blog) | 2026-05-08 | https://pankajpipada.com/posts/2026-05-08-human-habits-tokens/ | Per-word: `template` 1 vs `tempalte` 3; `like` 1 vs `liek` 2; `assistant` 1 vs `assitant` 2 (3 on Claude). One example prompt: 13 tokens with 2 typos, 6 corrected. OpenAI tokenizer page plus a third-party Claude tokenizer [V]. | C. Illustrative only. |
| "Do typos make AI work harder? Tokenization and misspelled prompts" | Sandesh Dhungana, DEV Community | Year not shown [U] | https://dev.to/sandesh32/do-typos-make-ai-work-harder-tokenization-and-misspelled-prompts-2dpk | One sentence, GPT-4 tokenizer: 10 → 12 tokens with 2 typos [V]. Its "≈24% more attention operations" is wrong by its own numbers (12²/10² = +44%). | C. Anecdote. |
| "How Typos Inflate AI Agent Costs" | Luz Wang, Terse (vendor) | Updated 2026-07-17 | https://www.terseai.org/typos-ai-agent-cost | Claims "two to four times" more tokens per misspelled word and "10,000+ tokens" for a path-typo recovery. No tokenizer, data or method given [V that nothing is given]. | **D.** Vendor marketing. Do not cite. |
| "Typos Are No Longer Innocent: How a Misspelled Word Quietly Inflates Your AI Bill" | Medium (@himanshusin) | ? | https://medium.com/@himanshusin/typos-are-no-longer-innocent-how-a-misspelled-word-quietly-inflates-your-ai-bill-c4f5614cc3bd | Could not open (HTTP 403). A search summary says it claims "50–70%" inflation per typo and "$80K+ a year" losses with no data. | **[U], D.** Do not cite. |
| Investigating Neurons and Heads in Transformer-based LLMs for Typographical Errors | arXiv 2502.19669 | 2025 | https://arxiv.org/abs/2502.19669 | Only seen in a search snippet: `young` = 1 token, `youneg` = 2. Not opened. | [U]. The mechanism is the same as our own measurement. |

### Answer quality under typos

| Title | Authors / outlet | Year | URL | Key finding (exact numbers) | Strength / relevance |
|---|---|---|---|---|---|
| At the Edge of Understanding: Sparse Autoencoders Trace The Limits of Transformer Generalization | Suresh, Stanley, Joseph, Scimeca, Bzdok; arXiv 2606.26396 | 2026 | https://arxiv.org/abs/2606.26396 (§4.2, Fig. 2A) | One typo per affected word, on MMLU questions; averaged over 5 typo configurations [V, quoted]. **Llama 3.1 8B 66.7% → 51.01%** (5% of words). **GPT-4o mini 82.10% → 74.85%** (5%) and 68.78% (75%). **GPT-5-thinking-nano 91.26% → 86.45%** (5%). | B (preprint). Natural-looking random typos at a realistic rate. **Best single number for the landing page.** |
| Should We Type or Talk to LLM Agents? A Comprehensive Study of Voice and Keyboard Input Perturbations (HIVE) | Hu, Segura, Rostami, Thomason; arXiv 2608.03970 | 2026 | https://arxiv.org/abs/2608.03970 (Table 1, Fig. 4, Fig. 7) | Keyboard perturbations pooled over 25 model-seed cells, as geometric-mean change vs clean [V]: random-replace −5.9, keyboard-neighbour −5.0, key-swap −2.8, connected-key −2.1, repeated-key −1.4, missed-space −0.9; **average −3.0 points**. Accuracy is flat to ~12% of words, then falls. At 100% of words, GSM8K drops −30.5 / −39.7 points. Thinking on Qwen3-8B: keyboard-neighbour −6.8 → −1.8; random-replace −7.3 → no measurable change. | A/B (preprint, large). **The important counterweight:** light typos hurt modern models only a little, and reasoning compensates, presumably by spending more reasoning tokens [I; the paper does not count them]. |
| Evaluating Robustness of Large Language Models Against Multilingual Typographical Errors (MulTypo) | Zhao, Liu, Altinger, Schütze, Hedderich; arXiv 2510.09536 | 2025, ACL 2026 per the arXiv comment | https://arxiv.org/abs/2510.09536 (Table 3) | 18 open models, 12 languages **including Russian**, keyboard-layout-aware typos [V]. At a 10% typo rate the average relative drop is 3.7%–9.9% depending on model size (Gemma large −3.7%, small −9.9%; Qwen −5.7% to −8.2%). MGSM on Qwen: ~40 → ~27 at 70% noise. "Typos consistently degrade performance," most in reasoning and generation tasks. Russian on Gemma: −11.9% at 10% [U: the table was garbled in extraction]. | A/B. **Relevant because Russian is included and typos follow keyboard layouts.** Open models only. |
| Reasoning Robustness of LLMs to Adversarial Typographical Errors | Gan, Zhao, Cheng, Mao, Goyal, Kawaguchi, Kan, Shieh; EMNLP 2024, pp. 10449–10459 | 2024 | https://aclanthology.org/2024.emnlp-main.584 · https://arxiv.org/abs/2411.05345 | Mistral-7B-Instruct on GSM8K: **43.7% → 38.6% with 1 character edit, → 19.2% with 8 edits** [V]. | A. But the typos are **adversarially chosen** (a worst case), and the model is a small open one. |
| PromptRobust (first released as PromptBench): Towards Evaluating the Robustness of LLMs on Adversarial Prompts | Zhu, Wang, Zhou, … Xie; arXiv 2306.04528 | 2023 (v5 2024) | https://arxiv.org/abs/2306.04528 (Table 2) | Average performance drop rate (APDR) when the *instruction* is attacked [V]: character-level TextBugger **0.21**, DeepWordBug **0.17**; word-level 0.31 / 0.33; sentence-level 0.11–0.12. 4,788 adversarial prompts, 8 tasks, 13 datasets; models include ChatGPT and GPT-4. | A/B (widely cited technical report). **Adversarial**, mostly 2023-era models. |
| Typos that Broke the RAG's Back: Genetic Attack on RAG Pipeline by Simulating Documents in the Wild via Low-level Perturbations | Cho, Jeong, Seo, Hwang, Park; Findings of EMNLP 2024, pp. 2826–2844 | 2024 | https://aclanthology.org/2024.findings-emnlp.161 | Typos are put in **retrieved documents**, not in the user's prompt. About 20% of document tokens are perturbed, adversarially (a genetic search) [V]. End-to-end attack success 69.5–75.9%; EM falls from 100 to 53.5–81.9 on originally correct answers. | A, but **low relevance**: it is about documents and adversarial attacks, not prompts. Do not cite for "your typos". |
| How Important is 'Perfect' English for Machine Translation Prompts? | Schmidtová, Bafna, Aycock, Vico, Kamzela, Hämmerl, Zouhar; arXiv 2507.09509 | 2025 | https://arxiv.org/abs/2507.09509 | Character-level noise in prompts degrades MT more than phrasal noise. With many errors, a good prompt can do worse than a minimal clean one. Lower prompt quality mainly hurts instruction following [V, abstract]. | B. Qualitative. Supports "clean prompts get followed better". |
| Library Hallucinations in LLM-Generated Code: A Risk Analysis Grounded in Developer Queries | Twist, Harman, Yannakoudakis, Zhang; arXiv 2509.22202, EMNLP 2026 | 2025/2026 | https://arxiv.org/abs/2509.22202 | "One-character misspellings trigger hallucinations in up to 26% of tasks" across 7 LLMs [V, abstract]. The misspellings are of **library names** in coding prompts. | A/B. Narrow scope (code, names), but vivid. |
| Evaluating the Robustness of Japanese LLMs to IME-Related and Typographical Errors | Mibayashi, Ohshima; arXiv 2610.01241 | 2026 | https://arxiv.org/abs/2610.01241 (Table 2) | 11 models; 10% perturbation; average accuracy [V]: Original 0.609, Transposition 0.562, Replacement 0.542, Homophone 0.605, **IME Conversion 0.609 (no change)**, Full-Width 0.610. | B. The closest analogue to "wrong input mode", **and it found no effect**. Caveat: its IME perturbation only touches ASCII words inside Japanese text (e.g. `minecraft` → `みねｃらｆｔ`), not whole sentences typed in the wrong mode. |

### Token cost of Russian vs English (context)

| Title | Authors / outlet | Year | URL | Key finding (exact numbers) | Strength / relevance |
|---|---|---|---|---|---|
| Language Model Tokenizers Introduce Unfairness Between Languages | Petrov, La Malfa, Torr, Bibi; NeurIPS 2023 | 2023 | https://arxiv.org/abs/2305.15425 (App. C tables) | Premium = \|t(lang)\| / \|t(English)\| on 2,000 FLORES-200 parallel sentences [V, from the PDF]. **Russian: cl100k_base (GPT-3.5/4) 2.49×; GPT-2 / r50k / p50k 5.74×; LLaMA 1.64×; BLOOM 2.48×; mT5 1.27×; Qwen(-VL) 1.75×.** Up to 15× for some languages. cl100k_base "still requires two tokens to represent some Cyrillic letters". | A. Pre-dates o200k and current Claude tokenizers. |
| Do All Languages Cost the Same? Tokenization in the Era of Commercial Language Models | Ahia, Kumar, Gonen, Kasai, Mortensen, Smith, Tsvetkov; arXiv 2305.13707 | 2023 | https://arxiv.org/abs/2305.13707 | 22 languages on OpenAI's API: speakers of many languages are "overcharged" and get weaker results [V, abstract; no numbers checked]. Venue: EMNLP 2023 according to a citing page [U]. | A/B. Context only. |
| "Русский текст в Claude Opus 5 стоит в 3,9 раза дороже, чем в GPT-5.5, при одинаковой цене за токен" | donseo, Habr (code at github.com/donseo-info/ru-token-tax) | 2026 (cites prices dated 27.09.2026) | https://habr.com/ru/articles/1089148/ | Four parallel RU/EN text pairs; RU/EN token ratio for prose [V]: **o200k (GPT-5.x/6) 1.19×; cl100k (GPT-4) 2.09×; Claude Opus 5 2.96×** (Russian 1.03 chars/token vs English 3.25); Gemini 3.7 Flash 1.20×; DeepSeek 1.38×; Qwen 3 1.52×; YandexGPT 5 Lite 0.91×; GigaChat 3 0.96×. Claude was counted from API `usage` via a gateway. | B/C. Small corpus (~2,500 characters per language); the author expects ±5%. The only Claude number we have. |
| Token counting (Claude API docs) | Anthropic | 2026 | https://platform.claude.com/docs/en/build-with-claude/token-counting | "Usage and billing on these models reflect this tokenizer's counts." Claude Opus 4.7 and later use a newer tokenizer that produces "approximately 30 percent more tokens" for the same text [V]. | A (first-party). Confirms that billing and limits are per token. |

---

## Own measurement [M]

- **Setup:** tiktoken 0.14.0 with `o200k_base` (GPT-4o, GPT-5-class) and `cl100k_base` (GPT-4, GPT-3.5).
- **Wrong-layout text** is generated mechanically: each Russian character goes to the same key on the U.S. layout, using the Russian – PC (ЙЦУКЕН) layout including shifted punctuation.
- **Typos are hand-written** in the sentence pairs. In the corpus run they are injected by swapping two adjacent inner letters in a random 5/10/20% of words with 4+ letters (seed 42). The table gives the share of *all* words that actually changed.
- **Corpus:** `Tests/EngineTests/Accuracy/{en,ru}.txt` at commit `0f0c6d7`. That is 3,000 running words of 2023 Leipzig news per language, without punctuation, joined with spaces.
- **Missing:** Claude's tokenizer is not public. Counting it needs the Anthropic `count_tokens` API and a key, which this note did not use.

### Sentence pairs

| Case | o200k_base | cl100k_base |
|---|---|---|
| `Привет, как дела?` → wrong layout `Ghbdtn? rfr ltkf&` | 6 → 10 (**+67%**) | 8 → 11 (+38%) |
| RU prompt "Напиши письмо клиенту с извинениями за задержку доставки и предложи скидку десять процентов." → wrong layout `Yfgbib gbcmvj rkbtyne …` | 22 → 45 (**+105%**) | 42 → 46 (+10%) |
| RU question "Объясни, почему мой код на Swift падает при обращении к массиву по индексу." → wrong layout | 22 → 36 (**+64%**) | 31 → 38 (+23%) |
| EN prompt "Please write a short email to the client …" → 9 typo'd words (`Plese wrte a shrot emial …`) | 21 → 31 (**+48%**) | 21 → 32 (+52%) |
| EN question "Explain why my Swift code crashes …" → 6 typo'd words | 14 → 20 (+43%) | 15 → 19 (+27%) |
| RU prompt → 9 typo'd words (`Напеши писмо клиенут …`) | 22 → 30 (+36%) | 42 → 42 (+0%) |
| RU question → 3 typo'd words (`Обьясни … подает … обрашении … масиву`) | 22 → 24 (+9%) | 31 → 33 (+6%) |
| EN reference with the same meaning as the RU prompt | 19 (RU = 1.16×) | 19 (RU = 2.21×) |

The sentence pairs are deliberately dense with typos: half the words in the English prompt are wrong. They show the mechanism, not a typical rate.

### Corpus (3,000 running words of news)

| Text | o200k_base | cl100k_base |
|---|---|---|
| EN clean | 3,209 | 3,237 |
| EN, 2.5% of words misspelled | 3,311 (+3.2%) | 3,341 (+3.2%) |
| EN, 5.8% of words misspelled | 3,454 (+7.6%) | 3,499 (+8.1%) |
| EN, 11.6% of words misspelled | 3,695 (+15.1%) | 3,763 (+16.2%) |
| RU clean | 5,157 | 9,558 |
| RU, 3.0% of words misspelled | 5,296 (+2.7%) | 9,636 (+0.8%) |
| RU, 7.0% of words misspelled | 5,476 (+6.2%) | 9,756 (+2.1%) |
| RU, 13.2% of words misspelled | 5,756 (+11.6%) | 9,885 (+3.4%) |
| **RU typed in the U.S. layout (wrong layout)** | **10,746 (+108.4%)** | 11,148 (+16.6%) |

### Per-word splits

| Word | o200k_base | cl100k_base |
|---|---|---|
| `привет` | `пр·ивет` (2) | `п·р·ив·ет` (4) |
| `ghbdtn` | `gh·bd·tn` (3) | `gh·bd·tn` (3) |
| `превет` | `пр·ев·ет` (3) | `п·р·ев·ет` (4) |
| `the` / `teh` | 1 / 2 | 1 / 2 |
| `authentication` / `authetnication` | 1 / 4 | 1 / 4 |

### Reading the numbers [I]

- **Wrong layout is the big effect, and it is specific to modern tokenizers.**
  - `o200k_base` has whole-word and large-piece Cyrillic tokens. The same keystrokes read as Latin are gibberish and fragment into 2–3-letter pieces, so the count doubles.
  - `cl100k_base` already shreds Cyrillic, which is the 2.49× premium in Petrov et al. So there the wrong-layout version is only ~17% longer.
  - For Claude the direction is unknown. If Claude Opus 5 really encodes Russian at ~1 character per token (donseo), wrong-layout Latin could be *cheaper* in input tokens. Measure this before saying anything about Claude.
- **Ordinary typos add tokens roughly linearly.** In English it is about +1.3% tokens per 1% of words misspelled in our run (only 4+ letter words were touched) and about +1% in mis-token's. The two independent measurements agree on the order of magnitude. Russian on `cl100k_base` barely changes, because Cyrillic is already split near the letter level.
- **Input tokens are rarely what you pay for in chat.** The output and reasoning a model spends decoding or second-guessing the text matter more (the DmNep anecdote), as does the retry after a bad answer. Neither has a rigorous published measurement for wrong-layout Russian; this is a gap.

---

## What we can honestly claim on the landing page

Each claim is tied to a source. Keep the numbers and qualifiers as written.

1. **"A typo'd word costs the AI more tokens: `the` is one token, `teh` is two. Misspell about one word in ten and your prompt gets roughly 10–15% longer."**
   Source: own measurement [M] (3,000 words of English news: 5.8% misspelled → +8%, 11.6% → +15–16%, on both `o200k_base` and `cl100k_base`); agrees with mis-token [V] (15% of words → +14–15%).
2. **"Russian typed in the wrong layout takes about twice as many tokens for GPT-4o and newer OpenAI models: `ghbdtn` instead of `привет`."**
   Source: own measurement [M], +108% on 3,000 words with `o200k_base`. Name OpenAI or GPT; do not say "all AIs".
3. **"Typos make answers worse. In a 2026 study, typos in just 5% of words cut GPT-4o mini's score on a standard knowledge test from 82% to 75%."**
   Source: Suresh et al. 2026, arXiv 2606.26396, §4.2 [V]. Supporting: MulTypo (10% typo rate → 4–10% relative drop across 18 open models, Russian included) [V].
4. *(Optional, label it as an anecdote)* **"In one test, a model spent hundreds to thousands of tokens trying to decode a wrong-layout message, and sometimes still failed."**
   Source: DmNep, Habr [V]: 336–2,356 tokens vs 66–84. Small test, and the author makes a competing tool. Better phrased as "we've seen…" than as a statistic, or dropped.

A safe framing line [I]: *"AI reads tokens, not intentions. Clean text is shorter for the model and easier to get right."*

### Claims we must NOT make

- **No dollar figures.** No "typos cost you $X a year" and no "$80K" (the source is unverified, D). The extra input tokens in one prompt cost a tiny fraction of a cent, and most chat users pay a subscription.
- **No "2–4× more tokens per typo" applied to prompts.** That holds for single words. A whole prompt grows roughly in proportion to the share of misspelled words.
- **No "wrong layout costs more tokens on Claude / in every AI".** It is measured only for OpenAI tokenizers: +108% on o200k, only +17% on cl100k. Claude is unmeasured and may be the opposite.
- **No "typos break ChatGPT/Claude" or "AI can't understand typos".** Modern models tolerate light typos well: the HIVE average is −3 points, accuracy is flat to ~12% of words, and thinking mode recovers most of the loss. The Japanese IME study found no effect from its IME-style errors.
- **Don't present adversarial numbers as typical.** That covers Gan et al. (43.7% → 19.2%), PromptBench (APDR 0.17–0.21) and GARAG (69–76% attack success). GARAG is about typos in *retrieved documents*, not in your prompt.
- **No "studies show wrong-layout text gets worse answers".** No peer-reviewed study tests Russian typed in the wrong layout. The only evidence is one anecdotal Habr post.
- **No "typo saves you N% tokens in real use"**, and no claim about how much typo itself saves. We have not measured real users' typo rates or real prompts.
- **No "Russian costs 3× more" as a general fact.** It depends on the tokenizer: 1.19× on o200k, 2.09–2.49× on cl100k, 2.96× on Claude Opus 5 (one small measurement). If used at all, it is context, not something typo fixes.

---

## Open questions

- Count wrong-layout vs correct Russian with Anthropic's `count_tokens` (Claude Opus 5 / Sonnet 5) and with Gemini's counter. This settles whether claim 2 can name Claude or Copilot.
- Measure output and reasoning tokens, not just input, when a frontier model (with and without thinking) gets wrong-layout Russian. Repeat runs and use more phrases than DmNep's three.
- Source a real-world typo rate for typed prompts. mis-token's "1 in 8 programmer prompts" is unsourced [U].

---

## Appendix: measurement script

Saved for this research at `/private/tmp/claude-501/s/381061512292/scratchpad/count_tokens.py`, a scratch location that is not kept. A full copy follows. To re-run:

```
python3 -m venv venv && venv/bin/pip install tiktoken
venv/bin/python -I count_tokens.py
```

```python
"""Count tokens for correct vs typo'd / wrong-layout text with tiktoken.

Run: ./venv/bin/python -I count_tokens.py
The wrong-layout strings are generated mechanically from the Russian text
(ЙЦУКЕН -> US QWERTY key positions), not typed by hand.
"""
import tiktoken

RU = "ёйцукенгшщзхъфывапролджэячсмитьбю."
EN = "`qwertyuiop[]asdfghjkl;'zxcvbnm,./"
RU_UP = "ЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ,"
EN_UP = "~QWERTYUIOP{}ASDFGHJKL:\"ZXCVBNM<>?"
# Shifted digit row of Russian - PC: ! " № ; % : ? * ( )  ->  US ! @ # $ % ^ & * ( )
PUNCT = {'"': "@", "№": "#", ";": "$", ":": "^", "?": "&"}
TABLE = {**dict(zip(RU, EN)), **dict(zip(RU_UP, EN_UP)), **PUNCT}


def wrong_layout(text: str) -> str:
    """What you get typing Russian text with the U.S. layout active."""
    return "".join(TABLE.get(ch, ch) for ch in text)


PAIRS = [
    # (label, correct, noisy)
    ("RU vs wrong layout (short)", "Привет, как дела?", None),
    ("RU vs wrong layout (prompt)",
     "Напиши письмо клиенту с извинениями за задержку доставки и предложи скидку десять процентов.",
     None),
    ("RU vs wrong layout (question)",
     "Объясни, почему мой код на Swift падает при обращении к массиву по индексу.",
     None),
    ("EN vs typos (prompt)",
     "Please write a short email to the client apologizing for the delayed delivery and offer a ten percent discount.",
     "Plese wrte a shrot emial to the cleint apologizng for the delayed delivry and ofer a ten percnet discount."),
    ("EN vs typos (question)",
     "Explain why my Swift code crashes when I access an array by index.",
     "Explian why my Swfit code crashse when I acess an arary by idnex."),
    ("RU vs typos (prompt)",
     "Напиши письмо клиенту с извинениями за задержку доставки и предложи скидку десять процентов.",
     "Напеши писмо клиенут с извенениями за зодержку доставкии и придложи скитку десять процетов."),
    ("RU vs typos (question)",
     "Объясни, почему мой код на Swift падает при обращении к массиву по индексу.",
     "Обьясни, почему мой код на Swift подает при обрашении к масиву по индексу."),
    ("EN reference (same meaning as RU prompt)",
     "Write an email to the client apologizing for the delivery delay and offer a ten percent discount.",
     None),
]


def main() -> None:
    encs = {name: tiktoken.get_encoding(name) for name in ("o200k_base", "cl100k_base")}
    print(f"tiktoken {tiktoken.__version__}\n")
    header = "| Case | Text | o200k_base | cl100k_base |"
    print(header)
    print("|---|---|---|---|")
    for label, good, bad in PAIRS:
        if bad is None and label.startswith("RU vs wrong layout"):
            bad = wrong_layout(good)
        rows = [("correct", good)] + ([("noisy", bad)] if bad else [])
        counts = {}
        for kind, text in rows:
            counts[kind] = {n: len(e.encode(text)) for n, e in encs.items()}
            print(f"| {label} [{kind}] | `{text}` | {counts[kind]['o200k_base']} | {counts[kind]['cl100k_base']} |")
        if bad:
            diffs = []
            for n in encs:
                g, b = counts["correct"][n], counts["noisy"][n]
                diffs.append(f"{(b - g) / g * 100:+.0f}%")
            print(f"| {label} [delta] | | {diffs[0]} | {diffs[1]} |")
    corpus_measurement(encs)
    # Per-word view for the classic example
    for w in ["привет", "ghbdtn", "превет", "the", "teh", "authentication", "authetnication"]:
        print(w, {n: [e.decode([t]) for t in e.encode(w)] for n, e in encs.items()})


CORPUS_DIR = "/Users/mchepurnoy/projects/github/typo/Tests/EngineTests/Accuracy"


def inject_typos(words, rate, seed):
    """Swap two adjacent inner letters in `rate` of the words with >= 4 letters (seeded)."""
    import random
    rng = random.Random(seed)
    out = []
    for w in words:
        if len(w) >= 4 and rng.random() < rate:
            i = rng.randrange(1, len(w) - 2)
            w = w[:i] + w[i + 1] + w[i] + w[i + 2:]
        out.append(w)
    return out


def corpus_measurement(encs):
    """3,000 words of running 2023 news text per language (Leipzig, held out in the repo)."""
    print("\nCorpus: 3,000 running words of 2023 news (Leipzig) joined with spaces\n")
    print("| Text | words | o200k_base | cl100k_base |")
    print("|---|---|---|---|")
    texts = {}
    for code in ("en", "ru"):
        words = open(f"{CORPUS_DIR}/{code}.txt", encoding="utf-8").read().split()
        texts[f"{code} clean"] = words
        for rate in (0.05, 0.10, 0.20):
            typod = inject_typos(words, rate, 42)
            changed = sum(a != b for a, b in zip(words, typod)) / len(words)
            name = f"{code} adjacent-swap typos in {rate:.0%} of 4+ letter words ({changed:.1%} of all words changed)"
            texts[name] = typod
    texts["ru typed in U.S. layout (wrong layout)"] = [wrong_layout(w) for w in texts["ru clean"]]
    base = {}
    for name, words in texts.items():
        text = " ".join(words)
        counts = {n: len(e.encode(text)) for n, e in encs.items()}
        key = name.split()[0]
        if name.endswith("clean"):
            base[key] = counts
            tag = {n: f"{c}" for n, c in counts.items()}
        else:
            tag = {n: f"{c} ({(c - base[key][n]) / base[key][n] * 100:+.1f}%)" for n, c in counts.items()}
        print(f"| {name} | {len(words)} | {tag['o200k_base']} | {tag['cl100k_base']} |")


if __name__ == "__main__":
    main()
```
