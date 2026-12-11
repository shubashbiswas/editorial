{**
 * plugins/themes/editorial/templates/frontend/pages/search.tpl
 *
 * Editorial Tailwind v4 search hero, left facets rail, and results layout.
 *}
{include file="frontend/components/header.tpl" pageTitle="common.search" isFullWidth=true}

{if !$heading}
	{assign var="heading" value="h2"}
{/if}

<div class="page page_search bg-paper">

	{capture name="searchFormUrl"}{url escape=false}{/capture}
	{assign var=formUrlParameters value=[]}{* Prevent Smarty warning *}
	{$smarty.capture.searchFormUrl|parse_url:$smarty.const.PHP_URL_QUERY|default:""|parse_str:$formUrlParameters}

	<form class="cmp_form" method="get" action="{$smarty.capture.searchFormUrl|strtok:"?"|escape}" role="search" toolname="search_articles" tooldescription="Search published scholarly articles by keyword, author, journal, or publication date range.">
		{foreach from=$formUrlParameters key=paramKey item=paramValue}
			<input type="hidden" name="{$paramKey|escape}" value="{$paramValue|escape}"/>
		{/foreach}

		{* Search Hero & Big Input *}
		<header class="editorial-page-hero border-b border-ink">
			<div class="editorial-wrap space-y-4 sm:space-y-6">
				{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="common.search"}

				<div class="space-y-2">
					<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
						{translate key="plugins.themes.editorial.searchArchive"}
					</div>
					<h1>{translate key="common.search"}</h1>
				</div>

				<div class="search_input flex max-w-4xl flex-col gap-2 border border-ink bg-paper p-2 sm:flex-row sm:items-center sm:pl-5">
					<label class="pkp_screen_reader" for="query">
						{translate key="search.searchFor"}
					</label>
					<span class="hidden text-ink-3 sm:inline-flex" aria-hidden="true">
						<svg width="20" height="20" viewBox="0 0 16 16" fill="none">
							<circle cx="7" cy="7" r="4.5" stroke="currentColor" stroke-width="1.4"/>
							<path d="M10.5 10.5L14 14" stroke="currentColor" stroke-width="1.4" stroke-linecap="square"/>
						</svg>
					</span>
					<div class="min-w-0 flex-1">
						{block name=searchQuery}
							<input type="text" id="query" name="query" value="{$query|escape}" toolparamdescription="Search query keywords, title, or topic." class="query !w-full !border-0 !bg-transparent !px-2 !py-3 !font-serif !text-xl text-ink placeholder:text-ink-3 focus:!outline-none focus:!shadow-none" placeholder="{translate|escape key="plugins.themes.editorial.searchPlaceholder"}">
						{/block}
					</div>
					<button class="submit inline-flex items-center justify-center gap-2 bg-ink px-6 py-3.5 text-sm font-medium text-paper hover:bg-accent-deep transition-colors cursor-pointer" type="submit">
						<span>{translate key="common.search"}</span>
						<span aria-hidden="true">&rarr;</span>
					</button>
				</div>

				<p class="font-sans text-sm text-ink-3">
					{translate key="plugins.themes.editorial.searchSubtitle"}
				</p>
			</div>
		</header>

		{* 2-Column Facets Rail + Results List *}
		<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
			<div class="grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[280px_minmax(0,1fr)] lg:gap-14 lg:items-start">

				{* Left Sticky Facets Rail *}
				<aside class="editorial-sticky-aside rounded-2xl border border-rule bg-paper-2 p-3.5 sm:p-5 space-y-4 sm:space-y-5">
					<fieldset class="search_advanced space-y-4 sm:space-y-5">
						<legend class="font-mono text-[11px] font-semibold uppercase tracking-[0.14em] text-ink-3">
							{translate key="search.advancedFilters"}
						</legend>

						<div class="author space-y-4">
							<div class="space-y-1.5">
								<label class="label block font-mono text-[11px] uppercase tracking-wider text-ink-3" for="authors">
									{translate key="search.author"}
								</label>
								{block name=searchAuthors}
									<input type="text" id="authors" name="authors" value="{$authors|escape}" toolparamdescription="Optional author name filter." class="min-h-11 w-full rounded-lg border border-rule-2 bg-paper px-3 py-2.5 text-base sm:text-sm text-ink focus:border-accent focus:outline-none">
								{/block}
							</div>

							{if $searchableContexts}
								<div class="space-y-1.5">
									<label class="label label_contexts block font-mono text-[11px] uppercase tracking-wider text-ink-3" for="searchJournal">
										{translate key="search.journal"}
									</label>
									<select name="searchJournal" id="searchJournal" toolparamdescription="Optional journal ID filter." class="min-h-11 w-full rounded-lg border border-rule-2 bg-paper px-3 py-2.5 text-base sm:text-sm text-ink focus:border-accent focus:outline-none">
										<option></option>
										{foreach from=$searchableContexts item="searchableContext"}
											<option value="{$searchableContext->id}" {if $searchJournal == $searchableContext->id}selected{/if}>
												{$searchableContext->name|escape}
											</option>
										{/foreach}
									</select>
								</div>
							{/if}
						</div>

						<div class="date_range space-y-4">
							<div class="from">
								{capture assign="dateFromLegend"}{translate key="search.dateFrom"}{/capture}
								{html_select_date_a11y legend=$dateFromLegend prefix="dateFrom" time=$dateFrom start_year=$yearStart end_year=$yearEnd}
							</div>
							<div class="to">
								{capture assign="dateFromTo"}{translate key="search.dateTo"}{/capture}
								{html_select_date_a11y legend=$dateFromTo prefix="dateTo" time=$dateTo start_year=$yearStart end_year=$yearEnd}
							</div>
						</div>

						{call_hook name="Templates::Search::SearchResults::AdditionalFilters"}

						<div class="pt-1 space-y-2">
							<button class="submit min-h-11 w-full justify-center rounded-lg bg-accent px-4 py-2.5 text-sm font-medium text-paper hover:bg-accent-deep transition-colors cursor-pointer" type="submit">
								{translate key="common.search"}
							</button>
							{if $query || $authors || $searchJournal || $dateFrom || $dateTo}
								<a href="{url page="search"}" class="inline-flex min-h-11 w-full items-center justify-center rounded-lg border border-rule-2 bg-paper px-4 py-2.5 text-sm sm:text-xs font-medium text-ink-2 hover:border-ink hover:text-ink transition-colors">
									{translate key="plugins.themes.editorial.clearFilters"}
								</a>
							{/if}
						</div>
					</fieldset>
				</aside>

				{* Right Results Column *}
				<section class="min-w-0 space-y-4 sm:space-y-6" id="results">
					{call_hook name="Templates::Search::SearchResults::PreResults"}

					<div class="flex flex-wrap items-baseline justify-between gap-3 border-b border-ink pb-4">
						<h2 class="font-serif text-2xl font-medium text-ink">
							{translate key="search.searchResults"}
						</h2>
						{if !$results->wasEmpty()}
							<div class="font-mono text-xs text-ink-3" role="status">
								{translate key="plugins.themes.editorial.searchResultsFound" count=$results->count total=$results->count}
							</div>
						{/if}
					</div>

					{if $results->wasEmpty()}
						<div role="status">
							{if $error}
								{include file="frontend/components/notification.tpl" type="error" message=$error|escape}
							{else}
								{include file="frontend/components/notification.tpl" type="notice" messageKey="search.noResults"}
							{/if}
						</div>
					{else}
						{assign var="searchResultIdx" value=0}
						<ul class="search_results divide-y-0">
							{iterate from=results item=result}
								{assign var="searchResultIdx" value=$searchResultIdx+1}
								<li>
									{include file="frontend/objects/article_summary.tpl" article=$result.publishedSubmission journal=$result.journal showDatePublished=true hideGalleys=true heading="h3" articleIndex=$searchResultIdx}
								</li>
							{/iterate}
						</ul>

						<div class="cmp_pagination editorial-ojs-pagination flex flex-wrap items-center justify-between gap-3 sm:gap-4 border-t border-rule pt-4 sm:pt-6">
							<span class="font-mono text-xs text-ink-3">{page_info iterator=$results}</span>
							<div class="editorial-page-links">{page_links anchor="results" iterator=$results name="search" query=$query searchJournal=$searchJournal authors=$authors dateFromMonth=$dateFromMonth dateFromDay=$dateFromDay dateFromYear=$dateFromYear dateToMonth=$dateToMonth dateToDay=$dateToDay dateToYear=$dateToYear}</div>
						</div>
					{/if}

					{block name=searchSyntaxInstructions}{/block}
				</section>

			</div>
		</div>

	</form>
</div>

{include file="frontend/components/footer.tpl"}
