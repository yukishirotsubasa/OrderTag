// Hash routing + drawer hook, kept free of page imports to avoid cycles.

export interface Page {
  el: HTMLElement;
  destroy(): void;
}

let drawerOpener: () => void = () => {};
export const setDrawerOpener = (fn: () => void) => (drawerOpener = fn);
export const openDrawer = () => drawerOpener();

export const currentHash = () => location.hash || '#/';

/** Hash of the route we came from (used to return from the icon editor). */
export const nav = { previous: null as string | null };

export function navigate(hash: string): void {
  if (currentHash() === hash) window.dispatchEvent(new HashChangeEvent('hashchange'));
  else location.hash = hash;
}
