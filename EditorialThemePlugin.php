<?php

/**
 * @file plugins/themes/editorial/EditorialThemePlugin.php
 *
 * @class EditorialThemePlugin
 *
 * @ingroup plugins_themes_editorial
 *
 * @brief Modern Tailwind v4 editorial theme for OJS 3.5.
 */

namespace APP\plugins\themes\editorial;

use APP\core\Application;
use APP\core\Request;
use APP\facades\Repo;
use APP\issue\Issue;
use APP\journal\Journal;
use APP\journal\JournalDAO;
use APP\publication\Publication;
use APP\submission\Collector as SubmissionCollector;
use APP\submission\Submission;
use APP\template\TemplateManager;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use PKP\config\Config;
use PKP\context\Context;
use PKP\core\PKPApplication;
use PKP\core\PKPSessionGuard;
use PKP\db\DAORegistry;
use PKP\decision\Collector as DecisionCollector;
use PKP\decision\Decision;
use PKP\facades\Locale;
use PKP\i18n\LocaleConversion;
use PKP\i18n\LocaleMetadata;
use PKP\plugins\Hook;
use PKP\plugins\PluginRegistry;
use PKP\submission\PKPSubmission;
use PKP\submission\reviewAssignment\ReviewAssignment;

class EditorialThemePlugin extends \PKP\plugins\ThemePlugin
{
    public const VALID_PALETTES = ['navy', 'emerald', 'oxblood', 'ink'];
    public const VALID_COLOR_MODES = ['light', 'auto', 'dark'];
    public const VALID_STATS_OPTIONS = ['none', 'bar', 'line'];
    public const VALID_SIDEBAR_PLACEMENTS = ['band', 'drawer', 'both', 'none'];

    /**
     * @copydoc ThemePlugin::isActive()
     */
    public function isActive()
    {
        if (PKPSessionGuard::isSessionDisable()) {
            return true;
        }
        return parent::isActive();
    }

    /**
     * Initialize the theme's options, styles, scripts, menu areas, and template hooks.
     */
    public function init()
    {
        $this->addOption('palette', 'FieldOptions', [
            'type' => 'radio',
            'label' => __('plugins.themes.editorial.option.palette.label'),
            'description' => __('plugins.themes.editorial.option.palette.description'),
            'options' => [
                [
                    'value' => 'navy',
                    'label' => __('plugins.themes.editorial.option.palette.navy'),
                ],
                [
                    'value' => 'emerald',
                    'label' => __('plugins.themes.editorial.option.palette.emerald'),
                ],
                [
                    'value' => 'oxblood',
                    'label' => __('plugins.themes.editorial.option.palette.oxblood'),
                ],
                [
                    'value' => 'ink',
                    'label' => __('plugins.themes.editorial.option.palette.ink'),
                ],
            ],
            'default' => 'navy',
        ]);

        $this->addOption('heroHeadline', 'FieldText', [
            'label' => __('plugins.themes.editorial.option.heroHeadline.label'),
            'description' => __('plugins.themes.editorial.option.heroHeadline.description'),
            'default' => '',
        ]);

        $this->addOption('showStatsStrip', 'FieldOptions', [
            'label' => __('plugins.themes.editorial.option.showStatsStrip.label'),
            'options' => [
                [
                    'value' => true,
                    'label' => __('plugins.themes.editorial.option.showStatsStrip.option'),
                ],
            ],
            'default' => true,
        ]);

        $this->addOption('indexingList', 'FieldText', [
            'label' => __('plugins.themes.editorial.option.indexingList.label'),
            'description' => __('plugins.themes.editorial.option.indexingList.description'),
            'default' => 'Google Scholar, Crossref, OAI-PMH',
        ]);

        $this->addOption('displayStats', 'FieldOptions', [
            'type' => 'radio',
            'label' => __('plugins.themes.editorial.option.displayStats.label'),
            'description' => __('plugins.themes.editorial.option.displayStats.description'),
            'options' => [
                [
                    'value' => 'none',
                    'label' => __('plugins.themes.editorial.option.displayStats.none'),
                ],
                [
                    'value' => 'bar',
                    'label' => __('plugins.themes.editorial.option.displayStats.bar'),
                ],
                [
                    'value' => 'line',
                    'label' => __('plugins.themes.editorial.option.displayStats.line'),
                ],
            ],
            'default' => 'none',
        ]);

        $this->addOption('colorMode', 'FieldOptions', [
            'type' => 'radio',
            'label' => __('plugins.themes.editorial.option.colorMode.label'),
            'description' => __('plugins.themes.editorial.option.colorMode.description'),
            'options' => [
                [
                    'value' => 'light',
                    'label' => __('plugins.themes.editorial.option.colorMode.light'),
                ],
                [
                    'value' => 'auto',
                    'label' => __('plugins.themes.editorial.option.colorMode.auto'),
                ],
                [
                    'value' => 'dark',
                    'label' => __('plugins.themes.editorial.option.colorMode.dark'),
                ],
            ],
            'default' => 'light',
        ]);

        $this->addOption('showPolicySummary', 'FieldOptions', [
            'label' => __('plugins.themes.editorial.option.showPolicySummary.label'),
            'options' => [
                [
                    'value' => true,
                    'label' => __('plugins.themes.editorial.option.showPolicySummary.option'),
                ],
            ],
            'default' => true,
        ]);

        $this->addOption('ethicsStatement', 'FieldTextarea', [
            'label' => __('plugins.themes.editorial.option.ethicsStatement.label'),
            'description' => __('plugins.themes.editorial.option.ethicsStatement.description'),
            'size' => 'large',
            'default' => '',
        ]);

        $this->addOption('apcStatement', 'FieldText', [
            'label' => __('plugins.themes.editorial.option.apcStatement.label'),
            'description' => __('plugins.themes.editorial.option.apcStatement.description'),
            'default' => '',
        ]);

        $this->addOption('showArticleTimeline', 'FieldOptions', [
            'label' => __('plugins.themes.editorial.option.showArticleTimeline.label'),
            'options' => [
                [
                    'value' => true,
                    'label' => __('plugins.themes.editorial.option.showArticleTimeline.option'),
                ],
            ],
            'default' => true,
        ]);

        $this->addOption('sidebarPlacement', 'FieldOptions', [
            'type' => 'radio',
            'label' => __('plugins.themes.editorial.option.sidebarPlacement.label'),
            'description' => __('plugins.themes.editorial.option.sidebarPlacement.description'),
            'options' => [
                [
                    'value' => 'band',
                    'label' => __('plugins.themes.editorial.option.sidebarPlacement.band'),
                ],
                [
                    'value' => 'drawer',
                    'label' => __('plugins.themes.editorial.option.sidebarPlacement.drawer'),
                ],
                [
                    'value' => 'both',
                    'label' => __('plugins.themes.editorial.option.sidebarPlacement.both'),
                ],
                [
                    'value' => 'none',
                    'label' => __('plugins.themes.editorial.option.sidebarPlacement.none'),
                ],
            ],
            'default' => 'band',
        ]);

        $this->addOption('hideSidebarMobile', 'FieldOptions', [
            'label' => __('plugins.themes.editorial.option.hideSidebarMobile.label'),
            'description' => __('plugins.themes.editorial.option.hideSidebarMobile.description'),
            'options' => [
                [
                    'value' => true,
                    'label' => __('plugins.themes.editorial.option.hideSidebarMobile.option'),
                ],
            ],
            'default' => false,
        ]);

        $this->addOption('showEditorialMetrics', 'FieldOptions', [
            'label' => __('plugins.themes.editorial.option.showEditorialMetrics.label'),
            'options' => [
                [
                    'value' => true,
                    'label' => __('plugins.themes.editorial.option.showEditorialMetrics.option'),
                ],
            ],
            'default' => false,
        ]);

        $this->addOption('organizationPhone', 'FieldText', [
            'label' => __('plugins.themes.editorial.option.organizationPhone.label'),
            'description' => __('plugins.themes.editorial.option.organizationPhone.description'),
            'default' => '',
        ]);

        $this->addOption('organizationAddress', 'FieldText', [
            'label' => __('plugins.themes.editorial.option.organizationAddress.label'),
            'description' => __('plugins.themes.editorial.option.organizationAddress.description'),
            'default' => '',
        ]);

        $this->addOption('organizationSameAs', 'FieldTextarea', [
            'label' => __('plugins.themes.editorial.option.organizationSameAs.label'),
            'description' => __('plugins.themes.editorial.option.organizationSameAs.description'),
            'default' => '',
        ]);

        $this->addOption('parentOrganizationName', 'FieldText', [
            'label' => __('plugins.themes.editorial.option.parentOrganizationName.label'),
            'description' => __('plugins.themes.editorial.option.parentOrganizationName.description'),
            'default' => '',
        ]);

        $this->addOption('parentOrganizationUrl', 'FieldText', [
            'label' => __('plugins.themes.editorial.option.parentOrganizationUrl.label'),
            'description' => __('plugins.themes.editorial.option.parentOrganizationUrl.description'),
            'default' => '',
        ]);

        $this->addOption('organizationLegalName', 'FieldText', [
            'label' => __('plugins.themes.editorial.option.organizationLegalName.label'),
            'description' => __('plugins.themes.editorial.option.organizationLegalName.description'),
            'default' => '',
        ]);

        $this->addOption('organizationFoundingDate', 'FieldText', [
            'label' => __('plugins.themes.editorial.option.organizationFoundingDate.label'),
            'description' => __('plugins.themes.editorial.option.organizationFoundingDate.description'),
            'default' => '',
        ]);

        $this->addOption('publishingPrinciplesUrl', 'FieldText', [
            'label' => __('plugins.themes.editorial.option.publishingPrinciplesUrl.label'),
            'description' => __('plugins.themes.editorial.option.publishingPrinciplesUrl.description'),
            'default' => '',
        ]);

        $this->addOption('correctionsPolicyUrl', 'FieldText', [
            'label' => __('plugins.themes.editorial.option.correctionsPolicyUrl.label'),
            'description' => __('plugins.themes.editorial.option.correctionsPolicyUrl.description'),
            'default' => '',
        ]);

        $this->addOption('ethicsPolicyUrl', 'FieldText', [
            'label' => __('plugins.themes.editorial.option.ethicsPolicyUrl.label'),
            'description' => __('plugins.themes.editorial.option.ethicsPolicyUrl.description'),
            'default' => '',
        ]);

        // Load compiled Tailwind v4 stylesheet (Google Fonts are loaded non-blockingly in headerHead.tpl)
        $this->addStyle('editorial-tailwind', 'styles/dist/output.css');

        // Load FontAwesome for icons emitted by core/plugin templates
        $request = Application::get()->getRequest();
        $this->addStyle(
            'fontAwesome',
            $request->getBaseUrl() . '/lib/pkp/styles/fontawesome/fontawesome.css',
            ['baseUrl' => '']
        );

        // Load jQuery for compatibility with core/plugin frontend scripts (theme scripts are deferred in footer.tpl)
        $min = Config::getVar('general', 'enable_minified') ? '.min' : '';
        $this->addScript('jQuery', $request->getBaseUrl() . '/js/build/jquery/jquery' . $min . '.js', ['baseUrl' => '']);

        // Register navigation menu areas
        $this->addMenuArea(['primary', 'user']);

        // Expose normalized theme variables and SEO/schema metadata to Smarty templates
        Hook::add('TemplateManager::display', $this->assignThemeTemplateData(...));
        Hook::add('SitemapHandler::createJournalSitemap', $this->enrichJournalSitemapLastmod(...));
        Hook::add('NavigationMenus::displaySettings', $this->resolveNavigationMenuDisplaySettings(...));
        Hook::add('Templates::Common::Sidebar', $this->resolveSidebarHtmlLinks(...), Hook::SEQUENCE_LAST);
    }

    /**
     * Pass theme option data, compliance summaries, and SEO/schema headers to Smarty templates.
     */
    public function assignThemeTemplateData(string $hookName, array $args): bool
    {
        /** @var TemplateManager $templateMgr */
        $templateMgr = $args[0];
        $template = (string) ($args[1] ?? '');

        $palette = $this->getOption('palette');
        if (!in_array($palette, self::VALID_PALETTES, true)) {
            $palette = 'navy';
        }

        $colorMode = $this->getOption('colorMode');
        if (!in_array($colorMode, self::VALID_COLOR_MODES, true)) {
            $colorMode = 'light';
        }

        $sidebarPlacement = $this->getOption('sidebarPlacement');
        if (!in_array($sidebarPlacement, self::VALID_SIDEBAR_PLACEMENTS, true)) {
            $sidebarPlacement = 'band';
        }

        $request = Application::get()->getRequest();
        $context = $request->getContext();
        $contextId = $context ? (int) $context->getId() : PKPApplication::SITE_CONTEXT_ID;

        $hasPfl = $this->isPluginEnabled('generic', 'pflplugin', $contextId);
        $hasCredit = $this->isPluginEnabled('generic', 'creditplugin', $contextId);
        $hasCsl = $this->isPluginEnabled('generic', 'citationstylelanguageplugin', $contextId);
        $hasGoogleScholar = $this->isPluginEnabled('generic', 'googlescholarplugin', $contextId);
        $hasPln = $this->isPluginEnabled('generic', 'plnplugin', $contextId);
        $hasLanguageToggle = $this->isPluginEnabled('blocks', 'languagetoggleblockplugin', $contextId);

        $indexingItems = $this->parseIndexingItems($request, $context, $hasPln);
        $countries = $this->getCountryMap();

        $appVersion = PKPSessionGuard::isSessionDisable()
            ? ''
            : (string) (Application::get()->getCurrentVersion()?->getVersionString() ?? '');

        $data = [
            'editorialThemePath' => $this->getPluginPath(),
            'editorialAssetVersion' => $appVersion,
            'editorialFontsUrl' => 'https://fonts.googleapis.com/css2?family=Newsreader:ital,opsz,wght@0,6..72,400..700;1,6..72,400..500&family=IBM+Plex+Sans:wght@400;500;600;700&family=IBM+Plex+Mono:wght@400;500&display=swap',
            'editorialPalette' => $palette,
            'editorialColorMode' => $colorMode,
            'editorialSidebarPlacement' => $sidebarPlacement,
            'editorialHideSidebarMobile' => $this->isOptionEnabled('hideSidebarMobile', false),
            'editorialHeroHeadline' => trim((string) $this->getOption('heroHeadline')),
            'editorialShowStatsStrip' => $this->isOptionEnabled('showStatsStrip', true),
            'editorialShowPolicySummary' => $this->isOptionEnabled('showPolicySummary', true),
            'editorialShowArticleTimeline' => $this->isOptionEnabled('showArticleTimeline', true),
            'editorialIndexingItems' => $indexingItems,
            'editorialCountries' => $countries,
            'editorialHasPfl' => $hasPfl,
            'editorialHasCredit' => $hasCredit,
            'editorialHasCsl' => $hasCsl,
            'editorialHasGoogleScholar' => $hasGoogleScholar,
            'editorialHasPln' => $hasPln,
            'editorialSiteLinks' => $this->getSiteCustomPageLinks($request),
            'editorialParentOrgName' => $this->getSiteInheritedOption('parentOrganizationName', $contextId),
            'editorialParentOrgUrl' => $this->sanitizeHttpUrl($this->getSiteInheritedOption('parentOrganizationUrl', $contextId)) ?? '',
            'editorialLegalName' => $this->getSiteInheritedOption('organizationLegalName', $contextId),
            'editorialFoundingDate' => $this->getSiteInheritedOption('organizationFoundingDate', $contextId),
        ];

        $locale = Locale::getLocale();
        if ($hasLanguageToggle && !$request->isPost()) {
            $supportedLocales = $context
                ? $context->getSupportedLocales()
                : $request->getSite()?->getSupportedLocales();
            $languageLocales = Locale::getFormattedDisplayNames(
                $supportedLocales,
                Locale::getLocales(),
                LocaleMetadata::LANGUAGE_LOCALE_ONLY
            );
            if (count($languageLocales) > 1) {
                $data['editorialLanguageLocales'] = $languageLocales;
                $data['editorialCurrentLocale'] = $locale;
            }
        }
        $siteData = null;
        $journalSummary = null;

        if ($context) {
            $policyData = $this->buildJournalComplianceData($request, $context, $countries, $hasPln);
            foreach (['licenseTerms', 'copyrightNotice', 'reviewGuidelines', 'competingInterestsPolicy'] as $policyHtmlKey) {
                if (!empty($policyData[$policyHtmlKey]) && is_string($policyData[$policyHtmlKey])) {
                    $policyData[$policyHtmlKey] = $this->resolvePortableHtmlUrls($request, $policyData[$policyHtmlKey]);
                }
            }
            $data['editorialPolicy'] = $policyData;
            $data['editorialAccessLabel'] = $policyData['accessBadgeLabel'];
            $data['editorialReviewLabel'] = $policyData['reviewBadgeLabel'];
            $data['editorialJournalCustomPages'] = $this->getJournalCustomPageLinks($request, $context);

            if ($this->isFrontendPageTemplate($template)) {
                $journalSummary = $this->getCachedJournalSummary(
                    $contextId,
                    (string) $context->getPath(),
                    trim((string) ($context->getLocalizedAcronym() ?: $context->getPath())),
                    trim((string) $context->getLocalizedName()),
                    $locale
                );
            }

            if ($template === 'frontend/pages/indexJournal.tpl') {
                $stats = $journalSummary ?? $this->rememberCached(
                    "editorial_theme_stats_{$contextId}",
                    300,
                    fn (): array => $this->computeJournalStats($contextId)
                );
                $data['editorialTotalIssues'] = $stats['issues'];
                $data['editorialTotalArticles'] = $stats['articles'];
                if ($this->isOptionEnabled('showEditorialMetrics', false) && !$hasPfl) {
                    $data['editorialJournalMetrics'] = $this->rememberCached(
                        "editorial_theme_metrics_{$contextId}",
                        300,
                        fn (): array => $this->computeEditorialMetrics($contextId)
                    );
                }
            } elseif ($template === 'frontend/pages/about.tpl') {
                $data['editorialAboutHtml'] = $this->resolvePortableHtmlUrls($request, (string) $context->getLocalizedData('about'));
                if ($this->isOptionEnabled('showEditorialMetrics', false) && !$hasPfl) {
                    $data['editorialJournalMetrics'] = $this->rememberCached(
                        "editorial_theme_metrics_{$contextId}",
                        300,
                        fn (): array => $this->computeEditorialMetrics($contextId)
                    );
                }
            } elseif ($template === 'frontend/pages/submissions.tpl') {
                $data['editorialAuthorGuidelines'] = $this->resolvePortableHtmlUrls($request, (string) $context->getLocalizedData('authorGuidelines'));
            } elseif ($template === 'frontend/pages/article.tpl') {
                $article = $templateMgr->getTemplateVars('article');
                $publication = $templateMgr->getTemplateVars('publication');
                $issue = $templateMgr->getTemplateVars('issue');
                if ($article instanceof Submission && $publication instanceof Publication) {
                    $articleData = $this->buildArticleTemplateData(
                        $request,
                        $context,
                        $article,
                        $publication,
                        $issue instanceof Issue ? $issue : null,
                        $countries
                    );
                    $data = array_merge($data, $articleData);
                }
            }
        } else {
            $siteData = $this->rememberCached("editorial_theme_site_data_v7_{$locale}", 300, $this->computeSiteData(...));
            $data['editorialSiteNavJournals'] = $siteData['navJournals'];
            $data['editorialAccessLabel'] = __('plugins.themes.editorial.openAccess');
            $data['editorialReviewLabel'] = __('plugins.themes.editorial.peerReviewed');
            $site = $request->getSite();
            if ($site) {
                $data['editorialSiteContactName'] = trim((string) $site->getLocalizedData('contactName'));
                $data['editorialSiteContactEmail'] = trim((string) $site->getLocalizedData('contactEmail'));
                $data['editorialSiteAnnouncementsEnabled'] = (bool) $site->getData('enableAnnouncements');
            }
            $siteContactSlugExists = $this->rememberCached(
                'editorial_site_contact_page_exists',
                300,
                static fn (): array => [
                    'exists' => DB::table('navigation_menu_items')
                        ->whereNull('context_id')
                        ->where('type', 'NMI_TYPE_CUSTOM')
                        ->where('path', 'contact-publisher')
                        ->exists(),
                ]
            )['exists'] ?? false;
            if ($siteContactSlugExists) {
                $data['editorialSiteContactUrl'] = $request->getDispatcher()->url(
                    $request,
                    PKPApplication::ROUTE_PAGE,
                    'index',
                    'contact-publisher'
                );
            } else {
                foreach ((array) ($siteData['journalsMeta'] ?? []) as $jMeta) {
                    if (!empty($jMeta['isRestricted']) || !empty($jMeta['noPublish']) || empty($jMeta['path'])) {
                        continue;
                    }
                    $data['editorialSiteContactUrl'] = $request->getDispatcher()->url(
                        $request,
                        PKPApplication::ROUTE_PAGE,
                        (string) $jMeta['path'],
                        'about',
                        'contact'
                    );
                    break;
                }
            }
            if ($template === 'frontend/pages/indexSite.tpl') {
                $data['editorialSiteJournalCount'] = $siteData['journalCount'];
                $data['editorialSiteTotalIssues'] = $siteData['totalIssues'];
                $data['editorialSiteTotalArticles'] = $siteData['totalArticles'];
                $data['editorialSiteJournals'] = $siteData['journalsMeta'];
                $data['editorialSiteLatestArticles'] = $siteData['latestArticles'];
            }
        }

        if ($this->isFrontendPageTemplate($template)) {
            $webMcpPayload = $this->buildWebMcpPayload($request, $context, $template, $templateMgr, $data, $siteData, $journalSummary);
            if ($webMcpPayload !== null) {
                $encodedWebMcp = $this->encodeSafeJson($webMcpPayload);
                if ($encodedWebMcp !== null) {
                    $data['editorialWebMcpJson'] = $encodedWebMcp;
                }
            }
        }

        $this->resolvePortableTemplateVars($request, $templateMgr);
        $templateMgr->assign($data);

        if ($this->isFrontendPageTemplate($template)) {
            $this->applyPageSeoAndSchema($templateMgr, $template, $request, $context, $data, $journalSummary);
        }

        return false;
    }

    /**
     * Determine whether the displayed template represents a full reader-facing frontend page.
     */
    private function isFrontendPageTemplate(string $template): bool
    {
        if ($template === '' || str_contains($template, 'display.tpl')) {
            return false;
        }
        return str_starts_with($template, 'frontend/pages/')
            || str_contains($template, 'staticPages')
            || str_contains($template, 'indexingPageManager')
            || str_contains($template, 'journalMetrics')
            || str_ends_with($template, 'template-grid.tpl')
            || str_ends_with($template, 'publicpage.tpl')
            || str_ends_with($template, ':content.tpl')
            || str_ends_with($template, '/content.tpl');
    }

    /**
     * Check whether a plugin in the given category is enabled for the active context.
     */
    private function isPluginEnabled(string $category, string $pluginClassOrName, ?int $contextId = null): bool
    {
        try {
            $plugins = PluginRegistry::loadCategory($category, true, $contextId);
            $needle = strtolower($pluginClassOrName);
            foreach ($plugins as $key => $plugin) {
                if (!$plugin || !$plugin->getEnabled($contextId)) {
                    continue;
                }
                if (
                    strtolower((string) $key) === $needle
                    || strtolower((string) $plugin->getName()) === $needle
                    || str_ends_with(strtolower($plugin::class), '\\' . $needle)
                ) {
                    return true;
                }
            }
        } catch (\Throwable) {
            return false;
        }
        return false;
    }

    /**
     * Parse indexingList ("Label | URL, Label2") and append detected OJS preservation & OAI endpoints.
     *
     * @return array<int, array{label: string, url: ?string}>
     */
    private function parseIndexingItems(Request $request, ?Context $context, bool $hasPln): array
    {
        $raw = (string) ($this->getOption('indexingList') ?: 'Google Scholar, Crossref, OAI-PMH');
        $items = [];
        $seenLabels = [];

        foreach (explode(',', $raw) as $part) {
            $part = trim($part);
            if ($part === '') {
                continue;
            }
            $label = $part;
            $url = null;
            if (str_contains($part, '|')) {
                [$rawLabel, $rawUrl] = array_pad(explode('|', $part, 2), 2, '');
                $label = trim($rawLabel);
                $url = $this->sanitizeHttpUrl($rawUrl);
            }
            if ($label === '') {
                continue;
            }
            $key = strtolower($label);
            if (isset($seenLabels[$key])) {
                continue;
            }
            $seenLabels[$key] = true;
            $items[] = ['label' => $label, 'url' => $url];
        }

        if ($context instanceof Context) {
            $dispatcher = $request->getDispatcher();
            $autoEntries = [];

            if ($context->getData('enableLockss')) {
                $autoEntries[] = [
                    'label' => 'LOCKSS',
                    'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $context->getPath(), 'gateway', 'lockss'),
                ];
            }
            if ($context->getData('enableClockss')) {
                $autoEntries[] = [
                    'label' => 'CLOCKSS',
                    'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $context->getPath(), 'gateway', 'clockss'),
                ];
            }
            if ($hasPln) {
                $autoEntries[] = [
                    'label' => 'PKP PN',
                    'url' => 'https://pkp.sfu.ca/pkp-pn/',
                ];
            }
            if ($context->getData('enableOai')) {
                $autoEntries[] = [
                    'label' => 'OAI-PMH',
                    'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $context->getPath(), 'oai'),
                ];
            }

            foreach ($autoEntries as $entry) {
                $key = strtolower($entry['label']);
                if (isset($seenLabels[$key])) {
                    // Upgrade unlinked manual entry with the real endpoint URL
                    foreach ($items as &$existing) {
                        if (strtolower($existing['label']) === $key && empty($existing['url']) && !empty($entry['url'])) {
                            $existing['url'] = $entry['url'];
                        }
                    }
                    unset($existing);
                    continue;
                }
                $seenLabels[$key] = true;
                $items[] = $entry;
            }
        }

        return $items;
    }

    /**
     * Build structured DOAJ / Scopus / COPE journal compliance data from OJS settings & theme options.
     */
    private function buildJournalComplianceData(Request $request, Context $context, array $countries, bool $hasPln): array
    {
        $dispatcher = $request->getDispatcher();
        $publishingMode = (int) ($context->getData('publishingMode') ?? Journal::PUBLISHING_MODE_OPEN);
        $delayedMonths = (int) ($context->getData('delayedOpenAccessDuration') ?? 0);

        $isOpenAccess = $publishingMode === Journal::PUBLISHING_MODE_OPEN;
        $isDelayedOa = $publishingMode === Journal::PUBLISHING_MODE_SUBSCRIPTION && $delayedMonths > 0;
        if ($isOpenAccess) {
            $accessBadge = __('plugins.themes.editorial.openAccess');
            $accessSummary = __('plugins.themes.editorial.policy.access.immediateOa');
        } elseif ($isDelayedOa) {
            $accessBadge = __('plugins.themes.editorial.delayedOpenAccess');
            $accessSummary = __('plugins.themes.editorial.policy.access.delayedOa', ['months' => $delayedMonths]);
        } elseif ($publishingMode === Journal::PUBLISHING_MODE_SUBSCRIPTION) {
            $accessBadge = __('plugins.themes.editorial.subscriptionAccess');
            $accessSummary = __('plugins.themes.editorial.policy.access.subscription');
        } else {
            $accessBadge = __('plugins.themes.editorial.onlineArchive');
            $accessSummary = __('plugins.themes.editorial.policy.access.archive');
        }

        $reviewMode = (int) ($context->getData('defaultReviewMode') ?? ReviewAssignment::SUBMISSION_REVIEW_METHOD_DOUBLEANONYMOUS);
        $reviewBadge = match ($reviewMode) {
            ReviewAssignment::SUBMISSION_REVIEW_METHOD_ANONYMOUS => __('plugins.themes.editorial.reviewMode.anonymous'),
            ReviewAssignment::SUBMISSION_REVIEW_METHOD_OPEN => __('plugins.themes.editorial.reviewMode.open'),
            default => __('plugins.themes.editorial.reviewMode.doubleAnonymous'),
        };

        $paymentsEnabled = (bool) $context->getData('paymentsEnabled');
        $pubFee = (float) ($context->getData('publicationFee') ?? 0);
        $subFee = (float) ($context->getData('submissionFee') ?? 0);
        $currency = trim((string) ($context->getData('currency') ?? ''));
        $customApc = trim((string) $this->getOption('apcStatement'));

        if ($customApc !== '') {
            $apcSummary = $customApc;
            $hasApcFee = $paymentsEnabled && ($pubFee > 0 || $subFee > 0);
        } elseif ($paymentsEnabled && ($pubFee > 0 || $subFee > 0)) {
            $parts = [];
            if ($subFee > 0) {
                $parts[] = __('plugins.themes.editorial.policy.apc.submissionFee', [
                    'amount' => number_format($subFee, 2) . ($currency !== '' ? ' ' . $currency : ''),
                ]);
            }
            if ($pubFee > 0) {
                $parts[] = __('plugins.themes.editorial.policy.apc.publicationFee', [
                    'amount' => number_format($pubFee, 2) . ($currency !== '' ? ' ' . $currency : ''),
                ]);
            }
            $apcSummary = implode(' · ', $parts);
            $hasApcFee = true;
        } else {
            $apcSummary = $isOpenAccess
                ? __('plugins.themes.editorial.policy.apc.diamondOa')
                : __('plugins.themes.editorial.policy.apc.noFees');
            $hasApcFee = false;
        }

        $licenseUrl = $this->sanitizeHttpUrl((string) $context->getData('licenseUrl'));
        $ccBadge = $licenseUrl ? Application::get()->getCCLicenseBadge($licenseUrl) : null;
        $copyrightHolderType = (string) ($context->getData('copyrightHolderType') ?? '');
        $copyrightHolderLabel = match ($copyrightHolderType) {
            'author' => __('plugins.themes.editorial.policy.copyright.authorRetains'),
            'context' => __('plugins.themes.editorial.policy.copyright.journalRetains', ['journal' => $context->getLocalizedName()]),
            'other' => trim((string) $context->getLocalizedData('copyrightHolderOther')) ?: __('plugins.themes.editorial.policy.copyright.other'),
            default => '',
        };

        $countryCode = strtoupper(trim((string) $context->getData('country')));
        $countryName = $countries[$countryCode] ?? $countryCode;

        $printIssn = trim((string) $context->getData('printIssn'));
        $onlineIssn = trim((string) $context->getData('onlineIssn'));

        return [
            'isOpenAccess' => $isOpenAccess,
            'isDelayedOa' => $isDelayedOa,
            'accessBadgeLabel' => $accessBadge,
            'accessSummary' => $accessSummary,
            'reviewMode' => $reviewMode,
            'reviewBadgeLabel' => $reviewBadge,
            'numReviewsPerSubmission' => (int) ($context->getData('numReviewsPerSubmission') ?? 0),
            'numWeeksPerReview' => (int) ($context->getData('numWeeksPerReview') ?? 0),
            'reviewGuidelines' => trim((string) $context->getLocalizedData('reviewGuidelines')),
            'competingInterestsPolicy' => trim((string) $context->getLocalizedData('competingInterests')),
            'requireAuthorCi' => (bool) $context->getData('requireAuthorCompetingInterests'),
            'dataAvailabilitySetting' => (string) ($context->getData('dataAvailability') ?? ''),
            'ethicsStatement' => trim((string) $this->getOption('ethicsStatement')),
            'apcSummary' => $apcSummary,
            'hasApcFee' => $hasApcFee,
            'licenseUrl' => $licenseUrl,
            'ccBadge' => $ccBadge,
            'licenseTerms' => trim((string) $context->getLocalizedData('licenseTerms')),
            'copyrightNotice' => trim((string) $context->getLocalizedData('copyrightNotice')),
            'copyrightHolderLabel' => $copyrightHolderLabel,
            'publisherName' => trim((string) $context->getData('publisherInstitution')),
            'publisherUrl' => $this->sanitizeHttpUrl((string) $context->getData('publisherUrl')),
            'countryName' => $countryName,
            'printIssn' => $printIssn,
            'onlineIssn' => $onlineIssn,
            'printIssnPortalUrl' => $printIssn !== '' ? 'https://portal.issn.org/resource/ISSN/' . rawurlencode($printIssn) : null,
            'onlineIssnPortalUrl' => $onlineIssn !== '' ? 'https://portal.issn.org/resource/ISSN/' . rawurlencode($onlineIssn) : null,
            'lockssEnabled' => (bool) $context->getData('enableLockss'),
            'lockssUrl' => $context->getData('enableLockss')
                ? $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $context->getPath(), 'gateway', 'lockss')
                : null,
            'clockssEnabled' => (bool) $context->getData('enableClockss'),
            'clockssUrl' => $context->getData('enableClockss')
                ? $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $context->getPath(), 'gateway', 'clockss')
                : null,
            'plnEnabled' => $hasPln,
            'oaiEnabled' => (bool) $context->getData('enableOai'),
            'oaiUrl' => $context->getData('enableOai')
                ? $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $context->getPath(), 'oai')
                : null,
        ];
    }

    /**
     * Build article provenance timeline, native metadata, author metadata, and fallback citation data.
     */
    private function buildArticleTemplateData(
        Request $request,
        Context $context,
        Submission $article,
        Publication $publication,
        ?Issue $issue,
        array $countries
    ): array {
        $submissionId = (int) $article->getId();
        $datePublished = (string) ($publication->getData('datePublished') ?? '');
        $dateSubmitted = (string) ($article->getData('dateSubmitted') ?? '');

        $dateAccepted = $this->rememberCached(
            "editorial_article_accepted_{$submissionId}",
            300,
            function () use ($submissionId): array {
                $acceptedDecision = Repo::decision()->getCollector()
                    ->filterBySubmissionIds([$submissionId])
                    ->filterByDecisionTypes([Decision::ACCEPT])
                    ->orderBy(DecisionCollector::ORDERBY_DATE_DECIDED, DecisionCollector::ORDER_DIR_ASC)
                    ->getMany()
                    ->first();

                return ['dateAccepted' => $acceptedDecision ? (string) $acceptedDecision->getData('dateDecided') : ''];
            }
        )['dateAccepted'] ?? '';

        $pubTs = $datePublished !== '' ? strtotime($datePublished) : false;
        $subTs = $dateSubmitted !== '' ? strtotime($dateSubmitted) : false;
        $accTs = $dateAccepted !== '' ? strtotime($dateAccepted) : false;

        // Guard against QuickSubmit / back-issue imports where submitted/accepted dates post-date publication
        $validSubmitted = ($subTs !== false && ($pubTs === false || $subTs <= $pubTs + 86400)) ? $dateSubmitted : '';
        $validAccepted = ($accTs !== false && ($pubTs === false || $accTs <= $pubTs + 86400) && ($subTs === false || $accTs >= $subTs - 86400))
            ? $dateAccepted
            : '';

        $turnaroundDays = null;
        if ($validSubmitted !== '' && $pubTs !== false && $subTs !== false && $pubTs >= $subTs) {
            $turnaroundDays = (int) round(($pubTs - $subTs) / 86400);
        }

        $agencies = [];
        foreach ((array) $publication->getLocalizedData('supportingAgencies') as $agency) {
            if (is_array($agency)) {
                $name = trim((string) ($agency['name'] ?? ''));
                if ($name !== '') {
                    $agencies[] = [
                        'name' => $name,
                        'identifier' => trim((string) ($agency['identifier'] ?? '')),
                        'source' => trim((string) ($agency['source'] ?? '')),
                    ];
                }
            } elseif (is_string($agency) && trim($agency) !== '') {
                $agencies[] = ['name' => trim($agency), 'identifier' => '', 'source' => ''];
            }
        }

        $extractVocab = static function ($rawList): array {
            $out = [];
            foreach ((array) $rawList as $item) {
                $name = is_array($item) ? trim((string) ($item['name'] ?? '')) : trim((string) $item);
                if ($name !== '') {
                    $out[] = $name;
                }
            }
            return $out;
        };

        $primaryContactId = (int) ($publication->getData('primaryContactId') ?? 0);
        $authors = $publication->getData('authors') ?? [];
        $authorMeta = [];
        $authorNames = [];
        $risAuthors = [];
        $bibAuthors = [];
        $hasCompetingInterests = false;

        foreach ($authors as $author) {
            $authorId = (int) $author->getId();
            $countryCode = strtoupper(trim((string) $author->getCountry()));
            $ciText = trim((string) $author->getLocalizedData('competingInterests'));
            if ($ciText !== '') {
                $hasCompetingInterests = true;
            }
            $authorMeta[$authorId] = [
                'isCorresponding' => ($primaryContactId > 0 && $authorId === $primaryContactId) || (bool) $author->getPrimaryContact(),
                'countryName' => $countries[$countryCode] ?? $countryCode,
                'url' => $this->sanitizeHttpUrl((string) $author->getUrl()),
                'competingInterests' => $ciText,
            ];

            $fullName = trim((string) $author->getFullName());
            if ($fullName !== '') {
                $authorNames[] = $fullName;
            }
            $given = trim((string) $author->getLocalizedGivenName());
            $family = trim((string) $author->getLocalizedFamilyName());
            if ($family !== '' && $given !== '') {
                $risAuthors[] = "{$family}, {$given}";
                $bibAuthors[] = "{$family}, {$given}";
            } elseif ($fullName !== '') {
                $risAuthors[] = $fullName;
                $bibAuthors[] = $fullName;
            }
        }

        $parsedCitations = $publication->getData('citations');
        $parsedCount = is_countable($parsedCitations) ? count($parsedCitations) : 0;
        if ($parsedCount === 0 && trim((string) $publication->getData('citationsRaw')) !== '') {
            $rawLines = array_filter(array_map('trim', preg_split('/\R+/', (string) $publication->getData('citationsRaw')) ?: []));
            $parsedCount = count($rawLines);
        }

        $doiObject = $publication->getData('doiObject') ?: $article->getCurrentPublication()?->getData('doiObject');
        $doi = $doiObject ? (string) $doiObject->getData('doi') : '';
        $doiUrl = $doiObject ? (string) $doiObject->getData('resolvingUrl') : '';
        $articleUrl = $request->getDispatcher()->url(
            $request,
            PKPApplication::ROUTE_PAGE,
            $context->getPath(),
            'article',
            'view',
            [$article->getBestId()]
        );

        $year = $datePublished !== '' ? date('Y', strtotime($datePublished)) : ($issue && $issue->getYear() ? (string) $issue->getYear() : '');
        $titleText = trim($publication->getLocalizedFullTitle(null, 'text'));
        $journalName = trim((string) $context->getLocalizedName());
        $volume = $issue && $issue->getShowVolume() ? (string) $issue->getVolume() : '';
        $issueNum = $issue && $issue->getShowNumber() ? (string) $issue->getNumber() : '';
        $pages = trim((string) $publication->getData('pages'));

        $apaAuthors = count($authorNames) ? implode(', ', $authorNames) : $journalName;
        $apaParts = [$apaAuthors];
        if ($year !== '') {
            $apaParts[] = "({$year}).";
        }
        if ($titleText !== '') {
            $apaParts[] = rtrim($titleText, '.') . '.';
        }
        $venue = $journalName;
        if ($volume !== '') {
            $venue .= ", {$volume}";
            if ($issueNum !== '') {
                $venue .= "({$issueNum})";
            }
        }
        if ($pages !== '') {
            $venue .= ", {$pages}";
        }
        $apaParts[] = rtrim($venue, '.') . '.';
        $apaParts[] = $doiUrl !== '' ? $doiUrl : $articleUrl;

        $abstractPlain = trim(preg_replace('/\s+/u', ' ', strip_tags(html_entity_decode((string) $publication->getLocalizedData('abstract'), ENT_QUOTES | ENT_HTML5, 'UTF-8'))) ?? '');
        $abstractWordCount = $abstractPlain !== '' ? str_word_count($abstractPlain) : 0;

        return [
            'editorialArticleTimeline' => [
                'submitted' => $validSubmitted,
                'accepted' => $validAccepted,
                'published' => $datePublished,
                'turnaroundDays' => $turnaroundDays,
            ],
            'editorialArticleMeta' => [
                'supportingAgencies' => $agencies,
                'subjects' => $extractVocab($publication->getLocalizedData('subjects')),
                'disciplines' => $extractVocab($publication->getLocalizedData('disciplines')),
                'coverage' => trim((string) $publication->getLocalizedData('coverage')),
                'rights' => trim((string) $publication->getLocalizedData('rights')),
                'source' => trim((string) $publication->getLocalizedData('source')),
                'type' => trim((string) $publication->getLocalizedData('type')),
                'abstractWordCount' => $abstractWordCount,
                'referenceCount' => $parsedCount,
                'hasCompetingInterests' => $hasCompetingInterests,
            ],
            'editorialAuthorMeta' => $authorMeta,
            'editorialFallbackCitation' => [
                'formatted' => implode(' ', array_filter($apaParts)),
                'payload' => json_encode([
                    'title' => $titleText,
                    'authors' => $risAuthors,
                    'bibAuthors' => $bibAuthors,
                    'year' => $year,
                    'datePublished' => $datePublished,
                    'journal' => $journalName,
                    'journalAbbrev' => trim((string) ($context->getLocalizedData('abbreviation') ?: $context->getLocalizedAcronym())),
                    'volume' => $volume,
                    'issue' => $issueNum,
                    'pages' => $pages,
                    'issn' => (string) ($context->getData('onlineIssn') ?: $context->getData('printIssn') ?: ''),
                    'doi' => $doi,
                    'url' => $doiUrl !== '' ? $doiUrl : $articleUrl,
                    'id' => (string) $article->getBestId(),
                ], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT),
            ],
        ];
    }

    /**
     * Emit missing <meta name="description">, <link rel="canonical">, Open Graph, Twitter, Highwire & Schema.org JSON-LD.
     */
    private function applyPageSeoAndSchema(
        TemplateManager $templateMgr,
        string $template,
        Request $request,
        ?Context $context,
        array $data,
        ?array $journalSummary = null
    ): void {
        $dispatcher = $request->getDispatcher();
        $requestedPage = (string) $request->getRequestedPage();
        $requestedOp = (string) $request->getRequestedOp();
        $contextPath = $context ? $context->getPath() : 'index';

        $canonicalUrl = null;
        $metaDescription = '';
        $ogType = 'website';
        $ogTitle = '';
        $ogImage = '';
        $jsonLd = null;

        $journalName = $context ? trim((string) $context->getLocalizedName()) : trim((string) ($request->getSite()?->getLocalizedTitle() ?? ''));
        $siteTitle = trim((string) ($request->getSite()?->getLocalizedTitle() ?? $journalName));

        if ($context) {
            $thumb = $context->getLocalizedData('journalThumbnail');
            if (is_array($thumb) && !empty($thumb['uploadName'])) {
                $ogImage = $request->getBaseUrl() . '/' . Config::getVar('files', 'public_files_dir') . '/journals/' . $context->getId() . '/' . rawurlencode((string) $thumb['uploadName']);
            }
            if ($ogImage === '') {
                $homepageImg = $context->getLocalizedData('homepageImage');
                if (is_array($homepageImg) && !empty($homepageImg['uploadName'])) {
                    $ogImage = $request->getBaseUrl() . '/' . Config::getVar('files', 'public_files_dir') . '/journals/' . $context->getId() . '/' . rawurlencode((string) $homepageImg['uploadName']);
                }
            }
        } else {
            $siteLogo = $request->getSite()?->getLocalizedData('pageHeaderTitleImage');
            if (is_array($siteLogo) && !empty($siteLogo['uploadName'])) {
                $ogImage = $request->getBaseUrl() . '/' . Config::getVar('files', 'public_files_dir') . '/site/' . rawurlencode((string) $siteLogo['uploadName']);
            }
        }

        switch ($template) {
            case 'frontend/pages/indexJournal.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath);
                $ogTitle = $data['editorialHeroHeadline'] ?: $journalName;
                $metaDescription = $this->summarizeText(
                    (string) ($context?->getLocalizedData('searchDescription') ?: $context?->getLocalizedData('description') ?: $context?->getLocalizedData('about') ?: $journalName)
                );
                $issue = $templateMgr->getTemplateVars('issue');
                if ($issue instanceof Issue && $ogImage === '' && $issue->getLocalizedCoverImageUrl()) {
                    $ogImage = (string) $issue->getLocalizedCoverImageUrl();
                }
                if ($context) {
                    $jsonLd = $this->buildJournalJsonLd(
                        $request,
                        $context,
                        $templateMgr,
                        $canonicalUrl,
                        $ogTitle,
                        $metaDescription,
                        $data['editorialPolicy'] ?? [],
                        $issue instanceof Issue ? $issue : null,
                        $journalSummary
                    );
                }
                break;

            case 'frontend/pages/indexSite.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, 'index');
                $ogTitle = $data['editorialHeroHeadline'] ?: $siteTitle;
                $site = $request->getSite();
                $metaDescription = $this->summarizeText(
                    (string) ($site?->getLocalizedAbout() ?: __('plugins.themes.editorial.site.discoverResearchDesc'))
                );
                $jsonLd = $this->buildSiteJsonLd(
                    $request,
                    $templateMgr,
                    $canonicalUrl,
                    $ogTitle,
                    $metaDescription,
                    $ogImage,
                    $data
                );
                break;

            case 'frontend/pages/article.tpl':
                $article = $templateMgr->getTemplateVars('article');
                $publication = $templateMgr->getTemplateVars('publication');
                $currentPublication = $templateMgr->getTemplateVars('currentPublication');
                $issue = $templateMgr->getTemplateVars('issue');
                if ($article instanceof Submission && $publication instanceof Publication && $context) {
                    $isPublished = $publication->getData('status') === PKPSubmission::STATUS_PUBLISHED;
                    $isCurrentVersion = !$currentPublication instanceof Publication || $currentPublication->getId() === $publication->getId();
                    if ($isPublished && $isCurrentVersion) {
                        $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'article', 'view', [$article->getBestId()]);
                    }
                    $ogType = 'article';
                    $ogTitle = trim($publication->getLocalizedFullTitle(null, 'text'));
                    $metaDescription = $this->summarizeText((string) ($publication->getLocalizedData('abstract') ?: $ogTitle));
                    if ($publication->getLocalizedData('coverImage') && $publication->getLocalizedCoverImageUrl((int) $article->getData('contextId'))) {
                        $ogImage = (string) $publication->getLocalizedCoverImageUrl((int) $article->getData('contextId'));
                    } elseif ($issue instanceof Issue && $issue->getLocalizedCoverImageUrl()) {
                        $ogImage = (string) $issue->getLocalizedCoverImageUrl();
                    }

                    $this->applyArticleExtraHeaders($templateMgr, $request, $context, $article, $publication, $issue instanceof Issue ? $issue : null, $data);
                    if ($isPublished) {
                        $articleUrl = $canonicalUrl ?: $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'article', 'view', [$article->getBestId()]);
                        $articleNode = $this->buildArticleJsonLd(
                            $request,
                            $context,
                            $article,
                            $publication,
                            $issue instanceof Issue ? $issue : null,
                            $articleUrl,
                            $metaDescription,
                            $ogImage,
                            $data['editorialArticleTimeline']['submitted'] ?? ''
                        );
                        $crumbs = [
                            ['name' => $journalName, 'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath)],
                            ['name' => __('navigation.archives'), 'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'issue', 'archive')],
                        ];
                        if ($issue instanceof Issue) {
                            $crumbs[] = [
                                'name' => (string) $issue->getIssueIdentification(),
                                'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'issue', 'view', [$issue->getBestIssueId()]),
                            ];
                        }
                        $crumbs[] = ['name' => $ogTitle, 'url' => $articleUrl];
                        $jsonLd = [
                            '@context' => 'https://schema.org',
                            '@graph' => [
                                $articleNode,
                                $this->buildBreadcrumbJsonLd($crumbs),
                            ],
                        ];
                    }
                }
                break;

            case 'frontend/pages/issue.tpl':
                $issue = $templateMgr->getTemplateVars('issue');
                if ($issue instanceof Issue && $context) {
                    $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'issue', 'view', [$issue->getBestIssueId()]);
                    $ogTitle = (string) ($templateMgr->getTemplateVars('issueIdentification') ?: $issue->getIssueIdentification());
                    $metaDescription = $this->summarizeText(
                        (string) ($issue->getLocalizedDescription() ?: ($ogTitle . ' — ' . $journalName))
                    );
                    if ($issue->getLocalizedCoverImageUrl()) {
                        $ogImage = (string) $issue->getLocalizedCoverImageUrl();
                    }
                    $issueNode = $this->buildIssueJsonLd($context, $issue, $canonicalUrl, $ogTitle, $metaDescription);
                    $jsonLd = [
                        '@context' => 'https://schema.org',
                        '@graph' => [
                            $issueNode,
                            $this->buildBreadcrumbJsonLd([
                                ['name' => $journalName, 'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath)],
                                ['name' => __('navigation.archives'), 'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'issue', 'archive')],
                                ['name' => $ogTitle, 'url' => $canonicalUrl],
                            ]),
                        ],
                    ];
                } else {
                    $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'issue', 'current');
                    $ogTitle = __('current.noCurrentIssue');
                    $metaDescription = $this->summarizeText(__('current.noCurrentIssueDesc'));
                    $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'CollectionPage');
                }
                break;

            case 'frontend/pages/issueArchive.tpl':
                $prevPage = (int) ($templateMgr->getTemplateVars('prevPage') ?? 0);
                $pagePath = $prevPage > 0 ? [$prevPage + 1] : [];
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'issue', 'archive', $pagePath);
                $ogTitle = __('archive.archives');
                $metaDescription = $this->summarizeText(__('plugins.themes.editorial.seo.archiveDesc', ['journal' => $journalName]));
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'CollectionPage');
                break;

            case 'frontend/pages/about.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'about');
                $ogTitle = __('about.aboutContext');
                $metaDescription = $this->summarizeText(
                    (string) ($context?->getLocalizedData('about') ?: $context?->getLocalizedData('description') ?: $journalName)
                );
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'AboutPage');
                break;

            case 'frontend/pages/editorialMasthead.tpl':
            case 'frontend/pages/editorialMastheadDisabled.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'about', 'editorialMasthead');
                $ogTitle = __('common.editorialMasthead');
                $metaDescription = $this->summarizeText(__('plugins.themes.editorial.seo.mastheadDesc', ['journal' => $journalName]));
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'AboutPage');
                break;

            case 'frontend/pages/editorialHistory.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'about', 'editorialHistory');
                $ogTitle = __('common.editorialHistory.page');
                $metaDescription = $this->summarizeText(
                    (string) ($context?->getLocalizedData('editorialHistory') ?: __('common.editorialHistory.page.description'))
                );
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'AboutPage');
                break;

            case 'frontend/pages/submissions.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'about', 'submissions');
                $ogTitle = __('about.submissions');
                $metaDescription = $this->summarizeText(
                    (string) ($context?->getLocalizedData('authorGuidelines') ?: __('plugins.themes.editorial.forAuthorsDesc'))
                );
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'WebPage');
                break;

            case 'frontend/pages/contact.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'about', 'contact');
                $ogTitle = __('about.contact');
                $metaDescription = $this->summarizeText(__('plugins.themes.editorial.seo.contactDesc', ['journal' => $journalName]));
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'ContactPage');
                break;

            case 'frontend/pages/privacy.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'about', 'privacy');
                $ogTitle = __('manager.setup.privacyStatement');
                $metaDescription = $this->summarizeText(
                    (string) ($templateMgr->getTemplateVars('privacyStatement') ?: $journalName)
                );
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'WebPage');
                break;

            case 'frontend/pages/information.tpl':
                $op = in_array($requestedOp, ['authors', 'readers', 'librarians'], true) ? $requestedOp : 'readers';
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'information', $op);
                $ogTitle = (string) ($templateMgr->getTemplateVars('pageTitle') ? __($templateMgr->getTemplateVars('pageTitle')) : __('manager.website.information'));
                $metaDescription = $this->summarizeText((string) ($templateMgr->getTemplateVars('content') ?: $ogTitle));
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'WebPage');
                break;

            case 'frontend/pages/aboutThisPublishingSystem.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'about', 'aboutThisPublishingSystem');
                $ogTitle = __('about.aboutSoftware');
                $metaDescription = $this->summarizeText(__('plugins.themes.editorial.seo.ojsDesc', ['journal' => $journalName]));
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'AboutPage');
                break;

            case 'frontend/pages/announcements.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'announcement');
                $ogTitle = __('announcement.announcements');
                $metaDescription = $this->summarizeText(
                    (string) ($context?->getLocalizedData('announcementsIntroduction') ?: __('plugins.themes.editorial.seo.announcementsDesc', ['journal' => $journalName]))
                );
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'CollectionPage');
                break;

            case 'frontend/pages/announcement.tpl':
                $announcement = $templateMgr->getTemplateVars('announcement');
                if ($announcement) {
                    $announcementId = method_exists($announcement, 'getId') ? $announcement->getId() : ($announcement->id ?? null);
                    if (!$announcementId) {
                        break;
                    }
                    $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'announcement', 'view', [$announcementId]);
                    $ogTitle = trim((string) $announcement->getLocalizedData('title'));
                    $metaDescription = $this->summarizeText(
                        (string) ($announcement->getLocalizedData('descriptionShort') ?: $announcement->getLocalizedData('description') ?: $ogTitle)
                    );
                    $pubOrg = [
                        '@type' => 'Organization',
                        'name' => $journalName ?: $siteTitle,
                        'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath),
                    ];
                    if ($sameAsUrls = $this->getOrganizationSameAsUrls()) {
                        $pubOrg['sameAs'] = count($sameAsUrls) === 1 ? $sameAsUrls[0] : $sameAsUrls;
                    }
                    $newsNode = [
                        '@type' => 'NewsArticle',
                        'headline' => $ogTitle,
                        'url' => $canonicalUrl,
                        'description' => $metaDescription,
                        'publisher' => $pubOrg,
                    ];
                    $rawPosted = method_exists($announcement, 'getDatePosted') ? $announcement->getDatePosted() : ($announcement->datePosted ?? null);
                    if ($rawPosted instanceof \DateTimeInterface) {
                        $newsNode['datePublished'] = $rawPosted->format('c');
                    } elseif ($isoPosted = $this->formatIso8601DateTime((string) $rawPosted)) {
                        $newsNode['datePublished'] = $isoPosted;
                    }
                    $jsonLd = [
                        '@context' => 'https://schema.org',
                        '@graph' => [
                            $newsNode,
                            $this->buildBreadcrumbJsonLd([
                                ['name' => $journalName ?: $siteTitle, 'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath)],
                                ['name' => __('announcement.announcements'), 'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'announcement')],
                                ['name' => $ogTitle, 'url' => $canonicalUrl],
                            ]),
                        ],
                    ];
                }
                break;

            case 'frontend/pages/catalogCategory.tpl':
                $category = $templateMgr->getTemplateVars('category');
                if ($category) {
                    $prevPage = (int) ($templateMgr->getTemplateVars('prevPage') ?? 0);
                    $catPath = $prevPage > 0 ? [$category->getPath(), $prevPage + 1] : [$category->getPath()];
                    $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'catalog', 'category', $catPath);
                    $ogTitle = trim((string) $category->getLocalizedTitle());
                    $metaDescription = $this->summarizeText((string) ($category->getLocalizedDescription() ?: ($ogTitle . ' — ' . $journalName)));
                    $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'CollectionPage');
                }
                break;

            case 'frontend/pages/search.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'search');
                $ogTitle = __('common.search');
                $metaDescription = $this->summarizeText(__('plugins.themes.editorial.searchSubtitle'));
                $hasQueryFilters = (bool) (
                    $templateMgr->getTemplateVars('query')
                    || $templateMgr->getTemplateVars('authors')
                    || $templateMgr->getTemplateVars('searchJournal')
                    || $templateMgr->getTemplateVars('dateFrom')
                    || $templateMgr->getTemplateVars('dateTo')
                );
                if ($hasQueryFilters) {
                    $templateMgr->addHeader('editorialRobotsSearch', '<meta name="robots" content="noindex,follow" />');
                }
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'SearchResultsPage');
                break;

            case 'frontend/pages/subscriptions.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'about', 'subscriptions');
                $ogTitle = __('about.subscriptions');
                $metaDescription = $this->summarizeText((string) ($templateMgr->getTemplateVars('subscriptionAdditionalInformation') ?: $ogTitle));
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'WebPage');
                break;

            case 'frontend/pages/orcidAbout.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'orcid', 'about');
                $ogTitle = __('orcid.about.title');
                $metaDescription = $this->summarizeText(__('orcid.about.orcidExplanation'));
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'AboutPage');
                break;

            case 'frontend/pages/userLogin.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'login');
                $ogTitle = __('user.login');
                $metaDescription = $this->summarizeText(__('plugins.themes.editorial.seo.loginDesc', ['journal' => $journalName]));
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'WebPage');
                break;

            case 'frontend/pages/userRegister.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'user', 'register');
                $ogTitle = __('user.register');
                $metaDescription = $this->summarizeText(__('plugins.themes.editorial.seo.registerDesc', ['journal' => $journalName]));
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'WebPage');
                break;

            case 'frontend/pages/userLostPassword.tpl':
                $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'login', 'lostPassword');
                $ogTitle = __('user.login.resetPassword');
                $metaDescription = $this->summarizeText(__('user.login.resetPasswordInstructions'));
                $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'WebPage');
                break;

            case 'frontend/pages/navigationMenuItemViewContent.tpl':
            default:
                if ($template === 'frontend/pages/navigationMenuItemViewContent.tpl' || str_contains($template, 'staticPages') || str_ends_with($template, 'content.tpl')) {
                    $canonicalUrl = $request->getRequestUrl();
                    $ogTitle = trim((string) ($templateMgr->getTemplateVars('title') ?? ''));
                    $metaDescription = $this->summarizeText((string) ($templateMgr->getTemplateVars('content') ?? $ogTitle));
                    if ($ogTitle !== '') {
                        $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'WebPage');
                    }
                } elseif (str_contains($template, 'indexingPageManager') || str_ends_with($template, 'template-grid.tpl')) {
                    $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'about', 'databases');
                    $ogTitle = trim((string) ($templateMgr->getTemplateVars('ipmPageTitle') ?: __('plugins.themes.editorial.policy.archivingNav')));
                    $metaDescription = $this->summarizeText(
                        (string) ($templateMgr->getTemplateVars('ipmIntroText') ?: __('plugins.themes.editorial.seo.indexingDesc', ['journal' => $journalName]))
                    );
                    if ($metaDescription === '' || $metaDescription === 'plugins.themes.editorial.seo.indexingDesc') {
                        $metaDescription = $this->summarizeText("Verified indexing, scholarly registries, persistent identifiers, and long-term digital preservation for {$journalName}.");
                    }
                    $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'CollectionPage');
                } elseif (str_contains($template, 'journalMetrics') || str_ends_with($template, 'publicpage.tpl')) {
                    $canonicalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'journalmetrics', 'publicpage');
                    $ogTitle = trim((string) ($templateMgr->getTemplateVars('pageTitle') ?: 'Journal Metrics'));
                    $metaDescription = $this->summarizeText("Published editorial activity, peer-review turnaround times, readership, and geographic reach metrics for {$journalName}.");
                    $jsonLd = $this->buildWebPageJsonLd($request, $context, $ogTitle, $canonicalUrl, $metaDescription, 'WebPage');
                }
                break;
        }

        // Core PKPTemplateManager only injects 'searchDescription' on journal index when searchDescription is populated
        $coreInjectedSearchDesc = ($requestedPage === '' || $requestedPage === 'index')
            && $context
            && trim((string) $context->getLocalizedData('searchDescription')) !== '';

        if ($metaDescription !== '' && !$coreInjectedSearchDesc) {
            $templateMgr->addHeader(
                'searchDescription',
                '<meta name="description" content="' . htmlspecialchars($metaDescription) . '" />'
            );
        }

        if ($canonicalUrl) {
            $templateMgr->addHeader(
                'canonical',
                '<link rel="canonical" href="' . htmlspecialchars($canonicalUrl) . '" />'
            );
        }

        if ($ogTitle !== '') {
            $fullOgTitle = ($requestedPage !== '' && $requestedPage !== 'index' && $journalName !== '' && $ogTitle !== $journalName)
                ? "{$ogTitle} | {$journalName}"
                : $ogTitle;

            $templateMgr->addHeader('editorialOgType', '<meta property="og:type" content="' . htmlspecialchars($ogType) . '" />');
            $templateMgr->addHeader('editorialOgSiteName', '<meta property="og:site_name" content="' . htmlspecialchars($journalName ?: $siteTitle) . '" />');
            $templateMgr->addHeader('editorialOgTitle', '<meta property="og:title" content="' . htmlspecialchars($fullOgTitle) . '" />');
            $templateMgr->addHeader('editorialOgLocale', '<meta property="og:locale" content="' . htmlspecialchars(str_replace('-', '_', LocaleConversion::toBcp47(Locale::getLocale()))) . '" />');
            if ($metaDescription !== '') {
                $templateMgr->addHeader('editorialOgDescription', '<meta property="og:description" content="' . htmlspecialchars($metaDescription) . '" />');
            }
            if ($canonicalUrl) {
                $templateMgr->addHeader('editorialOgUrl', '<meta property="og:url" content="' . htmlspecialchars($canonicalUrl) . '" />');
            }
            if ($ogImage !== '') {
                $templateMgr->addHeader('editorialOgImage', '<meta property="og:image" content="' . htmlspecialchars($ogImage) . '" />');
            }
            $templateMgr->addHeader('editorialTwitterCard', '<meta name="twitter:card" content="' . ($ogImage !== '' ? 'summary_large_image' : 'summary') . '" />');
            $templateMgr->addHeader('editorialTwitterTitle', '<meta name="twitter:title" content="' . htmlspecialchars($fullOgTitle) . '" />');
            if ($metaDescription !== '') {
                $templateMgr->addHeader('editorialTwitterDescription', '<meta name="twitter:description" content="' . htmlspecialchars($metaDescription) . '" />');
            }
        }

        if ($jsonLd !== null) {
            $encoded = $this->encodeSafeJson($jsonLd);
            if ($encoded !== null) {
                $templateMgr->addHeader(
                    'editorialJsonLd',
                    '<script type="application/ld+json">' . $encoded . '</script>'
                );
            }
        }

        if (str_starts_with($template, 'frontend/pages/') && PHP_SAPI !== 'cli' && !headers_sent()) {
            $linkHeader = $this->buildResourceLinkHeader($request);
            if ($linkHeader !== '') {
                header('Link: ' . $linkHeader, false);
            }
        }
    }

    /**
     * Build an RFC 8288 Link header advertising the site's llms.txt resource.
     */
    private function buildResourceLinkHeader(Request $request): string
    {
        $baseUrl = rtrim((string) $request->getBaseUrl(), '/');
        if ($baseUrl === '') {
            return '';
        }
        return '<' . $baseUrl . '/llms.txt>; rel="alternate"; type="text/markdown"; title="llms.txt"';
    }

    /**
     * Append a search query template placeholder cleanly whether path_info is enabled or not.
     */
    private function buildSearchUrlTemplate(string $searchUrl, string $paramName = 'query', string $placeholder = 'query'): string
    {
        return $searchUrl . (str_contains($searchUrl, '?') ? '&' : '?') . $paramName . '={' . $placeholder . '}';
    }

    /**
     * Encode data safely for embedding inside HTML <script> JSON containers.
     */
    private function encodeSafeJson(mixed $data): ?string
    {
        $encoded = json_encode(
            $data,
            JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_HEX_TAG | JSON_INVALID_UTF8_SUBSTITUTE
        );
        return $encoded !== false ? $encoded : null;
    }

    /**
     * Build dynamic read-only WebMCP payload for the current site or journal page.
     *
     * @return array<string, mixed>|null
     */
    private function buildWebMcpPayload(
        Request $request,
        ?Context $context,
        string $template,
        TemplateManager $templateMgr,
        array $data,
        ?array $siteData,
        ?array $journalSummary
    ): ?array {
        $dispatcher = $request->getDispatcher();
        $site = $request->getSite();
        $siteTitle = trim((string) ($site?->getLocalizedTitle() ?? ''));
        $indexingLabels = array_values(array_filter(array_map(
            static fn (array $item): string => trim((string) ($item['label'] ?? '')),
            (array) ($data['editorialIndexingItems'] ?? [])
        )));

        $buildSearchTemplate = fn (string $url): string => $this->buildSearchUrlTemplate($url);
        $formatJournalEntry = static function (
            string $name,
            string $acronym,
            string $url,
            int $issues,
            int $articles,
            string $onlineIssn = '',
            string $printIssn = '',
            ?string $currentIssue = null
        ): array {
            $entry = [
                'name' => $name,
                'acronym' => $acronym,
                'url' => $url,
                'publishedIssues' => $issues,
                'publishedArticles' => $articles,
            ];
            if ($onlineIssn !== '') {
                $entry['eissn'] = $onlineIssn;
            }
            if ($printIssn !== '') {
                $entry['issn'] = $printIssn;
            }
            if ($currentIssue !== null && $currentIssue !== '') {
                $entry['currentIssue'] = $currentIssue;
            }
            return $entry;
        };

        $formatArticleLinks = static function (array $articles) use ($dispatcher, $request): array {
            $formatted = [];
            foreach ($articles as $item) {
                $formatted[] = [
                    'title' => (string) ($item['title'] ?? ''),
                    'authors' => (string) ($item['authors'] ?? ''),
                    'journal' => (string) ($item['journalName'] ?? ''),
                    'journalAcronym' => (string) ($item['journalAcronym'] ?? ''),
                    'datePublished' => (string) ($item['datePublished'] ?? ''),
                    'url' => $dispatcher->url(
                        $request,
                        PKPApplication::ROUTE_PAGE,
                        (string) ($item['journalPath'] ?? ''),
                        'article',
                        'view',
                        [(string) ($item['articlePath'] ?? '')]
                    ),
                ];
            }
            return $formatted;
        };

        if (!$context) {
            if (!$siteData) {
                return null;
            }
            $siteUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, 'index');
            $searchUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, 'index', 'search');

            $journals = [];
            $openAccessCount = 0;
            foreach (($siteData['journalsMeta'] ?? []) as $jMeta) {
                if (!empty($jMeta['isRestricted']) || !empty($jMeta['noPublish'])) {
                    continue;
                }
                $journals[] = $formatJournalEntry(
                    (string) ($jMeta['name'] ?? ''),
                    (string) ($jMeta['acronym'] ?? ''),
                    $dispatcher->url($request, PKPApplication::ROUTE_PAGE, (string) ($jMeta['path'] ?? '')),
                    (int) ($jMeta['issues'] ?? 0),
                    (int) ($jMeta['articles'] ?? 0),
                    (string) ($jMeta['onlineIssn'] ?? ''),
                    (string) ($jMeta['printIssn'] ?? ''),
                    isset($jMeta['currentIssue']) ? (string) $jMeta['currentIssue'] : null
                );
                if (((int) ($jMeta['publishingMode'] ?? Journal::PUBLISHING_MODE_OPEN)) === Journal::PUBLISHING_MODE_OPEN) {
                    $openAccessCount++;
                }
            }

            $journalCount = count($journals);
            $accessModel = ($openAccessCount > 0 && $openAccessCount === $journalCount)
                ? 'Open access'
                : ($openAccessCount > 0 ? 'Open access & mixed access' : 'Online archive');

            $overview = [
                'scope' => 'site',
                'publisher' => $siteTitle !== '' ? $siteTitle : 'OJS Publishing Site',
                'url' => $siteUrl,
                'access' => $accessModel,
                'peerReviewed' => $journalCount > 0,
                'activeJournals' => $journalCount,
                'publishedArticles' => (int) ($siteData['totalArticles'] ?? 0),
                'publishedIssues' => (int) ($siteData['totalIssues'] ?? 0),
                'searchUrl' => $searchUrl,
                'searchUrlTemplate' => $buildSearchTemplate($searchUrl),
                'journals' => $journals,
            ];
            if ($indexingLabels) {
                $overview['indexing'] = $indexingLabels;
            }

            return [
                'overview' => $overview,
                'recentPublications' => $formatArticleLinks(array_slice((array) ($siteData['latestArticles'] ?? []), 0, 8)),
            ];
        }

        $publishingMode = (int) ($context->getData('publishingMode') ?? Journal::PUBLISHING_MODE_OPEN);
        $noPublish = $publishingMode === Journal::PUBLISHING_MODE_NONE;
        $policy = (array) ($data['editorialPolicy'] ?? []);
        $contextPath = (string) $context->getPath();
        $journalName = trim((string) $context->getLocalizedName());
        $acronym = trim((string) ($context->getLocalizedAcronym() ?: $contextPath));
        $publisherName = trim((string) ($policy['publisherName'] ?? ''));
        if ($publisherName === '') {
            $publisherName = $siteTitle !== '' ? $siteTitle : $journalName;
        }
        $journalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath);
        $searchUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'search');

        $issuesCount = $noPublish ? 0 : (int) ($journalSummary['issues'] ?? 0);
        $articlesCount = $noPublish ? 0 : (int) ($journalSummary['articles'] ?? 0);

        $journalEntry = $formatJournalEntry(
            $journalName,
            $acronym,
            $journalUrl,
            $issuesCount,
            $articlesCount,
            (string) ($policy['onlineIssn'] ?? ''),
            (string) ($policy['printIssn'] ?? ''),
            (!$noPublish && isset($journalSummary['currentIssue'])) ? (string) $journalSummary['currentIssue'] : null
        );

        $overview = [
            'scope' => 'journal',
            'publisher' => $publisherName,
            'journalName' => $journalName,
            'acronym' => $acronym,
            'url' => $journalUrl,
            'siteUrl' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, 'index'),
            'access' => !empty($policy['isOpenAccess']) ? 'Open access' : (string) ($policy['accessBadgeLabel'] ?? ''),
            'peerReviewed' => !$noPublish,
            'reviewMethod' => (string) ($policy['reviewBadgeLabel'] ?? ''),
            'apc' => (string) ($policy['apcSummary'] ?? ''),
            'activeJournals' => 1,
            'publishedArticles' => $articlesCount,
            'publishedIssues' => $issuesCount,
            'searchUrl' => $searchUrl,
            'searchUrlTemplate' => $buildSearchTemplate($searchUrl),
            'journals' => [$journalEntry],
        ];
        if (!empty($policy['licenseUrl'])) {
            $overview['licenseUrl'] = (string) $policy['licenseUrl'];
        }
        if ($indexingLabels) {
            $overview['indexing'] = $indexingLabels;
        }

        $articlePayload = null;
        if ($template === 'frontend/pages/article.tpl') {
            $article = $templateMgr->getTemplateVars('article');
            $publication = $templateMgr->getTemplateVars('publication');
            $issue = $templateMgr->getTemplateVars('issue');
            $section = $templateMgr->getTemplateVars('section');
            if (
                $article instanceof Submission
                && $publication instanceof Publication
                && $publication->getData('status') === PKPSubmission::STATUS_PUBLISHED
            ) {
                $articleViewUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'article', 'view', [$article->getBestId()]);
                $doi = trim((string) ($publication->getDoi() ?? ''));
                $doiObject = $publication->getData('doiObject') ?: $article->getCurrentPublication()?->getData('doiObject');
                $doiUrl = $doiObject ? trim((string) $doiObject->getData('resolvingUrl')) : ($doi !== '' ? 'https://doi.org/' . $doi : '');
                $timeline = (array) ($data['editorialArticleTimeline'] ?? []);
                $artMeta = (array) ($data['editorialArticleMeta'] ?? []);
                $authorMetaMap = (array) ($data['editorialAuthorMeta'] ?? []);

                $overview['currentArticle'] = array_filter([
                    'title' => trim((string) $publication->getLocalizedFullTitle(null, 'text')),
                    'authors' => trim((string) $publication->getShortAuthorString()),
                    'datePublished' => trim((string) ($publication->getData('datePublished') ?? '')),
                    'doi' => $doi,
                    'url' => $articleViewUrl,
                ], static fn ($value): bool => $value !== '');

                $articleAuthors = [];
                foreach (($publication->getData('authors') ?? []) as $author) {
                    $aId = (int) $author->getId();
                    $affs = [];
                    foreach (($author->getAffiliations() ?? []) as $aff) {
                        $affName = trim((string) $aff->getLocalizedName());
                        if ($affName !== '') {
                            $affs[] = $affName;
                        }
                    }
                    $articleAuthors[] = array_filter([
                        'name' => trim((string) $author->getFullName()),
                        'orcid' => trim((string) $author->getData('orcid')),
                        'affiliations' => $affs,
                        'isCorresponding' => !empty($authorMetaMap[$aId]['isCorresponding']),
                    ], static fn ($v): bool => $v !== '' && $v !== [] && $v !== false);
                }

                $keywordList = $this->extractPublicationKeywords($publication);

                $galleyLinks = [];
                foreach (($publication->getData('galleys') ?? []) as $galley) {
                    $galleyLinks[] = [
                        'label' => trim((string) $galley->getGalleyLabel()),
                        'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'article', 'view', [$article->getBestId(), $galley->getBestGalleyId()]),
                    ];
                }

                $abstractText = trim(preg_replace('/\s+/u', ' ', strip_tags(html_entity_decode((string) $publication->getLocalizedData('abstract'), ENT_QUOTES | ENT_HTML5, 'UTF-8'))) ?? '');
                $articlePayload = array_filter([
                    'title' => trim((string) $publication->getLocalizedFullTitle(null, 'text')),
                    'subtitle' => trim((string) $publication->getLocalizedSubtitle(null, 'text')),
                    'journal' => $journalName,
                    'journalAcronym' => $acronym,
                    'url' => $articleViewUrl,
                    'doi' => $doi,
                    'doiUrl' => $doiUrl,
                    'section' => $section ? trim((string) $section->getLocalizedTitle()) : '',
                    'issue' => $issue ? trim((string) $issue->getIssueIdentification()) : '',
                    'pages' => trim((string) ($publication->getData('pages') ?? '')),
                    'dateSubmitted' => trim((string) ($timeline['submitted'] ?? '')),
                    'dateAccepted' => trim((string) ($timeline['accepted'] ?? '')),
                    'datePublished' => trim((string) ($timeline['published'] ?? '')),
                    'abstract' => $abstractText,
                    'keywords' => $keywordList,
                    'authors' => $articleAuthors,
                    'galleys' => $galleyLinks,
                    'licenseUrl' => trim((string) ($publication->getData('licenseUrl') ?: ($policy['licenseUrl'] ?? ''))),
                    'referenceCount' => (int) ($artMeta['referenceCount'] ?? 0),
                    'citation' => trim((string) ($data['editorialFallbackCitation']['formatted'] ?? '')),
                ], static fn ($v): bool => $v !== '' && $v !== [] && $v !== 0);
            }
        }

        $recent = $noPublish ? [] : $formatArticleLinks((array) ($journalSummary['recentArticles'] ?? []));

        $payload = [
            'overview' => $overview,
            'recentPublications' => $recent,
        ];
        if ($articlePayload !== null) {
            $payload['article'] = $articlePayload;
        }
        return $payload;
    }

    /**
     * Build Schema.org BreadcrumbList node.
     *
     * @param array<int, array{name: string, url: string}> $items
     */
    private function buildBreadcrumbJsonLd(array $items): array
    {
        $listItems = [];
        $position = 1;
        foreach ($items as $item) {
            $name = trim((string) ($item['name'] ?? ''));
            $url = trim((string) ($item['url'] ?? ''));
            if ($name === '' || $url === '') {
                continue;
            }
            $listItems[] = [
                '@type' => 'ListItem',
                'position' => $position++,
                'name' => $name,
                'item' => $url,
            ];
        }
        return [
            '@type' => 'BreadcrumbList',
            'itemListElement' => $listItems,
        ];
    }

    /**
     * Build Schema.org WebPage/AboutPage/ContactPage/CollectionPage graph with BreadcrumbList.
     */
    private function buildWebPageJsonLd(
        Request $request,
        ?Context $context,
        string $title,
        string $canonicalUrl,
        string $description,
        string $pageType = 'WebPage'
    ): array {
        $dispatcher = $request->getDispatcher();
        $contextPath = $context ? $context->getPath() : 'index';
        $homeName = $context
            ? trim((string) $context->getLocalizedName())
            : trim((string) ($request->getSite()?->getLocalizedTitle() ?? ''));
        $homeUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath);

        $pageNode = [
            '@type' => $pageType,
            'name' => $title,
            'url' => $canonicalUrl,
            'isPartOf' => [
                '@type' => $context ? 'Periodical' : 'WebSite',
                'name' => $homeName,
                'url' => $homeUrl,
            ],
        ];
        if ($description !== '') {
            $pageNode['description'] = $description;
        }
        if ($pageType === 'ContactPage' && $context) {
            $contactPoint = ['@type' => 'ContactPoint', 'contactType' => 'editorial office'];
            if ($email = trim((string) $context->getData('contactEmail'))) {
                $contactPoint['email'] = $email;
            }
            if ($phone = trim((string) $context->getData('contactPhone'))) {
                $contactPoint['telephone'] = $phone;
            }
            $contactOrg = [
                '@type' => 'Organization',
                'name' => trim((string) ($context->getData('publisherInstitution') ?: $homeName)),
                'contactPoint' => $contactPoint,
            ];
            $this->enrichPublisherOrganizationNode($contactOrg, $request, $context);
            if ($sameAsUrls = $this->getOrganizationSameAsUrls(true)) {
                $contactOrg['sameAs'] = count($sameAsUrls) === 1 ? $sameAsUrls[0] : $sameAsUrls;
            }
            $pageNode['mainEntity'] = $contactOrg;
        }

        return [
            '@context' => 'https://schema.org',
            '@graph' => [
                $pageNode,
                $this->buildBreadcrumbJsonLd([
                    ['name' => $homeName, 'url' => $homeUrl],
                    ['name' => $title, 'url' => $canonicalUrl],
                ]),
            ],
        ];
    }

    /**
     * Complement GoogleScholarPlugin meta tags on OJS article pages without duplicating existing tags.
     */
    private function applyArticleExtraHeaders(
        TemplateManager $templateMgr,
        Request $request,
        Context $context,
        Submission $article,
        Publication $publication,
        ?Issue $issue,
        array $data
    ): void {
        $hasGs = !empty($data['editorialHasGoogleScholar']);
        $publisher = trim((string) ($context->getData('publisherInstitution') ?: $context->getLocalizedName()));
        $onlineIssn = trim((string) $context->getData('onlineIssn'));
        $printIssn = trim((string) $context->getData('printIssn'));
        $datePublished = (string) ($publication->getData('datePublished') ?? '');

        if ($datePublished !== '') {
            $templateMgr->addHeader(
                'editorialOgPublishedTime',
                '<meta property="article:published_time" content="' . htmlspecialchars(date('c', strtotime($datePublished))) . '" />'
            );
        }

        if ($publisher !== '') {
            // GoogleScholarPlugin omits citation_publisher on OJS (only emits on OPS)
            $templateMgr->addHeader(
                'editorialCitationPublisher',
                '<meta name="citation_publisher" content="' . htmlspecialchars($publisher) . '" />'
            );
        }

        if ($onlineIssn !== '' && $printIssn !== '' && $onlineIssn !== $printIssn) {
            // GoogleScholarPlugin emits only one citation_issn; expose online ISSN explicitly when both exist
            $templateMgr->addHeader(
                'editorialCitationOnlineIssn',
                '<meta name="citation_online_issn" content="' . htmlspecialchars($onlineIssn) . '" />'
            );
        }

        $authors = $publication->getData('authors') ?? [];
        foreach ($authors as $i => $author) {
            $orcid = trim((string) $author->getData('orcid'));
            if ($orcid !== '') {
                $templateMgr->addHeader(
                    'editorialCitationAuthorOrcid' . $i,
                    '<meta name="citation_author_orcid" content="' . htmlspecialchars($orcid) . '" />'
                );
            }
            $fullName = trim((string) $author->getFullName());
            if ($fullName !== '') {
                $templateMgr->addHeader(
                    'editorialOgArticleAuthor' . $i,
                    '<meta property="article:author" content="' . htmlspecialchars($fullName) . '" />'
                );
            }
        }

        // If GoogleScholarPlugin is disabled, emit core Highwire citation_* fallback tags
        if (!$hasGs) {
            $templateMgr->addHeader(
                'editorialCitationJournalTitle',
                '<meta name="citation_journal_title" content="' . htmlspecialchars((string) $context->getLocalizedName()) . '" />'
            );
            if ($onlineIssn !== '' || $printIssn !== '') {
                $templateMgr->addHeader(
                    'editorialCitationIssn',
                    '<meta name="citation_issn" content="' . htmlspecialchars($onlineIssn ?: $printIssn) . '" />'
                );
            }
            $templateMgr->addHeader(
                'editorialCitationTitle',
                '<meta name="citation_title" content="' . htmlspecialchars(trim($publication->getLocalizedFullTitle(null, 'text'))) . '" />'
            );
            foreach ($authors as $i => $author) {
                $templateMgr->addHeader(
                    'editorialCitationAuthor' . $i,
                    '<meta name="citation_author" content="' . htmlspecialchars((string) $author->getFullName()) . '" />'
                );
            }
            if ($datePublished !== '') {
                $templateMgr->addHeader(
                    'editorialCitationDate',
                    '<meta name="citation_publication_date" content="' . htmlspecialchars(date('Y/m/d', strtotime($datePublished))) . '" />'
                );
            }
            if ($issue) {
                if ($issue->getShowVolume()) {
                    $templateMgr->addHeader('editorialCitationVolume', '<meta name="citation_volume" content="' . htmlspecialchars((string) $issue->getVolume()) . '" />');
                }
                if ($issue->getShowNumber()) {
                    $templateMgr->addHeader('editorialCitationIssue', '<meta name="citation_issue" content="' . htmlspecialchars((string) $issue->getNumber()) . '" />');
                }
            }
            if ($doi = $publication->getDoi()) {
                $templateMgr->addHeader('editorialCitationDoi', '<meta name="citation_doi" content="' . htmlspecialchars((string) $doi) . '" />');
            }
            $articleUrl = $request->getDispatcher()->url($request, PKPApplication::ROUTE_PAGE, $context->getPath(), 'article', 'view', [$article->getBestId()]);
            $templateMgr->addHeader('editorialCitationAbstractUrl', '<meta name="citation_abstract_html_url" content="' . htmlspecialchars($articleUrl) . '" />');
            if ($pubLocale = trim((string) $publication->getData('locale'))) {
                $templateMgr->addHeader('editorialCitationLanguage', '<meta name="citation_language" content="' . htmlspecialchars(str_replace('_', '-', $pubLocale)) . '" />');
            }
            $kwTerms = $this->extractPublicationKeywords($publication);
            if ($kwTerms) {
                $templateMgr->addHeader('editorialCitationKeywords', '<meta name="citation_keywords" content="' . htmlspecialchars(implode('; ', $kwTerms)) . '" />');
            }
            foreach (($publication->getData('galleys') ?? []) as $galley) {
                $gFile = $galley->getFile();
                if ($gFile && $gFile->getData('mimetype') === 'application/pdf') {
                    $pdfUrl = $request->getDispatcher()->url($request, PKPApplication::ROUTE_PAGE, $context->getPath(), 'article', 'download', [$article->getBestId(), $galley->getBestGalleyId()]);
                    $templateMgr->addHeader('editorialCitationPdfUrl', '<meta name="citation_pdf_url" content="' . htmlspecialchars($pdfUrl) . '" />');
                    break;
                }
            }
        }
    }

    /**
     * Extract normalized localized keyword strings from a publication.
     *
     * @return string[]
     */
    private function extractPublicationKeywords(Publication $publication): array
    {
        $terms = [];
        foreach (($publication->getLocalizedData('keywords') ?? []) as $kw) {
            $name = is_array($kw) ? trim((string) ($kw['name'] ?? '')) : trim((string) $kw);
            if ($name !== '') {
                $terms[] = $name;
            }
        }
        return $terms;
    }

    /**
     * Build Schema.org ScholarlyArticle JSON-LD payload.
     */
    private function buildArticleJsonLd(
        Request $request,
        Context $context,
        Submission $article,
        Publication $publication,
        ?Issue $issue,
        string $canonicalUrl,
        string $description,
        string $imageUrl,
        string $submittedDate
    ): array {
        $authorsLd = [];
        foreach ((array) ($publication->getData('authors')?->toArray() ?? $publication->getData('authors') ?? []) as $author) {
            $authorUrl = $this->sanitizeHttpUrl((string) $author->getUrl());
            $orcid = $this->sanitizeHttpUrl((string) $author->getData('orcid'));
            $person = [
                '@type' => 'Person',
                'name' => trim((string) $author->getFullName()),
                'url' => $authorUrl ?: $orcid ?: $canonicalUrl,
            ];
            if ($orcid !== '') {
                $person['sameAs'] = $orcid;
            }
            $affiliations = [];
            foreach ($author->getAffiliations() as $affiliation) {
                $affName = trim((string) $affiliation->getLocalizedName());
                if ($affName === '') {
                    continue;
                }
                $org = ['@type' => 'Organization', 'name' => $affName];
                if ($ror = $this->sanitizeHttpUrl((string) $affiliation->getRor())) {
                    $org['sameAs'] = $ror;
                }
                $affiliations[] = $org;
            }
            if ($affiliations) {
                $person['affiliation'] = count($affiliations) === 1 ? $affiliations[0] : $affiliations;
            }
            $authorsLd[] = $person;
        }

        $issns = array_values(array_unique(array_filter([
            trim((string) $context->getData('onlineIssn')),
            trim((string) $context->getData('printIssn')),
        ])));

        $periodical = [
            '@type' => 'Periodical',
            'name' => trim((string) $context->getLocalizedName()),
            'url' => $request->getDispatcher()->url($request, PKPApplication::ROUTE_PAGE, $context->getPath()),
        ];
        if ($issns) {
            $periodical['issn'] = count($issns) === 1 ? $issns[0] : $issns;
        }

        $isPartOf = $periodical;
        if ($issue) {
            $issueLd = [
                '@type' => 'PublicationIssue',
                'isPartOf' => $periodical,
                'url' => $request->getDispatcher()->url($request, PKPApplication::ROUTE_PAGE, $context->getPath(), 'issue', 'view', [$issue->getBestIssueId()]),
            ];
            if ($issue->getShowVolume()) {
                $issueLd['volumeNumber'] = (string) $issue->getVolume();
            }
            if ($issue->getShowNumber()) {
                $issueLd['issueNumber'] = (string) $issue->getNumber();
            }
            if ($isoIssueDate = $this->formatIso8601DateTime((string) $issue->getDatePublished())) {
                $issueLd['datePublished'] = $isoIssueDate;
            }
            $isPartOf = $issueLd;
        }

        $ld = [
            '@type' => 'ScholarlyArticle',
            'mainEntityOfPage' => [
                '@type' => 'WebPage',
                '@id' => $canonicalUrl,
            ],
            'headline' => trim($publication->getLocalizedFullTitle(null, 'text')),
            'url' => $canonicalUrl,
            'inLanguage' => LocaleConversion::toBcp47((string) ($publication->getData('locale') ?: $context->getPrimaryLocale())),
            'isPartOf' => $isPartOf,
            'isAccessibleForFree' => ((int) $context->getData('publishingMode') === Journal::PUBLISHING_MODE_OPEN)
                || ((int) $publication->getData('accessStatus') === Submission::ARTICLE_ACCESS_OPEN),
        ];

        if ($description !== '') {
            $ld['description'] = $description;
        }
        if ($abstract = trim((string) $publication->getLocalizedData('abstract'))) {
            $plainAbs = html_entity_decode(strip_tags($abstract), ENT_QUOTES | ENT_HTML5, 'UTF-8');
            $ld['abstract'] = trim((string) preg_replace('/[\s\x{00A0}]+/u', ' ', $plainAbs));
        }
        if ($authorsLd) {
            $ld['author'] = $authorsLd;
        }
        if ($isoPubDate = $this->formatIso8601DateTime((string) $publication->getData('datePublished'))) {
            $ld['datePublished'] = $isoPubDate;
        }
        if ($isoCreatedDate = $this->formatIso8601DateTime($submittedDate)) {
            $ld['dateCreated'] = $isoCreatedDate;
        }
        if ($pages = trim((string) $publication->getData('pages'))) {
            $ld['pagination'] = $pages;
        }
        if ($imageUrl !== '') {
            $ld['image'] = $imageUrl;
        }
        if ($licenseUrl = $this->sanitizeHttpUrl((string) $publication->getData('licenseUrl'))) {
            $ld['license'] = $licenseUrl;
        }
        if ($doiObject = ($publication->getData('doiObject') ?: $article->getCurrentPublication()?->getData('doiObject'))) {
            $doi = (string) $doiObject->getData('doi');
            $doiUrl = (string) $doiObject->getData('resolvingUrl');
            if ($doi !== '') {
                $ld['identifier'] = [
                    '@type' => 'PropertyValue',
                    'propertyID' => 'DOI',
                    'value' => $doi,
                ];
            }
            if ($doiUrl !== '') {
                $ld['sameAs'] = $doiUrl;
            }
        }
        $keywords = [];
        foreach ((array) $publication->getLocalizedData('keywords') as $kw) {
            $kwName = is_array($kw) ? trim((string) ($kw['name'] ?? '')) : trim((string) $kw);
            if ($kwName !== '') {
                $keywords[] = $kwName;
            }
        }
        if ($keywords) {
            $ld['keywords'] = $keywords;
        }
        $publisherName = trim((string) ($context->getData('publisherInstitution') ?: $context->getLocalizedName()));
        if ($publisherName !== '') {
            $pubUrl = $this->sanitizeHttpUrl((string) $context->getData('publisherUrl'));
            $pubOrg = [
                '@type' => 'Organization',
                'name' => $publisherName,
                'url' => $pubUrl ?: $periodical['url'],
            ];
            $this->enrichPublisherOrganizationNode($pubOrg, $request, $context);
            if ($sameAsUrls = $this->getOrganizationSameAsUrls(true)) {
                $pubOrg['sameAs'] = count($sameAsUrls) === 1 ? $sameAsUrls[0] : $sameAsUrls;
            }
            $ld['publisher'] = $pubOrg;
        }

        return $ld;
    }

    /**
     * Build Schema.org graph for the multi-journal site landing page.
     */
    private function buildSiteJsonLd(
        Request $request,
        TemplateManager $templateMgr,
        string $canonicalUrl,
        string $pageTitle,
        string $description,
        string $logoUrl,
        array $data
    ): array {
        $dispatcher = $request->getDispatcher();
        $site = $request->getSite();
        $siteTitle = trim((string) ($site?->getLocalizedTitle() ?? $pageTitle));
        if ($siteTitle === '') {
            $siteTitle = $pageTitle !== '' ? $pageTitle : 'OJS Publishing Site';
        }
        $siteSearchUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, 'index', 'search');

        $websiteId = $canonicalUrl . '#website';
        $orgId = $canonicalUrl . '#organization';
        $webpageId = $canonicalUrl . '#webpage';
        $journalsListId = $canonicalUrl . '#journals';

        $organizationNode = [
            '@type' => 'Organization',
            '@id' => $orgId,
            'name' => $siteTitle,
            'url' => $canonicalUrl,
        ];
        if ($description !== '') {
            $organizationNode['description'] = $description;
        }
        $siteLogo = $site?->getLocalizedData('pageHeaderTitleImage');
        if ($logoUrl !== '') {
            $imageObject = [
                '@type' => 'ImageObject',
                'url' => $logoUrl,
            ];
            if (is_array($siteLogo)) {
                if (!empty($siteLogo['width'])) {
                    $imageObject['width'] = (int) $siteLogo['width'];
                }
                if (!empty($siteLogo['height'])) {
                    $imageObject['height'] = (int) $siteLogo['height'];
                }
            }
            $organizationNode['logo'] = $imageObject;
        }
        $contactEmail = trim((string) ($data['editorialSiteContactEmail'] ?? ''));
        $contactName = trim((string) ($data['editorialSiteContactName'] ?? ''));
        $phone = trim((string) $this->getOption('organizationPhone'));
        $address = trim((string) $this->getOption('organizationAddress'));
        $countryName = '';
        $countries = (array) ($data['editorialCountries'] ?? []);
        foreach ((array) ($data['editorialSiteJournals'] ?? []) as $jMeta) {
            if (!empty($jMeta['isRestricted']) || !empty($jMeta['noPublish'])) {
                continue;
            }
            if ($phone === '' && !empty($jMeta['contactPhone'])) {
                $phone = trim((string) $jMeta['contactPhone']);
            }
            if ($address === '' && !empty($jMeta['mailingAddress'])) {
                $address = trim((string) $jMeta['mailingAddress']);
            }
            if ($countryName === '' && !empty($jMeta['country'])) {
                $code = strtoupper(trim((string) $jMeta['country']));
                $countryName = $countries[$code] ?? $code;
            }
        }
        $this->applyOrganizationContactAndAddress($organizationNode, $phone, $address, $countryName, $contactEmail, $contactName);
        $this->enrichPublisherOrganizationNode($organizationNode, $request, null);

        $websiteNode = [
            '@type' => 'WebSite',
            '@id' => $websiteId,
            'name' => $siteTitle,
            'url' => $canonicalUrl,
            'description' => $description,
            'publisher' => ['@id' => $orgId],
            'potentialAction' => [
                '@type' => 'SearchAction',
                'target' => [
                    '@type' => 'EntryPoint',
                    'urlTemplate' => $this->buildSearchUrlTemplate($siteSearchUrl, 'query', 'search_term_string'),
                ],
                'query-input' => 'required name=search_term_string',
            ],
        ];

        $journalListItems = [];
        $openAccessByPath = [];
        $position = 1;
        foreach ((array) ($data['editorialSiteJournals'] ?? []) as $jMeta) {
            if (!empty($jMeta['isRestricted']) || !empty($jMeta['noPublish']) || empty($jMeta['path'])) {
                continue;
            }
            $jPath = (string) $jMeta['path'];
            $journalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $jPath);
            $isOa = ((int) ($jMeta['publishingMode'] ?? Journal::PUBLISHING_MODE_OPEN)) === Journal::PUBLISHING_MODE_OPEN;
            $openAccessByPath[$jPath] = $isOa;

            $periodical = [
                '@type' => 'Periodical',
                '@id' => $journalUrl . '#periodical',
                'name' => (string) ($jMeta['name'] ?? $jPath),
                'url' => $journalUrl,
                'isAccessibleForFree' => $isOa,
                'publisher' => ['@id' => $orgId],
            ];
            if (!empty($jMeta['acronym'])) {
                $periodical['alternateName'] = (string) $jMeta['acronym'];
            }
            $issns = array_values(array_unique(array_filter([
                (string) ($jMeta['onlineIssn'] ?? ''),
                (string) ($jMeta['printIssn'] ?? ''),
            ])));
            if ($issns) {
                $periodical['issn'] = count($issns) === 1 ? $issns[0] : $issns;
                $issnUrls = array_map(
                    static fn(string $issn): string => 'https://portal.issn.org/resource/ISSN/' . rawurlencode(trim($issn)),
                    $issns
                );
                $periodical['sameAs'] = count($issnUrls) === 1 ? $issnUrls[0] : $issnUrls;
            }
            if (!empty($jMeta['currentIssue'])) {
                $periodical['hasPart'] = [
                    '@type' => 'PublicationIssue',
                    'name' => (string) $jMeta['currentIssue'],
                    'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $jPath, 'issue', 'current'),
                    'isPartOf' => ['@id' => $journalUrl . '#periodical'],
                ];
            }

            $journalListItems[] = [
                '@type' => 'ListItem',
                'position' => $position++,
                'item' => $periodical,
            ];
        }

        $webpageNode = [
            '@type' => 'CollectionPage',
            '@id' => $webpageId,
            'name' => $pageTitle ?: $siteTitle,
            'url' => $canonicalUrl,
            'description' => $description,
            'isPartOf' => ['@id' => $websiteId],
            'about' => ['@id' => $orgId],
        ];
        if ($journalListItems) {
            $webpageNode['mainEntity'] = ['@id' => $journalsListId];
        }

        $graph = [
            $organizationNode,
            $websiteNode,
            $webpageNode,
        ];

        if ($journalListItems) {
            $graph[] = [
                '@type' => 'ItemList',
                '@id' => $journalsListId,
                'name' => __('context.contexts'),
                'numberOfItems' => count($journalListItems),
                'itemListElement' => $journalListItems,
            ];
        }

        $recentArticles = array_slice((array) ($data['editorialSiteLatestArticles'] ?? []), 0, 8);
        if ($recentArticles) {
            $articleItems = $this->buildArticleSummaryListItems($request, $recentArticles, $orgId, $openAccessByPath);
            if ($articleItems) {
                $graph[] = [
                    '@type' => 'ItemList',
                    '@id' => $canonicalUrl . '#recent-publications',
                    'name' => __('plugins.themes.editorial.site.recentPublications'),
                    'numberOfItems' => count($articleItems),
                    'itemListElement' => $articleItems,
                ];
            }
        }

        $newsItems = $this->buildHomepageAnnouncementsListItems($request, $templateMgr, null, $orgId);
        if ($newsItems) {
            $graph[] = [
                '@type' => 'ItemList',
                '@id' => $canonicalUrl . '#announcements',
                'name' => __('announcement.announcements'),
                'numberOfItems' => count($newsItems),
                'itemListElement' => $newsItems,
            ];
        }

        $graph[] = $this->buildBreadcrumbJsonLd([
            ['name' => $siteTitle, 'url' => $canonicalUrl],
        ]);

        return [
            '@context' => 'https://schema.org',
            '@graph' => $graph,
        ];
    }

    /**
     * Build ItemList ListItems of ScholarlyArticle nodes from cached recent-article summaries.
     *
     * @param array<int, array<string, mixed>> $articles
     * @param array<string, bool> $openAccessByPath
     * @return array<int, array<string, mixed>>
     */
    private function buildArticleSummaryListItems(
        Request $request,
        array $articles,
        string $publisherRefId,
        array $openAccessByPath
    ): array {
        $dispatcher = $request->getDispatcher();
        $listItems = [];
        $position = 1;

        foreach ($articles as $item) {
            $jPath = (string) ($item['journalPath'] ?? '');
            $articlePath = (string) ($item['articlePath'] ?? '');
            $title = trim((string) ($item['title'] ?? ''));
            if ($jPath === '' || $articlePath === '' || $title === '') {
                continue;
            }
            $journalUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $jPath);
            $articleUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $jPath, 'article', 'view', [$articlePath]);

            $articleNode = [
                '@type' => 'ScholarlyArticle',
                'headline' => $title,
                'name' => $title,
                'url' => $articleUrl,
                'isAccessibleForFree' => $openAccessByPath[$jPath] ?? true,
                'isPartOf' => [
                    '@type' => 'Periodical',
                    '@id' => $journalUrl . '#periodical',
                    'name' => (string) ($item['journalName'] ?? $jPath),
                    'url' => $journalUrl,
                ],
                'publisher' => ['@id' => $publisherRefId],
            ];

            if ($isoPubDate = $this->formatIso8601DateTime((string) ($item['datePublished'] ?? ''))) {
                $articleNode['datePublished'] = $isoPubDate;
            }
            if (!empty($item['pages'])) {
                $articleNode['pagination'] = (string) $item['pages'];
            }

            $authorPersons = [];
            foreach ((array) ($item['authorNames'] ?? []) as $authorName) {
                $authorName = trim((string) $authorName);
                if ($authorName !== '') {
                    $authorPersons[] = ['@type' => 'Person', 'name' => $authorName, 'url' => $articleUrl];
                }
            }
            if ($authorPersons) {
                $articleNode['author'] = count($authorPersons) === 1 ? $authorPersons[0] : $authorPersons;
            }

            $listItems[] = [
                '@type' => 'ListItem',
                'position' => $position++,
                'item' => $articleNode,
            ];
        }

        return $listItems;
    }

    /**
     * Build ItemList ListItems of NewsArticle nodes when announcements render on homepage.
     *
     * @return array<int, array<string, mixed>>
     */
    private function buildHomepageAnnouncementsListItems(
        Request $request,
        TemplateManager $templateMgr,
        ?Context $context,
        string $publisherRefId
    ): array {
        $numAnnouncements = (int) ($templateMgr->getTemplateVars('numAnnouncementsHomepage') ?? 0);
        $announcements = $templateMgr->getTemplateVars('announcements');
        if ($numAnnouncements <= 0 || !is_iterable($announcements)) {
            return [];
        }

        $dispatcher = $request->getDispatcher();
        $contextPath = $context ? $context->getPath() : 'index';
        $listItems = [];
        $position = 1;

        foreach ($announcements as $announcement) {
            if ($position > $numAnnouncements || !is_object($announcement) || !method_exists($announcement, 'getLocalizedData')) {
                break;
            }
            $title = trim((string) $announcement->getLocalizedData('title'));
            $announcementId = method_exists($announcement, 'getId') ? $announcement->getId() : ($announcement->id ?? null);
            if ($title === '' || !$announcementId) {
                continue;
            }
            $annUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'announcement', 'view', [$announcementId]);
            $news = [
                '@type' => 'NewsArticle',
                'headline' => $title,
                'url' => $annUrl,
                'publisher' => ['@id' => $publisherRefId],
            ];
            $rawPosted = method_exists($announcement, 'getDatePosted') ? $announcement->getDatePosted() : ($announcement->datePosted ?? null);
            if ($rawPosted instanceof \DateTimeInterface) {
                $news['datePublished'] = $rawPosted->format('c');
            } elseif ($isoPosted = $this->formatIso8601DateTime((string) $rawPosted)) {
                $news['datePublished'] = $isoPosted;
            }
            $desc = $this->summarizeText((string) ($announcement->getLocalizedData('descriptionShort') ?: $announcement->getLocalizedData('description') ?: ''));
            if ($desc !== '') {
                $news['description'] = $desc;
            }
            $listItems[] = [
                '@type' => 'ListItem',
                'position' => $position++,
                'item' => $news,
            ];
        }

        return $listItems;
    }

    /**
     * Parse and validate external social/directory profile URLs for Schema.org sameAs.
     */
    private function getOrganizationSameAsUrls(bool $excludeIssnPortal = false): array
    {
        $urls = [];
        $raw = trim($this->getSiteInheritedOption('organizationSameAs'));
        if ($raw !== '') {
            $parts = preg_split('/[\r\n,]+/u', $raw) ?: [];
            foreach ($parts as $part) {
                if ($valid = $this->sanitizeHttpUrl((string) $part)) {
                    if ($excludeIssnPortal && str_starts_with($valid, 'https://portal.issn.org/resource/ISSN/')) {
                        continue;
                    }
                    $urls[$valid] = $valid;
                }
            }
        }

        // Also include external directory profile URLs configured in indexingList (Label|URL format)
        $indexingRaw = trim((string) $this->getOption('indexingList'));
        if ($indexingRaw !== '') {
            foreach (explode(',', $indexingRaw) as $part) {
                if (!str_contains($part, '|')) {
                    continue;
                }
                [, $rawUrl] = array_pad(explode('|', $part, 2), 2, '');
                if ($valid = $this->sanitizeHttpUrl((string) $rawUrl)) {
                    if ($excludeIssnPortal && str_starts_with($valid, 'https://portal.issn.org/resource/ISSN/')) {
                        continue;
                    }
                    $urls[$valid] = $valid;
                }
            }
        }

        return array_values($urls);
    }

    /**
     * Read a theme option for the current context, falling back to site-level (context_id = 0) settings.
     */
    private function getSiteInheritedOption(string $name, ?int $contextId = null): string
    {
        $value = trim((string) $this->getOption($name));
        if ($value !== '') {
            return $value;
        }
        $resolvedContextId = $contextId ?? (Application::get()->getRequest()->getContext()?->getId() ?? PKPApplication::SITE_CONTEXT_ID);
        if ((int) $resolvedContextId === PKPApplication::SITE_CONTEXT_ID) {
            return '';
        }
        $siteOptions = $this->rememberCached(
            'editorial_site_theme_options_v1',
            300,
            static function (): array {
                $rows = DB::table('plugin_settings')
                    ->where('plugin_name', 'editorialthemeplugin')
                    ->where('context_id', PKPApplication::SITE_CONTEXT_ID)
                    ->get(['setting_name', 'setting_value']);
                $map = [];
                foreach ($rows as $row) {
                    $map[(string) $row->setting_name] = (string) ($row->setting_value ?? '');
                }
                return $map;
            }
        );
        return trim((string) ($siteOptions[$name] ?? ''));
    }

    /**
     * Enrich a Schema.org publisher Organization node with legalName, parentOrganization, foundingDate, and policy URLs.
     */
    private function enrichPublisherOrganizationNode(array &$organizationNode, Request $request, ?Context $context): void
    {
        $contextId = $context ? (int) $context->getId() : PKPApplication::SITE_CONTEXT_ID;

        if ($legalName = $this->getSiteInheritedOption('organizationLegalName', $contextId)) {
            $organizationNode['legalName'] = $legalName;
        }
        if ($foundingDate = $this->getSiteInheritedOption('organizationFoundingDate', $contextId)) {
            $organizationNode['foundingDate'] = $foundingDate;
        }
        if ($parentName = $this->getSiteInheritedOption('parentOrganizationName', $contextId)) {
            $parentNode = [
                '@type' => 'Organization',
                'name' => $parentName,
            ];
            if ($parentUrl = $this->sanitizeHttpUrl($this->getSiteInheritedOption('parentOrganizationUrl', $contextId))) {
                $parentNode['url'] = $parentUrl;
            }
            $organizationNode['parentOrganization'] = $parentNode;
        }

        $siteLinks = $this->getSiteCustomPageLinks($request);
        $journalLinks = $context ? $this->getJournalCustomPageLinks($request, $context) : [];
        $dispatcher = $request->getDispatcher();
        $contextPath = $context ? (string) $context->getPath() : 'index';

        $publishingPrinciples = $this->sanitizeHttpUrl($this->getSiteInheritedOption('publishingPrinciplesUrl', $contextId))
            ?: ($journalLinks['policies'] ?? null)
            ?: ($context ? $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'about') : null)
            ?: ($siteLinks['policies'] ?? null);
        if ($publishingPrinciples) {
            $organizationNode['publishingPrinciples'] = $publishingPrinciples;
        }

        $correctionsPolicy = $this->sanitizeHttpUrl($this->getSiteInheritedOption('correctionsPolicyUrl', $contextId))
            ?: ($siteLinks['corrections-retractions'] ?? null)
            ?: ($journalLinks['policies'] ?? null);
        if ($correctionsPolicy) {
            $organizationNode['correctionsPolicy'] = $correctionsPolicy;
        }

        $ethicsPolicy = $this->sanitizeHttpUrl($this->getSiteInheritedOption('ethicsPolicyUrl', $contextId))
            ?: ($journalLinks['policies'] ?? null)
            ?: ($siteLinks['policies'] ?? null);
        if ($ethicsPolicy) {
            $organizationNode['ethicsPolicy'] = $ethicsPolicy;
        }
    }

    /**
     * Populate telephone, PostalAddress, ContactPoint, and sameAs fields on a Schema.org Organization node.
     */
    private function applyOrganizationContactAndAddress(
        array &$organizationNode,
        string $phone,
        string $address,
        string $countryName,
        string $email,
        string $contactName
    ): void {
        if ($phone !== '') {
            $organizationNode['telephone'] = $phone;
        }
        if ($address !== '' || $countryName !== '') {
            $postal = ['@type' => 'PostalAddress'];
            if ($address !== '') {
                $postal['streetAddress'] = $address;
            }
            if ($countryName !== '') {
                $postal['addressCountry'] = $countryName;
            }
            $organizationNode['address'] = $postal;
        }
        if ($email !== '' || $phone !== '' || $contactName !== '') {
            $contactPoint = [
                '@type' => 'ContactPoint',
                'contactType' => 'editorial office',
            ];
            if ($email !== '') {
                $contactPoint['email'] = $email;
            }
            if ($phone !== '') {
                $contactPoint['telephone'] = $phone;
            }
            if ($contactName !== '') {
                $contactPoint['name'] = $contactName;
            }
            $organizationNode['contactPoint'] = $contactPoint;
        }
        $sameAsUrls = $this->getOrganizationSameAsUrls(true);
        if ($sameAsUrls) {
            $organizationNode['sameAs'] = count($sameAsUrls) === 1 ? $sameAsUrls[0] : $sameAsUrls;
        }
    }

    /**
     * Build Schema.org graph for journal landing page (`Periodical`, `WebSite`, `CollectionPage`, `ItemList`, `ScholarlyArticle`).
     */
    private function buildJournalJsonLd(
        Request $request,
        Context $context,
        TemplateManager $templateMgr,
        string $canonicalUrl,
        string $pageTitle,
        string $description,
        array $policyData,
        ?Issue $issue = null,
        ?array $journalSummary = null
    ): array {
        $dispatcher = $request->getDispatcher();
        $contextPath = (string) $context->getPath();
        $journalName = trim((string) $context->getLocalizedName());
        $noPublish = ((int) ($context->getData('publishingMode') ?? Journal::PUBLISHING_MODE_OPEN)) === Journal::PUBLISHING_MODE_NONE;
        $isOa = !empty($policyData['isOpenAccess']);

        $periodicalId = $canonicalUrl . '#periodical';
        $websiteId = $canonicalUrl . '#website';
        $webpageId = $canonicalUrl . '#webpage';
        $orgId = $canonicalUrl . '#organization';

        $publisherName = trim((string) ($policyData['publisherName'] ?? '')) ?: $journalName;
        $organizationNode = [
            '@type' => 'Organization',
            '@id' => $orgId,
            'name' => $publisherName,
            'url' => !empty($policyData['publisherUrl']) ? $policyData['publisherUrl'] : $canonicalUrl,
        ];
        $contactEmail = trim((string) $context->getData('contactEmail'));
        $contactPhone = trim((string) $context->getData('contactPhone')) ?: trim((string) $this->getOption('organizationPhone'));
        $mailingAddress = trim((string) preg_replace('/\s+/u', ' ', strip_tags((string) $context->getData('mailingAddress'))));
        if ($mailingAddress === '') {
            $mailingAddress = trim((string) $this->getOption('organizationAddress'));
        }
        $countryName = trim((string) ($policyData['countryName'] ?? ''));
        $this->applyOrganizationContactAndAddress($organizationNode, $contactPhone, $mailingAddress, $countryName, $contactEmail, '');
        $this->enrichPublisherOrganizationNode($organizationNode, $request, $context);

        $issns = array_values(array_unique(array_filter([
            $policyData['onlineIssn'] ?? '',
            $policyData['printIssn'] ?? '',
        ])));

        $periodicalNode = [
            '@type' => 'Periodical',
            '@id' => $periodicalId,
            'name' => $journalName,
            'url' => $canonicalUrl,
            'isAccessibleForFree' => $isOa,
            'publishingPrinciples' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'about'),
            'publisher' => ['@id' => $orgId],
        ];
        if ($description !== '') {
            $periodicalNode['description'] = $description;
        }
        if ($issns) {
            $periodicalNode['issn'] = count($issns) === 1 ? $issns[0] : $issns;
            $issnUrls = array_map(
                static fn(string $issn): string => 'https://portal.issn.org/resource/ISSN/' . rawurlencode(trim($issn)),
                $issns
            );
            $periodicalNode['sameAs'] = count($issnUrls) === 1 ? $issnUrls[0] : $issnUrls;
        }
        if (!empty($policyData['licenseUrl'])) {
            $periodicalNode['license'] = $policyData['licenseUrl'];
        }
        if (!$noPublish && $issue) {
            $issueUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'issue', 'view', [$issue->getBestIssueId()]);
            $issueDesc = $this->summarizeText((string) $issue->getLocalizedDescription());
            $issueNode = $this->buildIssueJsonLd($context, $issue, $issueUrl, (string) $issue->getIssueIdentification(), $issueDesc);
            $periodicalNode['hasPart'] = $issueNode;
        }

        $journalSearchUrl = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'search');
        $websiteNode = [
            '@type' => 'WebSite',
            '@id' => $websiteId,
            'name' => $journalName,
            'url' => $canonicalUrl,
            'publisher' => ['@id' => $orgId],
            'potentialAction' => [
                '@type' => 'SearchAction',
                'target' => [
                    '@type' => 'EntryPoint',
                    'urlTemplate' => $this->buildSearchUrlTemplate($journalSearchUrl, 'query', 'search_term_string'),
                ],
                'query-input' => 'required name=search_term_string',
            ],
        ];

        $webpageNode = [
            '@type' => 'CollectionPage',
            '@id' => $webpageId,
            'name' => $pageTitle ?: $journalName,
            'url' => $canonicalUrl,
            'isPartOf' => ['@id' => $websiteId],
            'mainEntity' => ['@id' => $periodicalId],
        ];
        if ($description !== '') {
            $webpageNode['description'] = $description;
        }

        $graph = [
            $organizationNode,
            $websiteNode,
            $periodicalNode,
            $webpageNode,
        ];

        $recentArticles = !$noPublish ? array_slice((array) ($journalSummary['recentArticles'] ?? []), 0, 6) : [];
        if ($recentArticles) {
            $articleItems = $this->buildArticleSummaryListItems($request, $recentArticles, $orgId, [$contextPath => $isOa]);
            if ($articleItems) {
                $graph[] = [
                    '@type' => 'ItemList',
                    '@id' => $canonicalUrl . '#recent-publications',
                    'name' => __('plugins.themes.editorial.site.recentPublications'),
                    'numberOfItems' => count($articleItems),
                    'itemListElement' => $articleItems,
                ];
            }
        }

        $newsItems = $this->buildHomepageAnnouncementsListItems($request, $templateMgr, $context, $orgId);
        if ($newsItems) {
            $graph[] = [
                '@type' => 'ItemList',
                '@id' => $canonicalUrl . '#announcements',
                'name' => __('announcement.announcements'),
                'numberOfItems' => count($newsItems),
                'itemListElement' => $newsItems,
            ];
        }

        $siteTitle = trim((string) ($request->getSite()?->getLocalizedTitle() ?? ''));
        $crumbs = [];
        if ($siteTitle !== '') {
            $crumbs[] = ['name' => $siteTitle, 'url' => $dispatcher->url($request, PKPApplication::ROUTE_PAGE, 'index')];
        }
        $crumbs[] = ['name' => $journalName, 'url' => $canonicalUrl];
        $graph[] = $this->buildBreadcrumbJsonLd($crumbs);

        return [
            '@context' => 'https://schema.org',
            '@graph' => $graph,
        ];
    }

    /**
     * Build Schema.org PublicationIssue JSON-LD payload.
     */
    private function buildIssueJsonLd(
        Context $context,
        Issue $issue,
        string $canonicalUrl,
        string $issueTitle,
        string $description
    ): array {
        $ld = [
            '@type' => 'PublicationIssue',
            'name' => $issueTitle,
            'url' => $canonicalUrl,
            'isPartOf' => [
                '@type' => 'Periodical',
                'name' => trim((string) $context->getLocalizedName()),
            ],
        ];
        if ($description !== '') {
            $ld['description'] = $description;
        }
        if ($issue->getShowVolume()) {
            $ld['volumeNumber'] = (string) $issue->getVolume();
        }
        if ($issue->getShowNumber()) {
            $ld['issueNumber'] = (string) $issue->getNumber();
        }
        if ($isoIssueDate = $this->formatIso8601DateTime((string) $issue->getDatePublished())) {
            $ld['datePublished'] = $isoIssueDate;
        }
        return $ld;
    }

    /**
     * Format a date or datetime string as ISO 8601 with timezone offset for Schema.org properties.
     */
    private function formatIso8601DateTime(string $dateStr): ?string
    {
        $trimmed = trim($dateStr);
        if ($trimmed === '') {
            return null;
        }
        $ts = strtotime($trimmed);
        if ($ts === false) {
            return null;
        }
        return date('c', $ts);
    }

    /**
     * Summarize HTML/text safely for meta descriptions without breaking mid-word.
     */
    private function summarizeText(string $htmlOrText, int $maxLength = 160): string
    {
        $plain = html_entity_decode(strip_tags($htmlOrText), ENT_QUOTES | ENT_HTML5, 'UTF-8');
        $plain = trim((string) preg_replace('/\s+/u', ' ', $plain));
        if ($plain === '' || mb_strlen($plain, 'UTF-8') <= $maxLength) {
            return $plain;
        }
        $slice = mb_substr($plain, 0, $maxLength - 1, 'UTF-8');
        $lastSpace = mb_strrpos($slice, ' ', 0, 'UTF-8');
        if ($lastSpace !== false && $lastSpace > (int) ($maxLength * 0.6)) {
            $slice = mb_substr($slice, 0, $lastSpace, 'UTF-8');
        }
        return rtrim($slice, " \t\n\r\0\x0B.,;:") . '…';
    }

    /**
     * Validate and return an http/https URL or null.
     */
    private function sanitizeHttpUrl(string $url): ?string
    {
        $url = trim($url);
        if ($url === '' || !filter_var($url, FILTER_VALIDATE_URL)) {
            return null;
        }
        $scheme = strtolower((string) parse_url($url, PHP_URL_SCHEME));
        return in_array($scheme, ['http', 'https'], true) ? $url : null;
    }

    /**
     * Return ISO alpha-2 => localized country name map.
     *
     * @return array<string, string>
     */
    private function getCountryMap(): array
    {
        static $map;
        if ($map !== null) {
            return $map;
        }
        $map = [];
        try {
            foreach (Locale::getCountries() as $country) {
                $map[strtoupper($country->getAlpha2())] = $country->getLocalName();
            }
        } catch (\Throwable) {
            $map = [];
        }
        return $map;
    }

    /**
     * Cache helper with direct computation fallback if cache storage fails.
     */
    private function rememberCached(string $key, int $ttlSeconds, callable $resolver): array
    {
        try {
            return Cache::remember($key, $ttlSeconds, $resolver);
        } catch (\Throwable) {
            return $resolver();
        }
    }

    /**
     * Count published issues and articles for a single journal context.
     */
    private function computeJournalStats(int $contextId): array
    {
        return [
            'issues' => Repo::issue()->getCollector()
                ->filterByContextIds([$contextId])
                ->filterByPublished(true)
                ->getCount(),
            'articles' => Repo::submission()->getCollector()
                ->filterByContextIds([$contextId])
                ->filterByStatus([PKPSubmission::STATUS_PUBLISHED])
                ->getCount(),
        ];
    }

    /**
     * Compute opt-in editorial peer-review & turnaround metrics (used only when PFL is inactive).
     */
    private function computeEditorialMetrics(int $contextId): array
    {
        $rows = DB::table('submissions as s')
            ->join('publications as p', 's.current_publication_id', '=', 'p.publication_id')
            ->join('sections as sec', 'p.section_id', '=', 'sec.section_id')
            ->where('s.context_id', $contextId)
            ->where('sec.meta_reviewed', 1)
            ->whereIn('s.status', [PKPSubmission::STATUS_PUBLISHED, PKPSubmission::STATUS_DECLINED])
            ->select(['s.submission_id', 's.status', 's.date_submitted', 'p.date_published'])
            ->get();

        $reviewableCount = $rows->count();
        $publishedCount = 0;
        $daysList = [];

        foreach ($rows as $row) {
            if ((int) $row->status === PKPSubmission::STATUS_PUBLISHED) {
                $publishedCount++;
                if ($row->date_submitted && $row->date_published) {
                    $subTs = strtotime((string) $row->date_submitted);
                    $pubTs = strtotime((string) $row->date_published);
                    if ($subTs !== false && $pubTs !== false && $pubTs >= $subTs) {
                        $daysList[] = (int) round(($pubTs - $subTs) / 86400);
                    }
                }
            }
        }

        $acceptanceRate = $reviewableCount > 0 ? (int) round(($publishedCount / $reviewableCount) * 100) : null;
        $avgDays = count($daysList) > 0 ? (int) round(array_sum($daysList) / count($daysList)) : null;

        $avgReviewers = null;
        if ($publishedCount > 0) {
            $revCounts = DB::table('review_assignments as ra')
                ->join('submissions as s', 'ra.submission_id', '=', 's.submission_id')
                ->join('publications as p', 's.current_publication_id', '=', 'p.publication_id')
                ->join('sections as sec', 'p.section_id', '=', 'sec.section_id')
                ->where('s.context_id', $contextId)
                ->where('sec.meta_reviewed', 1)
                ->where('s.status', PKPSubmission::STATUS_PUBLISHED)
                ->whereNotNull('ra.date_completed')
                ->groupBy('s.submission_id')
                ->selectRaw('COUNT(DISTINCT ra.reviewer_id) as cnt')
                ->pluck('cnt')
                ->all();

            if ($revCounts) {
                $avgReviewers = round(array_sum($revCounts) / count($revCounts), 1);
            }
        }

        return [
            'publishedReviewedCount' => $publishedCount,
            'acceptanceRate' => $acceptanceRate,
            'avgDaysToPublish' => $avgDays,
            'avgReviewers' => $avgReviewers,
        ];
    }

    /**
     * Get cached journal counts, current issue identification, and recent published articles.
     */
    private function getCachedJournalSummary(
        int $contextId,
        string $journalPath,
        string $journalAcronym,
        string $journalName,
        string $locale
    ): array {
        return $this->rememberCached(
            "editorial_theme_stats_v3_{$contextId}_{$locale}",
            300,
            function () use ($contextId, $journalPath, $journalAcronym, $journalName): array {
                $stats = $this->computeJournalStats($contextId);
                $currentIssue = Repo::issue()->getCurrent($contextId, true);
                return [
                    'issues' => $stats['issues'],
                    'articles' => $stats['articles'],
                    'currentIssue' => $currentIssue ? $currentIssue->getIssueIdentification() : null,
                    'currentIssueCoverUrl' => $currentIssue ? $currentIssue->getLocalizedCoverImageUrl() : null,
                    'recentArticles' => $this->fetchRecentJournalArticles(
                        $contextId,
                        $journalPath,
                        $journalAcronym,
                        $journalName,
                        6
                    ),
                ];
            }
        );
    }

    /**
     * Fetch latest published article summaries for a journal.
     *
     * @return array<int, array<string, mixed>>
     */
    private function fetchRecentJournalArticles(
        int $journalId,
        string $journalPath,
        string $journalAcronym,
        string $journalName,
        int $limit = 2
    ): array {
        $items = [];
        $recentSubs = Repo::submission()->getCollector()
            ->filterByContextIds([$journalId])
            ->filterByStatus([PKPSubmission::STATUS_PUBLISHED])
            ->orderBy(SubmissionCollector::ORDERBY_DATE_PUBLISHED, SubmissionCollector::ORDER_DIR_DESC)
            ->limit($limit)
            ->getMany();

        foreach ($recentSubs as $submission) {
            $publication = $submission->getCurrentPublication();
            if (!$publication) {
                continue;
            }
            $title = trim(strip_tags((string) $publication->getLocalizedFullTitle(null, 'html')));
            if ($title === '') {
                continue;
            }
            $authorNames = [];
            foreach ((array) ($publication->getData('authors')?->toArray() ?? $publication->getData('authors') ?? []) as $author) {
                $fullName = trim((string) $author->getFullName());
                if ($fullName !== '') {
                    $authorNames[] = $fullName;
                }
            }
            $items[] = [
                'id' => (int) $submission->getId(),
                'articlePath' => (string) ($publication->getData('urlPath') ?: $submission->getId()),
                'title' => $title,
                'authors' => trim((string) $publication->getShortAuthorString()),
                'authorNames' => $authorNames,
                'datePublished' => (string) $publication->getData('datePublished'),
                'pages' => trim((string) $publication->getData('pages')),
                'journalId' => $journalId,
                'journalPath' => $journalPath,
                'journalAcronym' => $journalAcronym,
                'journalName' => $journalName,
            ];
        }

        return $items;
    }

    /**
     * Collect cached publisher-wide metrics, current issue metadata, and footer journal links.
     */
    private function computeSiteData(): array
    {
        /** @var JournalDAO $journalDao */
        $journalDao = DAORegistry::getDAO('JournalDAO');
        $journals = $journalDao->getAll(true)->toArray();

        $totalIssues = 0;
        $totalArticles = 0;
        $journalsMeta = [];
        $navJournals = [];
        $latestArticles = [];

        foreach ($journals as $journal) {
            $journalId = (int) $journal->getId();
            $journalPath = $journal->getPath();
            $journalName = $journal->getLocalizedName();
            $journalAcronym = $journal->getLocalizedAcronym() ?: $journalPath;
            $publishingMode = (int) ($journal->getData('publishingMode') ?? Journal::PUBLISHING_MODE_OPEN);
            $isRestricted = (bool) $journal->getData('restrictSiteAccess');
            $noOnlinePublish = $publishingMode === Journal::PUBLISHING_MODE_NONE;

            $navJournals[] = [
                'id' => $journalId,
                'path' => $journalPath,
                'name' => $journalName,
                'acronym' => $journal->getLocalizedAcronym(),
            ];

            // Respect restrictSiteAccess and PUBLISHING_MODE_NONE: do not expose issue/article metadata publicly
            if ($isRestricted || $noOnlinePublish) {
                $journalsMeta[$journalId] = [
                    'issues' => 0,
                    'articles' => 0,
                    'currentIssue' => null,
                    'currentIssueCoverUrl' => null,
                    'isRestricted' => $isRestricted,
                    'noPublish' => $noOnlinePublish,
                ];
                continue;
            }

            $stats = $this->computeJournalStats($journalId);
            $currentIssue = Repo::issue()->getCurrent($journalId, true);

            $totalIssues += $stats['issues'];
            $totalArticles += $stats['articles'];

            $journalsMeta[$journalId] = [
                'name' => $journalName,
                'acronym' => $journalAcronym,
                'path' => $journalPath,
                'onlineIssn' => trim((string) $journal->getData('onlineIssn')),
                'printIssn' => trim((string) $journal->getData('printIssn')),
                'publishingMode' => $publishingMode,
                'contactPhone' => trim((string) $journal->getData('contactPhone')),
                'mailingAddress' => trim((string) preg_replace('/\s+/u', ' ', strip_tags((string) $journal->getData('mailingAddress')))),
                'country' => strtoupper(trim((string) $journal->getData('country'))),
                'issues' => $stats['issues'],
                'articles' => $stats['articles'],
                'currentIssue' => $currentIssue ? $currentIssue->getIssueIdentification() : null,
                'currentIssueCoverUrl' => $currentIssue ? $currentIssue->getLocalizedCoverImageUrl() : null,
                'hasMetrics' => $this->isPluginEnabled('generic', 'journalmetricsplugin', $journalId),
                'hasCertificateVerify' => $this->isPluginEnabled('generic', 'reviewercertificateplugin', $journalId),
                'isRestricted' => false,
                'noPublish' => false,
            ];

            foreach ($this->fetchRecentJournalArticles($journalId, $journalPath, $journalAcronym, $journalName, 2) as $articleItem) {
                $latestArticles[] = $articleItem;
            }
        }

        usort(
            $latestArticles,
            static fn (array $a, array $b): int => strcmp($b['datePublished'], $a['datePublished'])
        );

        return [
            'journalCount' => count($journals),
            'totalIssues' => $totalIssues,
            'totalArticles' => $totalArticles,
            'journalsMeta' => $journalsMeta,
            'navJournals' => $navJournals,
            'latestArticles' => array_slice($latestArticles, 0, 8),
        ];
    }

    /**
     * Enrich OJS journal sitemap <url> entries with ISO 8601 <lastmod> timestamps.
     */
    public function enrichJournalSitemapLastmod(string $hookName, array $args): bool
    {
        $doc = $args[0] ?? null;
        if (!$doc instanceof \DOMDocument || !$doc->documentElement) {
            return false;
        }

        $request = Application::get()->getRequest();
        $context = $request->getContext();
        if (!$context) {
            return false;
        }

        $journalId = (int) $context->getId();

        $articleLastmodByKey = [];
        $latestArticleTs = 0;
        $subRows = DB::table('submissions as s')
            ->join('publications as p', 'p.publication_id', '=', 's.current_publication_id')
            ->where('s.context_id', $journalId)
            ->where('s.status', PKPSubmission::STATUS_PUBLISHED)
            ->select([
                's.submission_id',
                's.last_modified as sub_last_modified',
                'p.url_path',
                'p.last_modified as pub_last_modified',
                'p.date_published',
            ])
            ->get();

        foreach ($subRows as $row) {
            $bestTs = $this->maxTimestamp([
                (string) ($row->pub_last_modified ?? ''),
                (string) ($row->sub_last_modified ?? ''),
                (string) ($row->date_published ?? ''),
            ]);
            if ($bestTs === null) {
                continue;
            }
            $iso = date('c', $bestTs);
            $articleLastmodByKey[(string) $row->submission_id] = $iso;
            if (!empty($row->url_path)) {
                $articleLastmodByKey[(string) $row->url_path] = $iso;
            }
            if ($bestTs > $latestArticleTs) {
                $latestArticleTs = $bestTs;
            }
        }

        $issueLastmodByKey = [];
        $latestIssueTs = 0;
        $issueRows = DB::table('issues')
            ->where('journal_id', $journalId)
            ->where('published', 1)
            ->select(['issue_id', 'url_path', 'last_modified', 'date_published'])
            ->get();

        foreach ($issueRows as $row) {
            $bestTs = $this->maxTimestamp([
                (string) ($row->last_modified ?? ''),
                (string) ($row->date_published ?? ''),
            ]);
            if ($bestTs === null) {
                continue;
            }
            $iso = date('c', $bestTs);
            $issueLastmodByKey[(string) $row->issue_id] = $iso;
            if (!empty($row->url_path)) {
                $issueLastmodByKey[(string) $row->url_path] = $iso;
            }
            if ($bestTs > $latestIssueTs) {
                $latestIssueTs = $bestTs;
            }
        }

        $announcementLastmodById = [];
        $latestAnnouncementTs = 0;
        if ($context->getData('enableAnnouncements') == 1) {
            $announcements = \PKP\announcement\Announcement::withContextIds([$journalId])
                ->get(['announcement_id', 'date_posted']);
            foreach ($announcements as $ann) {
                $annId = $ann->id ?? null;
                $rawPosted = $ann->datePosted ?? null;
                $ts = $rawPosted instanceof \DateTimeInterface
                    ? $rawPosted->getTimestamp()
                    : $this->maxTimestamp([(string) $rawPosted]);
                if (!$annId || $ts === null) {
                    continue;
                }
                $announcementLastmodById[(string) $annId] = date('c', $ts);
                if ($ts > $latestAnnouncementTs) {
                    $latestAnnouncementTs = $ts;
                }
            }
        }

        $latestIssueIso = $latestIssueTs > 0 ? date('c', $latestIssueTs) : null;
        $latestAnnouncementIso = $latestAnnouncementTs > 0 ? date('c', $latestAnnouncementTs) : null;
        $maxContentTs = max($latestArticleTs, $latestIssueTs, $latestAnnouncementTs);
        $fallbackIso = $maxContentTs > 0 ? date('c', $maxContentTs) : date('c');

        foreach ($doc->documentElement->getElementsByTagName('url') as $urlNode) {
            if (!$urlNode instanceof \DOMElement) {
                continue;
            }
            if ($urlNode->getElementsByTagName('lastmod')->length > 0) {
                continue;
            }
            $locNode = $urlNode->getElementsByTagName('loc')->item(0);
            $loc = $locNode ? trim((string) $locNode->textContent) : '';
            $path = (string) (parse_url($loc, PHP_URL_PATH) ?? '');

            $lastmod = $fallbackIso;
            if (preg_match('~/article/(?:view|download)/([^/?#]+)~', $path, $m)) {
                $key = rawurldecode($m[1]);
                $lastmod = $articleLastmodByKey[$key] ?? $fallbackIso;
            } elseif (preg_match('~/issue/view/([^/?#]+)~', $path, $m)) {
                $key = rawurldecode($m[1]);
                $lastmod = $issueLastmodByKey[$key] ?? $latestIssueIso ?? $fallbackIso;
            } elseif (preg_match('~/issue/(?:current|archive)/?$~', $path)) {
                $lastmod = $latestIssueIso ?? $fallbackIso;
            } elseif (preg_match('~/announcement/view/([^/?#]+)~', $path, $m)) {
                $key = rawurldecode($m[1]);
                $lastmod = $announcementLastmodById[$key] ?? $latestAnnouncementIso ?? $fallbackIso;
            } elseif (preg_match('~/announcement/?$~', $path)) {
                $lastmod = $latestAnnouncementIso ?? $fallbackIso;
            }

            $lastmodEl = $doc->createElement('lastmod', $lastmod);
            $insertBefore = $urlNode->getElementsByTagName('changefreq')->item(0)
                ?? $urlNode->getElementsByTagName('priority')->item(0);
            if ($insertBefore) {
                $urlNode->insertBefore($lastmodEl, $insertBefore);
            } else {
                $urlNode->appendChild($lastmodEl);
            }
        }

        return false;
    }

    /**
     * Return the highest valid Unix timestamp from an array of date/datetime strings.
     *
     * @param array<int, string> $candidates
     */
    private function maxTimestamp(array $candidates): ?int
    {
        $max = null;
        foreach ($candidates as $raw) {
            $trimmed = trim($raw);
            if ($trimmed === '') {
                continue;
            }
            $ts = strtotime($trimmed);
            if ($ts === false) {
                continue;
            }
            if ($max === null || $ts > $max) {
                $max = $ts;
            }
        }
        return $max;
    }

    /**
     * Resolve portable root-relative NMI_TYPE_REMOTE_URL items dynamically via OJS dispatcher.
     */
    public function resolveNavigationMenuDisplaySettings(string $hookName, array $args): bool
    {
        $nmi = $args[0] ?? null;
        if (!is_object($nmi) || !method_exists($nmi, 'getType') || !method_exists($nmi, 'getUrl') || !method_exists($nmi, 'setUrl')) {
            return false;
        }
        if ($nmi->getType() !== \PKP\navigationMenu\NavigationMenuItem::NMI_TYPE_REMOTE_URL) {
            return false;
        }
        $rawUrl = trim((string) $nmi->getUrl());
        if ($rawUrl === '' || !str_starts_with($rawUrl, '/') || str_starts_with($rawUrl, '//')) {
            return false;
        }
        $request = Application::get()->getRequest();
        $nmi->setUrl($this->resolvePortableUrl($request, $rawUrl));
        return false;
    }

    /**
     * Rewrite portable root-relative links inside sidebar block HTML output.
     */
    public function resolveSidebarHtmlLinks(string $hookName, array $args): bool
    {
        if (!isset($args[2]) || !is_string($args[2]) || $args[2] === '') {
            return false;
        }
        $request = Application::get()->getRequest();
        $args[2] = $this->resolvePortableHtmlUrls($request, $args[2]);
        return false;
    }

    /**
     * Safely interpret boolean-like theme option values ('true', 'false', true, false, 1, 0).
     */
    private function isOptionEnabled(string $name, bool $default = false): bool
    {
        $raw = $this->getOption($name);
        if ($raw === null || $raw === '') {
            return $default;
        }
        if (is_bool($raw)) {
            return $raw;
        }
        $parsed = filter_var($raw, FILTER_VALIDATE_BOOLEAN, FILTER_NULL_ON_FAILURE);
        return $parsed ?? $default;
    }

    /**
     * Build dynamic dispatcher URLs for existing site-level custom pages.
     *
     * @return array<string, string>
     */
    private function getSiteCustomPageLinks(Request $request): array
    {
        $slugs = $this->rememberCached(
            'editorial_site_custom_slugs_v1',
            300,
            static fn (): array => DB::table('navigation_menu_items')
                ->whereNull('context_id')
                ->where('type', 'NMI_TYPE_CUSTOM')
                ->whereNotNull('path')
                ->where('path', '!=', '')
                ->pluck('path')
                ->all()
        );
        $dispatcher = $request->getDispatcher();
        $links = [];
        foreach ($slugs as $slug) {
            $slug = trim((string) $slug);
            if ($slug !== '') {
                $links[$slug] = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, 'index', $slug);
            }
        }
        return $links;
    }

    /**
     * Build dynamic dispatcher URLs for existing journal-level custom & plugin pages.
     *
     * @return array<string, string>
     */
    private function getJournalCustomPageLinks(Request $request, Context $context): array
    {
        $contextId = (int) $context->getId();
        $contextPath = (string) $context->getPath();
        $slugs = $this->rememberCached(
            "editorial_journal_custom_slugs_v1_{$contextId}",
            300,
            static fn (): array => DB::table('navigation_menu_items')
                ->where('context_id', $contextId)
                ->where('type', 'NMI_TYPE_CUSTOM')
                ->whereNotNull('path')
                ->where('path', '!=', '')
                ->pluck('path')
                ->all()
        );
        $dispatcher = $request->getDispatcher();
        $links = [];
        foreach ($slugs as $slug) {
            $slug = trim((string) $slug);
            if ($slug !== '') {
                $links[$slug] = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, $slug);
            }
        }
        if ($this->isPluginEnabled('generic', 'indexingpagemanagerplugin', $contextId)) {
            $links['databases'] = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'about', 'databases');
        }
        if ($this->isPluginEnabled('generic', 'journalmetricsplugin', $contextId)) {
            $links['metrics'] = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'journalmetrics', 'publicpage');
        }
        if ($this->isPluginEnabled('generic', 'reviewercertificateplugin', $contextId)) {
            $links['certificateVerify'] = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, 'certificate', 'verify');
        }
        return $links;
    }

    /**
     * Rewrite portable root-relative href/src paths in rendered rich-text Smarty variables.
     */
    private function resolvePortableTemplateVars(Request $request, TemplateManager $templateMgr): void
    {
        foreach ([
            'content',
            'additionalHomeContent',
            'pageFooter',
            'privacyStatement',
            'about',
            'submissionChecklist',
            'authorGuidelines',
            'editorialHistory',
            'announcementsIntroduction',
        ] as $varName) {
            $value = $templateMgr->getTemplateVars($varName);
            if (is_string($value) && str_contains($value, '/')) {
                $templateMgr->assign($varName, $this->resolvePortableHtmlUrls($request, $value));
            }
        }
    }

    /**
     * Replace root-relative href/src attributes with environment-accurate OJS URLs.
     */
    private function resolvePortableHtmlUrls(Request $request, string $html): string
    {
        return (string) preg_replace_callback(
            '/\b(href|src)=(["\'])(\/[^"\']*)\2/i',
            fn (array $m): string => $m[1] . '=' . $m[2] . htmlspecialchars($this->resolvePortableUrl($request, $m[3]), ENT_QUOTES, 'UTF-8') . $m[2],
            $html
        );
    }

    /**
     * Map a root-relative path (/ijier/about, /index/policies, /public/...) onto the active OJS base_url and routing mode.
     */
    private function resolvePortableUrl(Request $request, string $rawUrl): string
    {
        $rawUrl = trim($rawUrl);
        if ($rawUrl === '' || !str_starts_with($rawUrl, '/') || str_starts_with($rawUrl, '//')) {
            return $rawUrl;
        }

        $fragment = '';
        if (($hashPos = strpos($rawUrl, '#')) !== false) {
            $fragment = substr($rawUrl, $hashPos);
            $rawUrl = substr($rawUrl, 0, $hashPos);
        }

        $query = '';
        if (($qPos = strpos($rawUrl, '?')) !== false) {
            $query = substr($rawUrl, $qPos + 1);
            $rawUrl = substr($rawUrl, 0, $qPos);
        }

        $path = '/' . ltrim($rawUrl, '/');
        $baseUrl = rtrim((string) $request->getBaseUrl(), '/');

        if (str_starts_with($path, '/public/') || in_array($path, ['/robots.txt', '/llms.txt', '/favicon.ico'], true)) {
            return $baseUrl . $path . ($query !== '' ? '?' . $query : '') . $fragment;
        }

        if (str_starts_with($path, '/index.php/')) {
            $path = '/' . substr($path, strlen('/index.php/'));
        }

        $dispatcher = $request->getDispatcher();
        $trimmed = trim($path, '/');
        if ($trimmed === '') {
            $url = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, 'index');
        } else {
            $segments = array_values(array_filter(explode('/', $trimmed), static fn (string $s): bool => $s !== ''));
            $contextPath = $segments[0] ?? 'index';
            $page = $segments[1] ?? null;
            $op = $segments[2] ?? null;
            $args = count($segments) > 3 ? array_slice($segments, 3) : null;
            $url = $dispatcher->url($request, PKPApplication::ROUTE_PAGE, $contextPath, $page, $op, $args);
        }

        if ($query !== '') {
            $url .= (str_contains($url, '?') ? '&' : '?') . $query;
        }
        return $url . $fragment;
    }

    /**
     * @copydoc Plugin::getContextSpecificPluginSettingsFile()
     */
    public function getContextSpecificPluginSettingsFile()
    {
        return $this->getPluginPath() . '/settings.xml';
    }

    /**
     * @copydoc Plugin::getInstallSitePluginSettingsFile()
     */
    public function getInstallSitePluginSettingsFile()
    {
        return $this->getPluginPath() . '/settings.xml';
    }

    /**
     * @copydoc Plugin::getDisplayName()
     */
    public function getDisplayName()
    {
        return __('plugins.themes.editorial.name');
    }

    /**
     * @copydoc Plugin::getDescription()
     */
    public function getDescription()
    {
        return __('plugins.themes.editorial.description');
    }
}
