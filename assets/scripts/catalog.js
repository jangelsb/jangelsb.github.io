const filters = document.querySelector('#apps .filters');
const buttons = [...filters.querySelectorAll('button')];
const grid = document.querySelector('#apps .grid');
const cards = [...grid.querySelectorAll('.card')];
const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)');
let selected = buttons[0];

function clearMotion() {
  grid.classList.remove('catalog-grid-resize');
  for (const card of cards) card.classList.remove('catalog-card-move', 'catalog-card-enter');
  for (const exit of grid.querySelectorAll('.catalog-card-exit')) exit.remove();
}

function animateCards(before, after, oldGrid, newGrid) {
  cards.forEach((card, index) => {
    const first = before[index];
    const last = after[index];
    if (!last && first) {
      // The visual copy can fade out after the real card leaves the layout.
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
    } else if (last && !first) {
      card.classList.add('catalog-card-enter');
    } else if (first && last && (first.left !== last.left || first.top !== last.top)) {
      card.style.setProperty('--catalog-x', `${first.left - last.left}px`);
      card.style.setProperty('--catalog-y', `${first.top - last.top}px`);
      card.classList.add('catalog-card-move');
    }
  });

  if (oldGrid.height !== newGrid.height) {
    grid.style.setProperty('--catalog-from-height', `${oldGrid.height}px`);
    grid.style.setProperty('--catalog-to-height', `${newGrid.height}px`);
    grid.classList.add('catalog-grid-resize');
  }
}

for (const button of buttons) {
  button.addEventListener('click', () => {
    if (button === selected) return;
    selected = button;

    const animate = !reducedMotion.matches;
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

grid.addEventListener('animationend', ({ target, animationName }) => {
  if (animationName === 'catalog-exit') target.remove();
  if (animationName === 'catalog-move') target.classList.remove('catalog-card-move');
  if (animationName === 'catalog-enter') target.classList.remove('catalog-card-enter');
  if (animationName === 'catalog-resize') target.classList.remove('catalog-grid-resize');
});
reducedMotion.addEventListener('change', clearMotion);
filters.hidden = false;
