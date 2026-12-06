// Single entry point for vibration feedback (port of lib/widgets/haptics.dart).
// navigator.vibrate exists on Android browsers only; elsewhere every call is a no-op.

const supported = typeof navigator !== 'undefined' && 'vibrate' in navigator;
const TICK_GAP_MS = 60;
let lastMs = -1000;

function fire(pattern: number | number[]): void {
  lastMs = performance.now();
  // Browsers block vibrate() until the user has interacted with the page.
  if (supported && navigator.userActivation?.hasBeenActive !== false) navigator.vibrate(pattern);
}

export const haptics = {
  /** selection / toggle / page detent */
  tick(): void {
    if (performance.now() - lastMs < TICK_GAP_MS) return;
    fire(8);
  },
  /** small completion */
  tap(): void {
    fire(14);
  },
  /** action committed (place, move, delete) */
  confirm(): void {
    fire(24);
  },
  /** something failed */
  error(): void {
    fire([40, 40, 40]);
  },
};
