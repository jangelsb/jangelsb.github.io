const filters = document.querySelector('.filters');
const buttons = [...filters.querySelectorAll('button')];
const cards = [...document.querySelectorAll('#apps .card')];
const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)');
let selected = buttons[0];
let transition;

if (document.startViewTransition) {
  cards.forEach((card, index) => {
    card.style.viewTransitionName = `catalog-app-${index}`;
  });
}

for (const button of buttons) {
  button.addEventListener('click', () => {
    if (button === selected) return;
    selected = button;
    transition?.skipTransition();

    const update = () => {
      if (button !== selected) return;
      const platform = button.dataset.filter;
      for (const option of buttons) {
        option.setAttribute('aria-pressed', String(option === button));
      }
      for (const card of cards) {
        card.hidden = Boolean(platform) && !card.dataset.platforms.split('|').includes(platform);
      }
    };

    if (!document.startViewTransition || reducedMotion.matches) {
      update();
      return;
    }
    transition = document.startViewTransition(update);
    // Rapid filter changes can interrupt the animation before it is ready.
    transition.ready.catch(() => {});
  });
}
filters.hidden = false;
