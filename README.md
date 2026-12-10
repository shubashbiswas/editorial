# Editorial Tailwind Theme (`editorial`)

A standalone Tailwind v4 editorial theme for **Open Journal Systems (OJS) 3.5+**.

## Features

- **Tailwind CSS v4 + Typography**: Self-contained CLI build compiling `styles/input.css` into `styles/dist/output.css`.
- **Editorial Typography & OKLCH Tokens**: Uses `Newsreader` (serif display), `IBM Plex Sans` (UI/body), and `IBM Plex Mono` (metadata/eyebrows) with swappable per-journal palettes (`navy`, `emerald`, `oxblood`, `ink`).
- **Journal & Multi-Journal Templates**:
  - `indexJournal.tpl`: Asymmetric hero with current issue card, indexing marquee, 4-column summary strip, split current-issue TOC, and Author/Reviewer callouts.
  - `indexSite.tpl`: Publishing-house grid for multi-journal OJS installations.
  - `issue_toc.tpl` & `article_summary.tpl`: Sticky issue metadata card paired with numbered article rows.

## Installation & Activation

1. Place this directory at `plugins/themes/editorial/`.
2. Install dependencies and build CSS (requires Node.js):
   ```bash
   npm install
   npm run build
   ```
3. In the OJS Dashboard:
   - Go to **Website Settings → Plugins → Installed Plugins** and enable **Editorial Tailwind Theme**.
   - Go to **Website Settings → Appearance → Theme**, select **Editorial Tailwind Theme**, and configure your palette, hero headline, stats strip, and indexing list.

## Development

Watch templates and rebuild CSS automatically while editing `.tpl` or `styles/input.css`:

```bash
npm run dev
```

For theme development workflow and Smarty/Tailwind details, see [`theme-workflow.md`](./theme-workflow.md). For full workspace and agentic handoff notes, see [`docs/agentic/README.md`](../../../docs/agentic/README.md).
