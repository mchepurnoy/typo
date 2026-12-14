// typo landing page: the typing demo and the latest release's version. No dependencies, no tracking.

(() => {
  // Download buttons point at the latest release page; once GitHub answers, at the zip itself.
  fetch('https://api.github.com/repos/mchepurnoy/typo/releases/latest', { headers: { Accept: 'application/vnd.github+json' } })
    .then((r) => (r.ok ? r.json() : Promise.reject(r.status)))
    .then((release) => {
      const zip = (release.assets || []).find((a) => a.name.endsWith('.zip'));
      if (zip) document.querySelectorAll('[data-download]').forEach((a) => { a.href = zip.browser_download_url; });
      const version = (release.tag_name || '').replace(/^v/, '');
      if (version) {
        document.querySelectorAll('[data-version]').forEach((el) => { el.textContent = version; });
        document.querySelectorAll('[data-version-wrap]').forEach((el) => { el.hidden = false; });
      }
    })
    .catch(() => { /* keep the links to the releases page */ });

  // Time saved: the numbers count up once, when they scroll into view. The page holds the final values,
  // so without JS or with reduced motion nothing changes.
  const ru = document.documentElement.lang.startsWith('ru');
  const number = new Intl.NumberFormat(ru ? 'ru-RU' : 'en-US');
  const formats = {
    count: (n) => number.format(n),
    minutes: (m) => (m < 60 ? `≈ ${m} ${ru ? 'мин' : 'min'}` : `≈ ${Math.floor(m / 60)} ${ru ? 'ч' : 'h'} ${m % 60} ${ru ? 'мин' : 'min'}`),
    hours: (h) => `≈ ${h} ${ru ? 'ч' : 'h'}`,
  };
  const counters = document.querySelectorAll('[data-count], [data-minutes], [data-hours]');
  if (counters.length && 'IntersectionObserver' in window && !window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
    const run = (el) => {
      const kind = Object.keys(formats).find((k) => el.dataset[k] !== undefined);
      const target = Number(el.dataset[kind]);
      const start = performance.now();
      const step = (now) => {
        const t = Math.min(1, (now - start) / 1400);
        el.textContent = formats[kind](Math.round(target * (1 - (1 - t) ** 3)));
        if (t < 1) requestAnimationFrame(step);
      };
      requestAnimationFrame(step);
    };
    const seen = new IntersectionObserver((entries) => {
      for (const e of entries) if (e.isIntersecting) { seen.unobserve(e.target); run(e.target); }
    }, { threshold: 0.6 });
    counters.forEach((el) => seen.observe(el));
  }

  // Typing demo. Each scene is a list of [typed, fixed] words; fixed is null for words left alone.
  const data = document.getElementById('demo-data');
  const line = document.querySelector('.demo-line');
  const note = document.querySelector('.demo-note');
  if (!data || !line) return;
  const scenes = JSON.parse(data.textContent);
  const still = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
  const caret = () => { const c = document.createElement('span'); c.className = 'caret'; return c; };
  const span = (cls, text) => { const s = document.createElement('span'); if (cls) s.className = cls; s.textContent = text; return s; };

  function showFinal(scene) {
    line.replaceChildren(...scene.words.flatMap(([typed, fixed]) => [span(fixed ? 'w-fixed' : '', fixed || typed), span('', ' ')]), caret());
    note.textContent = scene.note;
  }

  async function play(scene) {
    line.replaceChildren(caret());
    note.textContent = '';
    for (const [typed, fixed] of scene.words) {
      const word = span(fixed ? 'w-wrong' : '', '');
      line.insertBefore(word, line.lastChild);
      for (const ch of typed) {
        word.textContent += ch;
        await sleep(70 + Math.random() * 70);
      }
      await sleep(260);
      line.insertBefore(span('', ' '), line.lastChild);
      if (fixed) {
        await sleep(120);
        word.className = 'w-fixed';
        word.textContent = fixed;
      }
      await sleep(320);
    }
    note.textContent = scene.note;
    await sleep(2600);
  }

  if (still) { showFinal(scenes[0]); return; }
  (async () => {
    for (let i = 0; ; i = (i + 1) % scenes.length) await play(scenes[i]);
  })();
})();
