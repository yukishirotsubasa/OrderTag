// Zoomable menu image with icons pinned to normalised image coordinates.
// Port of lib/features/main_screen/image_canvas.dart: gestures are resolved
// from raw pointers (no per-icon recognisers). A one-finger touch that starts
// on an icon drags or taps that icon; as soon as a second finger lands the
// icon gesture is cancelled and the pinch zoom takes over. Icons keep a fixed
// on-screen size regardless of zoom.

import { clamp, iconHeightFor, type IconStyle, type Settings } from './logic';
import { measureSticker, stickerCanvas } from './sticker';
import type { Placed, RecordImage } from './store';

const MIN_HIT_SIZE = 44;
const TOUCH_SLOP = 10;
const MIN_SCALE = 1;
const MAX_SCALE = 8;

interface Pt {
  x: number;
  y: number;
}

export interface StageCallbacks {
  onTapImage(p: Pt): void;
  onTapIcon(icon: Placed): void;
  onIconDragged(icon: Placed, p: Pt): void;
}

export class Stage {
  readonly el: HTMLDivElement;
  private world: HTMLDivElement;
  private img: HTMLImageElement;
  private layer: HTMLDivElement;

  // view transform: screen = world * s + t
  private s = 1;
  private tx = 0;
  private ty = 0;
  /** Image rectangle inside the viewport (world coordinates). */
  private rect = { x: 0, y: 0, w: 0, h: 0 };

  private image: RecordImage | null = null;
  private icons: Placed[] = [];
  private styles = new Map<number, IconStyle>();
  private settings: Settings = { globalScale: 1, recentCount: 5 };
  private movingId: number | null = null;
  private iconEls = new Map<number, { el: HTMLCanvasElement; key: string }>();

  // pointer session
  private pointers = new Map<number, Pt>();
  private candidate: Placed | null = null;
  private downPos: Pt = { x: 0, y: 0 };
  private moved = false;
  private multi = false;
  private dragging: Placed | null = null;
  private dragPos: Pt = { x: 0, y: 0 };
  private dragOffset: Pt = { x: 0, y: 0 };
  private base = { s: 1, tx: 0, ty: 0, mid: { x: 0, y: 0 }, dist: 0 };

  constructor(private cb: StageCallbacks) {
    this.img = document.createElement('img');
    this.img.className = 'stage-img';
    this.img.draggable = false;
    this.world = document.createElement('div');
    this.world.className = 'stage-world';
    this.world.append(this.img);
    this.layer = document.createElement('div');
    this.layer.className = 'stage-icons';
    this.el = document.createElement('div');
    this.el.className = 'stage';
    this.el.append(this.world, this.layer);

    this.el.addEventListener('pointerdown', this.onDown);
    this.el.addEventListener('pointermove', this.onMove);
    this.el.addEventListener('pointerup', this.onUp);
    this.el.addEventListener('pointercancel', this.onCancel);
    this.el.addEventListener('wheel', this.onWheel, { passive: false });
    this.el.addEventListener('contextmenu', (e) => e.preventDefault());
    new ResizeObserver(() => this.layout()).observe(this.el);
  }

  get viewWidth(): number {
    return this.el.clientWidth;
  }

  // ------------------------------------------------------------------ public

  setImage(image: RecordImage | null): void {
    if (this.image?.id !== image?.id) {
      this.s = 1;
      this.tx = 0;
      this.ty = 0;
      this.resetSession();
      this.img.src = image?.url ?? '';
      this.img.style.visibility = image ? 'visible' : 'hidden';
    }
    this.image = image;
    this.layout();
  }

  setIcons(icons: Placed[], styles: IconStyle[], settings: Settings, movingId: number | null): void {
    this.icons = icons;
    this.styles = new Map(styles.map((s) => [s.id, s]));
    this.settings = settings;
    this.movingId = movingId;
    this.syncIconEls();
    this.positionIcons();
  }

  // ------------------------------------------------------------------ layout

  private get vw(): number {
    return this.el.clientWidth;
  }
  private get vh(): number {
    return this.el.clientHeight;
  }

  private layout(): void {
    const { vw, vh } = this;
    if (this.image && vw > 0 && vh > 0) {
      const ratio = Math.min(vw / this.image.width, vh / this.image.height);
      const w = this.image.width * ratio;
      const h = this.image.height * ratio;
      this.rect = { x: (vw - w) / 2, y: (vh - h) / 2, w, h };
    } else {
      this.rect = { x: 0, y: 0, w: 0, h: 0 };
    }
    Object.assign(this.world.style, { width: `${vw}px`, height: `${vh}px` });
    Object.assign(this.img.style, {
      left: `${this.rect.x}px`,
      top: `${this.rect.y}px`,
      width: `${this.rect.w}px`,
      height: `${this.rect.h}px`,
    });
    this.clampView();
    this.applyView();
  }

  private clampView(): void {
    this.tx = clamp(this.tx, this.vw - this.vw * this.s, 0);
    this.ty = clamp(this.ty, this.vh - this.vh * this.s, 0);
  }

  private applyView(): void {
    this.world.style.transform = `translate(${this.tx}px, ${this.ty}px) scale(${this.s})`;
    this.positionIcons();
  }

  private iconCenter(icon: Placed): Pt {
    return {
      x: (this.rect.x + icon.x * this.rect.w) * this.s + this.tx,
      y: (this.rect.y + icon.y * this.rect.h) * this.s + this.ty,
    };
  }

  private toWorld(p: Pt): Pt {
    return { x: (p.x - this.tx) / this.s, y: (p.y - this.ty) / this.s };
  }

  private normalize(world: Pt): Pt {
    return {
      x: clamp((world.x - this.rect.x) / this.rect.w, 0, 1),
      y: clamp((world.y - this.rect.y) / this.rect.h, 0, 1),
    };
  }

  // -------------------------------------------------------------------- icons

  private syncIconEls(): void {
    const seen = new Set<number>();
    for (const icon of this.icons) {
      const style = this.styles.get(icon.styleId);
      if (!style) continue;
      seen.add(icon.id);
      const height = iconHeightFor(style, this.settings);
      const selected = this.movingId === icon.id;
      const key = `${style.type}|${style.content}|${height}|${selected}`;
      const cur = this.iconEls.get(icon.id);
      if (cur?.key === key) continue;
      cur?.el.remove();
      const el = stickerCanvas(style.type, style.content, height);
      el.classList.add('placed');
      if (selected) {
        el.classList.add('selected');
        el.style.borderRadius = `${height / 2}px`;
      }
      this.layer.append(el);
      this.iconEls.set(icon.id, { el, key });
    }
    for (const [id, { el }] of this.iconEls) {
      if (!seen.has(id)) {
        el.remove();
        this.iconEls.delete(id);
      }
    }
  }

  private positionIcons(): void {
    for (const icon of this.icons) {
      const entry = this.iconEls.get(icon.id);
      if (!entry) continue;
      const c = this.dragging?.id === icon.id ? this.dragPos : this.iconCenter(icon);
      const w = parseFloat(entry.el.style.width);
      const h = parseFloat(entry.el.style.height);
      entry.el.style.transform = `translate(${c.x - w / 2}px, ${c.y - h / 2}px)`;
    }
  }

  private hitIcon(pos: Pt): Placed | null {
    let best: Placed | null = null;
    let bestDist = Infinity;
    for (const icon of this.icons) {
      const style = this.styles.get(icon.styleId);
      if (!style) continue;
      const size = measureSticker(style.type, style.content, iconHeightFor(style, this.settings));
      const c = this.iconCenter(icon);
      const hw = Math.max(size.w, MIN_HIT_SIZE) / 2;
      const hh = Math.max(size.h, MIN_HIT_SIZE) / 2;
      const dist = Math.hypot(pos.x - c.x, pos.y - c.y);
      if (Math.abs(pos.x - c.x) <= hw && Math.abs(pos.y - c.y) <= hh && dist < bestDist) {
        best = icon;
        bestDist = dist;
      }
    }
    return best;
  }

  // ----------------------------------------------------------------- pointers

  private local(e: PointerEvent): Pt {
    const r = this.el.getBoundingClientRect();
    return { x: e.clientX - r.left, y: e.clientY - r.top };
  }

  private resetSession(): void {
    this.candidate = null;
    this.dragging = null;
    this.moved = false;
    this.positionIcons();
  }

  private captureBase(): void {
    const pts = [...this.pointers.values()];
    const mid =
      pts.length === 0
        ? { x: 0, y: 0 }
        : { x: pts.reduce((a, p) => a + p.x, 0) / pts.length, y: pts.reduce((a, p) => a + p.y, 0) / pts.length };
    const dist = pts.length >= 2 ? Math.hypot(pts[0].x - pts[1].x, pts[0].y - pts[1].y) : 0;
    this.base = { s: this.s, tx: this.tx, ty: this.ty, mid, dist };
  }

  private onDown = (e: PointerEvent): void => {
    if (!this.image) return;
    const pos = this.local(e);
    this.pointers.set(e.pointerId, pos);
    try {
      this.el.setPointerCapture(e.pointerId);
    } catch {
      // Pointer already gone (or synthetic event): gestures still work without capture.
    }
    if (this.pointers.size === 1) {
      this.multi = false;
      this.moved = false;
      this.downPos = pos;
      this.candidate = this.hitIcon(pos);
    } else {
      // Second finger: hand the gesture over to pinch zoom.
      this.multi = true;
      if (this.candidate || this.dragging) this.resetSession();
    }
    this.captureBase();
  };

  private onMove = (e: PointerEvent): void => {
    if (!this.pointers.has(e.pointerId)) return;
    const pos = this.local(e);
    this.pointers.set(e.pointerId, pos);

    if (this.pointers.size >= 2) {
      const [a, b] = [...this.pointers.values()];
      const dist = Math.hypot(a.x - b.x, a.y - b.y);
      const mid = { x: (a.x + b.x) / 2, y: (a.y + b.y) / 2 };
      const ns = clamp(this.base.s * (this.base.dist > 0 ? dist / this.base.dist : 1), MIN_SCALE, MAX_SCALE);
      const wp = { x: (this.base.mid.x - this.base.tx) / this.base.s, y: (this.base.mid.y - this.base.ty) / this.base.s };
      this.s = ns;
      this.tx = mid.x - wp.x * ns;
      this.ty = mid.y - wp.y * ns;
      this.clampView();
      this.applyView();
      return;
    }

    if (!this.moved && Math.hypot(pos.x - this.downPos.x, pos.y - this.downPos.y) > TOUCH_SLOP) this.moved = true;
    if (this.candidate) {
      if (this.moved) {
        if (!this.dragging) {
          this.dragging = this.candidate;
          const c = this.iconCenter(this.candidate);
          this.dragOffset = { x: c.x - this.downPos.x, y: c.y - this.downPos.y };
        }
        this.dragPos = { x: pos.x + this.dragOffset.x, y: pos.y + this.dragOffset.y };
        this.positionIcons();
      }
    } else {
      // Pan the image (clamped to the viewport; a no-op at 1×).
      this.tx = this.base.tx + (pos.x - this.base.mid.x);
      this.ty = this.base.ty + (pos.y - this.base.mid.y);
      this.clampView();
      this.applyView();
    }
  };

  private onUp = (e: PointerEvent): void => {
    if (!this.pointers.delete(e.pointerId)) return;
    if (this.pointers.size > 0) {
      this.captureBase(); // still pinching: continue as pan with the remaining finger
      return;
    }
    const wasMulti = this.multi;
    const candidate = this.candidate;
    const wasDragging = this.dragging !== null;
    const dragPos = this.dragPos;
    const moved = this.moved;
    const pos = this.local(e);
    this.multi = false;
    this.resetSession();
    if (wasMulti) return;

    if (wasDragging && candidate) {
      this.cb.onIconDragged(candidate, this.normalize(this.toWorld(dragPos)));
    } else if (!moved) {
      if (candidate) {
        this.cb.onTapIcon(candidate);
      } else {
        const w = this.toWorld(pos);
        const r = this.rect;
        if (w.x >= r.x && w.x <= r.x + r.w && w.y >= r.y && w.y <= r.y + r.h) this.cb.onTapImage(this.normalize(w));
      }
    }
  };

  private onCancel = (e: PointerEvent): void => {
    this.pointers.delete(e.pointerId);
    if (this.pointers.size === 0) {
      this.multi = false;
      this.resetSession();
    }
  };

  private onWheel = (e: WheelEvent): void => {
    if (!this.image) return;
    e.preventDefault();
    const r = this.el.getBoundingClientRect();
    const p = { x: e.clientX - r.left, y: e.clientY - r.top };
    const k = e.ctrlKey ? 0.01 : 0.0015; // pinch gestures on trackpads arrive with ctrlKey
    const ns = clamp(this.s * Math.exp(-e.deltaY * k), MIN_SCALE, MAX_SCALE);
    const wp = this.toWorld(p);
    this.s = ns;
    this.tx = p.x - wp.x * ns;
    this.ty = p.y - wp.y * ns;
    this.clampView();
    this.applyView();
  };
}
