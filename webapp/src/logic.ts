// Pure rules shared by every screen. Mirrors lib/data/providers.dart and
// lib/data/image_import.dart of the Android app.

export type IconType = 'text' | 'emoji';

export interface IconStyle {
  id: number;
  type: IconType;
  /** Text / emoji content. */
  content: string;
  /** Replaces the global scale when set (0.5–2.0). */
  sizeOverride: number | null;
  pinned: boolean;
  pinOrder: number;
  hidden: boolean;
  /** epoch ms */
  lastUsedAt: number | null;
}

export interface Settings {
  globalScale: number;
  recentCount: number;
}

export const ICON_BASE_HEIGHT = 28;
export const MIN_ICON_SCALE = 0.5;
export const MAX_ICON_SCALE = 2.0;
export const DEFAULT_SETTINGS: Settings = { globalScale: 1, recentCount: 5 };

/** Effective on-screen height of a style in CSS px. */
export function iconHeightFor(style: IconStyle, settings: Settings): number {
  return ICON_BASE_HEIGHT * (style.sizeOverride ?? settings.globalScale);
}

export interface ShortcutStyles {
  pinned: IconStyle[];
  recent: IconStyle[];
}

/** Pinned (by pinOrder) and recently used (newest first, capped) styles. */
export function computeShortcuts(styles: IconStyle[], recentCount: number): ShortcutStyles {
  const visible = styles.filter((s) => !s.hidden);
  const pinned = visible.filter((s) => s.pinned).sort((a, b) => a.pinOrder - b.pinOrder);
  const recent = visible
    .filter((s) => !s.pinned && s.lastUsedAt !== null)
    .sort((a, b) => b.lastUsedAt! - a.lastUsedAt!)
    .slice(0, recentCount);
  return { pinned, recent };
}

export function isDigits(s: string): boolean {
  return /^\d+$/.test(s);
}

const two = (v: number) => String(v).padStart(2, '0');

/** `YYYY-MM-DD HH:mm` */
export function timeRecordName(t: Date): string {
  return `${t.getFullYear()}-${two(t.getMonth() + 1)}-${two(t.getDate())} ${two(t.getHours())}:${two(t.getMinutes())}`;
}

export function formatMB(bytes: number): string {
  return `${(bytes / 1024 / 1024).toFixed(1)} MB`;
}

export const clamp = (v: number, lo: number, hi: number) => Math.min(hi, Math.max(lo, v));
