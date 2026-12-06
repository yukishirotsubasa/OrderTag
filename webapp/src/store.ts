// In-memory app state. Icon styles + settings are mirrored to localStorage;
// records, images and placed icons live only as long as the page session.
// Mirrors the rules of lib/data/database.dart (cascade delete, hidden styles).

import { DEFAULT_SETTINGS, type IconStyle, type IconType, type Settings } from './logic';

export interface Placed {
  id: number;
  styleId: number;
  /** Normalized centre on the image (0..1). */
  x: number;
  y: number;
}

export interface RecordImage {
  id: number;
  blob: Blob;
  url: string;
  width: number;
  height: number;
  placed: Placed[];
}

export interface OrderRecord {
  id: number;
  name: string;
  createdAt: number;
  lastOpenedAt: number;
  images: RecordImage[];
}

export interface NewImage {
  blob: Blob;
  width: number;
  height: number;
}

const KEY = 'ordertag.web.v1';

interface Persisted {
  styles: IconStyle[];
  settings: Settings;
  nextStyleId: number;
}

function defaultStyles(): Persisted {
  // Built-in styles go to "recent" (not pinned); ✓ is the most recent.
  const now = Date.now();
  const styles: IconStyle[] = ['✓', '1', '2', '3'].map((content, i) => ({
    id: i + 1,
    type: 'text',
    content,
    sizeOverride: null,
    pinned: false,
    pinOrder: 0,
    hidden: false,
    lastUsedAt: now - i * 1000,
  }));
  return { styles, settings: { ...DEFAULT_SETTINGS }, nextStyleId: styles.length + 1 };
}

function loadPersisted(): Persisted {
  try {
    const raw = localStorage.getItem(KEY);
    if (!raw) return defaultStyles();
    const p = JSON.parse(raw) as Persisted;
    if (!Array.isArray(p.styles) || typeof p.nextStyleId !== 'number') return defaultStyles();
    return { styles: p.styles, settings: { ...DEFAULT_SETTINGS, ...p.settings }, nextStyleId: p.nextStyleId };
  } catch {
    return defaultStyles();
  }
}

type Listener = () => void;

class Store {
  styles: IconStyle[];
  settings: Settings;
  records: OrderRecord[] = [];
  currentId: number | null = null;

  private nextStyleId: number;
  private nextRecordId = 1;
  private nextImageId = 1;
  private nextPlacedId = 1;
  private listeners = new Set<Listener>();

  constructor() {
    const p = loadPersisted();
    this.styles = p.styles;
    this.settings = p.settings;
    this.nextStyleId = p.nextStyleId;
    // No records exist at startup, so history styles have no usage left.
    this.cleanupHiddenStyles();
  }

  subscribe(fn: Listener): () => void {
    this.listeners.add(fn);
    return () => this.listeners.delete(fn);
  }

  private notify(): void {
    for (const fn of [...this.listeners]) fn();
  }

  private persist(): void {
    try {
      const p: Persisted = { styles: this.styles, settings: this.settings, nextStyleId: this.nextStyleId };
      localStorage.setItem(KEY, JSON.stringify(p));
    } catch {
      // Storage unavailable (private mode / quota): keep working in memory.
    }
  }

  // ---------------------------------------------------------------- settings

  updateSettings(patch: Partial<Settings>): void {
    this.settings = { ...this.settings, ...patch };
    this.persist();
    this.notify();
  }

  // ----------------------------------------------------------------- records

  get current(): OrderRecord | null {
    return this.records.find((r) => r.id === this.currentId) ?? null;
  }

  record(id: number): OrderRecord | undefined {
    return this.records.find((r) => r.id === id);
  }

  /** Newest first. */
  get recordsByCreated(): OrderRecord[] {
    return [...this.records].sort((a, b) => b.createdAt - a.createdAt);
  }

  private makeImage(img: NewImage): RecordImage {
    return {
      id: this.nextImageId++,
      blob: img.blob,
      url: URL.createObjectURL(img.blob),
      width: img.width,
      height: img.height,
      placed: [],
    };
  }

  createRecord(name: string, images: NewImage[]): number {
    const now = Date.now();
    const rec: OrderRecord = {
      id: this.nextRecordId++,
      name,
      createdAt: now,
      lastOpenedAt: now,
      images: images.map((i) => this.makeImage(i)),
    };
    this.records.push(rec);
    this.notify();
    return rec.id;
  }

  open(id: number | null): void {
    this.currentId = id;
    const rec = id === null ? undefined : this.record(id);
    if (rec) rec.lastOpenedAt = Date.now();
    this.notify();
  }

  renameRecord(id: number, name: string): void {
    const rec = this.record(id);
    if (rec) rec.name = name;
    this.notify();
  }

  deleteRecord(id: number): void {
    const rec = this.record(id);
    if (!rec) return;
    for (const img of rec.images) URL.revokeObjectURL(img.url);
    this.records = this.records.filter((r) => r.id !== id);
    this.cleanupHiddenStyles();
    if (this.currentId === id) {
      const latest = [...this.records].sort((a, b) => b.lastOpenedAt - a.lastOpenedAt)[0];
      this.currentId = latest?.id ?? null;
      if (latest) latest.lastOpenedAt = Date.now();
    }
    this.notify();
  }

  // ------------------------------------------------------------ record images

  addImages(recordId: number, images: NewImage[]): void {
    const rec = this.record(recordId);
    if (!rec) return;
    rec.images.push(...images.map((i) => this.makeImage(i)));
    this.notify();
  }

  /** Deletes one image together with its icons. */
  deleteImage(recordId: number, imageId: number): void {
    const rec = this.record(recordId);
    const img = rec?.images.find((i) => i.id === imageId);
    if (!rec || !img) return;
    URL.revokeObjectURL(img.url);
    rec.images = rec.images.filter((i) => i.id !== imageId);
    this.cleanupHiddenStyles();
    this.notify();
  }

  moveImage(recordId: number, from: number, to: number): void {
    const rec = this.record(recordId);
    if (!rec || to < 0 || to >= rec.images.length) return;
    const [m] = rec.images.splice(from, 1);
    rec.images.splice(to, 0, m);
    this.notify();
  }

  // ------------------------------------------------------------ placed icons

  placeIcon(image: RecordImage, styleId: number, x: number, y: number): void {
    image.placed.push({ id: this.nextPlacedId++, styleId, x, y });
    this.markStyleUsed(styleId);
  }

  movePlaced(placed: Placed, x: number, y: number): void {
    placed.x = x;
    placed.y = y;
    this.notify();
  }

  deletePlaced(image: RecordImage, placedId: number): void {
    image.placed = image.placed.filter((p) => p.id !== placedId);
    this.cleanupHiddenStyles();
    this.notify();
  }

  // ------------------------------------------------------------- icon styles

  /** styleId → number of placed icons using it (this session). */
  styleUsage(): Map<number, number> {
    const m = new Map<number, number>();
    for (const r of this.records)
      for (const i of r.images)
        for (const p of i.placed) m.set(p.styleId, (m.get(p.styleId) ?? 0) + 1);
    return m;
  }

  style(id: number): IconStyle | undefined {
    return this.styles.find((s) => s.id === id);
  }

  private changed(): void {
    this.persist();
    this.notify();
  }

  markStyleUsed(styleId: number): void {
    const s = this.style(styleId);
    if (s) s.lastUsedAt = Date.now();
    this.changed();
  }

  private nextPinOrder(): number {
    const orders = this.styles.filter((s) => s.pinned).map((s) => s.pinOrder);
    return orders.length ? Math.max(...orders) + 1 : 0;
  }

  insertStyle(v: { type: IconType; content: string; sizeOverride: number | null; pinned: boolean }): number {
    const style: IconStyle = {
      id: this.nextStyleId++,
      type: v.type,
      content: v.content,
      sizeOverride: v.sizeOverride,
      pinned: v.pinned,
      pinOrder: v.pinned ? this.nextPinOrder() : 0,
      hidden: false,
      lastUsedAt: Date.now(),
    };
    this.styles.push(style);
    this.changed();
    return style.id;
  }

  updateStyle(id: number, patch: Partial<Pick<IconStyle, 'type' | 'content' | 'sizeOverride'>>): void {
    const s = this.style(id);
    if (s) Object.assign(s, patch);
    this.changed();
  }

  setPinned(id: number, pinned: boolean): void {
    const s = this.style(id);
    if (!s) return;
    s.pinned = pinned;
    s.pinOrder = pinned ? this.nextPinOrder() : 0;
    this.changed();
  }

  reorderPinned(orderedIds: number[]): void {
    orderedIds.forEach((id, i) => {
      const s = this.style(id);
      if (s) s.pinOrder = i;
    });
    this.changed();
  }

  /** Used styles become hidden history; unused ones are deleted. */
  removeStyle(id: number): 'hidden' | 'deleted' {
    const s = this.style(id);
    if (!s) return 'deleted';
    if ((this.styleUsage().get(id) ?? 0) > 0) {
      s.hidden = true;
      s.pinned = false;
      this.changed();
      return 'hidden';
    }
    this.styles = this.styles.filter((x) => x.id !== id);
    this.changed();
    return 'deleted';
  }

  restoreStyle(id: number): void {
    const s = this.style(id);
    if (s) s.hidden = false;
    this.changed();
  }

  /** Deletes a style and every placed icon that uses it. */
  deleteStyleEverywhere(id: number): void {
    for (const r of this.records)
      for (const i of r.images) i.placed = i.placed.filter((p) => p.styleId !== id);
    this.styles = this.styles.filter((s) => s.id !== id);
    this.changed();
  }

  /** Hidden styles with no remaining usage are deleted automatically. */
  private cleanupHiddenStyles(): void {
    const usage = this.styleUsage();
    const before = this.styles.length;
    this.styles = this.styles.filter((s) => !s.hidden || (usage.get(s.id) ?? 0) > 0);
    if (this.styles.length !== before) this.persist();
  }

  // ------------------------------------------------------------------ misc

  sessionBytes(): number {
    let total = 0;
    for (const r of this.records) for (const i of r.images) total += i.blob.size;
    return total;
  }
}

export const store = new Store();
