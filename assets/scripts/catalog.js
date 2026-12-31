const filters = document.querySelector('#apps .filters');
const buttons = [...filters.querySelectorAll('button')];
const grid = document.querySelector('#apps .grid');
const cards = [...grid.querySelectorAll('.card')];
const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)');
const spring = { duration: 360, easing: 'cubic-bezier(.2, .75, .28, 1.08)' };
let selected = buttons[0];
let animations = [];

function clearMotion() {
  for (const animation of animations) animation.cancel();
  for (const exit of grid.querySelectorAll('.catalog-card-exit')) exit.remove();
  animations = [];
}

function animateCards(before, after, oldGrid, newGrid) {
  // Keep a visual copy of each leaving card while the grid closes the gap.
  cards.forEach((card, index) => {
    const first = before[index];
    const last = after[index];
    if (!last && first) {
      const exit = card.cloneNode(true);
      exit.hidden = false;
      exit.inert = true;
      exit.setAttribute('aria-hidden', 'true');
      exit.classList.add('catalog-card-exit');
      Object.assign(exit.style, {
        top: `${first.top - oldGrid.top}px`,
        left: `${first.left - oldGrid.left}px`,
        width: `${first.width}px`,
        height: `${first.height}px`,
      });
      grid.append(exit);
      const animation = exit.animate(
        [{ opacity: 1, scale: 1 }, { opacity: 0, scale: 0.96 }],
        { duration: 160, easing: 'ease-in' },
      );
      animation.onfinish = () => exit.remove();
      animations.push(animation);
    } else if (last && !first) {
      animations.push(card.animate(
        [{ opacity: 0, translate: '0 10px', scale: 0.98 }, { opacity: 1, translate: '0 0', scale: 1 }],
        spring,
      ));
    } else if (first && last && (first.left !== last.left || first.top !== last.top)) {
      animations.push(card.animate(
        [{ translate: `${first.left - last.left}px ${first.top - last.top}px` }, { translate: '0 0' }],
        spring,
      ));
    }
  });
  if (oldGrid.height !== newGrid.height) {
    animations.push(grid.animate(
      [{ height: `${oldGrid.height}px` }, { height: `${newGrid.height}px` }],
      spring,
    ));
  }
}

for (const button of buttons) {
  button.addEventListener('click', () => {
    if (button === selected) return;
    selected = button;

    const animate = grid.animate && !reducedMotion.matches;
    const before = animate ? cards.map(card => card.hidden ? null : card.getBoundingClientRect()) : null;
    const oldGrid = animate ? grid.getBoundingClientRect() : null;
    clearMotion();
    const platform = button.dataset.filter;
    for (const option of buttons) {
      option.setAttribute('aria-pressed', String(option === button));
    }
    for (const card of cards) {
      card.hidden = Boolean(platform) && !card.dataset.platforms.split('|').includes(platform);
    }

    if (animate) {
      const after = cards.map(card => card.hidden ? null : card.getBoundingClientRect());
      animateCards(before, after, oldGrid, grid.getBoundingClientRect());
    }
  });
}

window.addEventListener('resize', clearMotion);
reducedMotion.addEventListener('change', clearMotion);
filters.hidden = false;
