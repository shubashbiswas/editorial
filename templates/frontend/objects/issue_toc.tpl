{**
 * plugins/themes/editorial/templates/frontend/objects/issue_toc.tpl
 *}
{if !$heading}
	{assign var="heading" value="h2"}
{/if}
{assign var="articleHeading" value="h3"}
{if $heading == "h3"}
	{assign var="articleHeading" value="h4"}
{elseif $heading == "h4"}
	{assign var="articleHeading" value="h5"}
{elseif $heading == "h5"}
	{assign var="articleHeading" value="h6"}
{/if}

<div class="obj_issue_toc">
	{if !$issue->getPublished()}
		{include file="frontend/components/notification.tpl" type="warning" messageKey="editor.issues.preview"}
	{/if}

	<div class="grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[360px_minmax(0,1fr)] lg:gap-14 lg:items-start">
		{* Sticky Left Issue Metadata Card *}
		<aside class="editorial-sticky-aside">
			<div class="rounded-2xl border border-rule bg-paper-2 p-3.5 sm:p-5 space-y-4 sm:space-y-5">
				{assign var=issueCover value=$issue->getLocalizedCoverImageUrl()}
				{if $issueCover}
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="issue" op="view" path=$issue->getBestIssueId()}" class="block overflow-hidden rounded-xl border border-rule bg-paper aspect-[3/4]">
						{capture assign="defaultAltText"}
							{translate key="issue.viewIssueIdentification" identification=$issue->getIssueIdentification()|escape}
						{/capture}
						<img src="{$issueCover|escape}" alt="{$issue->getLocalizedCoverImageAltText()|escape|default:$defaultAltText}" class="h-full w-full object-cover object-top">
					</a>
				{/if}

				{if $issue->hasDescription()}
					<div class="prose prose-sm max-w-none text-ink-2">
						{$issue->getLocalizedDescription()|strip_unsafe_html}
					</div>
				{/if}

				<dl class="divide-y divide-rule border-t border-rule text-sm">
					{if $issue->getIssueIdentification()}
						<div class="flex justify-between gap-4 py-2.5">
							<dt class="shrink-0 font-mono text-xs uppercase tracking-wider text-ink-3">{translate key="issue.issue"}</dt>
							<dd class="min-w-0 text-right font-medium text-ink break-words">{$issue->getIssueIdentification()|escape}</dd>
						</div>
					{/if}
					{if $includeIssuePublishDate && $issue->getDatePublished()}
						<div class="flex justify-between gap-4 py-2.5">
							<dt class="shrink-0 font-mono text-xs uppercase tracking-wider text-ink-3">{translate key="submissions.published"}</dt>
							<dd class="min-w-0 text-right font-medium text-ink">{$issue->getDatePublished()|date_format:$dateFormatShort}</dd>
						</div>
					{/if}
					{assign var=doiObject value=$issue->getData('doiObject')}
					{if $doiObject}
						{assign var="doiUrl" value=$doiObject->getData('resolvingUrl')|escape}
						<div class="flex justify-between gap-4 py-2.5">
							<dt class="shrink-0 font-mono text-xs uppercase tracking-wider text-ink-3">DOI</dt>
							<dd class="min-w-0 text-right font-mono text-xs break-all"><a class="text-accent-deep hover:underline" href="{$doiUrl|escape}">{$doiUrl}</a></dd>
						</div>
					{/if}
				</dl>

				{if $issueGalleys}
					<div class="space-y-2 border-t border-rule pt-4">
						<{$heading} id="issueTocGalleyLabel" class="font-mono text-xs uppercase tracking-wider text-ink-3">
							{translate key="issue.fullIssue"}
						</{$heading}>
						<ul class="flex flex-wrap gap-2">
							{foreach from=$issueGalleys item=galley}
								<li>
									{include file="frontend/objects/galley_link.tpl" parent=$issue labelledBy="issueTocGalleyLabel" purchaseFee=$currentJournal->getData('purchaseIssueFee') purchaseCurrency=$currentJournal->getData('currency')}
								</li>
							{/foreach}
						</ul>
					</div>
				{/if}
			</div>
		</aside>

		{* Right Column: Sections & Numbered Articles *}
		{assign var="totalIssueArticles" value=0}
		{assign var="issueSectionCount" value=0}
		{foreach from=$publishedSubmissions item=secCountItem}
			{if $secCountItem.articles}
				{assign var="issueSectionCount" value=$issueSectionCount+1}
				{assign var="totalIssueArticles" value=$totalIssueArticles+$secCountItem.articles|@count}
			{/if}
		{/foreach}
		<div class="min-w-0 space-y-6 sm:space-y-10" data-editorial-issue-toc>
			{if $totalIssueArticles >= 4}
				<div class="rounded-2xl border border-rule bg-paper-2/50 p-3.5 sm:p-4 space-y-3" data-editorial-issue-filter>
					<div class="flex flex-col gap-2.5 sm:flex-row sm:items-center">
						<div class="relative flex-1 min-w-0">
							<label for="editorialIssueFilterInput" class="pkp_screen_reader">{translate key="plugins.themes.editorial.issue.filterLabel"}</label>
							<input
								id="editorialIssueFilterInput"
								type="search"
								data-editorial-issue-filter-input
								placeholder="{translate|escape key="plugins.themes.editorial.issue.filterPlaceholder"}"
								class="w-full min-h-11 rounded-lg border border-rule-2 bg-paper px-3.5 py-2 text-base sm:text-sm text-ink placeholder:text-ink-3 focus:border-accent focus:outline-none"
							>
						</div>
						<div class="flex items-center justify-between gap-3 sm:justify-end">
							<span
								class="font-mono text-xs text-ink-3 whitespace-nowrap"
								data-editorial-issue-count
								data-total="{$totalIssueArticles}"
								data-template="{translate|escape key="plugins.themes.editorial.issue.filterCount"}"
							>
								{translate key="plugins.themes.editorial.papersCount" count=$totalIssueArticles total=$totalIssueArticles}
							</span>
							<button
								type="button"
								data-editorial-issue-clear
								class="hidden min-h-11 items-center rounded-lg border border-rule-2 bg-paper px-3 font-mono text-xs uppercase tracking-wider text-ink-2 hover:border-ink hover:text-ink cursor-pointer"
							>
								{translate key="plugins.themes.editorial.issue.clearFilter"}
							</button>
						</div>
					</div>
					{if $issueSectionCount >= 2}
						<nav class="flex flex-wrap gap-1.5 pt-0.5" aria-label="{translate|escape key="section.sections"}">
							{foreach name=secJumps from=$publishedSubmissions item=secJump}
								{if $secJump.articles && $secJump.title}
									<a href="#issueSec-{$smarty.foreach.secJumps.iteration}" class="inline-flex min-h-9 items-center rounded-full border border-rule bg-paper px-3 py-1 font-mono text-[11px] text-ink-2 hover:border-accent hover:text-accent-deep transition-colors">
										{$secJump.title|escape}
									</a>
								{/if}
							{/foreach}
						</nav>
					{/if}
				</div>
				<div class="hidden rounded-xl border border-rule bg-paper-2/40 p-5 text-sm text-ink-3" data-editorial-issue-empty>
					{translate key="plugins.themes.editorial.issue.noMatchingPapers"}
				</div>
			{/if}

			{assign var="runningArticleNumber" value=0}
			{foreach name=sections from=$publishedSubmissions item=section}
				{if $section.articles}
					<div class="space-y-2" data-editorial-issue-section>
						{if $section.title}
							<div id="issueSec-{$smarty.foreach.sections.iteration}" class="editorial-scroll-target flex flex-wrap items-baseline justify-between gap-2 border-b-2 border-ink pb-2">
								<{$heading} class="min-w-0 font-serif text-2xl font-medium text-ink">
									{$section.title|escape}
								</{$heading}>
								<span class="shrink-0 font-mono text-xs text-ink-3">
									{translate key="plugins.themes.editorial.papersCount" count=$section.articles|@count total=$section.articles|@count}
								</span>
							</div>
						{/if}

						<div>
							{foreach from=$section.articles item=article}
								{assign var="runningArticleNumber" value=$runningArticleNumber+1}
								{include file="frontend/objects/article_summary.tpl" heading=$articleHeading articleIndex=$runningArticleNumber}
							{/foreach}
						</div>
					</div>
				{/if}
			{/foreach}
		</div>
	</div>
</div>
