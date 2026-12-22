// Lets screens open the Add Event form owned by the floating + button
// (mounted once in App.tsx), e.g. from the Home "No upcoming events" card.
type Opener = () => void;

let opener: Opener | null = null;

export function registerOpenAddEvent(fn: Opener) {
  opener = fn;
  return () => {
    if (opener === fn) opener = null;
  };
}

export function openAddEvent() {
  opener?.();
}
