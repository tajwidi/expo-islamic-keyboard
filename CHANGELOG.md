# Changelog

## 0.2.0 (2026-12-27)

- After a name, or a phrase in other letters, the keyboard suggests what goes with it: ﷺ after "Muhammad", the Arabic for "inshallah". After two names together it suggests the form for both. It knows about 170 people in 13 languages (`suggestions`), and `SOURCES.md` says where each was checked
- For an app that has these keys in a keyboard extension too: the bar goes while that keyboard is open (`extensionLanguage`)
- A key can take more than one column of its row (`span`)
- ʿ and ʾ are larger on their keys, so they can be told apart
- `build/islamicLayout.js` can be read in Node, for a script or a config plugin
- The pages leave the memory when their field does. iOS 26 keeps the view they stood in

## 0.1.0 (2026-12-26)

The first version, for iOS 17 and later.

- ﷺ in one tap, from a bar over the keyboard
- Pages with 19 honorifics, 10 phrases, and the Arabic letters and vowel marks
- The letters for Arabic words in Latin script: ā ī ū ʿ ʾ ḥ ṣ ḍ ṭ ẓ
- Names for the keys in 13 languages
