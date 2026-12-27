# Lexicon Data Licences & Attribution

`Lernraum`'s Swift codebase (`Sources/`, `Scripts/`, `Packaging/Info.plist`, `Docs/`) and the 130 starter scenario cards, 6 `Lektüre` graded reading passages, 24 verb lab entries, and 10 grammar chapters are original works created for this project.

The extended **Goethe A1–C2 frequency lexicon** (`Packaging/goethe_lexicon.json`, 5,500+ words) integrates open educational datasets for **personal, non-commercial study** with full upstream attribution:

1. **Goethe-Institut A1–B2 Vocabulary & Frequency Layer**
   - Packaged by [`hasharmujahid/deutsch-karten`](https://github.com/hasharmujahid/deutsch-karten) (MIT code) and [`voothi/20260716201616-german-5000`](https://github.com/voothi/20260716201616-german-5000) (MIT).
   - Underlying exam wordlists © Goethe-Institut.
2. **C1–C2 Extended Layer**
   - Derived from [`abdullahbutt/wordfeather`](https://github.com/abdullahbutt/wordfeather) via `deutsch-karten`, licensed **CC BY-NC 4.0** (non-commercial personal study).
3. **Wiktionary Plurals & IPA Pronunciation**
   - Sourced from [de.wiktionary.org](https://de.wiktionary.org/), licensed **CC BY-SA 4.0**.
4. **Corpus Frequency Ranks**
   - Derived from [`hermitdave/FrequencyWords`](https://github.com/hermitdave/FrequencyWords) (OpenSubtitles 2018), licensed **CC BY-SA 4.0**.
5. **German–Chinese Bilingual Gloss Enrichment**
   - Enriched offline using **HanDeDict** ([`zydeo/HanDeDict`](https://github.com/zydeo/HanDeDict) / `chdw.de`), licensed **CC BY-SA 2.0**.

> Note: Because the C1–C2 layer is CC BY-NC 4.0 and Wiktionary / HanDeDict fields are CC BY-SA, `Packaging/goethe_lexicon.json` is intended strictly for personal/non-commercial learning and open attribution.
