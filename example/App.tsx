import {
  islamicLayout,
  IslamicKeyboard,
  LANGUAGES,
  type Language,
} from '@tajwidi/expo-islamic-keyboard';
import { useMemo, useState } from 'react';
import { PlatformColor, Pressable, ScrollView, StyleSheet, Text, TextInput } from 'react-native';

const LONGEST = 280;

export default function App() {
  const [note, setNote] = useState('');
  const [language, setLanguage] = useState<Language>();
  // Without a layout of its own, the keyboard is in the phone's language.
  const layout = useMemo(() => (language ? islamicLayout(language) : undefined), [language]);

  return (
    <ScrollView
      style={styles.page}
      contentContainerStyle={styles.content}
      contentInsetAdjustmentBehavior="automatic"
      keyboardDismissMode="interactive"
      keyboardShouldPersistTaps="handled">
      <IslamicKeyboard layout={layout} />

      <TextInput
        style={[styles.field, styles.title]}
        inputAccessoryViewID="islamic-keyboard"
        placeholder="Title"
        testID="title"
      />
      <TextInput
        style={[styles.field, styles.note]}
        inputAccessoryViewID="islamic-keyboard"
        multiline
        maxLength={LONGEST}
        onChangeText={setNote}
        placeholder="Note"
        testID="note"
        value={note}
      />
      <Text style={styles.caption}>
        {note.length} of {LONGEST} characters
      </Text>

      <Text style={[styles.caption, styles.heading]}>The keyboard’s language</Text>
      <ScrollView
        style={styles.languages}
        contentContainerStyle={styles.languageRow}
        horizontal
        keyboardShouldPersistTaps="handled"
        showsHorizontalScrollIndicator={false}>
        <Chip name="Phone" isSelected={!language} onPress={() => setLanguage(undefined)} />
        {LANGUAGES.map((one) => (
          <Chip
            key={one}
            name={one}
            isSelected={one === language}
            onPress={() => setLanguage(one)}
          />
        ))}
      </ScrollView>
    </ScrollView>
  );
}

interface ChipProps {
  name: string;
  isSelected: boolean;
  onPress: () => void;
}

function Chip({ name, isSelected, onPress }: ChipProps) {
  return (
    <Pressable
      style={[styles.chip, isSelected && styles.selected]}
      accessibilityRole="button"
      accessibilityState={{ selected: isSelected }}
      onPress={onPress}>
      <Text style={[styles.chipText, isSelected && styles.selectedText]}>{name}</Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  page: { backgroundColor: PlatformColor('systemGroupedBackground') },
  content: { gap: 12, padding: 16 },
  field: {
    padding: 16,
    borderRadius: 20,
    borderCurve: 'continuous',
    backgroundColor: PlatformColor('secondarySystemGroupedBackground'),
    color: PlatformColor('label'),
    fontSize: 17,
  },
  title: { fontWeight: '600' },
  note: { minHeight: 132, paddingTop: 16 },
  caption: { marginHorizontal: 16, color: PlatformColor('secondaryLabel'), fontSize: 13 },
  heading: { marginTop: 12 },
  // From one edge of the screen to the other.
  languages: { marginHorizontal: -16 },
  languageRow: { gap: 8, paddingHorizontal: 16 },
  chip: {
    minWidth: 44,
    alignItems: 'center',
    paddingHorizontal: 14,
    paddingVertical: 12,
    borderRadius: 22,
    backgroundColor: PlatformColor('secondarySystemGroupedBackground'),
  },
  chipText: { color: PlatformColor('label'), fontSize: 15 },
  selected: { backgroundColor: PlatformColor('label') },
  selectedText: { color: PlatformColor('systemBackground') },
});
