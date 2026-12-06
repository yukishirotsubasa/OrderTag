// Sticker (icon) measuring and painting. Used by on-screen widgets and by
// export so both look identical (port of lib/widgets/sticker.dart).

import { isDigits, type IconType } from './logic';

export const STICKER_FILL = '#185FA5';
export const STICKER_OUTLINE = '#2C2C2A';
const FONT_RATIO = 0.55;
const MAX_CHARS = 6;

const TEXT_FONT = 'system-ui, -apple-system, "Segoe UI", "Noto Sans TC", "PingFang TC", "Microsoft JhengHei", sans-serif';
const EMOJI_FONT = '"Apple Color Emoji", "Segoe UI Emoji", "Noto Color Emoji", sans-serif';

const measureCtx = document.createElement('canvas').getContext('2d')!;

function fontFor(type: IconType, size: number): string {
  return type === 'emoji' ? `${size}px ${EMOJI_FONT}` : `500 ${size}px ${TEXT_FONT}`;
}

function textWidth(type: IconType, text: string, size: number): number {
  measureCtx.font = fontFor(type, size);
  return measureCtx.measureText(text).width;
}

const padH = (h: number) => h * 0.3;
const maxTextWidth = (h: number) => h * FONT_RATIO * MAX_CHARS;

export interface Size {
  w: number;
  h: number;
}

/** Size of a sticker of [height]. */
export function measureSticker(type: IconType, content: string, height: number): Size {
  if (type !== 'text') return { w: height, h: height };
  const textW = Math.min(textWidth('text', content, height * FONT_RATIO), maxTextWidth(height));
  const pad = isDigits(content) ? height * 0.2 : padH(height);
  return { w: Math.max(height, textW + 2 * pad), h: height };
}

function centeredText(
  ctx: CanvasRenderingContext2D,
  type: IconType,
  text: string,
  cx: number,
  cy: number,
  fontSize: number,
  color: string,
  maxWidth: number,
): void {
  const w = textWidth(type, text, fontSize);
  const scale = w > maxWidth ? maxWidth / w : 1;
  ctx.save();
  ctx.translate(cx, cy);
  ctx.scale(scale, scale);
  ctx.font = fontFor(type, fontSize);
  ctx.fillStyle = color;
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillText(text, 0, 0);
  ctx.restore();
}

function pill(ctx: CanvasRenderingContext2D, x: number, y: number, w: number, h: number, r: number): void {
  ctx.beginPath();
  ctx.roundRect(x, y, w, h, Math.max(0, r));
}

/** Paints a sticker of [height] centred on (cx, cy). */
export function paintSticker(
  ctx: CanvasRenderingContext2D,
  cx: number,
  cy: number,
  type: IconType,
  content: string,
  height: number,
): void {
  const { w, h } = measureSticker(type, content, height);
  const x = cx - w / 2;
  const y = cy - h / 2;
  const ring = Math.max(1.5, h * 0.07);
  const outline = Math.max(1, h * 0.035);
  const inset = outline + ring;

  pill(ctx, x, y, w, h, h / 2);
  ctx.fillStyle = STICKER_OUTLINE;
  ctx.fill();
  pill(ctx, x + outline, y + outline, w - 2 * outline, h - 2 * outline, h / 2 - outline);
  ctx.fillStyle = '#fff';
  ctx.fill();

  const iw = w - 2 * inset;
  if (type === 'text') {
    pill(ctx, x + inset, y + inset, iw, h - 2 * inset, h / 2 - inset);
    ctx.fillStyle = STICKER_FILL;
    ctx.fill();
    centeredText(ctx, 'text', content, cx, cy, h * FONT_RATIO, '#fff', maxTextWidth(h));
  } else {
    centeredText(ctx, 'emoji', content, cx, cy, h * 0.6, '#000', iw);
  }
}

/** A `<canvas>` showing the sticker, sharp on high-DPI screens. */
export function stickerCanvas(type: IconType, content: string, height: number): HTMLCanvasElement {
  const { w, h } = measureSticker(type, content, height);
  const dpr = Math.min(window.devicePixelRatio || 1, 3);
  const c = document.createElement('canvas');
  c.width = Math.ceil(w * dpr);
  c.height = Math.ceil(h * dpr);
  c.style.width = `${w}px`;
  c.style.height = `${h}px`;
  c.className = 'sticker';
  const ctx = c.getContext('2d')!;
  ctx.scale(c.width / w, c.height / h);
  paintSticker(ctx, w / 2, h / 2, type, content, height);
  return c;
}
