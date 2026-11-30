# Veyon Labs — website

A static marketing site for a web and app development studio. No build step, no dependencies, no
framework — an editorial type system in one stylesheet. Every page is plain HTML referencing
one stylesheet and one script, so you can open `index.html` directly or drop the folder on any
host.
HTML that references one stylesheet and one script, so you can open `index.html` directly in
a browser or drop the folder on any host.

## Structure

```
index.html                       Home
services.html                    Services + engagement models
onehostbox.html                  Onehostbox — in-house product page
work.html                        Work index
about.html                       Studio / about
blog.html                        Journal index
blog-six-week-mvp.html           Post
blog-react-native-vs-native.html Post
blog-shipping-ai-features.html   Post
contact.html                     Contact form
terms.html                       Terms of Service
privacy.html                     Privacy Policy
refund.html                      Refund and Cancellation Policy (+ delivery)
404.html                         Not found
robots.txt, sitemap.xml          SEO
assets/css/main.css              All styling (design tokens at the top)
assets/js/main.js                Theme toggle, nav, reveals, form handling
assets/img/                      Logo, mark, reversed versions + favicon (SVG)
```

## Run it locally

Open `index.html` in a browser, or serve it:

```bash
python3 -m http.server 8000     # then visit http://localhost:8000
```

## Contact form

The form posts to OneHostBox Forms, the site's host: enquiries land in the site's **Forms**
inbox in the OneHostBox dashboard and are emailed to the account owner. The address is in the
form's `action` (also shown under Site → Forms):

```html
<form class="form" data-contact-form action="https://api.onehostbox.com/api/v1/forms/9b71ff62-6690-4943-bca1-070621231544" method="POST">
```

The hidden `_form` field names the form in the inbox. To use another backend (Formspree, Basin,
Web3Forms), put its endpoint in `action` instead. With `action` left as
`https://formspree.io/f/YOUR_FORM_ID`, the form falls back to opening the visitor's mail client.

The script in `assets/js/main.js` handles the rest: validation, a hidden honeypot field for
spam, the sending state, and success/error messages. No other change is needed.

## Maintenance

- **After editing `main.css` or `main.js`**, run `./scripts/version-assets.sh`. It stamps every
  page's asset links with a content hash (`main.css?v=…`). Assets are served with a one-year
  `immutable` cache, so without a new URL returning visitors keep the old file.
- **Deploying:** pushing to `main` publishes the site. HTML is never cached by browsers; CSS/JS
  are cached for a year, which is why the `?v=` stamp above matters.
- **Canonical host is `https://www.veyonlabs.com`** — the apex redirects there. Use the `www`
  form in canonicals, `og:url`, the sitemap and any new absolute links.
- **New page:** copy an existing page's `<head>` (canonical, `og:*`, `og:image`), add it to
  `sitemap.xml` with a `lastmod`, and link it from the nav or footer.
- **Social card:** `assets/img/og-card.png` (1200×630) is the preview for every page.

## The design system

The site is an editorial type system, not a component kit. Structure comes from hairline
rules and a 12-column grid — there are no shadows, gradients or rounded corners anywhere, and
that is deliberate. Keep it that way and new pages will match without effort.

**Type** — three faces, each with one job:

| Face | Role |
| --- | --- |
| Archivo | Headlines, body, UI. Tight tracking (`-0.035em` and below) at large sizes. |
| Instrument Serif (italic) | Emphasis words in headlines, pull quotes, figure units. Nothing else. |
| JetBrains Mono | Labels, metadata, numbers, tags, nav. Always uppercase with wide tracking. |

**Colour** — warm paper, near-black ink, and exactly one accent. The red is for emphasis
(hover states, the brand mark, list numbers), never for decoration or large fills.

```css
:root {
  --paper: #f3f1ec;   /* page */
  --ink:   #15150f;   /* text */
  --rule:  #d4d1c4;   /* hairlines */
  --signal:#d8351a;   /* the one accent */
}
```

Dark values live in the `:root[data-theme="dark"]` block directly below. Change a token in
both places and it propagates everywhere.

**Layout** — `.wrap` is the container; `.g12` is a 12-column grid. Width comes from
`.span-N` and offset from `.start-N`:

```html
<div class="wrap g12">
  <div class="span-6">…</div>
  <div class="span-4 start-8">…</div>   <!-- 4 columns wide, starting at column 8 -->
</div>
```

`.span-N` sets only `grid-column-end`. It must stay that way — using the `grid-column`
shorthand also writes `grid-column-start`, which `.start-N` then overrides, collapsing the
element to a single track.

**Recurring components:** `.index` / `.index__row` (the numbered, ruled list used for work and
journal entries), `.numbered` (services, process, principles), `.figures` (statistics),
`.panel` (hairline box), `.kv` (key/value table), `.opener` (section heading with rule and
index number), `.quote`, `.faq`, `.prose` (article body).

**Graphics** — all artwork is inline SVG built on the same grid, coloured only with theme
tokens (`assets/css/main.css` §Graphics), so it follows light/dark with no second asset and
nothing extra to download. The source lives in one module and is injected at build time.
Classes inside a graphic: `s-rule` / `s-ink` / `s-signal` for strokes, `f-ink` / `f-signal` /
`f-muted` / `f-rule` / `f-paper` for fills, `t` for mono labels, `dash` for dashed lines.

| Mark | Where |
| --- | --- |
| Quarter-circle fan on a module grid | Home hero |
| Stage timeline, drawn to real durations | Home, process section |
| Unit chart (96 of 100 squares) | Home, beside the 96% figure |
| Git → AI code → hosting flow | `onehostbox.html` |

Two rules worth keeping: a mark that states a number must be drawn to scale, and `.plate .gfx` is capped at 560px so a 400-unit viewBox never
scales up to container width and blows the type inside the drawing out of proportion.

**Logo** — the Quarter tile: an ink square with a quarter circle cut from its top-right corner and
the signal-red square set in the cut. It is the home-page hero graphic reduced to one tile.
Files in `assets/img/`: `logo.svg` (mark + wordmark), `logo-mark.svg` (mark only), and
`logo-reversed.svg` / `logo-mark-reversed.svg` for dark backgrounds. `favicon.svg` switches to
the reversed colours in dark mode. `apple-touch-icon.png` (180px) is the iPhone home-screen icon,
and `avatar-light.png` / `avatar-dark.png` (800px) are profile pictures for social accounts. In the site header and footer the mark is inline SVG
(`.brand__mark`), coloured by `currentColor` and `--signal` so it follows the theme.

## Theme switching

The toggle in the header writes to `localStorage` under `veyon-theme`. Until a visitor picks a
theme the site follows their OS setting. An inline script in each page's `<head>` applies the
theme before first paint, so there is no flash of the wrong palette — keep it there if you edit
the pages.

## Before you go live

- [ ] Replace `hello@veyonlabs.com` throughout (footer, contact strip and `contact.html`).
      The phone number is already set to `+91 98249 98870`.
- [x] Point the contact form at a real endpoint (above).
- [ ] **Review the legal pages** (`terms.html`, `privacy.html`, `refund.html`) with a lawyer, and
      confirm the refund terms (7-day refund on new Onehostbox subscriptions) match how you bill.
      Update the "Last updated" date whenever you change them.
- [ ] Add real client case studies to `work.html` (and a "Selected work" section on the home
      page) once they're ready. The placeholder case studies and testimonials have been removed.
- [ ] Swap `https://veyonlabs.com` in each page's `<link rel="canonical">`, the Open Graph
      tags, `robots.txt` and `sitemap.xml` if the domain differs.
- [ ] Add an Open Graph share image (1200×630) and reference it with
      `<meta property="og:image" content="...">`.
- [ ] Update the social links in the footer.

## Deploying

Any static host works. The folder is the site root.

- **Netlify / Vercel / Cloudflare Pages** — drag the folder into the dashboard, or connect the
  repo with no build command and the project root as the publish directory.
- **GitHub Pages** — push to a repo and enable Pages on the branch root.
- **Any web server** — copy the folder into the document root.

`404.html` is picked up automatically by Netlify, Cloudflare Pages and GitHub Pages. On Vercel,
add `{ "cleanUrls": true }` to `vercel.json` if you want extensionless URLs.
