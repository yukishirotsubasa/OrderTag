// App shell: hash router + slide-in drawer.

import { h, icon } from './dom';
import { currentHash, goTop, REFRESH_EVENT, setDrawerOpener, type Page } from './nav';
import { editorPage } from './pages/editor';
import { iconsPage } from './pages/icons';
import { mainPage } from './pages/main';
import { recordsPage } from './pages/records';
import { settingsPage } from './pages/settings';
import { startNewRecord } from './ui';

function resolve(hash: string): Page {
  if (hash === '#/records') return recordsPage();
  if (hash === '#/icons') return iconsPage();
  if (hash === '#/settings') return settingsPage();
  if (hash === '#/icon/new') return editorPage(null);
  const m = /^#\/icon\/(\d+)$/.exec(hash);
  if (m) return editorPage(Number(m[1]));
  return mainPage();
}

export function mountApp(host: HTMLElement): void {
  const shell = h('div', { class: 'shell' });
  const content = h('div', { class: 'content' });
  const scrim = h('div', { class: 'scrim', onClick: () => closeDrawer() });
  const drawer = h('nav', { class: 'drawer', 'aria-label': '主選單' });
  shell.append(content, scrim, drawer);
  host.append(shell);

  const closeDrawer = () => shell.classList.remove('drawer-open');

  function item(hash: string, iconName: string, label: string): HTMLElement {
    const active = currentHash() === hash;
    return h(
      'button',
      {
        class: `drawer-item${active ? ' active' : ''}`,
        type: 'button',
        onClick: () => {
          closeDrawer();
          goTop(hash);
        },
      },
      icon(iconName),
      label,
    );
  }

  function buildDrawer(): void {
    drawer.replaceChildren(
      h('div', { class: 'drawer-title' }, '點餐小幫手'),
      h(
        'button',
        {
          class: 'big-filled',
          type: 'button',
          onClick: () => {
            closeDrawer();
            startNewRecord();
          },
        },
        icon('add'),
        '新增',
      ),
      item('#/records', 'receipt', '點餐紀錄'),
      item('#/icons', 'interests', '圖標庫'),
      item('#/settings', 'settings', '設定'),
    );
  }

  setDrawerOpener(() => {
    buildDrawer();
    shell.classList.add('drawer-open');
  });

  let page: Page | null = null;
  let lastHash = currentHash();
  const show = (force = false) => {
    const hash = currentHash();
    if (!force && page && hash === lastHash) return;
    lastHash = hash;
    page?.destroy();
    page = resolve(hash);
    content.replaceChildren(page.el);
  };
  // hashchange covers our own push/replace and most back/forward traversals;
  // popstate covers engines that skip hashchange for pushState entries.
  window.addEventListener('hashchange', () => show());
  window.addEventListener('popstate', () => show());
  window.addEventListener(REFRESH_EVENT, () => show(true));
  show(true);
}
