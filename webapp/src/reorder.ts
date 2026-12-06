// Touch-friendly drag-to-reorder for a vertical list of equally tall rows.
// HTML5 drag-and-drop does not work with touch, so this uses pointer events.
// Rows need `data-id`; the drag starts from an element with class `.handle`.

export function enableReorder(
  list: HTMLElement,
  onStart: () => void,
  onReorder: (orderedIds: number[]) => void,
): void {
  list.addEventListener('pointerdown', (down) => {
    const handle = (down.target as HTMLElement).closest('.handle');
    const row = handle?.closest<HTMLElement>('[data-id]');
    if (!handle || !row || !list.contains(row)) return;
    down.preventDefault();

    const rows = [...list.querySelectorAll<HTMLElement>(':scope > [data-id]')];
    const from = rows.indexOf(row);
    const rowH = row.offsetHeight;
    const startY = down.clientY;
    let to = from;
    handle.setPointerCapture(down.pointerId);
    row.classList.add('dragging');
    onStart();

    const move = (e: PointerEvent) => {
      const dy = Math.max(-from * rowH, Math.min((rows.length - 1 - from) * rowH, e.clientY - startY));
      row.style.transform = `translateY(${dy}px)`;
      to = Math.max(0, Math.min(rows.length - 1, from + Math.round(dy / rowH)));
      rows.forEach((r, i) => {
        if (r === row) return;
        let shift = 0;
        if (from < to && i > from && i <= to) shift = -rowH;
        if (from > to && i < from && i >= to) shift = rowH;
        r.style.transform = shift ? `translateY(${shift}px)` : '';
      });
    };
    const end = (e: PointerEvent) => {
      handle.removeEventListener('pointermove', move as EventListener);
      handle.removeEventListener('pointerup', end as EventListener);
      handle.removeEventListener('pointercancel', end as EventListener);
      handle.releasePointerCapture(e.pointerId);
      rows.forEach((r) => (r.style.transform = ''));
      row.classList.remove('dragging');
      if (to !== from) {
        const ids = rows.map((r) => Number(r.dataset.id));
        const [m] = ids.splice(from, 1);
        ids.splice(to, 0, m);
        onReorder(ids);
      }
    };
    handle.addEventListener('pointermove', move as EventListener);
    handle.addEventListener('pointerup', end as EventListener);
    handle.addEventListener('pointercancel', end as EventListener);
  });
}
