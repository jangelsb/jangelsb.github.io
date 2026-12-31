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

## Customize the homepage banner

Edit the fields between the first two `---` lines in the featured app’s Markdown
file. The current banner comes from [`_apps/review3.md`](_apps/review3.md).

| To change | Edit |
| --- | --- |
| “Here’s a closer look…” | Set `featured_note: "Your new homepage copy."` or delete it to use `description`. |
| Which app is featured | Remove `featured: true` from the current app and add it to another listed app. |
| The app name, icon, or banner accent | Edit `title`, `image`, or `accent`. These fields also affect the app page. |
| The text above the banner | Edit `intro_heading` or `intro` in [`index.html`](index.html). |

## Update an existing app

Edit the settings between the first two `---` lines in its `_apps/*.md` file.
For example, [Magic Device Switch](_apps/mds.md) controls the Mac app, and
[review3.md](_apps/review3.md) controls review³ on both iOS and Mac.

| Goal | Setting |
| --- | --- |
| Feature an app | Move `featured: true` to its file. Lowest `order` wins a tie. |
| Hide a listing | Add `unlisted: true`. Remove it to restore the listing. |
| Add a beta invite under Support | Add `testflight: https://testflight.apple.com/join/YOUR_CODE`. Delete the line to remove it. |
| Make TestFlight the main action | Put the invite in `downloads` with a “Join TestFlight” label instead. |
| Change the product hero artwork | Set `hero_image: /assets/apps/focus/mac.webp` to a wide screenshot or transparent cutout. |
| Add a personal note below the banner | Put your note in `maker_note`. |
| Add a short feature example | Set `workflow.example` and `workflow.detail`, with an optional `workflow.image` and `workflow.alt`. |

For a Mac app, set `platforms: [Mac]` and use the Mac App Store, Gumroad or a direct
download in `downloads`. A single app can list multiple platforms and buttons.
Product pages and the homepage spotlight use the same banner. The banner uses
the app icon by default and accepts a wide `hero_image` when you provide one.

An unlisted page stays public at its original URL. It disappears from the homepage,
recommendations and sitemap. A bundle is hidden if any member is unlisted.
This does not prevent search engines from indexing a direct link.

## Search visibility

Write a short `search_title` describing the task and platform. The template prepends
the app name. Keep `seo.name` in sync with `title` for structured data.

```yaml
search_title: Focus timer for Mac
seo:
  name: Focus
```

Use the description and opening paragraph to explain what the app does in customers’
words. The sitemap at `/sitemap.xml` updates automatically. For standalone web apps
it points to `launch`, so keep the title and description in that tool’s HTML current.

## Optional fields

Add any of these inside the same front matter block. See [review³](_apps/review3.md)
for two stores and [re:timer](_apps/retimer.md) for a demo.

```yaml
image: /assets/apps/focus/icon.webp
accent: "#65dbbc"
order: 7
maker_note: I built Focus to keep my favorite timers one tap away.
workflow:
  example: Start a 25-minute focus session
  detail: Pick a saved session to start the timer in one tap.
screenshots:
  - { file: 1.webp, alt: "Choosing a session length" }
  - { file: 2.webp, alt: "Countdown with a pause button" }
playlist: https://www.youtube.com/playlist?list=YOUR_PLAYLIST_ID
videos:
  - { id: "VIDEO_ID_01", label: "Focus on iPhone" }
  - { id: "VIDEO_ID_02", label: "Focus on Mac" }
related: [review3, retimer]
privacy: /focus/privacy
testflight: https://testflight.apple.com/join/YOUR_CODE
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
  Copy [the folder redirect](mds/index.md) to `focus/index.md` and change its location to `/focus.html` so `/focus/` works too.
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

## Edit FAQs

Open [review³ questions](_data/faqs/review3.yml) or [Magic Device Switch questions](_data/faqs/mds.yml).
Copy a block, edit it, and reorder blocks to change the display order. Answers accept Markdown.
For another app, create `_data/faqs/<app filename without .md>.yml`. No template edits are needed.

```yaml
- question: "Where can I see a demo?"
  answer: |
    Watch the [walkthrough](https://www.youtube.com/watch?v=gbmOIh6oaf8).
```

Link directly to the section with `/review3/#faq` or `/mds#faq`.

## Publish a Markdown blog post

Copy [the starter post](_posts/2026-12-30-planning-between-meetings.md) to
`_posts/YYYY-MM-DD-short-title.md`. Use the publication date and a unique filename.
The filename sets the URL (`/blog/short-title/`). Keep it stable after publishing.

```markdown
---
title: "Switching a keyboard between two Macs"
description: A quick demo of sharing one keyboard between a work and personal Mac.
apps: [mds]
---

Here's how I set up [Magic Device Switch](/mds).

{% include youtube.html id="qW9lVXVLDR8" title="Magic Device Switch demo" %}

[Watch on YouTube](https://www.youtube.com/watch?v=qW9lVXVLDR8)
```

- Use `apps: [review3, retimer]` to generate product cards and link back from those
  apps’ pages. Use filenames without extensions. Omit `apps` for general posts.
  Unlisted apps are omitted from automatic cards. Check manual links separately.
- Repeat the YouTube include on its own line for each embed. A normal Markdown
  link works too. Write a useful `description` for the blog index and RSS preview.
- Preview at [localhost:4000/blog/](http://localhost:4000/blog/). To draft locally,
  use `_drafts/short-title.md` and `bundle exec jekyll serve --drafts`. Move the
  finished draft to `_posts/` with a date. A public repository exposes draft files.
- Publish through the same GitHub Pages workflow as the apps. The blog index,
  sitemap, linked app pages and RSS feed update when Jekyll rebuilds.

## Gumroad newsletter drafts

Signup buttons use [Josh’s Gumroad subscribe page](https://jangelsb.gumroad.com/subscribe).
Change `newsletter_url` in `_config.yml` and restart Jekyll to change the destination.
The public RSS feed at `/feed.xml` stays independent of email.

### One-time setup

1. [Register a dedicated Gumroad application](https://gumroad.com/settings/advanced#application-form).
   For a personal token use **Generate access token** on the application page.
   [Gumroad’s API](https://gumroad.com/api) accepts OAuth scope `edit_emails` or
   `account`. Prefer `edit_emails` if available. If the generator offers only Read
   only and Full access, only Full access can write drafts. That grants broad
   account permissions. Neither option limits the token to drafts.
2. Add the **access token** as a [GitHub Actions repository secret](https://github.com/jangelsb/jangelsb.github.io/settings/secrets/actions/new)
   named `GUMROAD_ACCESS_TOKEN`. Never put it in Markdown, a chat, a workflow file
   or a repository variable. Restrict who can change your workflows.
3. Ensure GitHub Actions is enabled and the workflow is on `master`. No separate
   email provider, subscriber export or RSS connection is needed.

### Request a draft

Add `newsletter: true` to a post’s front matter to request a draft. The subject and
intro default to the title and description. Only the first line below is required.

```yaml
newsletter: true
audience: all
email_subject: "One keyboard, two Macs"
email_intro: "I use the same keyboard and trackpad at my desk for work and personal projects. Here’s how I switch between Macs."
email_highlights:
  - "Set up both Macs, even with different Apple IDs."
  - "Wake the other Mac with a tap of the spacebar."
email_cta: "Watch the walkthrough"
```

- `all` (default) means Gumroad’s Everyone audience, including eligible customers,
  followers and affiliates. Override with `followers`, `customers` or `mds` (Magic
  Device Switch buyers, product permalink `liknbj`). Check the audience in Gumroad.
- Use plain text. The [shared email template](.github/scripts/email.html.erb) adds
  the post title, optional bullets, a link to the article, a sign-off and an apps link.
  Videos stay on the website. Gumroad controls the final presentation.
- Preview any post locally, even without opting in. Replace the filename below and
  open the resulting HTML in your browser. No network access or token is required.

  ```sh
  ruby .github/scripts/gumroad.rb --preview 2026-12-30-planning-between-meetings.md > /tmp/newsletter.html
  open /tmp/newsletter.html
  ```

- Push to `master`. The workflow checks added or modified `_posts/*.md` files.
  Use lowercase letters, digits and hyphens in the slug, the filename date and
  the default blog permalink. An omitted flag, `newsletter: false` or
  `published: false` skips creation.
- Open **Gumroad → Emails → Drafts**. Check the link after Pages deploys, edit
  your copy and confirm recipients. The workflow never sends or schedules email.
- For a missed run, use **Actions → Gumroad newsletter drafts → Run workflow**
  on `master` and enter only the filename. The opt-in flag still applies.
  The script skips an existing draft, scheduled email or published email that
  contains the post URL. Edit drafts directly in Gumroad. Removing the URL,
  renaming a post or deleting the draft can allow a second draft on a later run.
- Run `ruby .github/scripts/gumroad_test.rb` with Minitest to test against simulated
  API responses. The test suite uses no real token.

## Pricing

Set `price: "$9.99"` or `price: "Free"` for the product page. For a trial, add
`trial_days: 30` and lead the download button label with the free trial. Optional `price_detail` overrides the hero price.
For different prices by device, replace `price` with groups matching your app’s
`platforms`.

```yaml
platform_prices:
  - platforms: [iPhone, iPad]
    price: "$4.99"
  - platforms: [Mac]
    price: "$9.99"
```

Update these USD prices when stores change.
Set `subscription: false` for apps without subscriptions.
