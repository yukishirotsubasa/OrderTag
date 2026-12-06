// Main screen: image canvas, place / move / delete modes, shortcut bar,
// image carousel (port of lib/features/main_screen/*).

import { actionSheet, askChoice, askText, confirmDelete } from '../dialogs';
import { h, icon, iconButton } from '../dom';
import { exportImages } from '../exporter';
import { haptics } from '../haptics';
import { computeShortcuts, type IconStyle } from '../logic';
import { depth, push, type Page } from '../nav';
import { pickMenuImages, type PickSource } from '../picker';
import { Stage } from '../stage';
import { store, type OrderRecord, type Placed, type RecordImage } from '../store';
import { stickerCanvas } from '../sticker';
import { appBar, chooseSource, deleteRecordWithConfirm, menuButton, startNewRecord } from '../ui';

export function mainPage(): Page {
  // ------------------------------------------------------------------ state
  let shownRecordId: number | null | undefined;
  let index = 0;
  let placingStyleId: number | null = null;
  let moving: Placed | null = null;
  let confirmingDelete = false;
  let carouselOpen = false;
  let carouselIndex = 0;

  const hasMode = () => carouselOpen || placingStyleId !== null || moving !== null || confirmingDelete;
  const clearModes = () => {
    placingStyleId = null;
    moving = null;
    confirmingDelete = false;
    carouselOpen = false;
  };

  // ------------------------------------------------------------------- DOM
  const root = h('div', { class: 'page main' });
  const appbarHost = h('div', { class: 'host' });
  const overlayHost = h('div', { class: 'overlay-host' });
  const shortcutHost = h('div', { class: 'host' });
  const keysHost = h('div', { class: 'host' });

  const stage = new Stage({
    onTapImage: (p) => onTapImage(p),
    onTapIcon: (icon) => onTapIcon(icon),
    onIconDragged: (icon, p) => {
      haptics.confirm();
      store.movePlaced(icon, p.x, p.y);
    },
  });
  const stageWrap = h('div', { class: 'stage-wrap' }, stage.el, overlayHost);
  const shell = h('div', { class: 'main-shell' }, appbarHost, stageWrap, shortcutHost, keysHost);

  // ----------------------------------------------------- history (back key)
  // Browser "back" first leaves the active mode, like Android's back key.
  let modePushed = false;
  let ignorePops = 0;
  const onPop = () => {
    if (ignorePops > 0) {
      ignorePops--;
      return;
    }
    if (modePushed) {
      modePushed = false;
      clearModes();
      render();
    }
  };
  window.addEventListener('popstate', onPop);
  function syncHistory(): void {
    if (hasMode() && !modePushed) {
      history.pushState({ mode: true, d: depth() }, '');
      modePushed = true;
    } else if (!hasMode() && modePushed) {
      modePushed = false;
      ignorePops++;
      history.back();
    }
  }

  // ---------------------------------------------------------------- helpers
  const record = (): OrderRecord | null => store.current;
  const images = (): RecordImage[] => record()?.images ?? [];
  const currentImage = (): RecordImage | null => images()[index] ?? null;
  const labelOf = (placed: Placed) => store.style(placed.styleId)?.content ?? '圖標';

  // ---------------------------------------------------------------- actions
  function onTapImage(p: { x: number; y: number }): void {
    const image = currentImage();
    if (!image) return;
    if (placingStyleId !== null) {
      haptics.confirm();
      const styleId = placingStyleId;
      placingStyleId = null;
      store.placeIcon(image, styleId, p.x, p.y);
    } else if (moving) {
      haptics.confirm();
      // One tap-move is one action: leave move mode afterwards.
      const m = moving;
      moving = null;
      confirmingDelete = false;
      store.movePlaced(m, p.x, p.y);
    }
  }

  function onTapIcon(placed: Placed): void {
    haptics.tick();
    confirmingDelete = false;
    if (moving?.id === placed.id) {
      moving = null;
    } else {
      moving = placed;
      placingStyleId = null;
    }
    render();
  }

  async function addImages(recordId: number, source: PickSource): Promise<void> {
    const oldCount = images().length;
    const picked = await pickMenuImages(source);
    if (picked.length === 0) return;
    store.addImages(recordId, picked);
    carouselOpen = false;
    index = oldCount;
    render();
  }

  function step(delta: number): void {
    const n = images().length;
    if (n === 0) return;
    if (carouselOpen) {
      scrollCarouselTo(clampIndex(carouselIndex + delta), true);
      return;
    }
    if (n > 1) {
      const next = index + delta;
      next < 0 || next >= n ? haptics.tap() : haptics.tick();
    }
    index = (index + delta + n) % n;
    moving = null;
    confirmingDelete = false;
    render();
  }
  const clampIndex = (i: number) => Math.max(0, Math.min(images().length - 1, i));

  async function onMenu(): Promise<void> {
    const rec = record();
    if (!rec) return;
    const action = await actionSheet([
      { label: '分享／下載圖片', value: 'export' as const },
      { label: '刪除紀錄', value: 'delete' as const, danger: true },
    ]);
    if (action === 'export') {
      if (rec.images.length === 0) return;
      const all =
        rec.images.length === 1
          ? false
          : await askChoice<boolean>('分享／下載', [
              ['目前這張', false],
              ['全部', true],
            ]);
      if (all === undefined) return;
      await exportImages(all ? rec.images : [rec.images[index]], stage.viewWidth, rec.name);
    } else if (action === 'delete') {
      await deleteRecordWithConfirm(rec);
    }
  }

  async function rename(): Promise<void> {
    const rec = record();
    if (!rec) return;
    const name = await askText({ title: '改名', initial: rec.name });
    if (name) store.renameRecord(rec.id, name);
  }

  // --------------------------------------------------------------- carousel
  let track: HTMLElement | null = null;

  function cards(): HTMLElement[] {
    return track ? ([...track.children] as HTMLElement[]).filter((c) => c.classList.contains('card')) : [];
  }

  function scrollCarouselTo(i: number, smooth: boolean): void {
    const card = cards()[i];
    if (!track || !card) return;
    track.scrollTo({
      left: card.offsetLeft + card.offsetWidth / 2 - track.clientWidth / 2,
      behavior: smooth ? 'smooth' : 'instant',
    });
  }

  function markCurrentCard(): void {
    cards().forEach((c, i) => c.classList.toggle('current', i === carouselIndex));
  }

  function buildCarousel(): HTMLElement {
    const rec = record()!;
    const list = rec.images;
    const t = h('div', { class: 'carousel-track' });
    track = t;
    list.forEach((img, i) => {
      let timer = 0;
      let fired = false;
      let start = { x: 0, y: 0 };
      const card = h(
        'div',
        {
          class: `card${i === carouselIndex ? ' current' : ''}`,
          onClick: () => {
            if (fired) return;
            if (i === carouselIndex) {
              index = carouselIndex;
              carouselOpen = false;
              render();
            } else {
              scrollCarouselTo(i, true);
            }
          },
          onPointerdown: (e: PointerEvent) => {
            fired = false;
            start = { x: e.clientX, y: e.clientY };
            timer = window.setTimeout(() => {
              fired = true;
              void onCarouselLongPress(i);
            }, 500);
          },
          onPointermove: (e: PointerEvent) => {
            if (Math.hypot(e.clientX - start.x, e.clientY - start.y) > 8) window.clearTimeout(timer);
          },
          onPointerup: () => window.clearTimeout(timer),
          onPointercancel: () => window.clearTimeout(timer),
          onContextmenu: (e: Event) => e.preventDefault(),
        },
        h('img', { src: img.url, alt: `第 ${i + 1} 張`, draggable: false }),
      );
      t.append(card);
    });

    let raf = 0;
    t.addEventListener('scroll', () => {
      cancelAnimationFrame(raf);
      raf = requestAnimationFrame(() => {
        const center = t.scrollLeft + t.clientWidth / 2;
        let best = carouselIndex;
        let bestDist = Infinity;
        cards().forEach((c, i) => {
          const d = Math.abs(c.offsetLeft + c.offsetWidth / 2 - center);
          if (d < bestDist) {
            bestDist = d;
            best = i;
          }
        });
        if (best !== carouselIndex) {
          carouselIndex = best;
          haptics.tick();
          markCurrentCard();
          renderKeys();
        }
      });
    });
    requestAnimationFrame(() => scrollCarouselTo(carouselIndex, false));

    return h(
      'div',
      { class: 'carousel' },
      h(
        'button',
        {
          class: 'fab-small',
          type: 'button',
          'aria-label': '新增圖片',
          title: '新增圖片',
          onClick: () => chooseSource((source) => void addImages(rec.id, source)),
        },
        icon('add'),
      ),
      t,
    );
  }

  async function onCarouselLongPress(i: number): Promise<void> {
    const rec = record();
    if (!rec) return;
    const n = rec.images.length;
    haptics.confirm();
    const action = await actionSheet([
      ...(i > 0 ? [{ label: '左移', value: 'left' as const, icon: icon('left') }] : []),
      ...(i < n - 1 ? [{ label: '右移', value: 'right' as const, icon: icon('right') }] : []),
      { label: '刪除…', value: 'delete' as const, danger: true, icon: icon('delete') },
    ]);
    if (!action) return;
    if (action === 'delete') {
      const ok = await confirmDelete({ title: '刪除這張圖片？', message: '圖片上的圖標會一併刪除，無法復原。' });
      if (!ok) return;
      store.deleteImage(rec.id, rec.images[i].id);
      carouselOpen = false;
      index = i > 0 ? i - 1 : 0;
      render();
      return;
    }
    const target = action === 'left' ? i - 1 : i + 1;
    haptics.tap();
    carouselIndex = target;
    store.moveImage(rec.id, i, target);
  }

  // ----------------------------------------------------------------- render
  function renderAppBar(rec: OrderRecord): void {
    if (moving) {
      appbarHost.replaceChildren(
        appBar(
          iconButton('close', '結束移動模式', () => {
            moving = null;
            confirmingDelete = false;
            render();
          }),
          '移動模式：點目標位置',
          [iconButton('delete', '刪除', () => {
            confirmingDelete = true;
            render();
          }, 'danger')],
          'moving',
        ),
      );
      return;
    }
    appbarHost.replaceChildren(
      appBar(
        menuButton(),
        h('button', { class: 'title-btn', type: 'button', onClick: () => void rename() }, h('span', {}, rec.name), icon('edit', 16)),
        [iconButton('more', '更多', () => void onMenu())],
      ),
    );
  }

  function renderOverlays(): void {
    const parts: Node[] = [];
    if (placingStyleId !== null && !carouselOpen) parts.push(h('div', { class: 'hint' }, '點擊畫面位置放置'));
    if (confirmingDelete && moving) {
      const m = moving;
      parts.push(
        h(
          'div',
          { class: 'delete-bar' },
          h('span', {}, `刪除「${labelOf(m)}」？`),
          h('button', { class: 'text-btn', type: 'button', onClick: () => { confirmingDelete = false; render(); } }, '取消'),
          h(
            'button',
            {
              class: 'text-btn danger',
              type: 'button',
              onClick: () => {
                const image = currentImage();
                haptics.confirm();
                moving = null;
                confirmingDelete = false;
                if (image) store.deletePlaced(image, m.id);
                else render();
              },
            },
            '刪除',
          ),
        ),
      );
    }
    if (carouselOpen) parts.push(buildCarousel());
    else track = null;
    overlayHost.replaceChildren(...parts);
  }

  function renderShortcuts(): void {
    const keep = shortcutHost.querySelector('.chips')?.scrollLeft ?? 0;
    const sc = computeShortcuts(store.styles, store.settings.recentCount);
    const chip = (s: IconStyle) =>
      h(
        'button',
        {
          class: `chip${s.id === placingStyleId ? ' selected' : ''}`,
          type: 'button',
          'aria-label': s.content,
          onClick: () => {
            haptics.tick();
            moving = null;
            confirmingDelete = false;
            placingStyleId = placingStyleId === s.id ? null : s.id;
            render();
          },
        },
        stickerCanvas(s.type, s.content, 24),
      );
    const chips = h(
      'div',
      { class: 'chips' },
      ...sc.pinned.map(chip),
      sc.pinned.length && sc.recent.length ? h('span', { class: 'vdivider' }) : null,
      ...sc.recent.map(chip),
    );
    shortcutHost.replaceChildren(
      h('div', { class: 'shortcut-bar' }, chips, iconButton('add', '新增圖標', () => push('#/icon/new'))),
    );
    chips.scrollLeft = keep;
  }

  function renderKeys(): void {
    const n = images().length;
    const shown = (carouselOpen ? carouselIndex : index) + 1;
    keysHost.replaceChildren(
      h(
        'div',
        { class: 'bottom-keys' },
        iconButton('left', '上一張', () => step(-1)),
        h(
          'button',
          {
            class: 'text-btn center-key',
            type: 'button',
            onClick: () => {
              if (carouselOpen) {
                index = carouselIndex;
                carouselOpen = false;
              } else if (n > 0) {
                placingStyleId = null;
                moving = null;
                confirmingDelete = false;
                carouselIndex = index;
                carouselOpen = true;
              }
              render();
            },
          },
          icon(carouselOpen ? 'check' : 'library', 20),
          n === 0 ? '0 / 0' : `${shown} / ${n}`,
        ),
        iconButton('right', '下一張', () => step(1)),
      ),
    );
  }

  function noRecordView(): HTMLElement {
    return h(
      'div',
      { class: 'no-record' },
      appBar(menuButton(), '點餐小幫手'),
      h(
        'div',
        { class: 'center-col' },
        h('button', { class: 'big-btn', type: 'button', onClick: () => startNewRecord() }, icon('add', 28), '新增'),
        h('p', { class: 'note' }, '網頁輕量版：點餐紀錄只保留到關閉此分頁；圖標與設定會存在這個瀏覽器。'),
      ),
    );
  }

  function emptyImagesView(rec: OrderRecord): HTMLElement {
    return h(
      'div',
      { class: 'no-images' },
      h('button', { class: 'outline-btn', type: 'button', onClick: () => void addImages(rec.id, 'camera') }, icon('camera', 20), '拍照'),
      h('button', { class: 'outline-btn', type: 'button', onClick: () => void addImages(rec.id, 'gallery') }, icon('library', 20), '相簿'),
    );
  }

  function render(): void {
    const rec = record();
    if ((rec?.id ?? null) !== shownRecordId) {
      shownRecordId = rec?.id ?? null;
      index = 0;
      clearModes();
    }
    if (!rec) {
      root.replaceChildren(noRecordView());
      syncHistory();
      return;
    }
    if (shell.parentElement !== root) root.replaceChildren(shell);
    const list = rec.images;
    if (index >= list.length) index = Math.max(0, list.length - 1);
    if (carouselIndex >= list.length) carouselIndex = Math.max(0, list.length - 1);
    // A moved/deleted icon may no longer exist.
    const image = list[index] ?? null;
    if (moving && !image?.placed.some((p) => p.id === moving!.id)) {
      moving = null;
      confirmingDelete = false;
    }

    renderAppBar(rec);
    stage.setImage(image);
    stage.setIcons(image?.placed ?? [], store.styles, store.settings, moving?.id ?? null);
    renderOverlays();
    // "No images" placeholder sits under the overlays.
    stageWrap.querySelector('.no-images')?.remove();
    if (!image) stageWrap.append(emptyImagesView(rec));
    renderShortcuts();
    renderKeys();
    syncHistory();
  }

  const unsubscribe = store.subscribe(render);
  render();

  return {
    el: root,
    destroy() {
      unsubscribe();
      window.removeEventListener('popstate', onPop);
    },
  };
}
