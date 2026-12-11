# Changelog

All notable changes to the **Editorial Tailwind Theme** for OJS 3.5+ are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and releases map cleanly to OJS 4-part `version.xml` tags (`1.0.0.0` → `v1.0.0`).

## [1.2.0] - 2026-12-11

### Added
- **Client-Side WebMCP Tool Registration**:
  - Added CSP-safe external `js/webmcp.js` loaded via `EditorialThemePlugin::init()` (`editorial-webmcp`) using `document.modelContext || navigator.modelContext` and non-executing `<script type="application/json" id="editorialWebMcpData">` in `templates/frontend/components/footer.tpl`.
  - Registers read-only (`readOnlyHint: true`) `get_journal_overview` and `get_recent_publications` tools backed dynamically by live cached site-wide (`editorial_theme_site_data_v4_{$locale}`) and single-journal (`editorial_theme_stats_v2_{$contextId}_{$locale}`) OJS metadata, including publisher/journal names, acronyms, eISSN/ISSN, access mode, peer-review method, indexing labels, active/published counts, search URL template, and current published article metadata while excluding `restrictSiteAccess` and `PUBLISHING_MODE_NONE` journals.
  - Added `Promise.resolve(...)` and `try/catch` wrapping around `registerTool()` so implementations returning `undefined` or rejecting Promises fail gracefully without uncaught runtime errors.
  - Added `js/webmcp.js` syntax checking to `.github/workflows/ci.yml` and `.github/workflows/release.yml`.

## [1.1.1] - 2026-12-11

### Security
- **GitHub Actions Release Workflow**: Bound `TAG_INPUT` via environment variable and added strict semver regex validation in `.github/workflows/release.yml` to prevent workflow expression injection.
- **Restricted Journal Access Control**: Updated `EditorialThemePlugin::computeSiteData()` and `indexSite.tpl` to omit issue counts, current issue covers, and recent publication feeds for journals with `restrictSiteAccess` or `PUBLISHING_MODE_NONE`.
- **Template & JSON-LD Hardening**: Added `JSON_HEX_TAG` to JSON-LD `json_encode()`, escaped `$currentUrl` in `orcidVerify.tpl` via `@json_encode`, double-quoted and escaped `altcha-widget` `challengejson` attributes (`userLogin.tpl`, `userLostPassword.tpl`, `userRegister.tpl`), escaped `$announcement->imageUrl`, and sanitized newlines/braces in client-side RIS/BibTeX citation exports (`js/main.js`).

## [1.1.0] - 2026-12-11

### Added
- **DOAJ, Scopus & COPE Governance Framework**:
  - New Theme Settings (`showPolicySummary`, `ethicsStatement`, `apcStatement`, `showArticleTimeline`, `showEditorialMetrics`) and structured, auto-TOC-indexed sections on `about.tpl` (`#journal-identity`, `#peer-review-policy`, `#open-access-licensing`, `#apc-fees`, `#publication-ethics`, `#archiving-indexing`) plus a pre-submission compliance summary card on `submissions.tpl`.
  - Dynamic access-mode and peer-review-method detection (`publishingMode`, `delayedOpenAccessDuration`, `defaultReviewMode`), APC/Diamond OA fee transparency, copyright holder & CC license display, and clickable ISSN Portal, publisher URL, LOCKSS, CLOCKSS, PKP PN, and OAI-PMH links.
  - `Label | URL` support in `indexingList` (backwards-compatible with plain labels) for clickable registry links in the homepage marquee and footer.
- **Article Provenance, Disclosures & Fallback Citation Exporter**:
  - Received (`dateSubmitted`), Accepted (`Decision::ACCEPT`), and Published timeline dates on `article_details.tpl` (guarded for back-issue imports), version badge & version-aware DOI handling, article type and Open Access badges.
  - Corresponding author badge, author country/website links (preserving `<ul class="authors">` for `CreditPlugin` and `PflPlugin`), Funding & Supporting Agencies (`#funding-data`), Subjects/Disciplines, conditional Competing Interests & Rights fallback when `PflPlugin` is inactive, and numbered reference list with reference count.
  - Client-side fallback citation box (`Copy`, `.ris`, `.bib`) in `js/main.js` when `CitationStyleLanguagePlugin` is disabled, plus DOI & Open Access indicators on `article_summary.tpl`.
- **Editorial Masthead & Multi-Journal Publishing House**:
  - Masthead overview strip (active member count, countries represented, peer-review model), member & reviewer countries, expandable biography/profile disclosures, and consistent `hasVerifiedOrcid()` checks in `editorialMasthead.tpl`.
  - Multi-journal publishing house showcase on `indexSite.tpl` with inline cross-journal search, portfolio cover mosaic, journal directory cards, and filterable recent publications feed (`EditorialThemePlugin::computeSiteData()`).
- **Site-Wide SEO, Canonical URLs, Open Graph & Schema.org JSON-LD**:
  - `<meta name="description">`, `<link rel="canonical">` (with `noindex,follow` on filtered search queries), Open Graph (`og:*`), Twitter Cards, complementary Highwire Press `citation_*` tags (`citation_publisher`, `citation_online_issn`, `citation_author_orcid`, plus fallback when `GoogleScholarPlugin` is off), and Schema.org JSON-LD (`@graph` with `ScholarlyArticle`, `PublicationIssue`, `Periodical`, `WebSite` + `Organization`, `NewsArticle`, `AboutPage`, `ContactPage`, `CollectionPage`, `SearchResultsPage`, `WebPage`, and `BreadcrumbList`) across all frontend pages and `StaticPages`.

### Fixed
- Added site-level `<title>` fallback in `headerHead.tpl` and `header.tpl`, plus missing `pageTitle` defaults on `orcidAbout.tpl`, empty `issue.tpl`, and versioned `article.tpl`.
- Localized issue count singular/plural attributes on `issueArchive.tpl` and refined `.editorial-art-meta-bar` border wrapping in `styles/input.css`.
- Fixed context-aware home URLs in `header.tpl`, `footer.tpl`, `userLogin.tpl`, `userRegister.tpl`, and `userRegisterComplete.tpl`.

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
