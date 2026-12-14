// Style preview: turns on one of the theme stylesheets and shows a switcher to compare them.
// Choose with ?theme=apple|cyber|mono, or the switcher; the choice is kept in localStorage.
// Loaded in <head> without defer, so the theme applies before the first paint.

(() => {
  const themes = [
    ['', 'Current'],
    ['apple', 'Apple glass'],
    ['cyber', 'Cyberpunk'],
    ['mono', 'Mono'],
  ];
  const base = document.currentScript.src.replace(/preview\.js.*$/, '');
  const param = new URLSearchParams(location.search).get('theme');
  let current = param ?? localStorage.getItem('typo-theme') ?? '';
  if (!themes.some(([id]) => id === current)) current = '';

  const links = {};
  for (const [id] of themes.slice(1)) {
    const link = document.createElement('link');
    link.rel = 'stylesheet';
    link.href = `${base}${id}.css`;
    link.disabled = id !== current;
    document.head.appendChild(link);
    links[id] = link;
  }

  function apply(id) {
    current = id;
    for (const [key, link] of Object.entries(links)) link.disabled = key !== id;
    if (id) document.documentElement.dataset.theme = id; else delete document.documentElement.dataset.theme;
    localStorage.setItem('typo-theme', id);
    document.querySelectorAll('.theme-switch button').forEach((b) => b.setAttribute('aria-pressed', String(b.value === id)));
  }
  apply(current);

  document.addEventListener('DOMContentLoaded', () => {
    const bar = document.createElement('div');
    bar.className = 'theme-switch';
    bar.setAttribute('role', 'group');
    bar.setAttribute('aria-label', 'Style preview');
    bar.innerHTML = '<span>Style</span>' + themes.map(([id, name]) => `<button type="button" value="${id}">${name}</button>`).join('');
    bar.addEventListener('click', (e) => { if (e.target.value !== undefined && e.target.tagName === 'BUTTON') apply(e.target.value); });
    document.body.appendChild(bar);
    apply(current);
  });
})();
