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
use APP\facades\Repo;
use APP\template\TemplateManager;
use Illuminate\Support\Facades\Cache;
use PKP\config\Config;
use PKP\core\PKPSessionGuard;
use PKP\plugins\Hook;
use PKP\submission\PKPSubmission;

class EditorialThemePlugin extends \PKP\plugins\ThemePlugin
{
    public const VALID_PALETTES = ['navy', 'emerald', 'oxblood', 'ink'];
    public const VALID_COLOR_MODES = ['light', 'auto', 'dark'];
    public const VALID_STATS_OPTIONS = ['none', 'bar', 'line'];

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
            'default' => 'Google Scholar, CLOCKSS, LOCKSS, PKP PLN, OAI-PMH, Crossref',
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

        // Load Google Fonts non-blockingly via <link> rather than CSS @import
        $this->addStyle(
            'editorial-fonts',
            'https://fonts.googleapis.com/css2?family=Newsreader:ital,opsz,wght@0,6..72,400;0,6..72,500;0,6..72,600;0,6..72,700;1,6..72,400;1,6..72,500&family=IBM+Plex+Sans:wght@300;400;500;600;700&family=IBM+Plex+Mono:wght@400;500;600&display=swap',
            ['baseUrl' => '']
        );

        // Load compiled Tailwind v4 stylesheet
        $this->addStyle('editorial-tailwind', 'styles/dist/output.css');

        // Load FontAwesome for icons emitted by core/plugin templates
        $request = Application::get()->getRequest();
        $this->addStyle(
            'fontAwesome',
            $request->getBaseUrl() . '/lib/pkp/styles/fontawesome/fontawesome.css',
            ['baseUrl' => '']
        );

        // Load jQuery for compatibility with core/plugin frontend scripts, plus vanilla theme script
        $min = Config::getVar('general', 'enable_minified') ? '.min' : '';
        $this->addScript('jQuery', $request->getBaseUrl() . '/js/build/jquery/jquery' . $min . '.js', ['baseUrl' => '']);
        $this->addScript('editorial-js', 'js/main.js');

        // Register navigation menu areas
        $this->addMenuArea(['primary', 'user']);

        // Expose normalized theme variables to Smarty templates
        Hook::add('TemplateManager::display', $this->assignThemeTemplateData(...));
    }

    /**
     * Pass theme option data cleanly into Smarty templates before rendering.
     */
    public function assignThemeTemplateData(string $hookName, array $args): bool
    {
        /** @var TemplateManager $templateMgr */
        $templateMgr = $args[0];
        $template = $args[1] ?? '';

        $palette = $this->getOption('palette');
        if (!in_array($palette, self::VALID_PALETTES, true)) {
            $palette = 'navy';
        }

        $colorMode = $this->getOption('colorMode');
        if (!in_array($colorMode, self::VALID_COLOR_MODES, true)) {
            $colorMode = 'light';
        }

        $indexingRaw = (string) ($this->getOption('indexingList') ?: 'Google Scholar, CLOCKSS, LOCKSS, PKP PLN, OAI-PMH, Crossref');
        $indexingItems = array_values(array_filter(array_map('trim', explode(',', $indexingRaw))));

        $data = [
            'editorialPalette' => $palette,
            'editorialColorMode' => $colorMode,
            'editorialHeroHeadline' => trim((string) $this->getOption('heroHeadline')),
            'editorialShowStatsStrip' => (bool) $this->getOption('showStatsStrip'),
            'editorialIndexingItems' => $indexingItems,
        ];

        if ($template === 'frontend/pages/indexJournal.tpl') {
            $context = Application::get()->getRequest()->getContext();
            if ($context) {
                $contextId = (int) $context->getId();
                try {
                    $stats = Cache::remember("editorial_theme_stats_{$contextId}", 300, static function () use ($contextId): array {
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
                    });
                } catch (\Throwable) {
                    $stats = [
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
                $data['editorialTotalIssues'] = $stats['issues'];
                $data['editorialTotalArticles'] = $stats['articles'];
            }
        }

        $templateMgr->assign($data);

        return false;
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
