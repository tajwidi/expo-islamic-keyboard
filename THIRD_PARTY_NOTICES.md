# Third-party notices

The code is under the [MIT License](LICENSE). Four things that come with it are not ours.

## Scheherazade New

`ios/Fonts/ScheherazadeNew-Regular.ttf` is version 4.500 of [Scheherazade New](https://software.sil.org/scheherazade/), unchanged. It draws the signs and the vowelled Arabic on the keys.

Copyright (c) 1994-2026, SIL Global (https://www.sil.org/), with Reserved Font Names "Scheherazade" and "SIL". It is under the [SIL Open Font License 1.1](ios/Fonts/OFL.txt). The licence is copied into your app with the font.

## OpenDua

The ten phrases in `src/texts.ts` were taken from this dataset:

> OpenDua dataset v0.0.5 (https://opendua.org), by Ihsan Labs at the Human Development Fund. Based on Hisn al-Muslim by Sa'id ibn Ali ibn Wahf al-Qahtani. OpenDua editorial text, dataset structure and the recitation by Muhammad Jumah are licensed CC BY 4.0. OpenDua makes no ownership claim over the underlying religious texts.

The licence is [Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/). We cut the phrases out of longer texts. OpenDua, Ihsan Labs and the Human Development Fund have not reviewed this keyboard and do not endorse it.

## HadeethEnc and QuranEnc

Which honorific goes with whom was checked against the Arabic of [HadeethEnc.com](https://hadeethenc.com) and of _al-Tafsīr al-Muyassar_ on [QuranEnc.com](https://quranenc.com). Many spellings of names in `src/people.ts` are those of their translations. Both allow free use with credit. [SOURCES.md](SOURCES.md#names) links to the pages. None of their texts are in this package, and they have not reviewed it.

## Wikidata

The other names in Arabic script, in Bengali and in Japanese in `src/people.ts` and `src/spellings.ts` were taken from [Wikidata](https://www.wikidata.org). Its data is in the public domain ([CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/)) and asks for no credit.

## For your app's credits

If your app lists its credits, this line covers the font and the phrases:

> The Islamic keyboard uses the font Scheherazade New by SIL Global (SIL Open Font License 1.1) and phrases from OpenDua v0.0.5 by Ihsan Labs at the Human Development Fund (CC BY 4.0, opendua.org).
