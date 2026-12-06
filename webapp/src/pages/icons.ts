// Icon library: pinned (reorderable), others, history (port of icon_library_screen.dart).

import { confirmDelete, toast } from '../dialogs';
import { h, icon, iconButton } from '../dom';
import { haptics } from '../haptics';
import { navigate, type Page } from '../nav';
import { enableReorder } from '../reorder';
import { store } from '../store';
import { stickerCanvas } from '../sticker';
import type { IconStyle } from '../logic';
import { appBar, menuButton } from '../ui';

export function iconsPage(): Page {
  const root = h('div', { class: 'page' });

  const scaleText = (s: IconStyle) => `×${(s.sizeOverride ?? store.settings.globalScale).toFixed(1)}`;

  async function remove(s: IconStyle, used: number): Promise<void> {
    // Used styles are only hidden (reversible), so no confirmation.
    if (used === 0) {
      const ok = await confirmDelete({ title: `刪除「${s.content}」？` });
      if (!ok) return;
    }
    const wasPinned = s.pinned;
    const result = store.removeStyle(s.id);
    if (result === 'hidden') {
      haptics.tap();
      toast(`「${s.content}」已移到歷史圖標`, {
        action: {
          label: '復原',
          run: () => {
            store.restoreStyle(s.id);
            if (wasPinned) store.setPinned(s.id, true);
          },
        },
      });
    }
  }

  function row(s: IconStyle, usage: Map<number, number>, reorderable: boolean): HTMLElement {
    return h(
      'div',
      {
        class: 'row',
        'data-id': s.id,
        onClick: () => navigate(`#/icon/${s.id}`),
      },
      reorderable
        ? h('span', { class: 'handle', 'aria-label': '拖曳排序', onClick: (e: Event) => e.stopPropagation() }, icon('drag'))
        : h('span', { class: 'handle-space' }),
      h('div', { class: 'row-text' }, stickerCanvas(s.type, s.content, 28)),
      h('span', { class: 'row-trailing' }, scaleText(s)),
      h(
        'button',
        {
          class: `icon-btn${s.pinned ? ' active' : ''}`,
          type: 'button',
          'aria-label': s.pinned ? '取消釘選' : '釘選',
          title: s.pinned ? '取消釘選' : '釘選',
          onClick: (e: Event) => {
            e.stopPropagation();
            haptics.tick();
            store.setPinned(s.id, !s.pinned);
          },
        },
        icon('pin'),
      ),
      h(
        'button',
        {
          class: 'icon-btn',
          type: 'button',
          'aria-label': '移除',
          title: '移除',
          onClick: (e: Event) => {
            e.stopPropagation();
            void remove(s, usage.get(s.id) ?? 0);
          },
        },
        icon('delete'),
      ),
    );
  }

  function historyRow(s: IconStyle, count: number): HTMLElement {
    return h(
      'div',
      { class: 'row', 'data-id': s.id },
      h('span', { class: 'handle-space' }),
      h('div', { class: 'row-text history' }, stickerCanvas(s.type, s.content, 28), h('span', { class: 'row-sub' }, `用於 ${count} 處`)),
      iconButton('restore', '還原', () => {
        haptics.tick();
        store.restoreStyle(s.id);
      }),
      iconButton('delete', '刪除', () => {
        void (async () => {
          const ok = await confirmDelete({
            title: `刪除歷史圖標「${s.content}」？`,
            message: `會一併移除所有紀錄裡的同樣式圖標（共 ${count} 處），無法復原。`,
          });
          if (ok) store.deleteStyleEverywhere(s.id);
        })();
      }, 'danger'),
    );
  }

  function render(): void {
    const usage = store.styleUsage();
    const visible = store.styles.filter((s) => !s.hidden);
    const pinned = visible.filter((s) => s.pinned).sort((a, b) => a.pinOrder - b.pinOrder);
    const others = visible.filter((s) => !s.pinned).sort((a, b) => (b.lastUsedAt ?? 0) - (a.lastUsedAt ?? 0));
    const history = store.styles.filter((s) => s.hidden);
    const keep = root.querySelector('.scroll')?.scrollTop ?? 0;

    const body = h('div', { class: 'scroll' });
    body.append(
      h(
        'button',
        { class: 'outline-btn wide', type: 'button', onClick: () => navigate('#/icon/new') },
        icon('add', 20),
        '新增圖標',
      ),
    );
    if (pinned.length) {
      const list = h('div', { class: 'reorder-list' }, ...pinned.map((s) => row(s, usage, true)));
      enableReorder(
        list,
        () => haptics.tick(),
        (ids) => {
          haptics.tap();
          store.reorderPinned(ids);
        },
      );
      body.append(h('div', { class: 'section-title' }, '常用'), list);
    }
    if (others.length) {
      body.append(h('div', { class: 'section-title' }, '其他'), ...others.map((s) => row(s, usage, false)));
    }
    if (history.length) {
      body.append(h('div', { class: 'section-title' }, '歷史圖標'), ...history.map((s) => historyRow(s, usage.get(s.id) ?? 0)));
    }
    root.replaceChildren(appBar(menuButton(), '圖標庫'), body);
    body.scrollTop = keep;
  }

  const unsubscribe = store.subscribe(render);
  render();
  return { el: root, destroy: unsubscribe };
}
