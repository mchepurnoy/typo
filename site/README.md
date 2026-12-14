# typo landing page

A static page, no build step: `index.html` (English), `ru/index.html` (Russian), `style.css` (layout), `glass.css` (the look: translucent panels over soft colour fields), `app.js` and `assets/`. All links are relative, so the same files work at `https://mchepurnoy.github.io/typo/` and at the root of a custom domain.

`app.js` does three things: plays the typing demo (scenes are the JSON in each page's `#demo-data`), counts up the Time saved numbers when they scroll into view (the final values are in the HTML), and asks the GitHub API for the latest release, to show its version and point the download buttons at its zip. If that request fails, the buttons keep linking to the releases page.

## Preview

```sh
python3 -m http.server 8765 --directory site
```

Then open http://127.0.0.1:8765/.

## Publish

`.github/workflows/pages.yml` uploads `site/` to GitHub Pages on every push to `main` that changes `site/`, and on demand from the Actions tab. Nothing else in the repo is published, and app releases are unaffected.

One-time setup, by the repo owner:

1. **Settings → Pages → Build and deployment → Source: GitHub Actions.** Or:
   ```sh
   gh api -X POST repos/mchepurnoy/typo/pages -f build_type=workflow
   ```
2. Merge to `main`. The site appears at `https://mchepurnoy.github.io/typo/`.

## Custom domain

With an Actions deploy there is no `CNAME` file to commit: the domain lives in the repo settings.

1. **Verify the domain first** (account Settings → Pages → Add a domain), so nobody else's repo can claim it.
2. DNS at your registrar:
   - a subdomain (`typo.example.com`): `CNAME` → `mchepurnoy.github.io`;
   - an apex domain (`example.com`): `A` → `185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153`, and `AAAA` → `2606:50c0:8000::153`, `2606:50c0:8001::153`, `2606:50c0:8002::153`, `2606:50c0:8003::153`; add `www` as a `CNAME` → `mchepurnoy.github.io`.
3. Repo **Settings → Pages → Custom domain**: enter it, wait for the DNS check, then tick **Enforce HTTPS**.

After that, `mchepurnoy.github.io/typo/` redirects to the domain. Consider pointing the repo's website field and README's download line at it too.

## Time saved numbers

The Time saved section shows the developer's own Settings → Statistics from 14 December 2026. To refresh them, edit the `data-count`, `data-minutes` and `data-hours` values and the text beside them in both pages, and the date in the section's subtitle. The per-fix breakdown mirrors `Statistics.Cost` in `Sources/Engine/Statistics.swift`; change both together.
