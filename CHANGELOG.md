# Changelog

All notable changes to the **Editorial Tailwind Theme** for OJS 3.5+ are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and releases map cleanly to OJS 4-part `version.xml` tags (`1.0.0.0` → `v1.0.0`).

## [1.0.0] - 2026-12-10

### Added
- **Tailwind CSS v4 + Typography architecture**: Standalone `@tailwindcss/cli` + `@tailwindcss/typography` build compiling `styles/input.css` into `styles/dist/output.css`, with prebuilt CSS bundled for OJS servers without Node.js.
- **Full OJS 3.5 template coverage**:
  - Homepage (`indexJournal.tpl`), multi-journal site index (`indexSite.tpl`), issue TOC & summary, issue archive with grid/list toggle, search with filters & clear action, announcements, articles with sticky TOC & 1-click citation copy, submissions, editorial masthead & history, contact, privacy, ORCID verify/about, subscriptions, and compact two-column login/register screens with OpenID styling and password visibility toggles.
  - Full-viewport PDF & HTML galley viewer layout (`header_view`, `galley_view`).
- **Configurable theme options** (`EditorialThemePlugin.php` & `settings.xml`):
  - **Color Palettes**: `navy`, `emerald`, `oxblood`, and `ink`.
  - **Surface Color Modes**: `light`, `auto` (system preference), and `dark` (Editorial Slate), plus an interactive header Light/Dark toggle (`[data-editorial-theme-toggle]`) with pre-paint `localStorage` initialization.
  - **Usage Statistics Chart**: Configurable `none` / `bar` / `line` galley download chart on article pages.
  - **Homepage Controls**: Optional custom hero headline, stats summary strip (backed by 300s `Cache::remember` metrics), and customizable indexing & preservation marquee.
- **Accessibility, RTL, Reduced Motion & Print**:
  - Skip links, focus-trapped mobile drawer with active-route indicators, scroll-spy anchor rails, RTL layout rules, `prefers-reduced-motion` support, and clean print styles.
