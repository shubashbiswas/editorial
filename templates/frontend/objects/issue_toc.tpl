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
		<div class="min-w-0 space-y-6 sm:space-y-10">
			{assign var="runningArticleNumber" value=0}
			{foreach name=sections from=$publishedSubmissions item=section}
				{if $section.articles}
					<div class="space-y-2">
						{if $section.title}
							<div class="flex flex-wrap items-baseline justify-between gap-2 border-b-2 border-ink pb-2">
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
