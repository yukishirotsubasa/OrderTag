// Shared UI pieces: app bar and record actions.

import { confirmDelete, sourceSheet, toast } from './dialogs';
import { h, icon, iconButton } from './dom';
import { timeRecordName } from './logic';
import { navigate, openDrawer } from './nav';
import { pickMenuImages, type PickSource } from './picker';
import { store, type OrderRecord } from './store';

export function appBar(left: Node, title: Node | string, right: Node[] = [], cls = ''): HTMLElement {
  return h('header', { class: `appbar ${cls}`.trim() }, left, h('div', { class: 'appbar-title' }, title), ...right);
}

export const menuButton = () => iconButton('menu', '選單', openDrawer);

/** Camera / gallery chooser. Picks synchronously inside the tap (user gesture). */
export function chooseSource(onPick: (source: PickSource) => void): void {
  sourceSheet(onPick, { camera: icon('camera'), library: icon('library') });
}

/** "New record" flow: choose a source, pick images, create and open the record. */
export function startNewRecord(): void {
  chooseSource((source) => {
    void (async () => {
      const images = await pickMenuImages(source);
      if (images.length === 0) return;
      const id = store.createRecord(timeRecordName(new Date()), images);
      store.open(id);
      navigate('#/');
    })();
  });
}

export async function deleteRecordWithConfirm(rec: OrderRecord): Promise<void> {
  const ok = await confirmDelete({
    title: `刪除「${rec.name}」？`,
    message: '紀錄內的圖片與圖標會一併刪除，無法復原。',
  });
  if (!ok) return;
  store.deleteRecord(rec.id);
  toast('已刪除');
}
