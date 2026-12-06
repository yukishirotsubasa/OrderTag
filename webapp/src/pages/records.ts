// Order record list for this browser session (port of record_list_screen.dart).

import { actionSheet, askText } from '../dialogs';
import { h, iconButton } from '../dom';
import { navigate, type Page } from '../nav';
import { store } from '../store';
import { appBar, deleteRecordWithConfirm, menuButton } from '../ui';

export function recordsPage(): Page {
  const root = h('div', { class: 'page' });

  function render(): void {
    const list = store.recordsByCreated;
    const body = h('div', { class: 'scroll' });
    if (list.length === 0) {
      body.append(h('p', { class: 'empty' }, '本次還沒有點餐紀錄。紀錄只保留到關閉此分頁。'));
    }
    for (const rec of list) {
      const isCurrent = rec.id === store.currentId;
      const iconCount = rec.images.reduce((n, i) => n + i.placed.length, 0);
      const thumb = rec.images[0]
        ? h('img', { class: 'thumb', src: rec.images[0].url, alt: '' })
        : h('div', { class: 'thumb empty-thumb' });
      body.append(
        h(
          'div',
          {
            class: `row${isCurrent ? ' current' : ''}`,
            role: 'button',
            tabindex: 0,
            onClick: () => {
              store.open(rec.id);
              navigate('#/');
            },
          },
          thumb,
          h(
            'div',
            { class: 'row-text' },
            h('div', { class: 'row-title' }, rec.name),
            h('div', { class: 'row-sub' }, `${rec.images.length} 張圖・${iconCount} 個圖標${isCurrent ? '・目前開啟' : ''}`),
          ),
          iconButton('more', '更多', () => {
            // keep the row's own click from firing
          }, 'row-more'),
        ),
      );
    }
    root.replaceChildren(appBar(menuButton(), '點餐紀錄'), body);

    // Wire the ⋮ buttons after insertion (they must not trigger the row click).
    body.querySelectorAll<HTMLButtonElement>('.row-more').forEach((b, i) => {
      b.addEventListener('click', (e) => {
        e.stopPropagation();
        void rowMenu(list[i].id);
      });
    });
  }

  async function rowMenu(id: number): Promise<void> {
    const rec = store.record(id);
    if (!rec) return;
    const action = await actionSheet([
      { label: '改名', value: 'rename' as const },
      { label: '刪除…', value: 'delete' as const, danger: true },
    ]);
    if (action === 'rename') {
      const name = await askText({ title: '改名', initial: rec.name });
      if (name) store.renameRecord(id, name);
    } else if (action === 'delete') {
      await deleteRecordWithConfirm(rec);
    }
  }

  const unsubscribe = store.subscribe(render);
  render();
  return { el: root, destroy: unsubscribe };
}
