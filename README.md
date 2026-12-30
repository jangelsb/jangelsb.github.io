# [Josh Angelsberg’s apps](https://jangelsb.dev)

GitHub Pages builds this Jekyll site. The homepage lives in `index.html`. Each file in
[`_apps/`](_apps/) supplies a catalog card and a product page. Edit the Markdown files
directly. No template changes are needed to publish a typical app.

## Add an app

1. Pick a unique lowercase filename such as `_apps/focus.md`. Its name becomes the
   public path `/focus` and the identifier for related apps. Avoid existing pages,
   aliases and web app directories. Keep filenames stable when rebranding.
2. Paste the example below. Replace the example copy and URL with verified details.
   Use spaces for indentation and quote text containing a colon followed by a space.
3. Preview, check the links on mobile and desktop, then commit the Markdown and assets
   together. Push to the GitHub Pages publishing branch when ready to go live.

```markdown
---
title: Focus
description: Save your favorite focus sessions and start one with a tap.
platforms: [iPhone, iPad]
downloads:
  - label: View on the App Store
    url: https://example.com/replace-me
---

## Set your own pace

Choose how long to work and when to take a break.
```

Without artwork the site uses the first two letters of the title. For an unreleased app, add
`published: false` above the closing `---` to omit it from the build.
Files in a public repository and static assets can still be read.

## Optional fields

Add any of these inside the same front matter block. See [review³](_apps/agenda.md)
for two stores and [re:timer](_apps/timer.md) for a demo.

```yaml
image: /assets/apps/focus/icon.webp
accent: "#65dbbc"
order: 7
screenshots:
  - { file: 1.webp, alt: "Choosing a session length" }
  - { file: 2.webp, alt: "Countdown with a pause button" }
playlist: https://www.youtube.com/playlist?list=YOUR_PLAYLIST_ID
videos:
  - { id: "VIDEO_ID_01", label: "Focus on iPhone" }
  - { id: "VIDEO_ID_02", label: "Focus on Mac" }
related: [agenda, timer]
privacy: /focus/privacy
links:
  - label: Join the beta
    url: https://example.com/replace-me
```

- **Artwork** — Put a square icon and screenshots together in `assets/apps/focus/`.
  Screenshot filenames resolve relative to the icon. Use descriptive alt text.
  Existing apps keep their original image paths. A short `symbol` overrides the initials.
- **Videos** — Copy the ID after `youtu.be/` or `watch?v=` without any extra parameters.
  Use one item per demo. For a playlist, paste the full YouTube playlist URL into
  `playlist`. Either field works on its own. Omit fields you don't have yet.
- **Platforms** — Reuse `iPhone`, `iPad`, `Mac` or `Web` where applicable.
  New values automatically create new filters.
- **Distribution** — Add one entry per destination under `downloads` for Apple,
  Gumroad, TestFlight, a trial or a direct download. For a browser tool, use
  `launch: /my-tool/` instead. Its card opens the tool directly. See [Dice Studio](_apps/dice-studio.md).
- **Promotion** — Lower order appears first (default 100). Set `featured: true`
  on one app to feature it. The hero uses the icon by default. Only use
  `hero_phones: true` with two screenshots framed like the review³ artwork.
  Use a light accent that reads well against a dark background.
- **Recommendations** — Reference filenames without `.md` or omit `related` for
  automatic suggestions. Edit [the bundle](_data/bundle.yml) to update its store link,
  copy or included apps.
- **Privacy** — Create `focus/privacy.md` with `layout: privacy`, `app: focus` and
  `title: Focus privacy policy` in its front matter, then write the actual policy.
  Copy [the folder redirect](agenda/index.md) to `focus/index.md` and change its location to `/focus.html` so `/focus/` works too.
  The `privacy` field links to a page you provide. Never assume another app’s policy applies.

## Preview and verify

With a recent Ruby and Bundler installed, run from the repository root.

```sh
bundle install
bundle exec jekyll serve
```

Open [localhost:4000](http://localhost:4000). Restart after changing `_config.yml`.
Check the card, platform filters, app page, gallery, video playback, purchase links
and privacy policy. Run `bundle exec jekyll build --strict_front_matter` before committing.

## Maintenance notes for contributors and AI

- Keep `CNAME`, `apple-app-site-association`, existing URL aliases, privacy pages and
  standalone tools (`dice/`, `dice4/`, `dicev1.html`, `mcalc/`) intact.
- Reuse [the app layout](_layouts/app.html) and [_includes](_includes/).
  Edit [projects](_includes/projects.md) for Alfred and BetterTouchTool links.
- Confirm store IDs, demo URLs and artwork with Josh when unavailable. Keep placeholder
  links out of published pages. Verify the generated HTML under `_site/` without committing it.
