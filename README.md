# @tajwidi/expo-islamic-keyboard

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/tajwidi/expo-islamic-keyboard/main/assets/keyboard-dark.gif" />
    <img src="https://raw.githubusercontent.com/tajwidi/expo-islamic-keyboard/main/assets/keyboard-light.gif" width="320" alt="A note being written on an iPhone. The bar over the keyboard writes ﷺ, then its pages of honorifics, phrases and Arabic letters open." />
  </picture>
</p>

A bar over the iOS keyboard that writes ﷺ in one tap. It works on any React Native `TextInput` in an Expo app, and its keys have names in 13 languages. There is no Android version yet.

[Try it in your browser](https://tajwidi.app/open-source/islamic-keyboard).

The plus at the end of the bar swaps the letters for three pages:

| Page      | Keys                                                                                                                         |
| :-------- | :--------------------------------------------------------------------------------------------------------------------------- |
| Blessings | 19 honorifics: for Allah, for the Prophet ﷺ, for other prophets and angels, for the Companions, and for someone who has died |
| Phrases   | 10 phrases with their vowels, such as _in shāʾa llāh_ and _jazāka llāhu khayrā_                                              |
| Arabic    | The alphabet, the vowel marks and the punctuation                                                                            |

The bar also has the letters for writing Arabic words in Latin script: ā ī ū ʿ ʾ ḥ ṣ ḍ ṭ ẓ.

After a name it suggests what is said with it. Write "Musa" and the bar shows _ʿalayhi s-salām_, one tap away. After "Umar" it's _raḍiya llāhu ʿanhu_.

[SOURCES.md](SOURCES.md) lists every text with its meaning and where it was taken from, and everyone whose name the keyboard knows.

## Demo

Everything it does, in about a minute. The typing is sped up.

https://github.com/user-attachments/assets/38fcf1a1-b766-4a12-bac8-cc954e881e08

## Install

```sh
npx expo install @tajwidi/expo-islamic-keyboard
```

Then build your app again. The keyboard is native code, so it doesn't run in Expo Go. There's nothing to add to your app config. A React Native app without Expo needs [Expo modules](https://docs.expo.dev/bare/installing-expo-modules/) first. It needs Xcode 26 to build, and shows on iOS 17 or later. Your app can support older versions: there, a field keeps the phone's own keyboard.

## Use

```tsx
import { IslamicKeyboard } from '@tajwidi/expo-islamic-keyboard';
import { TextInput } from 'react-native';

export function Note() {
  return (
    <>
      <IslamicKeyboard />
      <TextInput multiline inputAccessoryViewID="islamic-keyboard" />
    </>
  );
}
```

`IslamicKeyboard` shows nothing where you put it. As long as it's mounted, every field with that `inputAccessoryViewID` has the bar, so one near the root of your app is enough.

The keys write the way typing does: `onChangeText`, `maxLength` and undo keep working. A space is added before ﷺ when there isn't one.

### Language

The keys are named in the phone's language. If your app has its own language setting, pass a layout in that language:

```tsx
import { islamicLayout, IslamicKeyboard } from '@tajwidi/expo-islamic-keyboard';

const french = islamicLayout('fr');

<IslamicKeyboard layout={french} />;
```

There are names in Arabic, Bengali, Dutch, English, French, German, Indonesian, Japanese, Malay, Persian, Spanish, Turkish and Urdu. Any other language gets the English ones.

In Arabic, Persian and Urdu the keyboard runs from right to left. In those three, and in Bengali and Japanese, the bar has five more honorifics in place of ā, ḥ and the others.

### Suggestions

The keyboard knows about 170 prophets, angels, Companions and scholars by their names in the 13 languages. When you've just written one of them, it suggests the honorific for that person, and after "Abu Bakr and Umar" the one for both. [SOURCES.md](SOURCES.md#names) says where each of them was checked. A short form after the name, as in "Musa pbuh", is replaced by the Arabic. So is a phrase in other letters, like "inshallah".

It never writes by itself, because many people are called Muhammad.

To leave the suggestions out:

```tsx
const withoutSuggestions = { ...islamicLayout('en'), suggestions: undefined };
```

### Your own keys

A layout is plain data, so you can change it before you pass it on:

```tsx
const standard = islamicLayout('en');

const withoutPhrases = {
  ...standard,
  pages: standard.pages.filter((page) => page.id !== 'phrases'),
};
```

Or keep only ﷺ:

```tsx
const onlyTheBlessing = {
  ...standard,
  bar: { ...standard.bar, keys: [] },
  pages: [],
};
```

You can also write one yourself. [`src/layout.ts`](src/layout.ts) describes its parts. Make it outside your component or with `useMemo`, so that it isn't made again on every render.

To draw the keys in your app's typeface, give its name in `fonts`:

```tsx
const layout = { ...standard, fonts: { words: 'Inter-Regular' } };
```

### Props

| Prop       | Type             | Default                                   |                                                                   |
| :--------- | :--------------- | :---------------------------------------- | :---------------------------------------------------------------- |
| `layout`   | `KeyboardLayout` | the standard one, in the phone's language | The keys                                                          |
| `nativeID` | `string`         | `'islamic-keyboard'`                      | The keyboard is for fields with this ID as `inputAccessoryViewID` |

The package also exports `LANGUAGES`, the codes of the 13 languages, and `isIslamicKeyboardAvailable`, which is false where there is no keyboard.

## Set it up with an agent

Paste this into Claude Code, Codex, Cursor or another coding agent, from your app's folder:

```text
Add the package @tajwidi/expo-islamic-keyboard to this Expo app. It puts a bar with ﷺ over the iOS keyboard.

1. Run `npx expo install @tajwidi/expo-islamic-keyboard`.
2. Put one <IslamicKeyboard /> from it near the root of the app.
3. Give inputAccessoryViewID="islamic-keyboard" to the text fields where people write sentences:
   notes, comments, messages, posts. Leave out fields for a search, an email address, a password
   or a number. Leave out fields that already have an inputAccessoryViewID, and tell me which.
4. If the app has its own language setting, pass layout={islamicLayout(language)}, made with useMemo.
5. Build the app for iOS again, because the keyboard is native code. Then check that a tap on ﷺ
   writes it in one of those fields.
```

## Where it doesn't work

- **On Android and the web**, `IslamicKeyboard` renders nothing and the field keeps its usual keyboard. The texts are still there as data, in `islamicLayout('en')`, if you want to draw your own keys.
- **In other apps**: it belongs to your app's text fields, and can't be chosen in WhatsApp or Mail. That takes a keyboard extension. If your app has one with the same keys, put its `PrimaryLanguage` into the layout as `extensionLanguage`, and the bar goes while that keyboard is open.
- **In fields that aren't a React Native `TextInput`**, such as a SwiftUI field from `@expo/ui` or an editor in a web view.
- **Together with a toolbar of your own**: iOS gives a field one accessory view, so a field with your `InputAccessoryView` can't have this bar too.

We built it with Expo SDK 58 and tried it on iOS 26.5, in the iPhone and iPad simulators. The tests of its Swift code also pass on iOS 18.5 and 26.2.

## What it writes

ﷺ is one character (U+FDFA), and that's what its key writes. Unicode has characters for most of the other honorifics too, but iOS 26 shows an empty box for nearly all of them. Their keys show the sign and write the words.

## Privacy

The keyboard doesn't store or send what people type. It looks at the words just before the caret, to know which name was written, whether ﷺ needs a space and whether ā should be a capital. There is no network code in the package.

It's a view inside your app, so nobody has to add it in Settings or allow it full access, as with a keyboard from the App Store.

## Contribute

If a text or a translation is wrong, please [tell us](https://github.com/tajwidi/expo-islamic-keyboard/issues/new?template=text.yml). [CONTRIBUTING.md](CONTRIBUTING.md) explains how to correct one yourself, how to run the example and what would help most. An Android version is at the top of that list.

Questions go into [an issue](https://github.com/tajwidi/expo-islamic-keyboard/issues) too. [SUPPORT.md](SUPPORT.md) says what to expect from us.

## Credits

This keyboard comes from [Tajwidi](https://tajwidi.app/beta?s=github), the app we are building to help people recite the Quran beautifully.

The signs are drawn in Scheherazade New by SIL Global. The phrases were taken from OpenDua by Ihsan Labs at the Human Development Fund. Both have their own licences, and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) has a line for your app's credits.

## License

[MIT](LICENSE)
