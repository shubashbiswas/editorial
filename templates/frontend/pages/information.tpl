{**
 * plugins/themes/editorial/templates/frontend/pages/information.tpl
 *
 * Editorial Tailwind v4 Information page (For Authors / Readers / Librarians).
 * Preserves $contentOnly flag for modal/AJAX loading.
 *}
{if !$contentOnly}
	{include file="frontend/components/header.tpl" pageTitle=$pageTitle isFullWidth=true}
{/if}

<div class="page page_information bg-paper">
	{if !$contentOnly}
		<header class="editorial-page-hero">
			<div class="editorial-wrap space-y-4">
				{include file="frontend/components/breadcrumbs.tpl" currentTitleKey=$pageTitle}
				<div class="flex flex-wrap items-end justify-between gap-4">
					<div class="space-y-2">
						<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
							{translate key="manager.website.information"}
						</div>
						<h1>{translate key=$pageTitle}</h1>
					</div>
					{include file="frontend/components/editLink.tpl" page="management" op="settings" path="website" anchor="setup/information" sectionTitleKey="manager.website.information"}
				</div>
			</div>
		</header>
	{/if}

	<div class="{if !$contentOnly}editorial-wrap py-5 sm:py-10 lg:py-14{/if}">
		{if !$contentOnly}
			<div class="grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[260px_minmax(0,1fr)] lg:gap-14 lg:items-start">
				{include file="frontend/components/editorial_anchor_aside.tpl"}

				<div class="description min-w-0 editorial-prose rounded-2xl border border-rule bg-paper-2/35 p-3.5 sm:p-10" data-editorial-toc-source>
					{$content}
				</div>
			</div>
		{else}
			<div class="description editorial-prose rounded-2xl border border-rule bg-paper-2/35 p-3.5 sm:p-10">
				{$content}
			</div>
		{/if}
	</div>
</div>

{if !$contentOnly}
	{include file="frontend/components/footer.tpl"}
{/if}
