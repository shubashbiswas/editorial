{**
 * plugins/themes/editorial/templates/frontend/components/footer.tpl
 *
 * Multi-column dark-ink editorial footer matching reference structure.
 *}

			</div><!-- .pkp_structure_main -->

			{assign var="editorialHasFullWidthBlocks" value=false}
			{assign var="editorialPlacement" value=$editorialSidebarPlacement|default:"band"}
			{if !isset($editorialSidebarCode) && empty($editorialHideSidebar)}
				{capture assign="editorialSidebarCode"}{call_hook name="Templates::Common::Sidebar"}{/capture}
			{/if}
			{if empty($isFullWidth) && empty($editorialIsFullWidth) && empty($editorialHideSidebar)}
				{if $editorialSidebarCode|trim}
					<aside class="pkp_structure_sidebar left{if $editorialHideSidebarMobile} editorial-sidebar-mobile-hidden{/if}" role="complementary" aria-label="{translate|escape key="plugins.themes.editorial.sidebarBlocks"}">
						{$editorialSidebarCode}
					</aside>
				{/if}
			{/if}
		</div><!-- .pkp_structure_content -->

		{if (!empty($isFullWidth) || !empty($editorialIsFullWidth)) && empty($editorialHideSidebar) && ($editorialPlacement === 'band' || $editorialPlacement === 'both')}
			{if $editorialSidebarCode|trim}
				{assign var="editorialHasFullWidthBlocks" value=true}
				<aside class="editorial-blocks-band{if $editorialHideSidebarMobile} editorial-sidebar-mobile-hidden{/if} border-t border-rule bg-paper-2/45 py-8 sm:py-12" role="complementary" aria-label="{translate|escape key="plugins.themes.editorial.sidebarBlocks"}">
					<div class="editorial-wrap">
						<div class="pkp_structure_sidebar editorial-blocks-grid">
							{$editorialSidebarCode}
						</div>
					</div>
				</aside>
			{/if}
		{/if}

		<footer class="editorial-footer{if !$editorialHasFullWidthBlocks} mt-8 sm:mt-14{elseif $editorialHideSidebarMobile} mt-8 lg:mt-0{/if} bg-ink text-paper/85" role="contentinfo">
			<a id="pkp_content_footer"></a>

			<div class="editorial-wrap pt-7 pb-16 sm:pt-14 sm:pb-8">
				<div class="grid grid-cols-2 gap-x-4 min-[380px]:gap-x-6 gap-y-7 border-b border-paper/12 pb-6 sm:gap-10 sm:pb-10 lg:grid-cols-[1.5fr_repeat(4,minmax(0,1fr))]">

					{* Brand & Journal Summary Column *}
					<div class="col-span-2 min-w-0 space-y-4 border-b border-paper/12 pb-5 lg:col-span-1 lg:space-y-5 lg:border-b-0 lg:pb-0">
						<a href="{if $currentContext}{url context=$currentContext->getPath() router=PKP\core\PKPApplication::ROUTE_PAGE}{else}{url context="index" router=PKP\core\PKPApplication::ROUTE_PAGE}{/if}" class="flex items-start sm:items-center gap-3.5 group">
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
									<div class="mt-1 font-mono text-[11px] uppercase tracking-[0.12em] text-paper/60 leading-snug max-w-md">
										{$currentContext->getLocalizedName()|escape}
									</div>
								{/if}
							</div>
						</a>

						{if $pageFooter}
							<div class="editorial-footer-rich max-w-md text-sm leading-relaxed text-paper/75">
								{$pageFooter}
							</div>
						{elseif $editorialPolicy && $editorialPolicy.publisherName}
							<p class="font-serif text-sm leading-relaxed text-paper/75 max-w-md">
								{if $editorialPolicy.publisherUrl}
									<a href="{$editorialPolicy.publisherUrl|escape}" target="_blank" rel="noopener" class="hover:text-accent-tint underline underline-offset-4 transition-colors">
										{$editorialPolicy.publisherName|escape}
									</a>
								{else}
									{$editorialPolicy.publisherName|escape}
								{/if}
								{if $editorialPolicy.countryName}
									<span class="text-paper/55"> &middot; {$editorialPolicy.countryName|escape}</span>
								{/if}
							</p>
						{elseif $currentContext && $currentContext->getLocalizedData('publisherInstitution')}
							<p class="font-serif text-sm leading-relaxed text-paper/75 max-w-md">
								{$currentContext->getLocalizedData('publisherInstitution')|escape}
							</p>
						{/if}
						{if !$currentContext && $editorialParentOrgName}
							<p class="font-mono text-[11px] uppercase tracking-[0.12em] text-paper/65">
								{if $editorialParentOrgUrl}
									{translate key="plugins.themes.editorial.site.operatedBy" parent=""}
									<a href="{$editorialParentOrgUrl|escape}" target="_blank" rel="noopener" class="text-paper/85 hover:text-accent-tint underline underline-offset-4 transition-colors">{$editorialParentOrgName|escape}</a>
								{else}
									{translate key="plugins.themes.editorial.site.operatedBy" parent=$editorialParentOrgName|escape}
								{/if}
							</p>
						{/if}

						{if $currentContext && ($currentContext->getData('printIssn') || $currentContext->getData('onlineIssn'))}
							<div class="flex flex-wrap gap-x-5 gap-y-1.5 font-mono text-xs uppercase tracking-[0.12em] text-paper/65">
								{if $currentContext->getData('printIssn')}
									<span>
										<strong class="font-medium text-paper">ISSN</strong>
										{if $editorialPolicy && $editorialPolicy.printIssnPortalUrl}
											<a href="{$editorialPolicy.printIssnPortalUrl|escape}" target="_blank" rel="noopener" class="hover:text-accent-tint transition-colors">{$currentContext->getData('printIssn')|escape}</a>
										{else}
											{$currentContext->getData('printIssn')|escape}
										{/if}
									</span>
								{/if}
								{if $currentContext->getData('onlineIssn')}
									<span>
										<strong class="font-medium text-paper">eISSN</strong>
										{if $editorialPolicy && $editorialPolicy.onlineIssnPortalUrl}
											<a href="{$editorialPolicy.onlineIssnPortalUrl|escape}" target="_blank" rel="noopener" class="hover:text-accent-tint transition-colors">{$currentContext->getData('onlineIssn')|escape}</a>
										{else}
											{$currentContext->getData('onlineIssn')|escape}
										{/if}
									</span>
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
								{if $editorialJournalCustomPages.aim}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialJournalCustomPages.aim|escape}">{translate key="plugins.themes.editorial.footer.aimsScope"}</a></li>
								{/if}
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="editorialMasthead"}">{translate key="common.editorialMasthead"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="editorialHistory"}">{translate key="common.editorialHistory"}</a></li>
								{if $editorialJournalCustomPages.databases}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialJournalCustomPages.databases|escape}">{translate key="plugins.themes.editorial.policy.archivingNav"}</a></li>
								{/if}
								{if $editorialJournalCustomPages.metrics}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialJournalCustomPages.metrics|escape}">{translate key="plugins.themes.editorial.footer.journalMetrics"}</a></li>
								{/if}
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
								{if $editorialJournalCustomPages['call-for-papers']}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialJournalCustomPages['call-for-papers']|escape}">{translate key="plugins.themes.editorial.footer.callForPapers"}</a></li>
								{/if}
								{if $editorialJournalCustomPages['special-issues']}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialJournalCustomPages['special-issues']|escape}">{translate key="plugins.themes.editorial.footer.specialIssues"}</a></li>
								{/if}
								{if $editorialJournalCustomPages.payment}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialJournalCustomPages.payment|escape}">{translate key="about.authorFees"}</a></li>
								{/if}
								{if $editorialJournalCustomPages['for-reviewers']}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialJournalCustomPages['for-reviewers']|escape}">{translate key="plugins.themes.editorial.forReviewers"}</a></li>
								{/if}
								{if $editorialJournalCustomPages.certificateVerify}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialJournalCustomPages.certificateVerify|escape}">{translate key="plugins.themes.editorial.footer.verifyCertificate"}</a></li>
								{/if}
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
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="information" op="authors"}">{translate key="navigation.infoForAuthors"}</a></li>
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
								{if $editorialJournalCustomPages.policies}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialJournalCustomPages.policies|escape}">{translate key="plugins.themes.editorial.policy.ethicsNav"}</a></li>
								{elseif $editorialShowPolicySummary}
									<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" anchor="publication-ethics"}">{translate key="plugins.themes.editorial.policy.ethicsNav"}</a></li>
								{/if}
								<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="privacy"}">{translate key="manager.setup.privacyStatement"}</a></li>
								{if $editorialShowPolicySummary}
									<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" anchor="open-access-licensing"}">{translate key="plugins.themes.editorial.policy.openAccessNav"}</a></li>
									<li><a class="hover:text-accent-tint transition-colors" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" anchor="archiving-indexing"}">{translate key="plugins.themes.editorial.policy.archivingNav"}</a></li>
								{/if}
								{if $editorialJournalCustomPages.faq}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialJournalCustomPages.faq|escape}">{translate key="plugins.themes.editorial.footer.faq"}</a></li>
								{/if}
								{if $editorialPolicy && $editorialPolicy.oaiEnabled && $editorialPolicy.oaiUrl}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialPolicy.oaiUrl|escape}">OAI-PMH</a></li>
								{/if}
							</ul>
						</div>
					{else}
						<div class="min-w-0 space-y-2.5 sm:space-y-4">
							<h4 class="font-mono text-[11px] font-medium uppercase tracking-[0.16em] text-paper/50">
								{translate key="context.contexts"}
							</h4>
							{if $editorialSiteNavJournals && $editorialSiteNavJournals|@count}
								<ul class="space-y-0.5 sm:space-y-1 text-sm text-paper/85">
									{foreach from=$editorialSiteNavJournals item=navJournal name=footerJournals}
										{if $smarty.foreach.footerJournals.iteration <= 6}
											<li>
												<a class="hover:text-accent-tint transition-colors" href="{url journal=$navJournal.path router=PKP\core\PKPApplication::ROUTE_PAGE}">
													{if $navJournal.acronym}{$navJournal.acronym|escape}{else}{$navJournal.name|escape}{/if}
												</a>
											</li>
										{/if}
									{/foreach}
									{if $editorialSiteLinks['call-for-papers']}
										<li><a class="hover:text-accent-tint transition-colors" href="{$editorialSiteLinks['call-for-papers']|escape}">{translate key="plugins.themes.editorial.footer.callForPapers"}</a></li>
									{/if}
								</ul>
							{else}
								<p class="text-sm text-paper/65">{translate key="site.noJournals"}</p>
							{/if}
						</div>
						<div class="min-w-0 space-y-2.5 sm:space-y-4">
							<h4 class="font-mono text-[11px] font-medium uppercase tracking-[0.16em] text-paper/50">
								{translate key="plugins.themes.editorial.site.publisherServices"}
							</h4>
							<ul class="space-y-0.5 sm:space-y-1 text-sm text-paper/85">
								{if $editorialSiteLinks['about-publisher']}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialSiteLinks['about-publisher']|escape}">{translate key="plugins.themes.editorial.site.aboutPublisher"}</a></li>
								{/if}
								{if $editorialSiteLinks['author-resources']}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialSiteLinks['author-resources']|escape}">{translate key="plugins.themes.editorial.site.authorResources"}</a></li>
								{/if}
								{if $editorialSiteLinks['publishing-services']}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialSiteLinks['publishing-services']|escape}">{translate key="plugins.themes.editorial.site.publishingPartnerships"}</a></li>
								{/if}
								{if $editorialSiteLinks['for-libraries']}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialSiteLinks['for-libraries']|escape}">{translate key="plugins.themes.editorial.site.forLibraries"}</a></li>
								{/if}
								{if $editorialSiteAnnouncementsEnabled}
									<li><a class="hover:text-accent-tint transition-colors" href="{url page="announcement" router=PKP\core\PKPApplication::ROUTE_PAGE}">{translate key="announcement.announcements"}</a></li>
								{/if}
								<li><a class="hover:text-accent-tint transition-colors" href="{url page="search" router=PKP\core\PKPApplication::ROUTE_PAGE}">{translate key="common.search"}</a></li>
							</ul>
						</div>
						<div class="min-w-0 space-y-2.5 sm:space-y-4">
							<h4 class="font-mono text-[11px] font-medium uppercase tracking-[0.16em] text-paper/50">
								{translate key="plugins.themes.editorial.site.standardsPolicies"}
							</h4>
							<ul class="space-y-0.5 sm:space-y-1 text-sm text-paper/85">
								{if $editorialSiteLinks.policies}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialSiteLinks.policies|escape}">{translate key="plugins.themes.editorial.policy.ethicsNav"}</a></li>
								{/if}
								{if $editorialSiteLinks['corrections-retractions']}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialSiteLinks['corrections-retractions']|escape}">{translate key="plugins.themes.editorial.site.correctionsRetractions"}</a></li>
								{/if}
								{if $editorialSiteLinks['indexing-preservation']}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialSiteLinks['indexing-preservation']|escape}">{translate key="plugins.themes.editorial.policy.archivingNav"}</a></li>
								{/if}
								{if $editorialSiteLinks['privacy-policy']}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialSiteLinks['privacy-policy']|escape}">{translate key="manager.setup.privacyStatement"}</a></li>
								{/if}
								{if $editorialSiteLinks['terms-of-use']}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialSiteLinks['terms-of-use']|escape}">{translate key="plugins.themes.editorial.site.termsOfUse"}</a></li>
								{/if}
							</ul>
						</div>
						<div class="min-w-0 space-y-2.5 sm:space-y-4">
							<h4 class="font-mono text-[11px] font-medium uppercase tracking-[0.16em] text-paper/50">
								{translate key="plugins.themes.editorial.site.contactPublisher"}
							</h4>
							<ul class="space-y-0.5 sm:space-y-1 text-sm text-paper/85">
								{if $editorialSiteContactUrl}
									<li><a class="hover:text-accent-tint transition-colors" href="{$editorialSiteContactUrl|escape}">{translate key="about.contact"}</a></li>
								{/if}
								{if $editorialSiteContactName}
									<li class="text-paper/85">{$editorialSiteContactName|escape}</li>
								{/if}
								{if $editorialSiteContactEmail}
									<li><a class="hover:text-accent-tint transition-colors break-all" href="mailto:{$editorialSiteContactEmail|escape:"url"}">{$editorialSiteContactEmail|escape}</a></li>
								{/if}
								<li><a class="hover:text-accent-tint transition-colors" href="{url page="login" router=PKP\core\PKPApplication::ROUTE_PAGE}">{translate key="user.login"}</a></li>
								<li><a class="hover:text-accent-tint transition-colors" href="{url page="user" op="register" router=PKP\core\PKPApplication::ROUTE_PAGE}">{translate key="user.register"}</a></li>
							</ul>
						</div>
					{/if}
				</div>

				{* Indexing & Copyright Bottom Row *}
				<div class="flex flex-col items-start gap-3 border-b border-paper/12 py-4 font-mono text-[11px] uppercase tracking-[0.1em] text-paper/60 sm:flex-row sm:flex-wrap sm:items-center sm:justify-between sm:gap-4 sm:py-5">
					{if $editorialIndexingItems && $editorialIndexingItems|@count}
						<div class="flex flex-wrap items-center gap-x-3 gap-y-1.5 sm:gap-x-5 sm:gap-y-2">
							<span class="w-full text-paper/60 sm:w-auto sm:border-r sm:border-paper/15 sm:pr-4">
								{translate key="plugins.themes.editorial.indexedPreserved"}
							</span>
							{foreach from=$editorialIndexingItems item=indexer}
								{if $indexer.url}
									<a href="{$indexer.url|escape}" target="_blank" rel="noopener" class="text-paper/80 hover:text-accent-tint underline underline-offset-4 transition-colors">
										{$indexer.label|escape}
									</a>
								{else}
									<span class="text-paper/75">{$indexer.label|escape}</span>
								{/if}
							{/foreach}
						</div>
					{else}
						<span>{$editorialAccessLabel|default:"Open Access"|escape} &middot; {$editorialReviewLabel|default:"Peer Reviewed"|escape}</span>
					{/if}

					<div class="leading-relaxed text-paper/65">
						&copy; {$smarty.now|date_format:"Y"} &middot;
						{if $currentContext}
							{$currentContext->getLocalizedName()|escape}
						{else}
							{$siteTitle|escape}
							{if $editorialParentOrgName}
								&middot; {translate key="plugins.themes.editorial.site.legalImprintOf" parent=$editorialParentOrgName|escape}
							{/if}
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
						<img loading="lazy" decoding="async" width="300" height="195" class="h-7 sm:h-8 w-auto brightness-0 invert" alt="{translate|escape key="about.aboutThisPublishingSystem"}" src="{$baseUrl}/{$brandImage}">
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
		class="editorial-back-to-top hidden fixed bottom-5 right-5 z-35 inline-flex h-11 w-11 items-center justify-center rounded-full border border-rule-2 bg-paper lg:bg-paper/95 text-ink shadow-md lg:backdrop-blur-sm hover:border-accent hover:bg-accent hover:text-paper transition-colors cursor-pointer"
	>
		<svg width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
			<path d="M8 13V3M3.5 7.5L8 3l4.5 4.5" stroke="currentColor" stroke-width="1.5" stroke-linecap="square"/>
		</svg>
	</button>

	{if $editorialWebMcpJson}
		<script type="application/json" id="editorialWebMcpData">{$editorialWebMcpJson}</script>
	{/if}
	{capture assign="editorialFrontendScripts"}{load_script context="frontend"}{/capture}
	{$editorialFrontendScripts|replace:'<script src="https://cdn.plu.mx/':'<script defer src="https://cdn.plu.mx/'|replace:'<script src="https://badge.dimensions.ai/':'<script defer src="https://badge.dimensions.ai/'|replace:'<script src="https://d1bxh8uas1mnw7.cloudfront.net/':'<script defer src="https://d1bxh8uas1mnw7.cloudfront.net/'}
	{if $editorialThemePath}
		<script defer src="{$baseUrl}/{$editorialThemePath}/js/main.js{if $editorialAssetVersion}?v={$editorialAssetVersion|escape:"url"}{/if}"></script>
		{if $editorialWebMcpJson}
			<script defer src="{$baseUrl}/{$editorialThemePath}/js/webmcp.js{if $editorialAssetVersion}?v={$editorialAssetVersion|escape:"url"}{/if}"></script>
		{/if}
	{/if}
	{call_hook name="Templates::Common::Footer::PageFooter"}
</body>
</html>
