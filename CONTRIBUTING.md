# Contributing

What you send in is published under the package's [MIT license](LICENSE).

## Correct a text

The texts are in [`src/texts.ts`](src/texts.ts), and [SOURCES.md](SOURCES.md) shows where each one comes from. To change one or add one:

1. Name the source: the book, its volume and page, and a link that others can open.
2. Copy the Arabic from the source. Don't type it.
3. Run `npm run sources`, which writes SOURCES.md again, and `npm test`, which compares the letters of the Arabic with how the text is said.

We take the words people write in messages and notes. We don't settle differences between schools of law or between groups here, so please keep those out of the issues.

If you don't write code, [open an issue](https://github.com/tajwidi/expo-islamic-keyboard/issues/new?template=text.yml) with the source instead.

## Correct a translation

The names on the keys are in [`src/names.ts`](src/names.ts), in 13 languages. Not every language has been read by a native speaker yet, so corrections are welcome, and so are new languages. The page names stand side by side on the bar: keep them to one short word.

## Change the code

You need a Mac with Xcode 26 and Node 22 or later.

```sh
npm install
npm run lint
npm run typecheck
npm test
```

`npm run test:ios` runs the Swift tests on real text fields in the simulator that is booted.

To try the keyboard by hand, build the example. It uses the files in `src` and `ios`, so an edit in `src` shows at once; after an edit in `ios`, build again.

```sh
cd example
npm install
npx expo run:ios
```

Swift is formatted with `xcrun swift-format format --in-place --configuration .swift-format --recursive ios test/ios`, the rest with `npm run format`.

## Release a version

For those who look after the package:

1. Write what changed in [CHANGELOG.md](CHANGELOG.md).
2. Run `npm version minor`, or `patch` when nothing was added.
3. Run `git push --follow-tags`. GitHub runs the checks again and puts the version on npm.
