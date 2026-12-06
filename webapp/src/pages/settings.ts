// Settings (port of settings_screen.dart). Storage shows this session's memory.

import { h } from '../dom';
import { haptics } from '../haptics';
import { formatMB, ICON_BASE_HEIGHT, MAX_ICON_SCALE, MIN_ICON_SCALE } from '../logic';
import type { Page } from '../nav';
import { store } from '../store';
import { stickerCanvas } from '../sticker';
import { appBar, menuButton } from '../ui';

const VERSION = '0.1.0（網頁原型）';

export function settingsPage(): Page {
  const root = h('div', { class: 'page' });
  let scale = store.settings.globalScale;

  const scaleText = () => `×${scale.toFixed(1)}（${Math.round(ICON_BASE_HEIGHT * scale)}px）`;
  const sizeValue = h('span', { class: 'row-trailing' }, scaleText());
  const previewHost = h('div', { class: 'settings-preview' });

  function renderPreview(): void {
    const height = ICON_BASE_HEIGHT * scale;
    previewHost.replaceChildren(stickerCanvas('text', '小辣', height), stickerCanvas('text', '2', height));
  }

  const slider = h('input', {
    type: 'range',
    min: MIN_ICON_SCALE,
    max: MAX_ICON_SCALE,
    step: 0.1,
    value: scale,
    'aria-label': '圖標預設大小',
    onInput: (e: Event) => {
      const v = Number((e.target as HTMLInputElement).value);
      if (v !== scale) haptics.tick();
      scale = v;
      sizeValue.textContent = scaleText();
      renderPreview();
    },
    // Written on release, like the Android slider's onChangeEnd.
    onChange: () => store.updateSettings({ globalScale: scale }),
  });

  const recent = h(
    'select',
    {
      class: 'select',
      'aria-label': '最近數量',
      onChange: (e: Event) => store.updateSettings({ recentCount: Number((e.target as HTMLSelectElement).value) }),
    },
    ...Array.from({ length: 8 }, (_, i) => {
      const n = i + 3;
      return h('option', { value: n, selected: n === store.settings.recentCount }, String(n));
    }),
  );

  renderPreview();
  root.append(
    appBar(menuButton(), '設定'),
    h(
      'div',
      { class: 'scroll' },
      h('div', { class: 'row static' }, h('span', { class: 'row-text' }, '圖標預設大小'), sizeValue),
      h('div', { class: 'pad-x' }, slider),
      previewHost,
      h('div', { class: 'row static' }, h('span', { class: 'row-text' }, '快捷列「最近」數量'), recent),
      h('div', { class: 'row static' }, h('span', { class: 'row-text' }, '刪除前再確認'), h('span', { class: 'row-trailing' }, '固定開啟')),
      h('hr', {}),
      h('div', { class: 'row static' }, h('span', { class: 'row-text' }, '本次佔用記憶體'), h('span', { class: 'row-trailing' }, formatMB(store.sessionBytes()))),
      h('div', { class: 'row static' }, h('span', { class: 'row-text' }, '版本'), h('span', { class: 'row-trailing' }, VERSION)),
      h('p', { class: 'note pad-x' }, '點餐紀錄、圖片與已放置的圖標只保留到關閉此分頁；圖標庫與設定存在這個瀏覽器的 localStorage。'),
    ),
  );
  return { el: root, destroy() {} };
}
