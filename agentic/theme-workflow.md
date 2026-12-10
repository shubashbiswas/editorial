# Editorial Tailwind v4 Theme — Development Workflow

Design reference: AJDSI-style editorial journal layout (`Newsreader` serif headlines, `IBM Plex Sans` UI/body, `IBM Plex Mono` metadata/eyebrows, warm paper surfaces, OKLCH palette tokens, and split issue layout).

## 1. Build Commands

Run inside `C:\laragon\www\ojs\plugins\themes\editorial`:

```powershell
# Watch templates & CSS during development
npm run dev

# Production minified build (styles/dist/output.css)
npm run build
```

Verify PHP syntax after editing `EditorialThemePlugin.php`:

```powershell
php -l "C:\laragon\www\ojs\plugins\themes\editorial\EditorialThemePlugin.php"
```

## 2. File Map

| File | Purpose |
| :--- | :--- |
| `EditorialThemePlugin.php` | Registers theme options (`palette`, `heroHeadline`, `showStatsStrip`, `indexingList`), CSS/JS assets, menu areas, and Smarty variables (including journal-wide issue/article counts on `indexJournal.tpl`) via `TemplateManager::display` hook. |
| `styles/input.css` | Tailwind v4 entry (`@import "tailwindcss"`, `@plugin "@tailwindcss/typography"`), `@source` directives, OKLCH palette tokens, `--maxw: 1600px` / `--maxw-header: 1320px`, editorial prose & tables, auth shell, and plugin compatibility rules (`CreditPlugin`, `PflPlugin`, `CitationStyleLanguage`, `Viewcounter`, `OpenIDPlugin`, `RecommendByAuthor/Similarity`, `StaticPages`). |
| `styles/dist/output.css` | Compiled static stylesheet loaded by OJS (`$this->addStyle(...)`). Do not edit manually. |
| `js/main.js` | Mobile menu drawer, submenu keyboard/click handling, active nav highlighting, Ctrl+K/`/` search overlay, article reading progress bar & auto-TOC, share/cite actions, generic `"On This Page"` TOC, and archive grid/list/year controls. |
| `locale/en/locale.po` | English strings with `Plural-Forms` and `msgid_plural` support. |
| `templates/frontend/components/headerHead.tpl` | `<head>` tags and stylesheet/header injection. |
| `templates/frontend/components/header.tpl` | Top dark utility bar (OA badge, ISSNs, For Authors/Readers/Librarians, dynamic user menu), sticky glassmorphic masthead, single-logo-or-monogram brand lockup, search overlay, and full-screen mobile menu. |
| `templates/frontend/components/footer.tpl` | Sidebar wrapper (on non-full-width pages) and 5-column dark-ink editorial footer with indexing strip and OJS credits. |
| `templates/frontend/components/pagination.tpl` | Editorial previous/next and item-count pagination bar. |
| `templates/frontend/components/announcements.tpl` | Responsive announcements card grid. |
| `templates/frontend/pages/indexJournal.tpl` | Full-width journal landing page (asymmetric hero + cover card, indexing marquee, 4-column stats strip, current issue split layout, full-bleed For Authors / For Reviewers `.twoup`). |
| `templates/frontend/pages/indexSite.tpl` | Multi-journal publishing house landing page. |
| `templates/frontend/pages/article.tpl` | Full-width article wrapper with reading progress bar, breadcrumbs, and `Templates::Article::Footer::PageFooter` hook. |
| `templates/frontend/objects/article_details.tpl` | 3-column article landing page (metadata bar, sticky `"In This Article"` TOC, prose body, sticky actions/cite/share/galleys/metadata/plugins rail, preserving `<ul class="authors">` for `CreditPlugin` and `PflPlugin`). |
| `templates/frontend/pages/issue.tpl` | Full-width single/current issue landing header wrapping `issue_toc.tpl`. |
| `templates/frontend/pages/issueArchive.tpl` | Archive hero, grid/list toggle + year filter controls, and responsive issue cards with pagination. |
| `templates/frontend/objects/issue_summary.tpl` | Issue card with 3:4 cover (or dark-accent typographic fallback) supporting grid & list views. |
| `templates/frontend/objects/issue_toc.tpl` | Sticky issue metadata sidebar + section-grouped numbered article rows. |
| `templates/frontend/objects/article_summary.tpl` | Editorial numbered `.article-row` summary with galley download pills. |
| `templates/frontend/pages/search.tpl` | Search hero with big input, sticky left facets rail, numbered results, and styled pagination. |
| `templates/frontend/pages/submissions.tpl` | 2-column Author Guidelines, submission portal CTA card, checklist, section policies, copyright, and privacy layout. |
| `templates/frontend/pages/about.tpl` | About page hero with sticky `"On This Page"` auto-TOC and `.editorial-prose` body. |
| `templates/frontend/pages/editorialMasthead.tpl` | Editorial board & peer reviewer directory with initial avatars and ORCID badges (`editorialMastheadDisabled.tpl` fallback when disabled). |
| `templates/frontend/pages/editorialHistory.tpl` | Editorial service timeline and history prose. |
| `templates/frontend/pages/contact.tpl` | Numbered direct contact channels paired with dark editorial office/mailing card. |
| `templates/frontend/pages/privacy.tpl` | Privacy statement with sticky `"On This Page"` auto-TOC. |
| `templates/frontend/pages/information.tpl` | For Authors / Readers / Librarians info page (preserves `$contentOnly`). |
| `templates/frontend/pages/aboutThisPublishingSystem.tpl` | Editorial OJS software & journal information page. |
| `templates/frontend/pages/navigationMenuItemViewContent.tpl` | Custom navigation menu content page with sticky `"On This Page"` auto-TOC. |
| `templates/frontend/pages/announcements.tpl` & `announcement.tpl` | Announcements archive and single-notice reader pages (`objects/announcements_list.tpl`, `announcement_summary.tpl`, `announcement_full.tpl`). |
| `templates/frontend/pages/userLogin.tpl`, `userRegister.tpl`, `userLostPassword.tpl`, `userConfirmActivation.tpl`, `userRegisterComplete.tpl` | Split-shell editorial authentication pages preserving `userLoginForm`/`userRegisterForm` blocks, OpenID, ORCID, reCAPTCHA, and Altcha hooks. |
| `templates/frontend/pages/message.tpl`, `error.tpl`, `orcidAbout.tpl`, `subscriptions.tpl`, `catalogCategory.tpl` | Editorial status, error, ORCID info, subscription tables, and category listing pages. |

## 3. OJS 3.5 Guardrails for Agents

1. **Dynamic URLs only**: Always generate links with `{url ...}` in Smarty and `$request->getBaseUrl()` in PHP—never hardcode `scholarsjournal.net` or `http://ojs.test`.
2. **Protect user-authored HTML**: TinyMCE content (journal descriptions, abstracts, custom sidebar blocks, footer HTML) loses margins/bullets under Tailwind preflight—always wrap those blocks with Tailwind's `prose` class.
3. **Preserve `.pkp_screen_reader`**: Core OJS templates and plugins rely on `.pkp_screen_reader`; keep its visually-hidden rules in `styles/input.css`.
4. **Clear Smarty cache when templates change**: If `.tpl` edits don't show up immediately, clear `C:\laragon\www\ojs\cache\t_compile\*` and `C:\laragon\www\ojs\cache\frontEndCache\*`.
5. **Do not pass Tailwind through OJS LESS**: Register compiled `.css` directly with `$this->addStyle(...)`.

## 4. Theme Template Coverage

All primary reader-facing pages, editorial pages, announcements, authentication pages, and plugin hooks are implemented in `templates/frontend/`:

- **Core & Navigation**: `header.tpl`, `headerHead.tpl`, `footer.tpl`, `pagination.tpl`, `announcements.tpl`
- **Home & Discovery**: `indexJournal.tpl`, `indexSite.tpl`, `search.tpl`, `catalogCategory.tpl`
- **Issues & Articles**: `issue.tpl`, `issueArchive.tpl`, `issue_summary.tpl`, `issue_toc.tpl`, `article.tpl`, `article_details.tpl`, `article_summary.tpl`
- **Editorial & Journal Info**: `about.tpl`, `submissions.tpl`, `editorialMasthead.tpl`, `editorialHistory.tpl`, `contact.tpl`, `privacy.tpl`, `information.tpl`, `aboutThisPublishingSystem.tpl`, `navigationMenuItemViewContent.tpl`, `orcidAbout.tpl`, `subscriptions.tpl`
- **Announcements & System**: `announcements.tpl`, `announcement.tpl`, `announcements_list.tpl`, `announcement_summary.tpl`, `announcement_full.tpl`, `message.tpl`, `error.tpl`
- **Auth & Accounts**: `userLogin.tpl`, `userRegister.tpl`, `userLostPassword.tpl`, `userConfirmActivation.tpl`, `userRegisterComplete.tpl`
