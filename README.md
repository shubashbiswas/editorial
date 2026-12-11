# Editorial Tailwind Theme (`editorial`)

A modern, standalone Tailwind v4 editorial theme for **Open Journal Systems (OJS) 3.5+**.

## Features

- **Tailwind CSS v4 + Typography**: Self-contained build compiling `styles/input.css` into `styles/dist/output.css`, with the compiled stylesheet committed so OJS servers without Node.js work out of the box.
- **Editorial Typography & OKLCH Color System**: Uses `Newsreader` (serif display), `IBM Plex Sans` (UI/body), and `IBM Plex Mono` (metadata/eyebrows) across four per-journal palettes (`navy`, `emerald`, `oxblood`, `ink`).
- **Light, Auto & Editorial Slate Dark Mode**: Configurable default surface mode (`light`, `auto`, `dark`) in Theme Settings plus an interactive Light/Dark header switcher persisted in `localStorage` with zero-flash pre-paint initialization.
- **Complete Journal & Multi-Journal Templates**:
  - **Homepage & Site Index**: Asymmetric hero with current issue card, indexing marquee, optional 4-column summary strip (with cached journal stats), split current-issue TOC, and Author/Reviewer callouts (`indexJournal.tpl`, `indexSite.tpl`).
  - **Articles & Galleys**: Sticky desktop/mobile TOC rail, 1-click citation copy, configurable monthly download chart (`displayStats`: `none` / `bar` / `line`), stylized reference links, Publication Facts card integration, and full-viewport PDF/HTML galley viewer.
  - **Discovery & Auth**: Full-width responsive layouts for archives (grid/list toggle), search filters with clear link, announcements, editorial masthead/history, submissions, contact, ORCID, subscriptions, and two-column login/register screens with password toggles and OpenID provider styling.
- **Responsive, Accessible & Print Ready**: Minimal mobile padding, focus-trapped mobile drawer with active-route indicators, RTL styling, reduced-motion support, and print stylesheet.
- **Standards, SEO & WebMCP Integration**: DOAJ/Scopus/COPE policy sections, site-wide canonical URLs/Open Graph/Schema.org JSON-LD, Highwire Press fallback tags, and CSP-safe external client-side WebMCP (`get_journal_overview`, `get_recent_publications`) via `js/webmcp.js`.

## Installation

### Option 1: Install from GitHub Releases (Recommended for OJS Servers)

1. Download `editorial-v1.2.0.tar.gz` from [GitHub Releases](https://github.com/shubashbiswas/editorial/releases).
2. In your OJS Dashboard, navigate to **Website Settings → Plugins → Upload A New Plugin** and upload the `.tar.gz` archive.
3. Enable **Editorial Tailwind Theme** under **Installed Plugins**.
4. Open **Website Settings → Appearance → Theme**, select **Editorial Tailwind Theme**, and configure your palette, surface color mode, hero headline, stats strip, download chart, and indexing list.

> **Note:** Use the release asset (`editorial-v*.tar.gz`) rather than GitHub's auto-generated "Source code" archive, because OJS requires the top-level directory inside the archive to be named `editorial/`.

### Option 2: Manual / Git Clone

1. Clone or copy this repository to `plugins/themes/editorial/` in your OJS 3.5+ installation.
2. Prebuilt CSS (`styles/dist/output.css`) is already included. If you customize templates or styles, rebuild with Node.js:
   ```bash
   npm install
   npm run build
   ```
3. Activate and configure the plugin in **Website Settings → Plugins** and **Website Settings → Appearance → Theme**.

## Development

Watch templates and rebuild CSS automatically while editing `.tpl`, `.js`, or `styles/input.css`:

```bash
npm run dev
```

For theme development notes and Smarty/Tailwind architecture, see [`agentic/theme-workflow.md`](./agentic/theme-workflow.md) and [`agentic/README.md`](./agentic/README.md).

## License

Licensed under the [GNU General Public License v3.0](./LICENSE), matching Open Journal Systems / PKP.
