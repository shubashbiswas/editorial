{**
 * plugins/themes/editorial/templates/frontend/pages/indexSite.tpl
 *
 * Modern editorial multi-journal publishing house landing page.
 *}
{include file="frontend/components/header.tpl" isFullWidth=true}

<div class="page_index_site">

	{* 1. Modern Editorial Publishing House Hero *}
	<section class="border-b border-rule bg-gradient-to-b from-paper-2/80 via-paper to-paper">
		<div class="editorial-wrap grid grid-cols-[minmax(0,1fr)] gap-8 py-6 sm:gap-10 sm:py-11 lg:grid-cols-[minmax(0,1.35fr)_minmax(0,1fr)] lg:items-center lg:gap-14 lg:py-16">
			<div class="min-w-0 space-y-5 sm:space-y-6">
				<div class="flex flex-wrap items-center gap-2">
					<span class="inline-flex items-center gap-1.5 rounded-full bg-accent-soft px-3 py-1 font-mono text-[11px] font-medium uppercase tracking-wider text-accent-deep">
						<span class="h-1.5 w-1.5 rounded-full bg-accent"></span>
						{$editorialAccessLabel|default:"Open Access"|escape}
					</span>
					<span class="inline-flex items-center rounded-full border border-rule bg-paper px-3 py-1 font-mono text-[11px] uppercase tracking-wider text-ink-2">
						{$editorialReviewLabel|default:"Peer Reviewed"|escape}
					</span>
					{if $journals && $journals|@count}
						<span class="inline-flex items-center rounded-full border border-rule bg-paper px-3 py-1 font-mono text-[11px] uppercase tracking-wider text-ink-3">
							{translate key="plugins.themes.editorial.site.activeJournalsCount" count=$journals|@count total=$journals|@count}
						</span>
					{/if}
				</div>

				<h2 class="font-serif text-[1.875rem] font-normal leading-[1.08] tracking-tight text-ink sm:text-5xl sm:leading-[1.03] lg:text-[3.5rem]">
					{if $editorialHeroHeadline}
						{$editorialHeroHeadline|escape}
					{else}
						{$siteTitle|escape}
					{/if}
				</h2>

				{if $about}
					<div class="editorial-prose max-w-2xl text-ink-2">
						{$about}
					</div>
				{/if}

				{* Inline Multi-Journal Search Bar *}
				{capture name="siteHeroSearchUrl"}{url router=PKP\core\PKPApplication::ROUTE_PAGE page="search" escape=false}{/capture}
				{assign var=siteHeroSearchParams value=[]}
				{$smarty.capture.siteHeroSearchUrl|parse_url:$smarty.const.PHP_URL_QUERY|default:""|parse_str:$siteHeroSearchParams}
				<form method="get" action="{$smarty.capture.siteHeroSearchUrl|strtok:"?"|escape}" role="search" toolname="search_articles" tooldescription="Search published scholarly articles across all active journals on this site." class="max-w-2xl pt-1">
					{foreach from=$siteHeroSearchParams key=paramKey item=paramValue}
						<input type="hidden" name="{$paramKey|escape}" value="{$paramValue|escape}"/>
					{/foreach}
					<div class="flex flex-col gap-2 border border-ink bg-paper p-1.5 shadow-sm transition-shadow focus-within:shadow-md sm:flex-row sm:items-center sm:pl-4">
						<div class="flex min-w-0 flex-1 items-center gap-3 px-2 sm:px-0">
							<svg width="18" height="18" viewBox="0 0 16 16" fill="none" class="shrink-0 text-ink-3" aria-hidden="true">
								<circle cx="7" cy="7" r="4.5" stroke="currentColor" stroke-width="1.4"/>
								<path d="M10.5 10.5L14 14" stroke="currentColor" stroke-width="1.4" stroke-linecap="square"/>
							</svg>
							<label for="editorialSiteHeroSearch" class="pkp_screen_reader">{translate key="search.searchFor"}</label>
							<input
								id="editorialSiteHeroSearch"
								type="search"
								name="query"
								autocomplete="off"
								toolparamdescription="Keywords, article title, author name, or topic to search."
								placeholder="{translate|escape key="plugins.themes.editorial.site.heroSearchPlaceholder"}"
								class="w-full min-w-0 border-0 bg-transparent py-2.5 text-base text-ink placeholder:text-ink-3 focus:outline-none"
							/>
						</div>
						<button type="submit" class="inline-flex shrink-0 items-center justify-center gap-2 bg-accent px-5 py-2.5 text-sm font-medium text-paper hover:bg-accent-deep transition-colors cursor-pointer">
							<span>{translate key="common.search"}</span>
							<span aria-hidden="true">&rarr;</span>
						</button>
					</div>
				</form>

				{* Quick-Jump Anchors & Journal Pills *}
				<div class="flex flex-wrap items-center gap-2 pt-1">
					{if $journals && $journals|@count}
						<a href="#siteJournals" class="inline-flex items-center gap-1.5 bg-ink px-4 py-2 text-xs font-medium text-paper hover:bg-accent-deep transition-colors">
							<span>{translate key="plugins.themes.editorial.site.exploreJournals"}</span>
							<span aria-hidden="true">&darr;</span>
						</a>
						{if $editorialSiteLinks['call-for-papers']}
							<a href="{$editorialSiteLinks['call-for-papers']|escape}" class="inline-flex items-center gap-1.5 border border-ink bg-paper px-4 py-2 text-xs font-medium text-ink hover:bg-ink hover:text-paper transition-colors">
								<span>{translate key="plugins.themes.editorial.footer.callForPapers"}</span>
								<span aria-hidden="true">&rarr;</span>
							</a>
						{/if}
						{foreach from=$journals item=quickJournal name=quickNav}
							{if $smarty.foreach.quickNav.iteration <= 6}
								<a href="{url journal=$quickJournal->getPath() router=PKP\core\PKPApplication::ROUTE_PAGE}" class="inline-flex items-center border border-rule-2 bg-paper px-3 py-2 font-mono text-[11px] font-medium uppercase tracking-wider text-ink-2 hover:border-ink hover:text-ink transition-colors">
									{$quickJournal->getLocalizedAcronym()|default:$quickJournal->getPath()|escape}
								</a>
							{/if}
						{/foreach}
					{/if}
					{if $editorialSiteLatestArticles && $editorialSiteLatestArticles|@count}
						<a href="#siteLatestResearch" class="inline-flex items-center px-2 py-2 text-xs font-medium text-accent-deep underline underline-offset-4 hover:text-ink transition-colors">
							{translate key="plugins.themes.editorial.site.recentPublications"} &darr;
						</a>
					{/if}
				</div>
			</div>

			{* Right Column: Flagship Journal Portfolio Cover Mosaic *}
			<aside class="min-w-0 lg:border-l lg:border-rule lg:pl-10">
				<div class="mb-3.5 flex items-center justify-between font-mono text-[11px] uppercase tracking-[0.14em]">
					<span class="text-ink-3">{translate key="plugins.themes.editorial.site.journalPortfolio"}</span>
					{if $editorialSiteTotalArticles}
						<span class="text-accent-deep font-semibold">{translate key="plugins.themes.editorial.papersCount" count=$editorialSiteTotalArticles total=$editorialSiteTotalArticles|number_format}</span>
					{/if}
				</div>

				{if $journals && $journals|@count == 1}
					{assign var="soloJournal" value=$journals[0]}
					{assign var="soloMeta" value=$editorialSiteJournals[$soloJournal->getId()]|default:[]}
					{assign var="soloThumb" value=$soloJournal->getLocalizedData('journalThumbnail')}
					{assign var="soloCover" value=""}
					{if $soloThumb}
						{assign var="soloCover" value="{$journalFilesPath}{$soloJournal->getId()}/{$soloThumb.uploadName|escape:"url"}"}
					{elseif $soloMeta.currentIssueCoverUrl}
						{assign var="soloCover" value=$soloMeta.currentIssueCoverUrl}
					{/if}
					<a href="{url journal=$soloJournal->getPath() router=PKP\core\PKPApplication::ROUTE_PAGE}" class="group relative block overflow-hidden rounded-xl border border-rule bg-paper-2 aspect-[3/4] max-w-[420px] shadow-sm hover:border-ink transition-colors">
						{if $soloCover}
							<img src="{$soloCover|escape}" alt="{$soloJournal->getLocalizedName()|escape}" class="h-full w-full object-cover object-top group-hover:scale-[1.02] transition-transform duration-300">
						{else}
							<div class="flex h-full w-full flex-col justify-between bg-accent-dark p-6 text-paper">
								<span class="font-mono text-xs uppercase tracking-widest text-paper/70">{$soloJournal->getLocalizedAcronym()|escape}</span>
								<div class="font-serif text-3xl font-medium leading-snug">{$soloJournal->getLocalizedName()|escape}</div>
							</div>
						{/if}
					</a>
				{elseif $journals && $journals|@count > 1}
					<div class="grid grid-cols-2 gap-3 sm:gap-4 max-w-[460px]">
						{foreach from=$journals item=showcaseJournal name=showcaseLoop}
							{if $smarty.foreach.showcaseLoop.iteration <= 4}
								{assign var="scId" value=$showcaseJournal->getId()}
								{assign var="scMeta" value=$editorialSiteJournals[$scId]|default:[]}
								{assign var="scThumb" value=$showcaseJournal->getLocalizedData('journalThumbnail')}
								{assign var="scCover" value=""}
								{if $scThumb}
									{assign var="scCover" value="{$journalFilesPath}{$scId}/{$scThumb.uploadName|escape:"url"}"}
								{elseif $scMeta.currentIssueCoverUrl}
									{assign var="scCover" value=$scMeta.currentIssueCoverUrl}
								{/if}
								<a href="{url journal=$showcaseJournal->getPath() router=PKP\core\PKPApplication::ROUTE_PAGE}" class="group relative block overflow-hidden rounded-xl border border-rule bg-paper-2 aspect-[3/4] shadow-sm hover:border-ink hover:shadow-md transition-all">
									{if $scCover}
										<img src="{$scCover|escape}" alt="{$showcaseJournal->getLocalizedName()|escape}" class="h-full w-full object-cover object-top group-hover:scale-[1.03] transition-transform duration-300">
									{else}
										<div class="flex h-full w-full flex-col justify-between bg-accent-dark p-4 text-paper">
											<span class="font-mono text-[11px] uppercase tracking-widest text-paper/75">
												{$showcaseJournal->getLocalizedAcronym()|default:$showcaseJournal->getPath()|escape}
											</span>
											<div class="font-serif text-lg font-medium leading-snug line-clamp-3">
												{$showcaseJournal->getLocalizedName()|escape}
											</div>
										</div>
									{/if}
									<div class="pointer-events-none absolute inset-x-0 bottom-0 bg-gradient-to-t from-black/85 via-black/45 to-transparent p-3 pt-9 text-white">
										<div class="flex items-baseline justify-between gap-2">
											<span class="font-mono text-[11px] font-semibold uppercase tracking-[0.14em] text-white truncate">
												{$showcaseJournal->getLocalizedAcronym()|default:$showcaseJournal->getPath()|escape}
											</span>
											{if $scMeta.articles}
												<span class="font-mono text-[10px] text-white/80 shrink-0">
													{$scMeta.articles|number_format}
												</span>
											{/if}
										</div>
									</div>
								</a>
							{/if}
						{/foreach}
					</div>
				{else}
					<div class="flex aspect-[3/4] max-w-[420px] flex-col justify-between rounded-xl border border-rule bg-accent-dark p-5 sm:p-7 text-paper shadow-sm">
						<span class="font-mono text-xs uppercase tracking-widest text-paper/70">
							{translate key="plugins.themes.editorial.site.publishingHouse"}
						</span>
						<div class="font-serif text-3xl font-medium leading-snug">
							{$siteTitle|escape}
						</div>
					</div>
				{/if}
			</aside>
		</div>
	</section>

	{* 2. Indexing & Preservation Marquee Strip *}
	{if $editorialIndexingItems && $editorialIndexingItems|@count}
		<div class="border-b border-rule bg-paper-2 py-2.5 sm:py-4 overflow-hidden">
			<div class="editorial-wrap flex items-center gap-3 sm:gap-8">
				<div class="shrink-0 border-r border-rule pr-3 sm:pr-6 font-mono text-[11px] font-medium uppercase tracking-[0.12em] sm:tracking-[0.16em] text-ink-3">
					{translate key="plugins.themes.editorial.indexedPreserved"}
				</div>
				<div class="min-w-0 flex-1 overflow-hidden">
					<div class="editorial-marquee-track font-serif text-base text-ink-2">
						{foreach from=$editorialIndexingItems item=indexer}
							{if $indexer.url}
								<a href="{$indexer.url|escape}" target="_blank" rel="noopener" class="inline-flex items-center gap-2 whitespace-nowrap hover:text-accent-deep transition-colors">
									<span class="h-1.5 w-1.5 rounded-full bg-accent"></span>
									<span>{$indexer.label|escape}</span>
								</a>
							{else}
								<span class="inline-flex items-center gap-2 whitespace-nowrap">
									<span class="h-1.5 w-1.5 rounded-full bg-accent"></span>
									<span>{$indexer.label|escape}</span>
								</span>
							{/if}
						{/foreach}
						{foreach from=$editorialIndexingItems item=indexer}
							<span class="inline-flex items-center gap-2 whitespace-nowrap" aria-hidden="true">
								<span class="h-1.5 w-1.5 rounded-full bg-accent"></span>
								<span>{$indexer.label|escape}</span>
							</span>
						{/foreach}
					</div>
				</div>
			</div>
		</div>
	{/if}

	{* 3. Four-Column Publisher Stats Strip *}
	{if $editorialShowStatsStrip}
		<div class="border-b border-rule bg-paper">
			<div class="editorial-wrap">
				<div class="grid grid-cols-1 border-l border-rule min-[440px]:grid-cols-2 sm:grid-cols-4 [&>*]:border-r [&>*]:border-b [&>*]:border-rule -mb-px">
					<div class="relative min-w-0 p-3.5 sm:p-6 lg:p-8">
						<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3 sm:absolute sm:right-5 sm:top-4">01 / 04</div>
						<div class="mt-2 font-serif text-xl font-medium tracking-tight text-ink sm:mt-0 sm:text-3xl lg:text-4xl break-words">{$editorialAccessLabel|default:"Open Access"|escape}</div>
						<div class="mt-2 text-xs text-ink-3">{$editorialReviewLabel|default:"Peer Reviewed"|escape}</div>
					</div>
					<div class="relative min-w-0 p-3.5 sm:p-6 lg:p-8">
						<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3 sm:absolute sm:right-5 sm:top-4">02 / 04</div>
						{if $journals}
							{assign var="siteJournalTotal" value=$journals|@count}
						{else}
							{assign var="siteJournalTotal" value=0}
						{/if}
						<div class="mt-2 font-serif text-3xl font-medium tracking-tight text-ink sm:mt-0 sm:text-4xl lg:text-5xl">{$editorialSiteJournalCount|default:$siteJournalTotal}</div>
						<div class="mt-2 text-xs text-ink-3">{translate key="plugins.themes.editorial.site.activeJournals"}</div>
					</div>
					<div class="relative min-w-0 p-3.5 sm:p-6 lg:p-8">
						<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3 sm:absolute sm:right-5 sm:top-4">03 / 04</div>
						<div class="mt-2 font-serif text-3xl font-medium tracking-tight text-ink sm:mt-0 sm:text-4xl lg:text-5xl">{$editorialSiteTotalIssues|default:0|number_format}</div>
						<div class="mt-2 text-xs text-ink-3">{translate key="plugins.themes.editorial.publishedIssues"}</div>
					</div>
					<div class="relative min-w-0 p-3.5 sm:p-6 lg:p-8">
						<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3 sm:absolute sm:right-5 sm:top-4">04 / 04</div>
						<div class="mt-2 font-serif text-3xl font-medium tracking-tight text-ink sm:mt-0 sm:text-4xl lg:text-5xl">{$editorialSiteTotalArticles|default:0|number_format}</div>
						<div class="mt-2 text-xs text-ink-3">{translate key="plugins.themes.editorial.publishedArticles"}</div>
					</div>
				</div>
			</div>
		</div>
	{/if}

	{* Highlights & Announcements if configured *}
	{if $highlights && $highlights->count()}
		<section class="editorial-wrap pt-6 sm:pt-12">
			{include file="frontend/components/highlights.tpl" highlights=$highlights}
		</section>
	{/if}

	{if $announcements && $announcements|@count && $numAnnouncementsHomepage}
		<section class="editorial-wrap pt-6 sm:pt-12">
			{include file="frontend/objects/announcements_list.tpl" numAnnouncements=$numAnnouncementsHomepage}
		</section>
	{/if}

	{* 4. Editorial Journals Directory *}
	<section class="editorial-wrap py-8 sm:py-16" id="siteJournals">
		<div class="mb-6 flex flex-wrap items-end justify-between gap-4 border-b border-ink pb-4 sm:mb-9 sm:pb-6">
			<div>
				<div class="font-mono text-[11px] font-medium uppercase tracking-[0.14em] text-accent-deep">
					{translate key="plugins.themes.editorial.site.publisherCatalog"}
				</div>
				<h2 class="mt-2 font-serif text-3xl font-normal tracking-tight text-ink sm:text-4xl lg:text-5xl">
					{translate key="context.contexts"}
				</h2>
			</div>
			<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="search"}" class="border-b border-ink pb-0.5 text-sm font-medium text-ink hover:border-accent-deep hover:text-accent-deep transition-colors">
				{translate key="plugins.themes.editorial.searchArchive"} &rarr;
			</a>
		</div>

		{if !$journals || !$journals|@count}
			<div class="border border-rule bg-paper-2/50 p-6 text-sm text-ink-2">
				{translate key="site.noJournals"}
			</div>
		{else}
			<div class="grid grid-cols-[minmax(0,1fr)] gap-6 lg:grid-cols-2 lg:gap-8">
				{foreach from=$journals item=journal name=journalCards}
					{assign var="jId" value=$journal->getId()}
					{capture assign="url"}{url journal=$journal->getPath() router=PKP\core\PKPApplication::ROUTE_PAGE}{/capture}
					{assign var="thumb" value=$journal->getLocalizedData('journalThumbnail')}
					{assign var="description" value=$journal->getLocalizedDescription()}
					{assign var="jMeta" value=$editorialSiteJournals[$jId]|default:[]}
					{assign var="coverUrl" value=""}
					{if $thumb}
						{assign var="coverUrl" value="{$journalFilesPath}{$jId}/{$thumb.uploadName|escape:"url"}"}
					{elseif $jMeta.currentIssueCoverUrl}
						{assign var="coverUrl" value=$jMeta.currentIssueCoverUrl}
					{/if}

					<article class="group flex flex-col gap-5 border border-rule bg-paper p-4 transition-all hover:border-ink hover:shadow-sm sm:flex-row sm:gap-6 sm:p-6">
						{* Left: Portrait Cover Thumbnail or Typographic Fallback *}
						<a href="{$url}" class="shrink-0 overflow-hidden rounded-lg border border-rule bg-paper-2 aspect-[3/4] w-32 sm:w-40 self-start">
							{if $coverUrl}
								<img
									src="{$coverUrl|escape}"
									alt="{if $thumb && $thumb.altText}{$thumb.altText|escape}{else}{$journal->getLocalizedName()|escape}{/if}"
									class="h-full w-full object-cover object-top group-hover:scale-[1.03] transition-transform duration-300"
								>
							{else}
								<div class="flex h-full w-full flex-col justify-between bg-accent-dark p-4 text-paper">
									<span class="font-mono text-[11px] uppercase tracking-widest text-paper/70">
										{$journal->getLocalizedAcronym()|default:$journal->getPath()|escape}
									</span>
									<span class="font-serif text-base font-medium leading-snug line-clamp-4">
										{$journal->getLocalizedName()|escape}
									</span>
								</div>
							{/if}
						</a>

						{* Right: Journal Details & Actions *}
						<div class="flex min-w-0 flex-1 flex-col justify-between gap-4">
							<div class="space-y-3">
								<div class="flex flex-wrap items-center gap-2 font-mono text-[11px] uppercase tracking-[0.12em]">
									<span class="text-ink-3">{$smarty.foreach.journalCards.iteration|string_format:"%02d"}</span>
									{if $journal->getLocalizedAcronym()}
										<span class="bg-accent-soft px-2 py-0.5 font-semibold text-accent-deep">{$journal->getLocalizedAcronym()|escape}</span>
									{/if}
									{if $journal->getData('onlineIssn')}
										<span class="text-ink-3">eISSN {$journal->getData('onlineIssn')|escape}</span>
									{elseif $journal->getData('printIssn')}
										<span class="text-ink-3">ISSN {$journal->getData('printIssn')|escape}</span>
									{/if}
									{if !$jMeta.isRestricted && !$jMeta.noPublish}
										{if $jMeta.articles >= 50}
											<span class="border border-rule bg-paper-2 px-2 py-0.5 text-[10px] text-ink-2">{translate key="plugins.themes.editorial.site.flagshipActive"}</span>
										{else}
											<span class="border border-rule bg-paper-2 px-2 py-0.5 text-[10px] text-ink-2">{translate key="plugins.themes.editorial.site.acceptingSubmissions"}</span>
										{/if}
									{/if}
								</div>

								<h3 class="font-serif text-2xl font-medium leading-snug text-ink">
									<a href="{$url}" rel="bookmark" class="hover:text-accent-deep transition-colors">
										{$journal->getLocalizedName()|escape}
									</a>
								</h3>

								{if $jMeta.currentIssue || $jMeta.issues || $jMeta.articles}
									<div class="flex flex-wrap items-center gap-x-3 gap-y-1 border-l-2 border-accent bg-paper-2/75 px-3 py-1.5 font-mono text-[11px] text-ink-2">
										{if $jMeta.currentIssue}
											<span class="font-medium text-ink">{$jMeta.currentIssue|escape}</span>
										{/if}
										{if $jMeta.issues}
											<span class="text-ink-3">{translate key="plugins.themes.editorial.issuesCount" count=$jMeta.issues total=$jMeta.issues|number_format}</span>
										{/if}
										{if $jMeta.articles}
											<span class="text-ink-3">{translate key="plugins.themes.editorial.papersCount" count=$jMeta.articles total=$jMeta.articles|number_format}</span>
										{/if}
									</div>
								{/if}

								{if $description}
									<div class="editorial-prose text-sm text-ink-2 line-clamp-3">
										{$description}
									</div>
								{/if}
							</div>

							<div class="flex flex-wrap items-center gap-2.5 border-t border-rule pt-3.5">
								<a href="{$url}" class="inline-flex items-center gap-1.5 bg-ink px-4 py-2 text-xs font-medium text-paper hover:bg-accent-deep transition-colors">
									<span>{translate key="site.journalView"}</span>
									<span aria-hidden="true">&rarr;</span>
								</a>
								{if !$jMeta.isRestricted && !$jMeta.noPublish}
									<a href="{url journal=$journal->getPath() page="issue" op="current" router=PKP\core\PKPApplication::ROUTE_PAGE}" class="inline-flex items-center border border-rule-2 bg-paper px-3.5 py-2 text-xs font-medium text-ink hover:border-ink transition-colors">
										{translate key="site.journalCurrent"}
									</a>
									{if $jMeta.hasMetrics}
										<a href="{url journal=$journal->getPath() page="journalmetrics" op="publicpage" router=PKP\core\PKPApplication::ROUTE_PAGE}" class="inline-flex items-center border border-rule-2 bg-paper px-3.5 py-2 text-xs font-medium text-ink hover:border-ink transition-colors">
											{translate key="plugins.themes.editorial.footer.journalMetrics"}
										</a>
									{/if}
									<a href="{url journal=$journal->getPath() page="about" op="submissions" router=PKP\core\PKPApplication::ROUTE_PAGE}" class="ml-auto text-xs font-medium text-accent-deep hover:underline underline-offset-4">
										{translate key="plugins.themes.editorial.submit"} &rarr;
									</a>
								{/if}
							</div>
						</div>
					</article>
				{/foreach}
			</div>
		{/if}
	</section>

	{* 5. Governance, Ownership & Publishing Standards Band *}
	<section class="border-t border-rule bg-paper py-8 sm:py-14" id="siteGovernance">
		<div class="editorial-wrap">
			<div class="mb-6 flex flex-wrap items-end justify-between gap-4 border-b border-ink pb-4 sm:mb-8 sm:pb-5">
				<div>
					<div class="font-mono text-[11px] font-medium uppercase tracking-[0.14em] text-accent-deep">
						{translate key="plugins.themes.editorial.site.trustEyebrow"}
					</div>
					<h2 class="mt-2 font-serif text-2xl font-normal tracking-tight text-ink sm:text-3xl lg:text-4xl">
						{translate key="plugins.themes.editorial.site.trustTitle"}
					</h2>
				</div>
				{if $editorialSiteLinks['about-publisher']}
					<a href="{$editorialSiteLinks['about-publisher']|escape}" class="border-b border-ink pb-0.5 text-sm font-medium text-ink hover:border-accent-deep hover:text-accent-deep transition-colors">
						{translate key="plugins.themes.editorial.site.aboutPublisher"} &rarr;
					</a>
				{/if}
			</div>

			<div class="grid grid-cols-1 border-l border-t border-rule sm:grid-cols-2 lg:grid-cols-4 [&>*]:border-r [&>*]:border-b [&>*]:border-rule">
				<div class="flex min-w-0 flex-col justify-between gap-4 p-5 sm:p-6">
					<div class="space-y-2.5">
						<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3">01 / 04</div>
						<h3 class="font-serif text-xl font-medium text-ink">{translate key="plugins.themes.editorial.site.trustOwnershipTitle"}</h3>
						<p class="text-sm leading-relaxed text-ink-2">
							{if $editorialParentOrgName}
								{translate key="plugins.themes.editorial.site.trustOwnershipDesc" parent=$editorialParentOrgName|escape}
							{else}
								{translate key="plugins.themes.editorial.site.trustOwnershipFallback"}
							{/if}
						</p>
					</div>
					{if $editorialSiteLinks['about-publisher']}
						<a href="{$editorialSiteLinks['about-publisher']|escape}" class="font-mono text-[11px] uppercase tracking-wider text-accent-deep hover:underline underline-offset-4">
							{translate key="plugins.themes.editorial.site.aboutPublisher"} &rarr;
						</a>
					{/if}
				</div>

				<div class="flex min-w-0 flex-col justify-between gap-4 p-5 sm:p-6">
					<div class="space-y-2.5">
						<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3">02 / 04</div>
						<h3 class="font-serif text-xl font-medium text-ink">{translate key="plugins.themes.editorial.site.trustEthicsTitle"}</h3>
						<p class="text-sm leading-relaxed text-ink-2">
							{translate key="plugins.themes.editorial.site.trustEthicsDesc"}
						</p>
					</div>
					<div class="flex flex-wrap gap-x-4 gap-y-1 font-mono text-[11px] uppercase tracking-wider">
						{if $editorialSiteLinks.policies}
							<a href="{$editorialSiteLinks.policies|escape}" class="text-accent-deep hover:underline underline-offset-4">{translate key="plugins.themes.editorial.policy.ethicsNav"} &rarr;</a>
						{/if}
						{if $editorialSiteLinks['corrections-retractions']}
							<a href="{$editorialSiteLinks['corrections-retractions']|escape}" class="text-ink-2 hover:text-ink hover:underline underline-offset-4">{translate key="plugins.themes.editorial.site.correctionsRetractions"} &rarr;</a>
						{/if}
					</div>
				</div>

				<div class="flex min-w-0 flex-col justify-between gap-4 p-5 sm:p-6">
					<div class="space-y-2.5">
						<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3">03 / 04</div>
						<h3 class="font-serif text-xl font-medium text-ink">{translate key="plugins.themes.editorial.site.trustAuthorTitle"}</h3>
						<p class="text-sm leading-relaxed text-ink-2">
							{translate key="plugins.themes.editorial.site.trustAuthorDesc"}
						</p>
					</div>
					{if $editorialSiteLinks['author-resources']}
						<a href="{$editorialSiteLinks['author-resources']|escape}" class="font-mono text-[11px] uppercase tracking-wider text-accent-deep hover:underline underline-offset-4">
							{translate key="plugins.themes.editorial.site.authorResources"} &rarr;
						</a>
					{elseif $editorialSiteLinks['call-for-papers']}
						<a href="{$editorialSiteLinks['call-for-papers']|escape}" class="font-mono text-[11px] uppercase tracking-wider text-accent-deep hover:underline underline-offset-4">
							{translate key="plugins.themes.editorial.footer.callForPapers"} &rarr;
						</a>
					{/if}
				</div>

				<div class="flex min-w-0 flex-col justify-between gap-4 p-5 sm:p-6">
					<div class="space-y-2.5">
						<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3">04 / 04</div>
						<h3 class="font-serif text-xl font-medium text-ink">{translate key="plugins.themes.editorial.site.trustInfraTitle"}</h3>
						<p class="text-sm leading-relaxed text-ink-2">
							{translate key="plugins.themes.editorial.site.trustInfraDesc"}
						</p>
					</div>
					<div class="flex flex-wrap gap-x-4 gap-y-1 font-mono text-[11px] uppercase tracking-wider">
						{if $editorialSiteLinks['indexing-preservation']}
							<a href="{$editorialSiteLinks['indexing-preservation']|escape}" class="text-accent-deep hover:underline underline-offset-4">{translate key="plugins.themes.editorial.policy.archivingNav"} &rarr;</a>
						{/if}
						{if $editorialSiteLinks['for-libraries']}
							<a href="{$editorialSiteLinks['for-libraries']|escape}" class="text-ink-2 hover:text-ink hover:underline underline-offset-4">{translate key="plugins.themes.editorial.site.forLibraries"} &rarr;</a>
						{/if}
					</div>
				</div>
			</div>
		</div>
	</section>

	{* 6. Latest Research Across Our Journals *}
	{if $editorialSiteLatestArticles && $editorialSiteLatestArticles|@count}
		<section class="border-t border-rule bg-paper-2/45 py-8 sm:py-16" id="siteLatestResearch">
			<div class="editorial-wrap">
				<div class="mb-6 flex flex-wrap items-end justify-between gap-4 border-b border-ink pb-4 sm:mb-8 sm:pb-6">
					<div>
						<div class="font-mono text-[11px] font-medium uppercase tracking-[0.14em] text-accent-deep">
							{translate key="plugins.themes.editorial.site.latestResearch"}
						</div>
						<h2 class="mt-2 font-serif text-3xl font-normal tracking-tight text-ink sm:text-4xl">
							{translate key="plugins.themes.editorial.site.recentPublications"}
						</h2>
					</div>

					{if $journals && $journals|@count > 1}
						<div class="flex flex-wrap items-center gap-1.5" data-editorial-site-filter role="group" aria-label="{translate|escape key="context.contexts"}">
							<button type="button" data-journal-filter="all" aria-pressed="true" class="border border-ink bg-ink px-3 py-1.5 font-mono text-[11px] uppercase tracking-wider text-paper transition-colors cursor-pointer">
								{translate key="plugins.themes.editorial.site.allJournals"}
							</button>
							{foreach from=$journals item=filterJournal}
								<button type="button" data-journal-filter="{$filterJournal->getPath()|escape}" aria-pressed="false" class="border border-rule-2 bg-paper px-3 py-1.5 font-mono text-[11px] uppercase tracking-wider text-ink-2 hover:border-ink transition-colors cursor-pointer">
									{$filterJournal->getLocalizedAcronym()|default:$filterJournal->getPath()|escape}
								</button>
							{/foreach}
						</div>
					{/if}
				</div>

				<div class="grid grid-cols-[minmax(0,1fr)] gap-4 sm:gap-5 md:grid-cols-2">
					{foreach from=$editorialSiteLatestArticles item=recentArticle}
						{capture assign="recentArticleUrl"}{url router=PKP\core\PKPApplication::ROUTE_PAGE journal=$recentArticle.journalPath page="article" op="view" path=$recentArticle.articlePath}{/capture}
						<article
							data-editorial-site-article
							data-journal-path="{$recentArticle.journalPath|escape}"
							class="group flex flex-col justify-between gap-3 border border-rule bg-paper p-4 sm:p-5 transition-colors hover:border-ink"
						>
							<div class="space-y-2.5">
								<div class="flex flex-wrap items-center justify-between gap-2 font-mono text-[11px]">
									<a href="{url journal=$recentArticle.journalPath router=PKP\core\PKPApplication::ROUTE_PAGE}" class="bg-accent-soft px-2 py-0.5 font-semibold uppercase tracking-wider text-accent-deep hover:bg-accent hover:text-paper transition-colors">
										{$recentArticle.journalAcronym|escape}
									</a>
									<div class="flex items-center gap-3 text-ink-3">
										{if $recentArticle.datePublished}
											<span>{$recentArticle.datePublished|date_format:$dateFormatShort}</span>
										{/if}
										{if $recentArticle.pages}
											<span>pp. {$recentArticle.pages|escape}</span>
										{/if}
									</div>
								</div>

								<h3 class="font-serif text-lg font-medium leading-snug text-ink sm:text-xl">
									<a href="{$recentArticleUrl}" class="hover:text-accent-deep transition-colors">
										{$recentArticle.title|escape}
									</a>
								</h3>
							</div>

							<div class="flex flex-wrap items-center justify-between gap-2 border-t border-rule pt-3 text-xs">
								<span class="text-ink-2 truncate max-w-full">
									{if $recentArticle.authors}
										{$recentArticle.authors|escape}
									{else}
										{$recentArticle.journalName|escape}
									{/if}
								</span>
								<a href="{$recentArticleUrl}" class="shrink-0 font-mono text-[11px] uppercase tracking-wider text-accent-deep group-hover:underline underline-offset-4">
									{translate key="common.view"} &rarr;
								</a>
							</div>
						</article>
					{/foreach}
				</div>

				<div class="mt-6 flex justify-end sm:mt-8">
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="search"}" class="inline-flex items-center gap-2 border border-ink bg-paper px-5 py-2.5 text-sm font-medium text-ink hover:bg-ink hover:text-paper transition-colors">
						<span>{translate key="plugins.themes.editorial.site.searchAllJournals"}</span>
						<span aria-hidden="true">&rarr;</span>
					</a>
				</div>
			</div>
		</section>
	{/if}

	{* 6. Two-Column Publisher Callout (Full-Bleed Split) *}
	<section class="border-t border-ink">
		<div class="grid grid-cols-[minmax(0,1fr)] md:grid-cols-2">
			<div class="relative min-w-0 border-b border-rule bg-paper px-[var(--gutter)] py-8 sm:py-14 lg:px-14 lg:py-16 md:border-b-0 md:border-r">
				<span class="inline-block border border-rule-2 px-2.5 py-1 font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3 lg:absolute lg:right-12 lg:top-14">
					{translate key="plugins.themes.editorial.site.publishingHouse"}
				</span>
				<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-accent-deep">
					{translate key="plugins.themes.editorial.searchArchive"}
				</div>
				<h3 class="mt-4 font-serif text-3xl font-normal leading-tight text-ink lg:text-4xl">
					{translate key="plugins.themes.editorial.site.discoverResearch"}
				</h3>
				<p class="mt-4 max-w-md font-serif text-base leading-relaxed text-ink-2">
					{translate key="plugins.themes.editorial.site.discoverResearchDesc"}
				</p>
				<ul class="my-5 space-y-2.5 text-sm text-ink-2 sm:my-7 sm:space-y-3">
					<li class="relative pl-6 before:absolute before:left-0 before:top-2.5 before:h-px before:w-3 before:bg-accent-deep">{translate key="plugins.themes.editorial.authorRoleFeature1"}</li>
					<li class="relative pl-6 before:absolute before:left-0 before:top-2.5 before:h-px before:w-3 before:bg-accent-deep">{translate key="plugins.themes.editorial.authorRoleFeature2"}</li>
					<li class="relative pl-6 before:absolute before:left-0 before:top-2.5 before:h-px before:w-3 before:bg-accent-deep">{translate key="plugins.themes.editorial.authorRoleFeature3"}</li>
				</ul>
				<div class="flex flex-wrap items-center gap-4">
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="search"}" class="inline-flex items-center gap-2 bg-ink px-5 py-3 text-sm font-medium text-paper hover:bg-accent-deep transition-colors">
						<span>{translate key="plugins.themes.editorial.site.searchAllJournals"}</span>
						<span aria-hidden="true">&rarr;</span>
					</a>
					{if $journals && $journals|@count}
						<a href="#siteJournals" class="inline-flex items-center py-2 text-sm text-ink-2 underline underline-offset-4 hover:text-ink">
							{translate key="plugins.themes.editorial.site.exploreJournals"} &uarr;
						</a>
					{/if}
				</div>
			</div>

			<div class="relative min-w-0 bg-ink px-[var(--gutter)] py-8 text-paper sm:py-14 lg:px-14 lg:py-16">
				<span class="inline-block border border-paper/30 px-2.5 py-1 font-mono text-[11px] uppercase tracking-[0.14em] text-paper/70 lg:absolute lg:right-12 lg:top-14">
					{translate key="plugins.themes.editorial.memberAccess"}
				</span>
				<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-paper/55">
					{translate key="plugins.themes.editorial.openAccess"} &middot; {translate key="plugins.themes.editorial.peerReviewed"}
				</div>
				<h3 class="mt-4 font-serif text-3xl font-normal leading-tight text-paper lg:text-4xl">
					{translate key="plugins.themes.editorial.site.editorialCommunity"}
				</h3>
				<p class="mt-4 max-w-md font-serif text-base leading-relaxed text-paper/80">
					{translate key="plugins.themes.editorial.site.editorialCommunityDesc"}
				</p>
				<ul class="my-5 space-y-2.5 text-sm text-paper/85 sm:my-7 sm:space-y-3">
					<li class="relative pl-6 before:absolute before:left-0 before:top-2.5 before:h-px before:w-3 before:bg-gold">{translate key="plugins.themes.editorial.reviewerRoleFeature1"}</li>
					<li class="relative pl-6 before:absolute before:left-0 before:top-2.5 before:h-px before:w-3 before:bg-gold">{translate key="plugins.themes.editorial.reviewerRoleFeature2"}</li>
					<li class="relative pl-6 before:absolute before:left-0 before:top-2.5 before:h-px before:w-3 before:bg-gold">{translate key="plugins.themes.editorial.reviewerRoleFeature3"}</li>
				</ul>
				<div class="flex flex-wrap items-center gap-4 sm:gap-5">
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="user" op="register"}" class="inline-flex items-center gap-2 border border-paper px-5 py-3 text-sm font-medium text-paper hover:bg-paper hover:text-ink transition-colors">
						<span>{translate key="plugins.themes.editorial.createAccount"}</span>
					</a>
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="login"}" class="inline-flex items-center py-2 text-sm text-paper/80 underline underline-offset-4 hover:text-paper">
						{translate key="user.login"} &rarr;
					</a>
				</div>
			</div>
		</div>
	</section>

</div>

{include file="frontend/components/footer.tpl"}
