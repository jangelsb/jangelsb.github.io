const filters = document.querySelector('.filters');
const buttons = filters.querySelectorAll('button');
const prices = document.querySelectorAll('[data-price-for]');
const cards = document.querySelectorAll('#apps .card');

for (const button of buttons) {
  button.addEventListener('click', () => {
    const platform = button.dataset.filter;
    for (const option of buttons) {
      option.setAttribute('aria-pressed', String(option === button));
    }
    for (const price of prices) {
      price.hidden = Boolean(platform) && !price.dataset.priceFor.split('|').includes(platform);
      price.querySelector('span').hidden = Boolean(platform);
    }
    for (const card of cards) {
      card.hidden = Boolean(platform) && !card.dataset.platforms.split('|').includes(platform);
    }
  });
}
filters.hidden = false;
