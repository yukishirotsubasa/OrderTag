// Hash routing + drawer hook, kept free of page imports to avoid cycles.
//
// History model (mirrors Android's back stack):
//   depth 0  root entry ("#/" or whatever the page was opened at)
//   depth 1  one top-level destination opened from the drawer (records / icons / settings)
//   depth 2  a drill-down page (icon editor) opened from a top-level page
// Drawer navigation never stacks: it replaces the depth-1 entry. Back from any
// top-level page therefore returns to the main screen in a single step.

export interface Page {
  el: HTMLElement;
  destroy(): void;
}

let drawerOpener: () => void = () => {};
export const setDrawerOpener = (fn: () => void) => (drawerOpener = fn);
export const openDrawer = () => drawerOpener();

export const currentHash = () => location.hash || '#/';

/** Fired when the current route must be re-rendered even if the hash is unchanged. */
export const REFRESH_EVENT = 'app:refresh';

interface HistState {
  d?: number;
  mode?: boolean;
}
const state = (): HistState => (history.state as HistState | null) ?? {};

/** How many in-app entries sit above the root entry. */
export const depth = (): number => state().d ?? 0;

function write(hash: string, d: number, replace: boolean): void {
  const url = location.pathname + location.search + hash;
  if (replace) history.replaceState({ d }, '', url);
  else history.pushState({ d }, '', url);
  window.dispatchEvent(new HashChangeEvent('hashchange'));
}

/** Open a drill-down page on top of the current one (back returns to it). */
export function push(hash: string): void {
  // The main screen's transient "mode" entry is replaced, not left behind.
  write(hash, depth() + 1, state().mode === true);
}

/** Switch to a top-level destination (drawer). Never grows the history. */
export function goTop(hash: string): void {
  if (hash === currentHash()) {
    window.dispatchEvent(new Event(REFRESH_EVENT));
    return;
  }
  const d = depth();
  if (hash === '#/') {
    if (d > 0 && state().mode !== true) history.go(-d); // popstate → router re-renders
    else write('#/', 0, true);
    return;
  }
  if (d === 0) write(hash, 1, state().mode === true);
  else write(hash, d, true);
}

/** Leave a drill-down page: pop it when it was pushed in-app, otherwise go to `fallback`. */
export function back(fallback: string): void {
  if (depth() > 0) history.back();
  else write(fallback, 0, true);
}
