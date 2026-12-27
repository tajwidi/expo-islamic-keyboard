import { requireNativeView, requireOptionalNativeModule } from 'expo';
import { useMemo } from 'react';
import { Platform, type ViewProps } from 'react-native';

import { islamicLayout } from './islamicLayout.js';
import type { KeyboardLayout } from './layout.js';

const NAME = 'ExpoIslamicKeyboard';

/** Null on Android, on the web, and in an iOS build made before this package was installed. */
const native = requireOptionalNativeModule<{ language: string | null; isAvailable: boolean }>(NAME);
const NativeKeyboard = native?.isAvailable
  ? requireNativeView<ViewProps & { field: string; layout: string }>(NAME)
  : null;

/** Whether the keyboard can show here: on iOS 17 or later, in a build that has it. Elsewhere a field has the phone's own. */
export const isIslamicKeyboardAvailable = NativeKeyboard !== null;

// Not in a test: there is no native code there, and nothing is wrong.
if (process.env.NODE_ENV === 'development' && Platform.OS === 'ios' && !native) {
  console.warn(
    "@tajwidi/expo-islamic-keyboard isn't in this build, so fields have the phone's own keyboard. Build the app again. It can't run in Expo Go."
  );
}

export interface IslamicKeyboardProps {
  /** Goes to every `TextInput` whose `inputAccessoryViewID` is the same. `'islamic-keyboard'` unless you choose another. */
  nativeID?: string;
  /** Its keys: from `islamicLayout`, or your own. Without them: the standard ones, named in the phone's language. */
  layout?: KeyboardLayout;
}

let standard: KeyboardLayout | undefined;
const standardLayout = () => (standard ??= islamicLayout(native?.language ?? 'en'));

/**
 * Puts a bar with ﷺ over the iOS keyboard, for as long as it's mounted. It shows nothing where it stands.
 *
 * ```tsx
 * <IslamicKeyboard />
 * <TextInput inputAccessoryViewID="islamic-keyboard" />
 * ```
 */
export function IslamicKeyboard({
  nativeID = 'islamic-keyboard',
  layout = standardLayout(),
}: IslamicKeyboardProps) {
  const json = useMemo(() => JSON.stringify(layout), [layout]);
  if (!NativeKeyboard) return null;
  return <NativeKeyboard field={nativeID} layout={json} style={HIDDEN} />;
}

const HIDDEN = { position: 'absolute', width: 0, height: 0 } as const;
