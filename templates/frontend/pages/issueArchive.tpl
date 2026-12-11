{**
 * plugins/themes/editorial/templates/frontend/pages/issueArchive.tpl
 *
 * Editorial Tailwind v4 past issues archive with grid/list toggle and year filter.
 *}
{capture assign="pageTitle"}
	{if $prevPage}
		{translate key="archive.archivesPageNumber" pageNumber=$prevPage+1}
	{else}
		{translate key="archive.archives"}
	{/if}
{/capture}
{include file="frontend/components/header.tpl" pageTitleTranslated=$pageTitle isFullWidth=true}

{* Collect distinct issue years for the filter dropdown *}
{assign var="issueYears" value=[]}
{if !empty($issues)}
	{foreach from=$issues item="yrIssue"}
		{if $yrIssue->getYear()}
			{assign var="yrVal" value=$yrIssue->getYear()|string_format:"%s"}
		{elseif $yrIssue->getDatePublished()}
			{assign var="yrVal" value=$yrIssue->getDatePublished()|date_format:"%Y"}
		{else}
			{assign var="yrVal" value=""}
		{/if}
		{if $yrVal && !in_array($yrVal, $issueYears)}
			{append var="issueYears" value=$yrVal}
		{/if}
	{/foreach}
{/if}

<div class="page page_issue_archive bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitle=$pageTitle}

			<div class="space-y-3">
				<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
					{translate key="plugins.themes.editorial.pastIssues"}
				</div>
				<h1>{$pageTitle|escape}</h1>
			</div>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-12">
		{if empty($issues)}
			{include file="frontend/components/notification.tpl" type="notice" messageKey="current.noCurrentIssueDesc"}
		{else}
			{* Archive Controls Bar (Count, Grid/List toggle, Year Filter) *}
			<div data-editorial-archive-controls class="mb-5 sm:mb-8 flex flex-wrap items-center justify-between gap-3 sm:gap-4 border-y border-rule py-3 sm:py-4 font-mono text-[11px] uppercase tracking-[0.12em]">
				<div class="text-ink-3" data-editorial-archive-count data-singular="{translate|escape key="plugins.themes.editorial.issueSingular"}" data-plural="{translate|escape key="plugins.themes.editorial.issuePlural"}">
					{if $total}
						{translate key="common.pagination" start=$showingStart end=$showingEnd total=$total}
					{else}
						{translate key="plugins.themes.editorial.issuesCount" count=$issues|@count total=$issues|@count}
					{/if}
				</div>

				<div class="flex flex-wrap items-center gap-3">
					<div class="inline-flex border border-rule-2" role="group" aria-label="{translate|escape key="archive.archives"}">
						<button type="button" data-archive-view="grid" aria-pressed="true" class="min-h-11 bg-ink px-4 py-2.5 text-xs text-paper transition-colors cursor-pointer">
							{translate key="plugins.themes.editorial.viewGrid"}
						</button>
						<button type="button" data-archive-view="list" aria-pressed="false" class="min-h-11 border-l border-rule-2 px-4 py-2.5 text-xs text-ink-2 hover:text-ink transition-colors cursor-pointer">
							{translate key="plugins.themes.editorial.viewList"}
						</button>
					</div>

					{if $issueYears|@count > 1}
						<label class="pkp_screen_reader" for="editorialArchiveYearFilter">{translate key="plugins.themes.editorial.allYears"}</label>
						<select id="editorialArchiveYearFilter" data-editorial-archive-year class="min-h-11 border border-rule-2 bg-paper px-3 py-2 font-mono text-base sm:text-xs uppercase tracking-[0.08em] text-ink focus:border-accent focus:outline-none">
							<option value="all">{translate key="plugins.themes.editorial.allYears"}</option>
							{foreach from=$issueYears item="yrOption"}
								<option value="{$yrOption|escape}">{$yrOption|escape}</option>
							{/foreach}
						</select>
					{/if}
				</div>
			</div>

			<ul class="issues_archive grid grid-cols-[minmax(0,1fr)] gap-4 sm:gap-6 sm:grid-cols-2 lg:grid-cols-3">
				{foreach from=$issues item="issue"}
					{if $issue->getYear()}
						{assign var="cardYear" value=$issue->getYear()}
					{elseif $issue->getDatePublished()}
						{assign var="cardYear" value=$issue->getDatePublished()|date_format:"%Y"}
					{else}
						{assign var="cardYear" value=""}
					{/if}
					<li class="flex" data-editorial-issue-card data-issue-year="{$cardYear|escape}">
						{include file="frontend/objects/issue_summary.tpl"}
					</li>
				{/foreach}
			</ul>

			{* Pagination *}
			{if $prevPage > 1}
				{capture assign=prevUrl}{url router=PKP\core\PKPApplication::ROUTE_PAGE page="issue" op="archive" path=$prevPage}{/capture}
			{elseif $prevPage === 1}
				{capture assign=prevUrl}{url router=PKP\core\PKPApplication::ROUTE_PAGE page="issue" op="archive"}{/capture}
			{/if}
			{if $nextPage}
				{capture assign=nextUrl}{url router=PKP\core\PKPApplication::ROUTE_PAGE page="issue" op="archive" path=$nextPage}{/capture}
			{/if}
			<div class="mt-7 sm:mt-12">
				{include
					file="frontend/components/pagination.tpl"
					prevUrl=$prevUrl
					nextUrl=$nextUrl
					showingStart=$showingStart
					showingEnd=$showingEnd
					total=$total
				}
			</div>
		{/if}
	</div>

</div>

{include file="frontend/components/footer.tpl"}
