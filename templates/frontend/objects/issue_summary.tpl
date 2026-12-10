{**
 * plugins/themes/editorial/templates/frontend/objects/issue_summary.tpl
 *
 * Editorial issue summary card (supports both grid & list archive layouts).
 *}
{if $issue->getShowTitle()}
	{assign var=issueTitle value=$issue->getLocalizedTitle()}
{/if}
{assign var=issueSeries value=$issue->getIssueSeries()}
{assign var=issueCover value=$issue->getLocalizedCoverImageUrl()}
{capture assign=issueViewUrl}{url router=PKP\core\PKPApplication::ROUTE_PAGE page="issue" op="view" path=$issue->getBestIssueId()}{/capture}

<article class="obj_issue_summary group flex w-full flex-col justify-between rounded-2xl border border-rule bg-paper-2/50 p-3.5 sm:p-5 transition-all hover:border-rule-2 hover:bg-paper-2">
	<div class="space-y-4">
		{if $issueCover}
			<a class="cover block overflow-hidden rounded-xl border border-rule bg-paper aspect-[3/4]" href="{$issueViewUrl}">
				<img src="{$issueCover|escape}" alt="{$issue->getLocalizedCoverImageAltText()|escape|default:$issue->getIssueIdentification()|escape}" class="h-full w-full object-cover object-top transition-transform duration-300 group-hover:scale-[1.02]">
			</a>
		{else}
			<a class="cover flex aspect-[3/4] flex-col justify-between rounded-xl border border-rule bg-accent-dark p-4 sm:p-5 text-paper transition-colors group-hover:bg-accent-deep" href="{$issueViewUrl}">
				<span class="font-mono text-[11px] uppercase tracking-widest text-paper/70">
					{if $currentContext}
						{$currentContext->getLocalizedAcronym()|default:$currentContext->getLocalizedName()|escape}
					{else}
						{translate key="issue.issue"}
					{/if}
				</span>
				<div class="space-y-1.5">
					<div class="font-serif text-xl font-medium leading-snug text-paper">
						{$issue->getIssueIdentification()|escape}
					</div>
					{if $issue->getDatePublished()}
						<div class="font-mono text-xs text-paper/70">
							{$issue->getDatePublished()|date_format:$dateFormatShort}
						</div>
					{/if}
				</div>
			</a>
		{/if}

		<div class="min-w-0 flex-1 space-y-1.5">
			<div class="flex flex-wrap items-center justify-between gap-2 font-mono text-[11px] uppercase tracking-wider text-accent-deep">
				<span>
					{if $issueSeries}
						{$issueSeries|escape}
					{else}
						{translate key="issue.issue"}
					{/if}
				</span>
				{if $issue->getDatePublished()}
					<span class="text-ink-3">{$issue->getDatePublished()|date_format:$dateFormatShort}</span>
				{/if}
			</div>

			<h2 class="font-serif text-xl font-medium leading-snug text-ink">
				<a class="title hover:text-accent-deep transition-colors" href="{$issueViewUrl}">
					{if $issueTitle}
						{$issueTitle|escape}
					{else}
						{$issueSeries|escape}
					{/if}
				</a>
			</h2>

			{if $issue->hasDescription()}
				<div class="description prose prose-sm max-w-none text-ink-2 line-clamp-3">
					{$issue->getLocalizedDescription()|strip_unsafe_html}
				</div>
			{/if}
		</div>
	</div>

	<div class="mt-5 shrink-0 border-t border-rule pt-3.5">
		<a href="{$issueViewUrl}" class="inline-flex items-center gap-1.5 font-mono text-xs font-medium uppercase tracking-wider text-accent-deep hover:underline underline-offset-4">
			<span>{translate key="plugins.themes.editorial.viewIssue"}</span>
			<span aria-hidden="true">&rarr;</span>
		</a>
	</div>
</article>
