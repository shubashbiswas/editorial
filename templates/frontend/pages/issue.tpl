{**
 * plugins/themes/editorial/templates/frontend/pages/issue.tpl
 *
 * Editorial Tailwind v4 single issue / current issue landing page.
 *}
{if $issue}
	{include file="frontend/components/header.tpl" pageTitleTranslated=$issueIdentification isFullWidth=true}
{else}
	{include file="frontend/components/header.tpl" pageTitle="current.noCurrentIssue" isFullWidth=true}
{/if}

<div class="page page_issue bg-paper">

	{if !$issue}
		<div class="border-b border-rule bg-paper-2/60">
			<div class="editorial-wrap py-4">
				{include file="frontend/components/breadcrumbs_issue.tpl" currentTitleKey="current.noCurrentIssue"}
			</div>
		</div>
		<div class="editorial-wrap py-6 sm:py-12 space-y-4 sm:space-y-6">
			<h1 class="font-serif text-3xl font-medium tracking-tight text-ink sm:text-4xl">
				{translate key="current.noCurrentIssue"}
			</h1>
			{include file="frontend/components/notification.tpl" type="warning" messageKey="current.noCurrentIssueDesc"}
		</div>
	{else}
		<header class="border-b border-rule bg-gradient-to-b from-paper-2/70 to-paper">
			<div class="editorial-wrap py-5 sm:py-8 lg:py-10 space-y-3 sm:space-y-4">
				{include file="frontend/components/breadcrumbs_issue.tpl" currentTitle=$issueIdentification}

				<div class="flex flex-wrap items-end justify-between gap-4">
					<div class="space-y-2">
						<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
							{if $requestedOp === 'current'}
								{translate key="journal.currentIssue"}
							{else}
								{translate key="issue.issue"}
							{/if}
						</div>
						<h1 class="font-serif text-3xl font-medium leading-[1.12] tracking-tight text-ink sm:text-4xl lg:text-5xl">
							{$issueIdentification|escape}
						</h1>
					</div>

					<div class="flex flex-wrap items-center gap-3">
						{if $issue->getDatePublished()}
							<span class="rounded-full border border-rule bg-paper px-3.5 py-1.5 font-mono text-xs text-ink-2">
								{translate key="submissions.published"}: {$issue->getDatePublished()|date_format:$dateFormatShort}
							</span>
						{/if}
						<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="issue" op="archive"}" class="font-mono text-xs font-medium uppercase tracking-wider text-accent-deep hover:underline underline-offset-4">
							{translate key="journal.viewAllIssues"} &rarr;
						</a>
					</div>
				</div>
			</div>
		</header>

		<div class="editorial-wrap py-5 sm:py-10 lg:py-12">
			{include file="frontend/objects/issue_toc.tpl"}
		</div>
	{/if}

</div>

{include file="frontend/components/footer.tpl"}
