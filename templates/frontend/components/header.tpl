{**
 * plugins/themes/editorial/templates/frontend/components/header.tpl
 *
 * Editorial top utility bar, sticky glassmorphic masthead, search overlay, and mobile menu.
 *}
{strip}
	{assign var="showingLogo" value=true}
	{if !$displayPageHeaderLogo}
		{assign var="showingLogo" value=false}
	{/if}
{/strip}
{if $hideSidebar}
	{assign var="editorialHideSidebar" value=true scope="parent"}
{/if}
{assign var="editorialSidebarPlacement" value=$editorialSidebarPlacement|default:"band"}
{assign var="editorialSidebarCode" value=""}
{if empty($hideSidebar) && empty($editorialHideSidebar) && (empty($isFullWidth) || $editorialSidebarPlacement !== 'none')}
	{capture assign="editorialSidebarCode"}{call_hook name="Templates::Common::Sidebar"}{/capture}
{/if}
{assign var="editorialSidebarCode" value=$editorialSidebarCode scope="parent"}
{assign var="editorialShowSidebarDrawer" value=(!empty($isFullWidth) && !empty($editorialSidebarCode|trim) && ($editorialSidebarPlacement === 'drawer' || $editorialSidebarPlacement === 'both'))}
<!DOCTYPE html>
<html lang="{$currentLocale|replace:"_":"-"}" xml:lang="{$currentLocale|replace:"_":"-"}" data-palette="{$editorialPalette|escape|default:"navy"}" data-color-mode="{$editorialColorMode|escape|default:"light"}">
{if !$pageTitleTranslated}
	{if $pageTitle}
		{capture assign="pageTitleTranslated"}{translate key=$pageTitle}{/capture}
	{elseif $currentContext}
		{assign var="pageTitleTranslated" value=$currentContext->getLocalizedName()}
	{else}
		{assign var="pageTitleTranslated" value=$siteTitle|default:$applicationName}
	{/if}
{/if}
{include file="frontend/components/headerHead.tpl"}
<body class="min-h-screen flex flex-col bg-paper text-ink pkp_page_{$requestedPage|escape|default:"index"} pkp_op_{$requestedOp|escape|default:"index"}{if $showingLogo} has_site_logo{/if}" dir="{$currentLocaleLangDir|escape|default:"ltr"}">

	<div class="pkp_structure_page flex min-h-screen flex-col">

		{include file="frontend/components/skipLinks.tpl"}

		{* Top Dark Utility Bar *}
		<div class="editorial-util bg-ink text-paper">
			<div class="editorial-header-wrap flex min-h-9 flex-wrap items-center justify-between gap-x-4 gap-y-1.5 py-1.5 font-mono text-[11px] uppercase tracking-[0.08em]">
				<div class="flex min-w-0 flex-wrap items-center gap-x-4 gap-y-1 text-paper/85">
					<span class="inline-flex items-center gap-2">
						<span class="editorial-util-dot shrink-0" aria-hidden="true"></span>
						<span>{$editorialAccessLabel|default:"Open Access"|escape} &middot; {$editorialReviewLabel|default:"Peer Reviewed"|escape}</span>
					</span>
					{if $currentContext}
						{if $currentContext->getData('printIssn')}
							<span class="hidden md:inline whitespace-nowrap text-paper/75">ISSN {$currentContext->getData('printIssn')|escape}</span>
						{/if}
						{if $currentContext->getData('onlineIssn')}
							<span class="hidden md:inline whitespace-nowrap text-paper/75">eISSN {$currentContext->getData('onlineIssn')|escape}</span>
						{/if}
					{/if}
				</div>

				<div class="flex min-w-0 flex-wrap items-center gap-4 sm:gap-5">
					{if $currentContext}
						<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="information" op="authors"}" class="hidden xl:inline whitespace-nowrap text-paper/80 hover:text-paper transition-colors">
							{translate key="navigation.infoForAuthors"}
						</a>
						<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="information" op="readers"}" class="hidden xl:inline whitespace-nowrap text-paper/80 hover:text-paper transition-colors">
							{translate key="navigation.infoForReaders"}
						</a>
						<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="information" op="librarians"}" class="hidden xl:inline whitespace-nowrap text-paper/80 hover:text-paper transition-colors">
							{translate key="navigation.infoForLibrarians"}
						</a>
					{/if}
					{if !empty($editorialLanguageLocales) && $editorialLanguageLocales|@count > 1}
						<nav class="editorial-util-lang" aria-label="{translate|escape key="common.language"}">
							<ul class="editorial-util-user-nav">
								<li>
									<a href="#editorialLangMenu" data-editorial-lang-trigger>
										<svg width="13" height="13" viewBox="0 0 16 16" fill="none" aria-hidden="true">
											<circle cx="8" cy="8" r="6" stroke="currentColor" stroke-width="1.3"/>
											<path d="M2 8h12M8 2c1.8 1.6 2.6 3.7 2.6 6S9.8 12.4 8 14M8 2C6.2 3.6 5.4 5.7 5.4 8S6.2 12.4 8 14" stroke="currentColor" stroke-width="1.3"/>
										</svg>
										<span>{$editorialLanguageLocales[$editorialCurrentLocale]|default:$editorialCurrentLocale|escape}</span>
									</a>
									<ul id="editorialLangMenu">
										{foreach from=$editorialLanguageLocales item=localeName key=localeKey}
											<li>
												<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="user" op="setLocale" path=$localeKey source=$smarty.server.SERVER_NAME|cat:$smarty.server.REQUEST_URI}"{if $localeKey == $editorialCurrentLocale} class="is-active" aria-current="true"{/if} lang="{$localeKey|replace:"_":"-"}">
													{$localeName|escape}
												</a>
											</li>
										{/foreach}
									</ul>
								</li>
							</ul>
						</nav>
					{/if}
					<div id="navigationUserWrapper">
						{load_menu name="user" id="navigationUser" ulClass="editorial-util-user-nav" liClass="profile"}
					</div>
				</div>
			</div>
		</div>

		{* Sticky Masthead (solid on mobile to avoid blur compositing overhead, glassmorphic on desktop) *}
		<header class="editorial-masthead sticky top-0 z-40 border-b border-rule bg-paper lg:bg-paper/92 lg:backdrop-blur-md" id="headerNavigationContainer" role="banner">
			<div class="editorial-header-wrap grid grid-cols-[minmax(0,1fr)_auto] items-center gap-2 py-2.5 sm:gap-4 sm:py-3.5 lg:grid-cols-[auto_1fr_auto] lg:gap-8">

				{* Left: Brand / Logo Lockup *}
				<div class="flex min-w-0 items-center">
					{if !$requestedPage || $requestedPage === 'index'}
						<h1 class="pkp_screen_reader">
							{if $currentContext}
								{$displayPageHeaderTitle|escape}
							{else}
								{$siteTitle|escape}
							{/if}
						</h1>
					{/if}
					{capture assign="homeUrl"}{strip}
						{if $currentContext}
							{url context=$currentContext->getPath() router=PKP\core\PKPApplication::ROUTE_PAGE}
						{else}
							{url context="index" router=PKP\core\PKPApplication::ROUTE_PAGE}
						{/if}
					{/strip}{/capture}
					{capture assign="brandTitle"}
						{if $currentContext}
							{$currentContext->getLocalizedAcronym()|default:$currentContext->getLocalizedName()|escape}
						{elseif $displayPageHeaderTitle}
							{$displayPageHeaderTitle|escape}
						{else}
							{$siteTitle|default:$applicationName|escape}
						{/if}
					{/capture}
					{assign var="brandTitle" value=$brandTitle|trim}

					<a href="{$homeUrl}" class="group flex min-w-0 max-w-full items-center gap-3.5" data-editorial-home-link>
						{if $displayPageHeaderLogo}
							<img loading="eager" fetchpriority="high" decoding="async" class="max-h-8 sm:max-h-10 h-auto w-auto max-w-full sm:max-w-[200px] object-contain object-left" src="{$publicFilesDir}/{$displayPageHeaderLogo.uploadName|escape:"url"}" width="{$displayPageHeaderLogo.width|escape}" height="{$displayPageHeaderLogo.height|escape}" alt="{$displayPageHeaderLogo.altText|default:$brandTitle|escape}" />
						{else}
							<div class="editorial-mono-mark shrink-0" aria-hidden="true">
								{$brandTitle|substr:0:1|upper|escape}
							</div>
							<div class="min-w-0 leading-tight">
								<div class="font-serif text-base font-medium tracking-tight text-ink line-clamp-2 max-w-[210px] sm:truncate sm:text-lg sm:max-w-[260px] group-hover:text-accent-deep transition-colors">
									{$brandTitle}
								</div>
								{if $currentContext && $currentContext->getLocalizedAcronym()}
									<div class="hidden sm:block font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3 truncate max-w-[260px] mt-0.5">
										{$currentContext->getLocalizedName()|escape}
									</div>
								{/if}
							</div>
						{/if}
					</a>
				</div>

				{* Center: Desktop Primary Navigation *}
				<nav class="hidden lg:flex items-center justify-center min-w-0" aria-label="{translate|escape key="common.navigation.site"}">
					<a id="siteNav"></a>
					{load_menu name="primary" id="navigationPrimary" ulClass="editorial-nav-list"}
				</nav>

				{* Right: Masthead Actions (Search, Color Mode, Mobile Menu, Submit CTA) *}
				<div class="mast-actions flex shrink-0 items-center gap-1.5 sm:gap-2.5">
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="search"}" data-editorial-search-trigger class="editorial-icon-btn" aria-label="{translate|escape key="common.search"}" title="{translate|escape key="common.search"} (Ctrl+K)">
						<svg width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
							<circle cx="7" cy="7" r="4.5" stroke="currentColor" stroke-width="1.4"/>
							<path d="M10.5 10.5L14 14" stroke="currentColor" stroke-width="1.4" stroke-linecap="square"/>
						</svg>
					</a>

					<button
						type="button"
						data-editorial-theme-toggle
						class="editorial-icon-btn"
						aria-pressed="false"
						aria-label="{translate|escape key="plugins.themes.editorial.switchToDark"}"
						title="{translate|escape key="plugins.themes.editorial.switchToDark"}"
						data-dark-label="{translate|escape key="plugins.themes.editorial.switchToDark"}"
						data-light-label="{translate|escape key="plugins.themes.editorial.switchToLight"}"
					>
						<svg data-theme-icon="moon" width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
							<path d="M13.2 9.8A5.5 5.5 0 0 1 6.2 2.8a5.5 5.5 0 1 0 7 7Z" stroke="currentColor" stroke-width="1.4" stroke-linejoin="round"/>
						</svg>
						<svg data-theme-icon="sun" width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
							<circle cx="8" cy="8" r="3" stroke="currentColor" stroke-width="1.4"/>
							<path d="M8 1.5v1.5M8 13v1.5M1.5 8H3M13 8h1.5M3.4 3.4l1.1 1.1M11.5 11.5l1.1 1.1M12.6 3.4l-1.1 1.1M4.5 11.5l-1.1 1.1" stroke="currentColor" stroke-width="1.4" stroke-linecap="square"/>
						</svg>
					</button>

					{if $editorialShowSidebarDrawer}
						<button
							type="button"
							data-editorial-sidebar-toggle
							aria-expanded="false"
							aria-controls="editorialSidebarDrawer"
							aria-label="{translate|escape key="plugins.themes.editorial.sidebarBlocks"}"
							title="{translate|escape key="plugins.themes.editorial.sidebarBlocks"}"
							class="editorial-icon-btn{if $editorialHideSidebarMobile} editorial-sidebar-mobile-hidden{/if}"
						>
							<svg width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
								<rect x="2" y="2.5" width="12" height="11" rx="1.5" stroke="currentColor" stroke-width="1.35"/>
								<path d="M9.5 2.5v11" stroke="currentColor" stroke-width="1.35"/>
							</svg>
						</button>
					{/if}

					<button type="button" data-editorial-menu-toggle aria-expanded="false" aria-controls="editorialMobileMenu" aria-label="{translate|escape key="plugins.themes.editorial.menuToggle"}" class="editorial-icon-btn lg:hidden">
						<svg width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
							<path d="M2 4h12M2 8h12M2 12h12" stroke="currentColor" stroke-width="1.4"/>
						</svg>
					</button>

					{if $currentContext}
						<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="submissions"}" class="hidden lg:inline-flex items-center gap-2 bg-ink px-[18px] py-2.5 text-[13px] font-medium tracking-[0.01em] text-paper hover:bg-accent-deep transition-colors whitespace-nowrap">
							<span>{translate key="plugins.themes.editorial.submit"}</span>
							<svg width="14" height="14" viewBox="0 0 16 16" fill="none" aria-hidden="true">
								<path d="M2 8h12M9 3l5 5-5 5" stroke="currentColor" stroke-width="1.4" stroke-linecap="square"/>
							</svg>
						</a>
					{/if}
				</div>
			</div>
		</header>

		{* Full-Screen Mobile Navigation Drawer *}
		<div id="editorialMobileMenu" data-editorial-mobile-nav class="fixed inset-0 z-70 hidden overflow-y-auto bg-paper p-4 sm:p-6 lg:hidden" role="dialog" aria-modal="true" aria-label="{translate|escape key="common.navigation.site"}">
			<div class="mx-auto flex max-w-lg flex-col gap-4 pb-8 sm:gap-6 sm:pb-10">
				<div class="flex items-center justify-between border-b border-rule pb-4">
					<a href="{$homeUrl}" class="flex min-w-0 max-w-full items-center gap-3">
						{if $displayPageHeaderLogo}
							<img loading="lazy" decoding="async" class="max-h-8 h-auto w-auto max-w-[160px] object-contain object-left" src="{$publicFilesDir}/{$displayPageHeaderLogo.uploadName|escape:"url"}" width="{$displayPageHeaderLogo.width|escape}" height="{$displayPageHeaderLogo.height|escape}" alt="{$displayPageHeaderLogo.altText|default:$brandTitle|escape}" />
						{else}
							<span class="font-mono text-xs uppercase tracking-[0.14em] text-ink-3 truncate">
								{$brandTitle}
							</span>
						{/if}
					</a>
					<button type="button" data-editorial-menu-close aria-label="{translate|escape key="plugins.themes.editorial.close"}" class="editorial-icon-btn">
						<svg width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
							<path d="M3 3l10 10M13 3L3 13" stroke="currentColor" stroke-width="1.4" stroke-linecap="square"/>
						</svg>
					</button>
				</div>

				<nav aria-label="{translate|escape key="common.navigation.site"}">
					{load_menu name="primary" id="navigationPrimaryMobile" ulClass="editorial-mobile-primary-nav"}
				</nav>

				<div class="border-t border-rule pt-5 space-y-4">
					{load_menu name="user" id="navigationUserMobile" ulClass="editorial-mobile-user-nav" liClass="profile"}

					{if !empty($editorialLanguageLocales) && $editorialLanguageLocales|@count > 1}
						<div class="border-t border-rule pt-4 space-y-2">
							<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3">
								{translate key="common.language"}
							</div>
							<div class="flex flex-wrap gap-2">
								{foreach from=$editorialLanguageLocales item=localeName key=localeKey}
									<a
										href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="user" op="setLocale" path=$localeKey source=$smarty.server.SERVER_NAME|cat:$smarty.server.REQUEST_URI}"
										lang="{$localeKey|replace:"_":"-"}"
										{if $localeKey == $editorialCurrentLocale} aria-current="true"{/if}
										class="inline-flex min-h-10 items-center rounded-full border px-3 py-1.5 text-xs font-medium transition-colors {if $localeKey == $editorialCurrentLocale}border-accent bg-accent-soft text-accent-deep font-semibold{else}border-rule-2 bg-paper text-ink-2 hover:border-ink hover:text-ink{/if}"
									>
										{$localeName|escape}
									</a>
								{/foreach}
							</div>
						</div>
					{/if}

					{if $currentContext}
						<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="submissions"}" class="flex w-full items-center justify-between bg-ink px-5 py-3.5 text-[15px] font-medium text-paper hover:bg-accent-deep transition-colors">
							<span>{translate key="plugins.themes.editorial.submitManuscript"}</span>
							<svg width="15" height="15" viewBox="0 0 16 16" fill="none" aria-hidden="true">
								<path d="M2 8h12M9 3l5 5-5 5" stroke="currentColor" stroke-width="1.4" stroke-linecap="square"/>
							</svg>
						</a>
					{/if}
				</div>
			</div>
		</div>

		{* Search Overlay Modal (Ctrl/Cmd+K or / or header search icon) *}
		{capture name="headerSearchUrl"}{url router=PKP\core\PKPApplication::ROUTE_PAGE page="search" escape=false}{/capture}
		{assign var=headerSearchParams value=[]}
		{$smarty.capture.headerSearchUrl|parse_url:$smarty.const.PHP_URL_QUERY|default:""|parse_str:$headerSearchParams}
		<div data-editorial-search-overlay class="editorial-search-overlay hidden" role="dialog" aria-modal="true" aria-label="{translate|escape key="common.search"}">
			<div class="editorial-search-box">
				<form method="get" action="{$smarty.capture.headerSearchUrl|strtok:"?"|escape}" class="editorial-search-input-row">
					{foreach from=$headerSearchParams key=paramKey item=paramValue}
						<input type="hidden" name="{$paramKey|escape}" value="{$paramValue|escape}"/>
					{/foreach}
					<svg width="18" height="18" viewBox="0 0 16 16" fill="none" class="shrink-0 text-ink-3" aria-hidden="true">
						<circle cx="7" cy="7" r="4.5" stroke="currentColor" stroke-width="1.4"/>
						<path d="M10.5 10.5L14 14" stroke="currentColor" stroke-width="1.4" stroke-linecap="square"/>
					</svg>
					<label for="editorialOverlaySearchInput" class="pkp_screen_reader">{translate key="search.searchFor"}</label>
					<input id="editorialOverlaySearchInput" data-editorial-search-input type="search" name="query" placeholder="{translate|escape key="plugins.themes.editorial.searchPlaceholder"}" autocomplete="off" />
					<button type="button" data-editorial-search-close aria-label="{translate|escape key="plugins.themes.editorial.close"}" class="editorial-search-esc">
						<span class="sm:hidden">{translate key="plugins.themes.editorial.close"}</span>
						<span class="hidden sm:inline">ESC</span>
					</button>
				</form>
				<div class="editorial-search-footer">
					<span class="hidden sm:inline">Enter &crarr;</span>
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="search"}" class="text-accent-deep hover:underline underline-offset-4">
						{translate key="plugins.themes.editorial.advancedSearch"} &rarr;
					</a>
				</div>
			</div>
		</div>

		{if $editorialShowSidebarDrawer}
			<div id="editorialSidebarDrawer" data-editorial-sidebar-drawer class="editorial-sidebar-drawer hidden{if $editorialHideSidebarMobile} editorial-sidebar-mobile-hidden{/if}" role="dialog" aria-modal="true" aria-label="{translate|escape key="plugins.themes.editorial.sidebarBlocks"}">
				<div class="editorial-sidebar-backdrop" data-editorial-sidebar-close></div>
				<aside class="editorial-sidebar-panel" aria-label="{translate|escape key="plugins.themes.editorial.sidebarBlocks"}">
					<div class="flex items-center justify-between border-b border-rule pb-4 mb-5">
						<span class="font-mono text-xs font-semibold uppercase tracking-[0.14em] text-ink-3">
							{translate key="plugins.themes.editorial.sidebarBlocks"}
						</span>
						<button type="button" data-editorial-sidebar-close aria-label="{translate|escape key="plugins.themes.editorial.close"}" class="editorial-icon-btn">
							<svg width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
								<path d="M3 3l10 10M13 3L3 13" stroke="currentColor" stroke-width="1.4" stroke-linecap="square"/>
							</svg>
						</button>
					</div>
					<div class="pkp_structure_sidebar editorial-drawer-blocks">
						{$editorialSidebarCode}
					</div>
				</aside>
			</div>
		{/if}

		{if $isFullWidth}
			{assign var=hasSidebar value=0}
			{assign var="editorialIsFullWidth" value=true scope="parent"}
		{/if}
		<div class="pkp_structure_content flex-1{if $hasSidebar} has_sidebar{/if}{if $isFullWidth} is-full-width w-full{/if}">
			<div class="pkp_structure_main" role="main">
				<a id="pkp_content_main"></a>
