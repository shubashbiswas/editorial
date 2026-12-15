{**
 * plugins/themes/editorial/templates/frontend/pages/indexJournal.tpl
 *
 * Editorial journal landing page aligned with reference architecture.
 *}
{include file="frontend/components/header.tpl" pageTitleTranslated=$currentJournal->getLocalizedName() isFullWidth=true}

{* Count total articles in current issue *}
{assign var="currentIssueArticleCount" value=0}
{if $issue && $publishedSubmissions}
	{foreach from=$publishedSubmissions item=section}
		{if $section.articles}
			{assign var="currentIssueArticleCount" value=$currentIssueArticleCount+$section.articles|@count}
		{/if}
	{/foreach}
{/if}

<div class="page_index_journal">

	{call_hook name="Templates::Index::journal"}

	{* 1. Editorial Hero Section *}
	<section class="border-b border-rule bg-gradient-to-b from-paper-2/70 to-paper">
		<div class="editorial-wrap grid grid-cols-[minmax(0,1fr)] gap-6 py-5 sm:gap-10 sm:py-10 lg:grid-cols-[minmax(0,1.4fr)_minmax(0,1fr)] lg:items-start lg:gap-16 lg:py-14">
			<div class="min-w-0 space-y-4 sm:space-y-6">
				<div class="flex flex-wrap items-center gap-2">
					<span class="inline-flex items-center gap-1.5 rounded-full bg-accent-soft px-3 py-1 font-mono text-[11px] font-medium uppercase tracking-wider text-accent-deep">
						<span class="h-1.5 w-1.5 rounded-full bg-accent"></span>
						{$editorialAccessLabel|default:"Open Access"|escape}
					</span>
					<span class="inline-flex items-center rounded-full border border-rule bg-paper px-3 py-1 font-mono text-[11px] uppercase tracking-wider text-ink-2">
						{$editorialReviewLabel|default:"Peer Reviewed"|escape}
					</span>
					{if $currentJournal->getData('printIssn')}
						<span class="inline-flex items-center rounded-full border border-rule bg-paper px-3 py-1 font-mono text-[11px] text-ink-3">
							ISSN {$currentJournal->getData('printIssn')|escape}
						</span>
					{/if}
					{if $currentJournal->getData('onlineIssn')}
						<span class="inline-flex items-center rounded-full border border-rule bg-paper px-3 py-1 font-mono text-[11px] text-ink-3">
							e-ISSN {$currentJournal->getData('onlineIssn')|escape}
						</span>
					{/if}
					{if $currentJournal->getData('licenseUrl') && $currentJournal->getData('licenseUrl')|strstr:"creativecommons.org/licenses/by/"}
						<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" anchor="open-access-licensing"}" class="inline-flex items-center rounded-full border border-rule bg-paper px-3 py-1 font-mono text-[11px] text-ink-2 hover:border-accent hover:text-accent-deep transition-colors">
							CC BY 4.0
						</a>
					{/if}
					{if $editorialJournalMetrics && $editorialJournalMetrics.avgDaysToPublish !== null && $editorialJournalMetrics.avgDaysToPublish <= 120 && ($editorialJournalMetrics.publishedReviewedCount|default:0) >= 10}
						<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" anchor="peer-review-policy"}" class="inline-flex items-center rounded-full border border-rule bg-paper px-3 py-1 font-mono text-[11px] text-ink-2 hover:border-accent hover:text-accent-deep transition-colors">
							{translate key="plugins.themes.editorial.article.avgTurnaroundBadge" days=$editorialJournalMetrics.avgDaysToPublish}
						</a>
					{/if}
					{if $issue}
						<span class="font-mono text-xs uppercase tracking-wider text-ink-3 sm:ml-2">
							{$issue->getIssueIdentification()|escape}
						</span>
					{/if}
				</div>

				<h2 class="font-serif text-[1.875rem] font-normal leading-[1.08] tracking-tight text-ink sm:text-5xl sm:leading-[1.04] lg:text-6xl">
					{if $editorialHeroHeadline}
						{$editorialHeroHeadline|escape}
					{else}
						{$currentJournal->getLocalizedName()|escape}
					{/if}
				</h2>

				{if $currentContext && $currentContext->getLocalizedData('description')}
					<div class="editorial-prose max-w-2xl text-ink-2">
						{$currentContext->getLocalizedData('description')}
					</div>
				{/if}

				<div class="flex flex-wrap items-center gap-3 pt-2">
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="submissions"}" class="inline-flex items-center gap-2 bg-accent px-5 py-3 text-sm font-medium text-paper shadow-sm hover:bg-accent-deep transition-colors">
						<span>{translate key="plugins.themes.editorial.submitManuscript"}</span>
						<span aria-hidden="true">&rarr;</span>
					</a>
					{if $issue}
						<a href="#homepageIssue" class="inline-flex items-center gap-2 border border-ink bg-transparent px-5 py-3 text-sm font-medium text-ink hover:bg-ink hover:text-paper transition-colors">
							<span>{translate key="plugins.themes.editorial.browseCurrentIssue"}</span>
							<span aria-hidden="true">&darr;</span>
						</a>
					{/if}
				</div>
			</div>

			{* Right Column: Featured Current Issue Cover or Homepage Image *}
			<aside class="min-w-0 lg:border-l lg:border-rule lg:pl-10">
				<div class="mb-4 flex items-center justify-between font-mono text-[11px] uppercase tracking-[0.14em]">
					<span class="text-ink-3">{translate key="plugins.themes.editorial.nowReading"}</span>
					{if $currentIssueArticleCount > 0}
						<span class="text-accent-deep font-semibold">{translate key="plugins.themes.editorial.papersCount" count=$currentIssueArticleCount total=$currentIssueArticleCount}</span>
					{/if}
				</div>
				{if $issue && $issue->getLocalizedCoverImageUrl()}
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="issue" op="current"}" class="block overflow-hidden rounded-xl border border-rule bg-paper-2 aspect-[3/4] max-w-[440px] shadow-sm">
						<img src="{$issue->getLocalizedCoverImageUrl()|escape}" alt="{$issue->getIssueIdentification()|escape}" class="h-full w-full object-cover object-top hover:scale-[1.02] transition-transform duration-300">
					</a>
				{elseif $homepageImage}
					<div class="overflow-hidden rounded-xl border border-rule bg-paper-2 aspect-[4/3] shadow-sm">
						<img src="{$publicFilesDir}/{$homepageImage.uploadName|escape:"url"}"{if $homepageImage.altText} alt="{$homepageImage.altText|escape}"{/if} class="h-full w-full object-cover">
					</div>
				{else}
					<div class="flex aspect-[3/4] max-w-[440px] flex-col justify-between rounded-xl border border-rule bg-accent-dark p-5 sm:p-7 text-paper shadow-sm">
						<span class="font-mono text-xs uppercase tracking-widest text-paper/70">
							{$currentJournal->getLocalizedAcronym()|escape}
						</span>
						<div>
							<div class="font-serif text-3xl font-medium leading-snug">
								{$currentJournal->getLocalizedName()|escape}
							</div>
							{if $issue}
								<div class="mt-3 font-mono text-xs text-paper/75">
									{$issue->getIssueIdentification()|escape}
								</div>
							{/if}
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

	{* 3. Four-Column Editorial Stats Strip *}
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
						<div class="mt-2 font-serif text-3xl font-medium tracking-tight text-ink sm:mt-0 sm:text-4xl lg:text-5xl">{$currentIssueArticleCount}</div>
						<div class="mt-2 text-xs text-ink-3">{translate key="journal.currentIssue"}</div>
					</div>
					<div class="relative min-w-0 p-3.5 sm:p-6 lg:p-8">
						<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3 sm:absolute sm:right-5 sm:top-4">03 / 04</div>
						<div class="mt-2 font-serif text-3xl font-medium tracking-tight text-ink sm:mt-0 sm:text-4xl lg:text-5xl">
							{if $editorialTotalIssues !== null}
								{$editorialTotalIssues}
							{else}
								{$currentJournal->getData('onlineIssn')|default:"Online"|escape}
							{/if}
						</div>
						<div class="mt-2 text-xs text-ink-3">
							{if $editorialTotalIssues !== null}
								{translate key="plugins.themes.editorial.publishedIssues"}
							{else}
								ISSN
							{/if}
						</div>
					</div>
					<div class="relative min-w-0 p-3.5 sm:p-6 lg:p-8">
						<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3 sm:absolute sm:right-5 sm:top-4">04 / 04</div>
						<div class="mt-2 font-serif text-3xl font-medium tracking-tight text-ink sm:mt-0 sm:text-4xl lg:text-5xl">
							{if $editorialTotalArticles !== null}
								{$editorialTotalArticles}
							{else}
								{$currentJournal->getLocalizedAcronym()|default:"OJS"|escape}
							{/if}
						</div>
						<div class="mt-2 text-xs text-ink-3">
							{if $editorialTotalArticles !== null}
								{translate key="plugins.themes.editorial.publishedArticles"}
							{else}
								{translate key="plugins.themes.editorial.nowPublishing"}
							{/if}
						</div>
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

	{* 4. Current Issue Split Layout *}
	{if $issue}
		<section class="editorial-wrap py-8 sm:py-16" id="homepageIssue">
			<div class="mb-5 flex flex-wrap items-end justify-between gap-4 border-b border-ink pb-4 sm:mb-9 sm:pb-6">
				<div>
					<div class="font-mono text-[11px] font-medium uppercase tracking-[0.14em] text-accent-deep">
						{translate key="plugins.themes.editorial.nowPublishing"}
					</div>
					<h2 class="mt-2 font-serif text-3xl font-normal tracking-tight text-ink sm:text-4xl lg:text-5xl">
						{translate key="journal.currentIssue"}
					</h2>
				</div>
				<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="issue" op="archive"}" class="border-b border-ink pb-0.5 text-sm font-medium text-ink hover:border-accent-deep hover:text-accent-deep transition-colors">
					{translate key="journal.viewAllIssues"} &rarr;
				</a>
			</div>

			{include file="frontend/objects/issue_toc.tpl" heading="h3"}
		</section>
	{/if}

	{* 5. Additional Homepage Content *}
	{if $additionalHomeContent}
		<section class="editorial-wrap pb-8 sm:pb-14">
			<div class="editorial-prose rounded-2xl border border-rule bg-paper-2 p-4 sm:p-8 lg:p-10">
				{$additionalHomeContent}
			</div>
		</section>
	{/if}

	{* 6. Two-Column For Authors / For Reviewers Callout (Full-Bleed Split) *}
	<section class="border-t border-ink">
		<div class="grid grid-cols-[minmax(0,1fr)] md:grid-cols-2">
			<div class="relative min-w-0 border-b border-rule bg-paper px-[var(--gutter)] py-8 sm:py-14 lg:px-14 lg:py-16 md:border-b-0 md:border-r">
				<span class="inline-block border border-rule-2 px-2.5 py-1 font-mono text-[11px] uppercase tracking-[0.14em] text-ink-3 lg:absolute lg:right-12 lg:top-14">
					{translate key="plugins.themes.editorial.forAuthors"}
				</span>
				<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-accent-deep">
					{translate key="plugins.themes.editorial.submitManuscript"}
				</div>
				<h3 class="mt-4 font-serif text-3xl font-normal leading-tight text-ink lg:text-4xl">
					{translate key="about.submissions"}
				</h3>
				<p class="mt-4 max-w-md font-serif text-base leading-relaxed text-ink-2">
					{translate key="plugins.themes.editorial.forAuthorsDesc"}
				</p>
				<ul class="my-5 space-y-2.5 text-sm text-ink-2 sm:my-7 sm:space-y-3">
					<li class="relative pl-6 before:absolute before:left-0 before:top-2.5 before:h-px before:w-3 before:bg-accent-deep">{translate key="plugins.themes.editorial.authorRoleFeatureDynamic" reviewMethod=$editorialReviewLabel|default:"Peer Reviewed"|escape}</li>
					<li class="relative pl-6 before:absolute before:left-0 before:top-2.5 before:h-px before:w-3 before:bg-accent-deep">{$editorialPolicy.accessSummary|default:{translate key="plugins.themes.editorial.authorRoleFeature2"}|escape}</li>
					<li class="relative pl-6 before:absolute before:left-0 before:top-2.5 before:h-px before:w-3 before:bg-accent-deep">{translate key="plugins.themes.editorial.authorRoleFeature3"}</li>
				</ul>
				<div>
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="submissions"}" class="inline-flex items-center gap-2 bg-ink px-5 py-3 text-sm font-medium text-paper hover:bg-accent-deep transition-colors">
						<span>{translate key="plugins.themes.editorial.submitManuscript"}</span>
						<span aria-hidden="true">&rarr;</span>
					</a>
				</div>
			</div>

			<div class="relative min-w-0 bg-ink px-[var(--gutter)] py-8 text-paper sm:py-14 lg:px-14 lg:py-16">
				<span class="inline-block border border-paper/30 px-2.5 py-1 font-mono text-[11px] uppercase tracking-[0.14em] text-paper/70 lg:absolute lg:right-12 lg:top-14">
					{translate key="plugins.themes.editorial.forReviewers"}
				</span>
				<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-paper/55">
					{translate key="plugins.themes.editorial.editorialBoard"}
				</div>
				<h3 class="mt-4 font-serif text-3xl font-normal leading-tight text-paper lg:text-4xl">
					{translate key="plugins.themes.editorial.editorialBoard"}
				</h3>
				<p class="mt-4 max-w-md font-serif text-base leading-relaxed text-paper/80">
					{translate key="plugins.themes.editorial.forReviewersDesc"}
				</p>
				<ul class="my-5 space-y-2.5 text-sm text-paper/85 sm:my-7 sm:space-y-3">
					<li class="relative pl-6 before:absolute before:left-0 before:top-2.5 before:h-px before:w-3 before:bg-gold">{translate key="plugins.themes.editorial.reviewerRoleFeature1"}</li>
					<li class="relative pl-6 before:absolute before:left-0 before:top-2.5 before:h-px before:w-3 before:bg-gold">{translate key="plugins.themes.editorial.reviewerRoleFeature2"}</li>
					<li class="relative pl-6 before:absolute before:left-0 before:top-2.5 before:h-px before:w-3 before:bg-gold">{translate key="plugins.themes.editorial.reviewerRoleFeature3"}</li>
				</ul>
				<div class="flex flex-wrap items-center gap-4 sm:gap-5">
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="user" op="register"}" class="inline-flex items-center gap-2 border border-paper px-5 py-3 text-sm font-medium text-paper hover:bg-paper hover:text-ink transition-colors">
						<span>{translate key="plugins.themes.editorial.joinReviewers"}</span>
					</a>
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="editorialMasthead"}" class="inline-flex items-center py-2 text-sm text-paper/80 underline underline-offset-4 hover:text-paper">
						{translate key="plugins.themes.editorial.editorialBoard"} &rarr;
					</a>
				</div>
			</div>
		</div>
	</section>

</div>

{include file="frontend/components/footer.tpl"}
