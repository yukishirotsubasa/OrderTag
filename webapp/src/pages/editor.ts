// Create / edit an icon style (port of icon_editor_screen.dart; no image icons).

import { askUnsavedChanges } from '../dialogs';
import { h, iconButton } from '../dom';
import { haptics } from '../haptics';
import { ICON_BASE_HEIGHT, MAX_ICON_SCALE, MIN_ICON_SCALE, type IconType } from '../logic';
import { navigate, nav, type Page } from '../nav';
import { store } from '../store';
import { stickerCanvas } from '../sticker';
import { appBar } from '../ui';

const EMOJIS = [
  '✅', '❤️', '⭐', '🌶️', '🧊', '🔥', '👍', '👎', '❗', '❓',
  '🍜', '🍚', '🥤', '🧋', '☕', '🍵', '🍺', '🍰', '🥗', '🍗',
  '🐟', '🦐', '🥩', '🍳', '🥟', '🍤', '🙋', '👶', '🎂', '💯',
];

const PREVIEW_BG = ['#F1EFE8', '#2C2C2A', '#A32D2D'];

interface Form {
  type: IconType;
  text: string;
  emoji: string;
  useGlobal: boolean;
  scale: number;
  pinned: boolean;
}

export function editorPage(styleId: number | null): Page {
  const original = styleId === null ? undefined : store.style(styleId);
  const returnTo = nav.previous && !nav.previous.startsWith('#/icon/') ? nav.previous : '#/icons';

  const form: Form = {
    type: original?.type ?? 'text',
    text: original?.type === 'text' ? original.content : '',
    emoji: original?.type === 'emoji' ? original.content : '',
    useGlobal: original ? original.sizeOverride === null : true,
    scale: original?.sizeOverride ?? 1,
    pinned: original?.pinned ?? false,
  };
  const content = () => (form.type === 'text' ? form.text.trim() : form.emoji);
  const snapshot = () => JSON.stringify([form.type, content(), form.useGlobal, form.useGlobal ? 0 : form.scale, form.pinned]);
  const initial = snapshot();
  const dirty = () => snapshot() !== initial;
  let error = '';

  const root = h('div', { class: 'page' });

  function save(): boolean {
    const c = content();
    if (!c) {
      error = form.type === 'text' ? '請輸入文字或數字' : '請選擇 Emoji';
      render();
      return false;
    }
    const sizeOverride = form.useGlobal ? null : form.scale;
    if (!original) {
      store.insertStyle({ type: form.type, content: c, sizeOverride, pinned: form.pinned });
    } else {
      store.updateStyle(original.id, { type: form.type, content: c, sizeOverride });
      if (original.pinned !== form.pinned) store.setPinned(original.id, form.pinned);
    }
    return true;
  }

  async function close(): Promise<void> {
    if (!dirty()) return navigate(returnTo);
    const choice = await askUnsavedChanges();
    if (choice === 'discard') navigate(returnTo);
    else if (choice === 'save' && save()) navigate(returnTo);
  }

  function previewRow(): HTMLElement {
    const c = content();
    const height = ICON_BASE_HEIGHT * (form.useGlobal ? store.settings.globalScale : form.scale);
    return h(
      'div',
      { class: 'preview-row' },
      ...PREVIEW_BG.map((bg) =>
        h('div', { class: 'preview-cell', style: `background:${bg}` }, c ? stickerCanvas(form.type, c, height) : null),
      ),
    );
  }

  function render(): void {
    const seg = (type: IconType, label: string) =>
      h(
        'button',
        {
          class: `seg${form.type === type ? ' on' : ''}`,
          type: 'button',
          onClick: () => {
            form.type = type;
            error = '';
            render();
          },
        },
        label,
      );

    const input =
      form.type === 'text'
        ? h('input', {
            class: 'field',
            type: 'text',
            placeholder: '小辣',
            'aria-label': '文字或數字',
            value: form.text,
            onInput: (e: Event) => {
              form.text = (e.target as HTMLInputElement).value;
              error = '';
              refreshPreview();
            },
          })
        : h(
            'div',
            { class: 'emoji-grid' },
            ...EMOJIS.map((e) =>
              h(
                'button',
                {
                  class: `emoji${form.emoji === e ? ' on' : ''}`,
                  type: 'button',
                  onClick: () => {
                    haptics.tick();
                    form.emoji = e;
                    error = '';
                    render();
                  },
                },
                e,
              ),
            ),
          );

    const scaleLabel = h('span', {}, `×${form.scale.toFixed(1)}`);
    const slider = h('input', {
      type: 'range',
      min: MIN_ICON_SCALE,
      max: MAX_ICON_SCALE,
      step: 0.1,
      value: form.scale,
      onInput: (e: Event) => {
        const v = Number((e.target as HTMLInputElement).value);
        if (v !== form.scale) haptics.tick();
        form.scale = v;
        scaleLabel.textContent = `×${v.toFixed(1)}`;
        refreshPreview();
      },
    });

    const body = h(
      'div',
      { class: 'scroll pad' },
      h('div', { class: 'segmented' }, seg('text', '文字/數字'), seg('emoji', 'Emoji')),
      input,
      error ? h('div', { class: 'error' }, error) : null,
      h(
        'label',
        { class: 'check-row' },
        h('span', {}, '使用全域大小'),
        h('input', {
          type: 'checkbox',
          checked: form.useGlobal,
          onChange: (e: Event) => {
            form.useGlobal = (e.target as HTMLInputElement).checked;
            render();
          },
        }),
      ),
      form.useGlobal ? null : h('div', { class: 'slider-row' }, slider, scaleLabel),
      h(
        'label',
        { class: 'check-row' },
        h('span', {}, '釘選到常用'),
        h('input', {
          type: 'checkbox',
          checked: form.pinned,
          onChange: (e: Event) => {
            form.pinned = (e.target as HTMLInputElement).checked;
          },
        }),
      ),
      h('div', { class: 'section-title flush' }, '預覽'),
      h('div', { class: 'preview-host' }, previewRow()),
    );

    root.replaceChildren(
      appBar(
        iconButton('close', '關閉', () => void close()),
        original ? '編輯圖標' : '新增圖標',
        [
          h(
            'button',
            {
              class: 'text-btn',
              type: 'button',
              onClick: () => {
                if (save()) navigate(returnTo);
              },
            },
            '完成',
          ),
        ],
      ),
      body,
    );
  }

  /** Updates only the preview so the text field keeps focus while typing. */
  function refreshPreview(): void {
    root.querySelector('.preview-host')?.replaceChildren(previewRow());
  }

  render();
  return { el: root, destroy() {} };
}
