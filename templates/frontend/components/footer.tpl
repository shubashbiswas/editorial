{**
 * plugins/themes/editorial/templates/frontend/components/footer.tpl
 *
 * Multi-column dark-ink editorial footer matching reference structure.
 *}

			</div><!-- .pkp_structure_main -->

			{if empty($isFullWidth)}
				{capture assign="sidebarCode"}{call_hook name="Templates::Common::Sidebar"}{/capture}
				{if $sidebarCode}
					<aside class="pkp_structure_sidebar left" role="complementary">
						{$sidebarCode}
					</aside>
				{/if}
			{/if}
		</div><!-- .pkp_structure_content -->

		<footer class="editorial-footer mt-8 sm:mt-14 bg-ink text-paper/85" role="contentinfo">
			<a id="pkp_content_footer"></a>

			<div class="editorial-wrap pt-7 pb-5 sm:pt-14 sm:pb-8">
				<div class="grid grid-cols-2 gap-x-5 gap-y-6 border-b border-paper/12 pb-6 sm:gap-10 sm:pb-10 lg:grid-cols-[1.5fr_repeat(4,minmax(0,1fr))]">

					{* Brand & Journal Summary Column *}
					<div class="col-span-2 min-w-0 space-y-4 border-b border-paper/12 pb-5 lg:col-span-1 lg:space-y-5 lg:border-b-0 lg:pb-0">
						<a href="{url page="index" router=PKP\core\PKPApplication::ROUTE_PAGE}" class="flex items-start sm:items-center gap-3.5 group">
							{capture assign="footerBrandName"}
								{if $currentContext}
									{$currentContext->getLocalizedAcronym()|default:$currentContext->getLocalizedName()|escape}
								{else}
									{$siteTitle|default:$applicationName|escape}
								{/if}
							{/capture}
							{assign var="footerBrandName" value=$footerBrandName|trim}
							<div class="editorial-mono-mark !bg-paper !text-ink shrink-0" aria-hidden="true">
								{$footerBrandName|substr:0:1|upper|escape}
							</div>
							<div class="min-w-0 leading-tight">
								<div class="font-serif text-lg font-medium text-paper group-hover:text-accent-tint transition-colors">
									{$footerBrandName}
								</div>
								{if $currentContext && $currentContext->getLocalizedAcronym()}
									<div class="mt-1 font-mono text-[10px] uppercase tracking-[0.12em] text-paper/60 leading-snug max-w-md">
										{$currentContext->getLocalizedName()|escape}
									</div>
								{/if}
							</div>
						</a>

						{if $pageFooter}
							<div class="editorial-footer-rich max-w-md text-sm leading-relaxed text-paper/75">
								{$pageFooter}
							</div>
						{elseif $currentContext && $currentContext->getLocalizedData('publisherInstitution')}
							<p class="font-serif text-sm leading-relaxed text-paper/75 max-w-md">
								{$currentContext->getLocalizedData('publisherInstitution')|escape}
							</p>
						{/if}

						{if $currentContext && ($currentContext->getData('printIssn') || $currentContext->getData('onlineIssn'))}
							<div class="flex flex-wrap gap-x-5 gap-y-1.5 font-mono text-xs uppercase tracking-[0.12em] text-paper/65">
								{if $currentContext->getData('printIssn')}
									<span><strong class="font-medium text-paper">ISSN</strong> {$currentContext->getData('printIssn')|escape}</span>
								{/if}
								{if $currentContext->getData('onlineIssn')}
									<span><strong class="font-medium text-paper">eISSN</strong> {$currentContext->getData('onlineIssn')|escape}</span>
								{/if}
							</div>
						{/if}
					</div>

					{if $currentContext}
						{* Column 1: Journal *}
						<div class="min-w-0 space-y-2.5 sm:space-y-4">
							<h4 class="font-mono text-[11px] font-medium uppercase tracking-[0.16em] text-paper/50">
								{translate key="plugins.themes.editorial.footerJournal"}
							</h4>
							<ul class="space-y-0.5 sm:space-y-1 text-sm text-paper/85">
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about"}">{translate key="about.aboutContext"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="editorialMasthead"}">{translate key="common.editorialMasthead"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="editorialHistory"}">{translate key="common.editorialHistory"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="announcement"}">{translate key="announcement.announcements"}</a></li>
							</ul>
						</div>

						{* Column 2: Publish *}
						<div class="min-w-0 space-y-2.5 sm:space-y-4">
							<h4 class="font-mono text-[11px] font-medium uppercase tracking-[0.16em] text-paper/50">
								{translate key="plugins.themes.editorial.footerPublish"}
							</h4>
							<ul class="space-y-0.5 sm:space-y-1 text-sm text-paper/85">
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="submissions"}">{translate key="about.submissions"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="information" op="authors"}">{translate key="navigation.infoForAuthors"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="user" op="register"}">{translate key="user.register"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="contact"}">{translate key="about.contact"}</a></li>
							</ul>
						</div>

						{* Column 3: Access *}
						<div class="min-w-0 space-y-2.5 sm:space-y-4">
							<h4 class="font-mono text-[11px] font-medium uppercase tracking-[0.16em] text-paper/50">
								{translate key="plugins.themes.editorial.footerAccess"}
							</h4>
							<ul class="space-y-0.5 sm:space-y-1 text-sm text-paper/85">
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="issue" op="current"}">{translate key="navigation.current"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="issue" op="archive"}">{translate key="navigation.archives"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="search"}">{translate key="common.search"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="information" op="readers"}">{translate key="navigation.infoForReaders"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="information" op="librarians"}">{translate key="navigation.infoForLibrarians"}</a></li>
							</ul>
						</div>

						{* Column 4: Legal & System *}
						<div class="min-w-0 space-y-2.5 sm:space-y-4">
							<h4 class="font-mono text-[11px] font-medium uppercase tracking-[0.16em] text-paper/50">
								{translate key="plugins.themes.editorial.footerLegal"}
							</h4>
							<ul class="space-y-0.5 sm:space-y-1 text-sm text-paper/85">
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="privacy"}">{translate key="manager.setup.privacyStatement"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="aboutThisPublishingSystem"}">{translate key="about.aboutThisPublishingSystem"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="login"}">{translate key="user.login"}</a></li>
							</ul>
						</div>
					{else}
						<div class="min-w-0 space-y-2.5 sm:space-y-4 lg:col-span-2">
							<h4 class="font-mono text-[11px] font-medium uppercase tracking-[0.16em] text-paper/50">
								{translate key="navigation.about"}
							</h4>
							<ul class="space-y-0.5 sm:space-y-1 text-sm text-paper/85">
								<li><a class="hover:text-accent-tint transition-colors" href="{url page="index"}">{translate key="navigation.home"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url page="search"}">{translate key="common.search"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url page="about" op="aboutThisPublishingSystem"}">{translate key="about.aboutThisPublishingSystem"}</a></li>
							</ul>
						</div>
						<div class="min-w-0 space-y-2.5 sm:space-y-4 lg:col-span-2">
							<h4 class="font-mono text-[11px] font-medium uppercase tracking-[0.16em] text-paper/50">
								{translate key="plugins.themes.editorial.memberAccess"}
							</h4>
							<ul class="space-y-0.5 sm:space-y-1 text-sm text-paper/85">
								<li><a class="hover:text-accent-tint transition-colors" href="{url page="login"}">{translate key="user.login"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url page="user" op="register"}">{translate key="user.register"}</a></li>
							</ul>
						</div>
					{/if}
				</div>

				{* Indexing & Copyright Bottom Row *}
				<div class="flex flex-col items-start gap-3 border-b border-paper/12 py-4 font-mono text-[11px] uppercase tracking-[0.1em] text-paper/60 sm:flex-row sm:flex-wrap sm:items-center sm:justify-between sm:gap-4 sm:py-5">
					{if $currentContext && $editorialIndexingItems|@count}
						<div class="flex flex-wrap items-center gap-x-3 gap-y-1.5 sm:gap-x-5 sm:gap-y-2">
							<span class="w-full text-paper/45 sm:w-auto sm:border-r sm:border-paper/15 sm:pr-4">
								{translate key="plugins.themes.editorial.indexedPreserved"}
							</span>
							{foreach from=$editorialIndexingItems item=indexer}
								<span class="text-paper/75">{$indexer|escape}</span>
							{/foreach}
						</div>
					{else}
						<span>{translate key="plugins.themes.editorial.openAccess"} &middot; {translate key="plugins.themes.editorial.peerReviewed"}</span>
					{/if}

					<div class="leading-relaxed text-paper/65">
						&copy; {$smarty.now|date_format:"%Y"} &middot;
						{if $currentContext}
							{$currentContext->getLocalizedName()|escape}
						{else}
							{$siteTitle|escape}
						{/if}
					</div>
				</div>

				{* Publishing Platform Credits & Brand Badge *}
				<div class="flex flex-col items-start gap-3 pt-4 font-mono text-[11px] uppercase tracking-[0.1em] text-paper/60 sm:flex-row sm:flex-wrap sm:items-center sm:justify-between sm:gap-4 sm:pt-5">
					<div class="flex flex-wrap items-center gap-x-4 gap-y-1">
						<span>{translate key="plugins.themes.editorial.builtOnOjs"}</span>
						<a href="{url page="about" op="aboutThisPublishingSystem"}" class="inline-flex items-center py-1 text-accent-tint hover:underline underline-offset-4">
							{translate key="about.aboutThisPublishingSystem"} &rarr;
						</a>
					</div>

					<a href="{url page="about" op="aboutThisPublishingSystem"}" class="inline-flex items-center rounded-lg bg-paper/10 px-3 py-2 hover:bg-paper/15 transition-colors">
						<img class="h-7 sm:h-8 w-auto brightness-0 invert" alt="{translate|escape key="about.aboutThisPublishingSystem"}" src="{$baseUrl}/{$brandImage}">
					</a>
				</div>
			</div>
		</footer>

	</div><!-- .pkp_structure_page -->

	<button
		type="button"
		data-editorial-back-to-top
		aria-label="{translate|escape key="plugins.themes.editorial.backToTop"}"
		title="{translate|escape key="plugins.themes.editorial.backToTop"}"
		class="editorial-back-to-top hidden fixed bottom-5 right-5 z-35 inline-flex h-10 w-10 items-center justify-center rounded-full border border-rule-2 bg-paper/95 text-ink shadow-md backdrop-blur-sm hover:border-accent hover:bg-accent hover:text-paper transition-colors cursor-pointer"
	>
		<svg width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
			<path d="M8 13V3M3.5 7.5L8 3l4.5 4.5" stroke="currentColor" stroke-width="1.5" stroke-linecap="square"/>
		</svg>
	</button>

	{load_script context="frontend"}
	{call_hook name="Templates::Common::Footer::PageFooter"}
</body>
</html>
