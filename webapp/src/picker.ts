// Picking and normalising menu photos (port of lib/data/image_import.dart).
// Every result is re-encoded to an upright JPEG whose long side is ≤ 2048px,
// so the picture shows and exports identically on every browser.

import { askTakeAnother, toast } from './dialogs';
import type { NewImage } from './store';

const MAX_SIDE = 2048;
const QUALITY = 0.9;

export type PickSource = 'camera' | 'gallery';

/**
 * Opens the system file / camera picker. Must be called synchronously from a
 * user gesture. Resolves with [] when cancelled.
 */
export function pickFiles(opts: { multiple: boolean; capture: boolean }): Promise<File[]> {
  return new Promise((resolve) => {
    const input = document.createElement('input');
    input.type = 'file';
    input.accept = 'image/*';
    input.multiple = opts.multiple;
    if (opts.capture) input.setAttribute('capture', 'environment');
    input.style.display = 'none';
    document.body.append(input);
    const finish = (files: File[]) => {
      input.remove();
      resolve(files);
    };
    input.addEventListener('change', () => finish([...(input.files ?? [])]));
    input.addEventListener('cancel', () => finish([]));
    input.click();
  });
}

async function decode(file: File): Promise<ImageBitmap | HTMLImageElement> {
  try {
    return await createImageBitmap(file, { imageOrientation: 'from-image' });
  } catch {
    // Fallback: <img> decoding (also applies EXIF orientation).
    const url = URL.createObjectURL(file);
    try {
      const img = new Image();
      img.src = url;
      await img.decode();
      return img;
    } finally {
      URL.revokeObjectURL(url);
    }
  }
}

/** Scales to MAX_SIDE, bakes in EXIF orientation, encodes as JPEG. */
export async function processImage(file: File, maxSide = MAX_SIDE): Promise<NewImage> {
  const src = await decode(file);
  const sw = src instanceof ImageBitmap ? src.width : src.naturalWidth;
  const sh = src instanceof ImageBitmap ? src.height : src.naturalHeight;
  const ratio = Math.min(1, maxSide / Math.max(sw, sh));
  const width = Math.max(1, Math.round(sw * ratio));
  const height = Math.max(1, Math.round(sh * ratio));
  const canvas = document.createElement('canvas');
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext('2d')!;
  ctx.fillStyle = '#fff'; // JPEG has no alpha
  ctx.fillRect(0, 0, width, height);
  ctx.drawImage(src, 0, 0, width, height);
  if (src instanceof ImageBitmap) src.close();
  const blob = await new Promise<Blob | null>((r) => canvas.toBlob(r, 'image/jpeg', QUALITY));
  if (!blob) throw new Error('encode failed');
  return { blob, width, height };
}

/**
 * Gallery: multi-select. Camera: after every shot asks whether to take
 * another one. Empty when cancelled before any image was taken.
 * Call synchronously from a click handler.
 */
export async function pickMenuImages(source: PickSource): Promise<NewImage[]> {
  const out: NewImage[] = [];
  let failed = 0;
  const add = async (f: File) => {
    try {
      out.push(await processImage(f));
    } catch {
      failed++;
    }
  };

  if (source === 'gallery') {
    const files = await pickFiles({ multiple: true, capture: false });
    for (const f of files) await add(f);
  } else {
    const shoot = async () => (await pickFiles({ multiple: false, capture: true }))[0] ?? null;
    let shot: File | null = await shoot();
    while (shot) {
      await add(shot);
      shot = (await askTakeAnother(out.length, shoot)) ?? null;
    }
  }
  if (failed > 0) toast(`${failed} 張圖片無法讀取（格式不支援？）`);
  return out;
}
