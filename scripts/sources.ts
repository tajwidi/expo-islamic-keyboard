// Writes SOURCES.md from src/texts.ts: `npm run sources`.
import { writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { names } from '../src/names';
import { honorifics, phrases, sources, type Honorific, type Phrase } from '../src/texts';

const NOTES: Partial<Record<keyof typeof honorifics, string>> = {
  prophet: 'The first one is also the key at the start of the bar.',
  prophets: `Al-Nawawī finds this fine for others too, such as Luqmān and Maryam (${link('nawawi-656')}).`,
  companions: `Al-Nawawī writes that most scholars don’t keep this one for the Companions alone (${link('nawawi-655')}). The row is named for its most common use.`,
};

function link(id: string): string {
  const source = sources[id];
  if (!source) throw new Error(`No source is called ${id}`);
  return `[${[source.work, source.place].filter(Boolean).join(', ')}](${source.url})`;
}

function table(texts: readonly (Honorific | Phrase)[]): string {
  const rows = texts.map(({ arabic, latin, meaning, sources }) => {
    const from = [...new Set(sources.map(link))].join(' and ');
    return `| ${arabic} | ${latin} | ${meaning} | ${from} |`;
  });
  return [
    '| Arabic | How it’s said | Meaning | Source |',
    '| ---: | :--- | :--- | :--- |',
    ...rows,
  ].join('\n');
}

export const markdown = `# Sources

<!-- Written by \`npm run sources\` from src/texts.ts. Don’t edit it here. -->

Every text on the keyboard, what it means, and where it was taken from. The Arabic was copied, never typed: the honorifics from the books named here or from Unicode’s own signs, the phrases from _Ḥiṣn al-Muslim_. If you find a mistake, please [open an issue](https://github.com/tajwidi/expo-islamic-keyboard/issues/new?template=text.yml).

${Object.entries(honorifics)
  .map(([group, texts]) => {
    const note = NOTES[group as keyof typeof honorifics];
    return [`## ${names.en[group as keyof typeof honorifics]}`, note, table(texts)]
      .filter(Boolean)
      .join('\n\n');
  })
  .join('\n\n')}

## Phrases

${table(phrases)}

The numbers are those of [OpenDua](https://opendua.org), whose edition of _Ḥiṣn al-Muslim_ the phrases were taken from. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for its licence.
`;

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  writeFileSync(new URL('../SOURCES.md', import.meta.url), markdown);
}
