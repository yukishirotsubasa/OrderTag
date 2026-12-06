// Composites an image with its icons at full resolution and hands the PNGs to
// the Web Share sheet or to downloads (port of lib/features/export/exporter.dart).
// "Save to gallery" does not exist on the web; download / share replaces it.

import { iconHeightFor } from './logic';
import { paintSticker } from './sticker';
import { store, type RecordImage } from './store';
import { actionSheet, toast } from './dialogs';

/**
 * Renders [image] at full resolution. `viewWidth` is the on-screen width the
 * image is shown at; icons are scaled so they look the same as on screen.
 */
export async function renderWithIcons(image: RecordImage, viewWidth: number): Promise<Blob> {
  const base = await createImageBitmap(image.blob);
  const w = base.width;
  const h = base.height;
  const factor = w / viewWidth;
  const canvas = document.createElement('canvas');
  canvas.width = w;
  canvas.height = h;
  const ctx = canvas.getContext('2d')!;
  ctx.drawImage(base, 0, 0);
  base.close();
  for (const p of image.placed) {
    const style = store.style(p.styleId);
    if (!style) continue;
    paintSticker(ctx, p.x * w, p.y * h, style.type, style.content, iconHeightFor(style, store.settings) * factor);
  }
  const blob = await new Promise<Blob | null>((r) => canvas.toBlob(r, 'image/png'));
  if (!blob) throw new Error('PNG encode failed');
  return blob;
}

const nextFrame = () => new Promise<void>((r) => setTimeout(r, 0));

function download(blobs: Blob[], baseName: string): void {
  const safe = baseName.replace(/[\\/:*?"<>|]/g, '_');
  blobs.forEach((blob, i) => {
    setTimeout(() => {
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `${safe}_${i + 1}.png`;
      document.body.append(a);
      a.click();
      a.remove();
      setTimeout(() => URL.revokeObjectURL(url), 10_000);
    }, i * 250);
  });
}

/**
 * Renders the images, then lets the user pick share / download in a second
 * tap: Web Share requires a fresh user gesture, and rendering can take longer
 * than the first tap's activation window.
 */
export async function exportImages(images: RecordImage[], viewWidth: number, baseName: string): Promise<void> {
  const progress = toast('處理中…', { spinner: true });
  const blobs: Blob[] = [];
  try {
    for (const img of images) {
      await nextFrame(); // let the spinner paint between heavy images
      blobs.push(await renderWithIcons(img, viewWidth));
    }
  } catch {
    progress.close();
    toast('合成失敗');
    return;
  }
  progress.close();

  const files = blobs.map((b, i) => new File([b], `order_${i + 1}.png`, { type: 'image/png' }));
  const canShare = typeof navigator.canShare === 'function' && navigator.canShare({ files });
  const items = [
    ...(canShare ? [{ label: '分享…', value: 'share' as const }] : []),
    { label: '下載圖片', value: 'download' as const },
  ];
  const choice = await actionSheet(items, `已產生 ${blobs.length} 張圖片`);
  if (choice === 'share') {
    try {
      await navigator.share({ files });
    } catch (e) {
      if ((e as DOMException).name !== 'AbortError') toast('無法開啟分享');
    }
  } else if (choice === 'download') {
    download(blobs, baseName);
    toast(`已下載 ${blobs.length} 張`);
  }
}
