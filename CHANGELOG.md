# Changelog

All notable changes to the **Editorial Tailwind Theme** for OJS 3.5+ are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and releases map cleanly to OJS 4-part `version.xml` tags (`1.0.0.0` → `v1.0.0`).

## [1.9.0] - 2026-12-15

### Added
- **Organization Governance Schema & Site-Inherited Theme Options (`EditorialThemePlugin.php`, `locale/en/locale.po`)**:
  - Added 7 theme options (`parentOrganizationName`, `parentOrganizationUrl`, `organizationLegalName`, `organizationFoundingDate`, `publishingPrinciplesUrl`, `correctionsPolicyUrl`, `ethicsPolicyUrl`) and `getSiteInheritedOption()` so site-level (`context_id = 0`) values are inherited across journals when left blank at the journal level (also applied to `organizationSameAs`).
  - Added `enrichPublisherOrganizationNode()` to emit `legalName`, `foundingDate`, `parentOrganization`, `publishingPrinciples`, `correctionsPolicy`, and `ethicsPolicy` on Schema.org `Organization` / `publisher` / `mainEntity` nodes, while excluding `portal.issn.org/resource/ISSN/` URLs from organization `sameAs`.
- **Site Governance Band, Directory Badges & Footer Integration (`indexSite.tpl`, `indexJournal.tpl`, `footer.tpl`, `EditorialThemePlugin.php`, `locale/en/locale.po`)**:
  - Added the 4-card **Governance, Ownership & Publishing Standards** section (`#siteGovernance`), hero Call for Papers button, journal status badges (`Flagship · Active` / `Accepting Submissions`), and per-journal `Journal Metrics` links (`hasMetrics`) to `indexSite.tpl`.
  - Exposed `editorialSiteLinks` globally, added `editorialSiteAnnouncementsEnabled`, rendered parent-organization imprint/operator attribution, `Author & Reviewer Resources`, and `Announcements` in the site footer, and added `ReviewerCertificatePlugin` verification links (`certificateVerify`) in the journal footer.
  - Added `printIssn` badge alongside `onlineIssn` on `indexJournal.tpl`.
- **Redundant UsageStats Chart Suppression (`article_details.tpl`, `js/main.js`)**:
  - Tagged `.downloads_chart` with `data-has-viewcounter` and added `hideRedundantEmptyUsageCharts()` in `js/main.js` to hide empty `usageStatsUnavailable` chart sections when Viewcounter stats are active, revealing them if `usageStatsChartLoaded.pkp` fires.

## [1.8.0] - 2026-12-14

### Added
- **Dynamic Custom & Plugin Page Footer Links (`EditorialThemePlugin.php`, `footer.tpl`, `locale/en/locale.po`)**:
  - Added `getJournalCustomPageLinks()` and `getSiteCustomPageLinks()` (cached lookup of `NMI_TYPE_CUSTOM` navigation menu items plus enabled `indexingpagemanagerplugin` and `journalmetricsplugin` routes) exposed as `editorialJournalCustomPages` and `editorialSiteLinks`.
  - Wired conditional journal footer links (`aim`, `databases`, `metrics`, `call-for-papers`, `special-issues`, `payment`, `for-reviewers`, `policies`, `faq`) and restructured the multi-journal site footer columns (`Journals`, `Publisher & Services`, `Standards & Policies`, `Contact`) with 12 new English locale keys in `locale/en/locale.po`.
- **Boolean Theme Option Helper (`EditorialThemePlugin.php`)**:
  - Added `isOptionEnabled()` using `FILTER_VALIDATE_BOOLEAN` so string and boolean theme option values (`hideSidebarMobile`, `showStatsStrip`, `showPolicySummary`, `showArticleTimeline`, `showEditorialMetrics`) are evaluated consistently.

### Changed
- **Portable HTML URL Resolution (`EditorialThemePlugin.php`, `about.tpl`, `submissions.tpl`)**:
  - Extended `resolvePortableHtmlUrls()` to journal compliance HTML fields (`licenseTerms`, `copyrightNotice`, `reviewGuidelines`, `competingInterestsPolicy`), `editorialAboutHtml` (`about.tpl`), `editorialAuthorGuidelines` (`submissions.tpl`), and additional Smarty variables (`submissionChecklist`, `authorGuidelines`, `editorialHistory`, `announcementsIntroduction`), and broadened `resolvePortableTemplateVars()` matching to any `/` path.
- **Turnaround Badge Threshold (`indexJournal.tpl`)**:
  - Gated the homepage `avgTurnaroundBadge` pill to render only when `avgDaysToPublish <= 120` and `publishedReviewedCount >= 10`.

## [1.7.0] - 2026-12-14

### Changed
- **Mobile 2×2 Footer Grid & Balanced Navigation Columns (`footer.tpl`, `styles/dist/output.css`)**:
  - Updated the mobile footer grid to always show the Brand & Journal Summary full-width on top (`col-span-2`) followed by a **2×2** grid (`grid-cols-2`, `gap-x-4 min-[380px]:gap-x-6`) across all phone widths, while keeping the 5-section layout on desktop (`lg:grid-cols-[1.5fr_repeat(4,minmax(0,1fr))]`).
  - Rebalanced all four journal footer menu columns (**Journal**, **Publish**, **Access**, **Legal**) to 5 items each: moved `Login` under **Publish**, added `Author Fees` (`about#apc-fees`) to **Legal**, and removed the duplicate `about.aboutThisPublishingSystem` and `Login` links from **Legal**.

## [1.6.2] - 2026-12-14

### Changed
- **Dynamic UsageStats Chart Theming (`js/main.js`)**:
  - Styled `pkpUsageStats` Chart.js download charts using the active Editorial OKLCH palette and light/dark/auto color tokens (`usageStatsChartOptions.pkp`, `usageStatsChartLoaded.pkp`), and live-updated rendered charts on header color-mode toggles or system `prefers-color-scheme` changes.

### Fixed
- **Dark Mode, Plugin Widget & Contrast Refinements (`styles/input.css`, `footer.tpl`, `userLogin.tpl`, `userRegister.tpl`)**:
  - Added contrast-safe container and link styling for `.PlumX-Summary > .pps-container` and `a.pps-seemore`, and themed affiliation SVG icons (`svg path.st1`) with `--ink` in `dark` and `auto` modes.
  - Increased `.pkp_structure_page .viewcounter-stats` selector specificity so theme styling outranks `viewcounter.css` regardless of load order.
  - Raised muted text contrast from `text-paper/45` to `text-paper/60` in the footer indexing strip (`footer.tpl`) and auth sidebars (`userLogin.tpl`, `userRegister.tpl`).

## [1.6.1] - 2026-12-14

### Added
- **Mobile Sidebar Visibility Option (`EditorialThemePlugin.php`, `locale/en/locale.po`, `styles/input.css`, `header.tpl`, `footer.tpl`)**:
  - Added the `hideSidebarMobile` Theme Setting (`Hide sidebar blocks and drawer toggle on mobile view`) and `.editorial-sidebar-mobile-hidden` media query (`max-width: 1023px`) to hide the header sidebar drawer button, drawer panel, and sidebar block bands on mobile and tablet viewports.

### Changed
- **Mobile Masthead & Footer Layout (`header.tpl`, `footer.tpl`)**:
  - Refined responsive masthead logo sizing (`max-h-8 sm:max-h-10`, `max-w-full sm:max-w-[200px]`, `object-left`) and tightened mobile action button spacing (`gap-1.5 sm:gap-2.5`).
  - Adjusted footer top spacing (`mt-8 lg:mt-0`) when `hideSidebarMobile` hides pre-footer blocks on mobile.
  - Added explicit `width="300" height="195"` attributes to the OJS footer badge image and deferred third-party badge scripts (`cdn.plu.mx`, `badge.dimensions.ai`, `d1bxh8uas1mnw7.cloudfront.net`) loaded via `{load_script context="frontend"}`.

### Fixed
- **Footer Copyright Year Formatting (`footer.tpl`)**:
  - Updated `$smarty.now|date_format:"%Y"` to `date_format:"Y"` for OJS 3.5+ Smarty compatibility.

## [1.6.0] - 2026-12-14

### Added
- **Portable Root-Relative URL Resolution (`EditorialThemePlugin.php`)**:
  - Added `NavigationMenus::displaySettings` (`resolveNavigationMenuDisplaySettings()`) and `Templates::Common::Sidebar` (`resolveSidebarHtmlLinks()`) hooks along with `resolvePortableTemplateVars()`, `resolvePortableHtmlUrls()`, and `resolvePortableUrl()` to resolve root-relative links and asset paths (`/public/`, `/robots.txt`, `/llms.txt`, `/favicon.ico`, and OJS page routes) onto the active `base_url` and routing mode.
- **Indexing Page Manager & Journal Metrics Integration (`EditorialThemePlugin.php`, `styles/input.css`)**:
  - Recognized `indexingPageManager` (`template-grid.tpl` → `/about/databases`) and `journalMetrics` (`publicpage.tpl` → `/journalmetrics/publicpage`) in `isFrontendPageTemplate()` and `applyPageSeoAndSchema()`, emitting canonical URLs, meta descriptions, and `CollectionPage` / `WebPage` Schema.org JSON-LD.
  - Styled `.ipm-page` and `.jmx-public-page` / `.jmx-dashboard` using Editorial typography, spacing, and light/dark OKLCH tokens.
- **Prose Disclosure Accordions & Site Contact Routing (`styles/input.css`, `EditorialThemePlugin.php`)**:
  - Added semantic `<details>` / `<summary>` accordion styling inside `.editorial-prose`.
  - Linked `editorialSiteContactUrl` to `/index/contact-publisher` when a site-level `contact-publisher` custom navigation menu item exists (cached via `editorial_site_contact_page_exists`), falling back to the first public journal's `about/contact` page.

### Changed
- Tightened the default `indexingList` option and fallback in `EditorialThemePlugin.php` from `Google Scholar, Crossref, DOAJ, Scopus, OAI-PMH` to `Google Scholar, Crossref, OAI-PMH`.

## [1.5.0] - 2026-12-13

### Added
- **Issue TOC Live Filter & Section Jump (`templates/frontend/objects/issue_toc.tpl`, `article_summary.tpl`, `js/main.js`)**:
  - Added a real-time filter bar (`44px` touch height, `16px` mobile font-size) with live match counter, clear control, and smooth section jump chips when an issue contains 4 or more articles.
- **Article Reader, Citation & Lookup Upgrades (`templates/frontend/objects/article_details.tpl`, `EditorialThemePlugin.php`, `js/main.js`)**:
  - Added abstract word count + one-click **Copy Abstract**, one-click **Copy DOI**, and **Print** action (`@media print` layout) via a shared clipboard helper.
  - Added live **Filter references** input with match counter on articles with 6+ parsed citations.
  - Added outbound **Lookup & Indexing** links (`Crossref`, `OpenAlex`, `Google Scholar`, `Dimensions`) for DOI-assigned articles in the metadata rail.
- **Expanded Highwire / Zotero Citation Fallback & Journal Discovery (`EditorialThemePlugin.php`, `indexJournal.tpl`)**:
  - Emitted `citation_abstract_html_url`, `citation_language`, `citation_keywords`, and `citation_pdf_url` when `GoogleScholarPlugin` is disabled.
  - Surfaced a clickable `CC BY 4.0` license pill and `Avg. {days} days to publish` badge (when `showEditorialMetrics` is enabled) in `indexJournal.tpl`.
- **Article-Level WebMCP Tool (`get_article_details` in `js/webmcp.js` & `EditorialThemePlugin.php`)**:
  - Registered read-only `get_article_details` exposing structured authors, ORCID iDs, affiliations, abstract, keywords, DOI, galleys, and suggested citation on article landing pages.

## [1.4.1] - 2026-12-13

### Changed
- **Mobile & Frontend Performance Optimizations**:
  - Loaded Google Fonts non-blockingly via `preload` + `media="print" onload="this.media='all'"` (with `<noscript>` fallback) in `templates/frontend/components/headerHead.tpl` instead of render-blocking `addStyle()` in `EditorialThemePlugin.php`, and trimmed unused font weights (`IBM Plex Sans:300`, `IBM Plex Mono:600`, `Newsreader` italic `500`).
  - Deferred `js/main.js` and `js/webmcp.js` in `templates/frontend/components/footer.tpl`, and only load `js/webmcp.js` when `$editorialWebMcpJson` is present.
  - Scoped masthead and back-to-top `backdrop-blur-*` to desktop (`lg:`) with solid `bg-paper` on mobile (`< 1024px`) in `header.tpl` and `footer.tpl` to avoid per-frame blur compositing overhead during mobile scrolling.
  - Added `loading="eager" fetchpriority="high" decoding="async"` to the masthead logo in `header.tpl` (preventing `FrontEndCachePlugin` from converting it to `loading="lazy"`), and `loading="lazy" decoding="async"` to the hidden mobile drawer logo and footer OJS badge.
  - Added `content-visibility: auto; contain-intrinsic-size: auto 320px;` on `.editorial-blocks-band` and `.editorial-footer` in `styles/input.css`, and rebuilt `styles/dist/output.css`.
  - Cached header height in `syncStickyHeaderHeight()` and `requestAnimationFrame`-throttled scroll handlers (`bindScrollSpy`, `updateProgress`, `toggleBackToTop`) in `js/main.js`.

## [1.4.0] - 2026-12-12

### Added
- **Full OJS Block Plugins (`Templates::Common::Sidebar`) Support**:
  - Added configurable `sidebarPlacement` Theme Option (`band`, `drawer`, `both`, `none`; default `band`) in `EditorialThemePlugin.php` and `locale/en/locale.po`.
  - Added `.editorial-blocks-band` / `.editorial-blocks-grid` responsive pre-footer block grid in `templates/frontend/components/footer.tpl` and a focus-trapped slide-over `#editorialSidebarDrawer` in `templates/frontend/components/header.tpl` + `js/main.js` (with `resize` dispatch on open for canvas-based blocks such as Keyword Cloud).
  - Styled core and community OJS Block Plugins in `styles/input.css`: `information`, `languageToggle`, `browse`, `makeSubmission`, `developedBy`, `mostRead`, `announcementsBlock`, `subscription`, `keywordCloudClassicBeautiful`, and `customBlockManager` (including TinyMCE prose/lists and dark/auto inline black-text contrast overrides).
- **Header & Mobile Language Switcher**:
  - Generalized plugin detection to `EditorialThemePlugin::isPluginEnabled()` and detected `LanguageToggleBlockPlugin` on multi-locale sites to surface a compact language dropdown in `.editorial-util` and pill selector in `#editorialMobileMenu`.
- **Distraction-Free Auth & Utility Pages**:
  - Added `hideSidebar=true` support in `header.tpl`/`footer.tpl` and applied it to `userLogin.tpl`, `userRegister.tpl`, `userLostPassword.tpl`, `userConfirmActivation.tpl`, `userRegisterComplete.tpl`, `error.tpl`, and `message.tpl`.

## [1.3.2] - 2026-12-11

### Added
- **Sitemap `<lastmod>` Enrichment (`EditorialThemePlugin::enrichJournalSitemapLastmod()`)**:
  - Hooked `SitemapHandler::createJournalSitemap` to emit ISO 8601 `<lastmod>` timestamps on journal sitemap `<url>` entries using batched queries across published submissions/publications, published issues, and announcements.
- **Expanded Schema.org `sameAs` Coverage**:
  - Added ISSN portal `sameAs` links (`https://portal.issn.org/resource/ISSN/<issn>`) to `Periodical` nodes in `buildSiteJsonLd()`.
  - Propagated `getOrganizationSameAsUrls()` to `Organization` nodes in `buildArticleJsonLd()`, `buildWebPageJsonLd()` (`ContactPage`), and the announcement `NewsArticle` handler, and harvested external `Label|URL` entries from `indexingList`.

### Fixed
- **Google Rich Results Test Warnings (`EditorialThemePlugin.php`)**:
  - Added `formatIso8601DateTime()` (`date('c', ...)`) so all JSON-LD `datePublished` and `dateCreated` fields include time and timezone offsets and skip invalid/empty dates.
  - Added `url` to `Person` (`author`), `Organization` (`publisher`), and `PublicationIssue` (`hasPart`) nodes across JSON-LD builders.
- **OJS 3.5+ `Announcement` Eloquent Compatibility**:
  - Replaced legacy `Announcement::getId()` and `getDatePosted()` calls in `EditorialThemePlugin.php` with `$announcement->id` and `$announcement->datePosted` (with `method_exists` fallbacks and `DateTimeInterface` handling), resolving `BadMethodCallException` crashes in `TemplateManager::display`.
- **WebMCP Timing (`js/webmcp.js`)**:
  - Moved `#editorialWebMcpData` parsing into `readPayload()` inside `registerAllTools()` so tools register reliably on `DOMContentLoaded` regardless of script load order.

## [1.3.0] - 2026-12-11

### Added
- **Enriched Multi-Type Schema.org JSON-LD (`indexSite.tpl` & `indexJournal.tpl`)**:
  - Upgraded `EditorialThemePlugin::buildSiteJsonLd()` and `buildJournalJsonLd()` to emit full connected `@graph` markup covering `Organization` (with `ImageObject` logo and `ContactPoint` editorial office), `WebSite` (`SearchAction` / `EntryPoint`), `CollectionPage`, `ItemList` / `ListItem` catalogs of public `Periodical` journals and current `PublicationIssue` entries, recent `ScholarlyArticle` nodes with `Person` authors (`authorNames` cached via `fetchRecentJournalArticles()`), optional `NewsArticle` homepage announcements, and `BreadcrumbList`, while excluding `restrictSiteAccess` and `PUBLISHING_MODE_NONE` journals.
  - Added site logo `og:image` fallback on `indexSite.tpl`, query-separator safety (`buildSearchUrlTemplate()`), and bumped cache keys to `editorial_theme_site_data_v5_{$locale}` and `editorial_theme_stats_v3_{$contextId}_{$locale}`.
- **Mobile Quick Actions Strip**:
  - Added a `lg:hidden` Quick Actions bar beneath the article metadata strip in `article_details.tpl` for immediate mobile PDF/Galley access and `#articleActionsCard` cite/share jump.
  - Promoted the `submissions.tpl` anchor TOC into a sticky horizontal pill rail on `< 1024px` (`order: -1`) via `.editorial-submissions-aside { display: contents; }`.

### Fixed
- **Mobile Layout, Wrapping & Touch Targets (`styles/input.css` & templates)**:
  - Fixed Stats Strip border divider geometry across 1-column, 2-column (`min-[440px]:grid-cols-2`), and 4-column (`sm:grid-cols-4`) layouts in `indexSite.tpl` and `indexJournal.tpl`.
  - Fixed invalid CSS `shrink: 0;` to `flex-shrink: 0;` in list-mode archive cards and separated the `max-width: 639px` mobile stack breakpoint.
  - Added wrapping guards for narrow viewports in `.editorial-util-user-nav` (with bounded dropdown positioning), `blockquote`/`td`/`th`/`caption`, `contact.tpl` email/phone pills, `issue_toc.tpl` metadata rows and section headings, and `about.tpl` identity cards.
  - Standardized `44px` (`2.75rem`) touch minimums on header icon buttons, mobile drawer sub-toggles/links, galley pills, pagination links, fallback citation buttons, search modal close control (`Close` on mobile / `ESC` on `sm+`), login/register toggles and links, sticky anchor chips (with subtle scroll-fade masks), and `env(safe-area-inset-*)` back-to-top spacing.
  - Bumped mobile form inputs and `<select>` controls to `16px` (`1rem`) to prevent iOS Safari auto-zoom, scaled down oversized mobile hero headings, and raised `10px` UI labels to `11px–12px`.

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
