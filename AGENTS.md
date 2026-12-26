# For coding agents

[CONTRIBUTING.md](CONTRIBUTING.md) has the commands and the rules for texts and names. On top of that:

- Don't write Arabic yourself, and don't "correct" it, its vowels included. Every text in `src/texts.ts` is copied from the source named beside it. If one has to change, ask the person you work for to give you the book and the page.
- `SOURCES.md` and `build/` are made by `npm run sources` and `npm run build`. Don't edit them.
- Neither the type check nor `npm test` looks at the Swift code. After an edit in `ios/`, run `npm run test:ios` with a simulator booted.
- UIKit's input views can't be reloaded from inside a reload or while a field is becoming first responder. `KeyboardController.swift` asks for it in the main queue's next turn: keep it that way.
