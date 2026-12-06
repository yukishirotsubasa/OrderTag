// Modal dialogs, bottom sheets and toasts (port of lib/widgets/dialogs.dart).

import { h } from './dom';
import { haptics } from './haptics';

interface ModalOptions {
  sheet?: boolean;
  /** Backdrop click / Esc resolve with the dismiss value. Default true. */
  dismissable?: boolean;
}

function modal<T>(
  render: (done: (v: T) => void) => (Node | null)[],
  dismissValue: T,
  { sheet = false, dismissable = true }: ModalOptions = {},
): Promise<T> {
  return new Promise((resolve) => {
    const dlg = h('dialog', { class: sheet ? 'dlg sheet' : 'dlg' });
    let settled = false;
    const done = (v: T) => {
      if (settled) return;
      settled = true;
      dlg.close();
      dlg.remove();
      resolve(v);
    };
    dlg.addEventListener('cancel', (e) => {
      e.preventDefault();
      if (dismissable) done(dismissValue);
    });
    dlg.addEventListener('click', (e) => {
      if (e.target === dlg && dismissable) done(dismissValue);
    });
    dlg.append(h('div', { class: 'dlg-body' }, ...render(done)));
    document.body.append(dlg);
    dlg.showModal();
  });
}

const btn = (label: string, onClick: () => void, cls = '') =>
  h('button', { class: `text-btn ${cls}`.trim(), type: 'button', onClick }, label);

export function confirmDelete(opts: { title: string; message?: string; confirmLabel?: string }): Promise<boolean> {
  return modal<boolean>(
    (done) => [
      h('h2', {}, opts.title),
      opts.message ? h('p', {}, opts.message) : null,
      h(
        'div',
        { class: 'dlg-actions' },
        btn('取消', () => done(false)),
        btn(opts.confirmLabel ?? '刪除', () => {
          haptics.confirm();
          done(true);
        }, 'danger'),
      ),
    ],
    false,
  );
}

export function askText(opts: { title: string; initial?: string; hint?: string }): Promise<string | null> {
  return modal<string | null>(
    (done) => {
      const input = h('input', { type: 'text', value: opts.initial ?? '', placeholder: opts.hint ?? '', class: 'field' });
      const error = h('div', { class: 'error' });
      const submit = () => {
        const text = input.value.trim();
        if (!text) {
          error.textContent = '請輸入名稱';
          return;
        }
        done(text);
      };
      input.addEventListener('input', () => (error.textContent = ''));
      input.addEventListener('keydown', (e) => {
        if (e.key === 'Enter') submit();
      });
      queueMicrotask(() => input.focus());
      return [
        h('h2', {}, opts.title),
        input,
        error,
        h('div', { class: 'dlg-actions' }, btn('取消', () => done(null)), btn('確定', submit)),
      ];
    },
    null,
  );
}

export type UnsavedChoice = 'discard' | 'save' | 'keep';

export function askUnsavedChanges(): Promise<UnsavedChoice> {
  return modal<UnsavedChoice>(
    (done) => [
      h('h2', {}, '放棄修改？'),
      h(
        'div',
        { class: 'dlg-actions' },
        btn('放棄', () => done('discard')),
        btn('儲存', () => done('save')),
        btn('繼續編輯', () => done('keep')),
      ),
    ],
    'keep',
  );
}

export function askChoice<T>(title: string, options: [label: string, value: T][]): Promise<T | undefined> {
  return modal<T | undefined>(
    (done) => [
      h('h2', {}, title),
      ...options.map(([label, value]) => h('button', { class: 'list-btn', type: 'button', onClick: () => done(value) }, label)),
    ],
    undefined,
  );
}

export interface SheetItem<T> {
  label: string;
  value: T;
  danger?: boolean;
  icon?: Node;
}

/** Bottom action sheet; resolves undefined when dismissed. */
export function actionSheet<T>(items: SheetItem<T>[], title?: string): Promise<T | undefined> {
  return modal<T | undefined>(
    (done) => [
      title ? h('h2', {}, title) : null,
      ...items.map((it) =>
        h('button', { class: `list-btn${it.danger ? ' danger' : ''}`, type: 'button', onClick: () => done(it.value) }, it.icon, it.label),
      ),
    ],
    undefined,
    { sheet: true },
  );
}

/**
 * Source chooser (camera / gallery). `onPick` is called synchronously inside
 * the click handler: browsers only open a file picker while the click's user
 * activation is still fresh.
 */
export function sourceSheet(onPick: (source: 'camera' | 'gallery') => void, icons: { camera: Node; library: Node }): void {
  void modal<void>(
    (done) => [
      h('h2', {}, '新增圖片'),
      h(
        'button',
        {
          class: 'list-btn',
          type: 'button',
          onClick: () => {
            done();
            onPick('camera');
          },
        },
        icons.camera,
        '拍照',
      ),
      h(
        'button',
        {
          class: 'list-btn',
          type: 'button',
          onClick: () => {
            done();
            onPick('gallery');
          },
        },
        icons.library,
        '相簿（可多選）',
      ),
    ],
    undefined,
    { sheet: true },
  );
}

/**
 * After a camera shot: "take another" runs `shoot` synchronously in the click
 * (fresh user activation). Resolves with its result; `undefined` = finish.
 */
export function askTakeAnother<T>(count: number, shoot: () => Promise<T>): Promise<T | undefined> {
  return modal<Promise<T> | undefined>(
    (done) => [
      h('h2', {}, `已拍 ${count} 張`),
      h(
        'div',
        { class: 'dlg-actions' },
        btn('完成', () => done(undefined)),
        btn('再拍一張', () => done(shoot()), 'filled'),
      ),
    ],
    undefined,
    { dismissable: false },
  ).then((v) => v);
}

// ------------------------------------------------------------------- toast

let toastEl: HTMLElement | null = null;
let toastTimer = 0;

export interface ToastHandle {
  close(): void;
}

export function toast(
  message: string,
  opts: { action?: { label: string; run: () => void }; duration?: number; spinner?: boolean } = {},
): ToastHandle {
  toastEl?.remove();
  window.clearTimeout(toastTimer);
  const el = h(
    'div',
    { class: 'toast', role: 'status' },
    opts.spinner ? h('span', { class: 'spinner' }) : null,
    h('span', { class: 'toast-text' }, message),
    opts.action
      ? h(
          'button',
          {
            class: 'text-btn inverse',
            type: 'button',
            onClick: () => {
              close();
              opts.action!.run();
            },
          },
          opts.action.label,
        )
      : null,
  );
  const close = () => {
    window.clearTimeout(toastTimer);
    if (toastEl === el) toastEl = null;
    el.remove();
  };
  toastEl = el;
  document.body.append(el);
  const duration = opts.duration ?? (opts.spinner ? 0 : 4000);
  if (duration > 0) toastTimer = window.setTimeout(close, duration);
  return { close };
}
