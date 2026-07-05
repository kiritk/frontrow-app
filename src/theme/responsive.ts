import { Dimensions } from 'react-native';

// Captured once at module load. The app is portrait-locked (see app.json), so
// width is always the short edge and height the long edge — no rotation handling
// is needed. These mirror the per-file `Dimensions.get('window')` reads that were
// scattered across the screens, centralised so layout math has one source.
const { width, height } = Dimensions.get('window');

export const SCREEN_WIDTH = width;
export const SCREEN_HEIGHT = height;

// Design reference: iPhone 13 / 14 (390 × 844pt). All fixed paddings and hero
// heights in the onboarding/auth screens were eyeballed against a device this
// size, so we scale relative to it.
const BASE_HEIGHT = 844;

// Short phones where fixed vertical sizing overflows: iPhone SE 2/3 (667pt) and
// iPhone 12/13 mini (812pt) sit under this threshold. On these we trim the large
// hero offsets so the content above the fold doesn't get pushed off-screen.
export const IS_SMALL_DEVICE = height < 700;
export const IS_COMPACT_DEVICE = height < 820;

export const clamp = (value: number, min: number, max: number) =>
  Math.min(Math.max(value, min), max);

// Scale a vertical measurement against screen height, damped by `factor` so it
// tracks the screen without exaggerating, and clamped to a sane range. Used for
// the onboarding hero image heights and top paddings so a short screen gives up
// some empty space instead of shoving the controls into the footer.
export function vScale(size: number, factor = 0.5, min = size * 0.7, max = size * 1.15) {
  const scaled = size + ((height / BASE_HEIGHT) * size - size) * factor;
  return Math.round(clamp(scaled, min, max));
}
