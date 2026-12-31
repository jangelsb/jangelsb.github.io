// Keep native details behavior for reduced motion and browsers without Web Animations.
const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');

for (const summary of document.querySelectorAll('.prose details > summary')) {
  const panel = summary.parentElement;
  let animation;

  function finish() {
    panel.open = !panel.classList.contains('closing');
    panel.classList.remove('moving', 'closing');
    animation.cancel();
    animation = null;
  }

  summary.addEventListener('click', event => {
    if (event.defaultPrevented || event.target.closest('a, button')) return;
    if (reducedMotion.matches || !panel.animate) return;
    event.preventDefault();

    // Reverse from the current frame, even during a quick double tap.
    if (animation) {
      panel.classList.toggle('closing');
      animation.reverse();
      return;
    }

    const closing = panel.open;
    const start = panel.getBoundingClientRect().height;
    panel.classList.add('moving');
    panel.classList.toggle('closing', closing);
    panel.open = true;

    // The summary fills the collapsed panel except for its outer border.
    const border = panel.offsetHeight - panel.clientHeight;
    const end = closing
      ? summary.getBoundingClientRect().height + border
      : panel.getBoundingClientRect().height;

    animation = panel.animate(
      { height: [start + 'px', end + 'px'] },
      { fill: "both", duration: closing ? 230 : 320, easing: 'cubic-bezier(.25, .8, .25, 1)' }
    );
    animation.onfinish = finish;
  });
}
