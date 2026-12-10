{**
 * plugins/themes/editorial/templates/frontend/pages/editorialMastheadDisabled.tpl
 *
 * Editorial Tailwind v4 fallback Masthead page when masthead management is disabled.
 *}
{include file="frontend/components/header.tpl" pageTitle="common.editorialMasthead" isFullWidth=true}

<div class="page page_masthead bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="common.editorialMasthead"}

			<div class="flex flex-wrap items-end justify-between gap-4">
				<div class="space-y-2">
					<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
						{if $currentContext}
							{$currentContext->getLocalizedAcronym()|default:$currentContext->getLocalizedName()|escape}
						{else}
							{translate key="common.editorialMasthead"}
						{/if}
					</div>
					<h1>{translate key="common.editorialMasthead"}</h1>
				</div>

				{include file="frontend/components/editLink.tpl" page="management" op="settings" path="context" anchor="masthead" sectionTitleKey="common.editorialMasthead"}
			</div>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		{assign var="editorialHistoryHtml" value=$currentContext->getLocalizedData('editorialHistory')|default:""}
		{if $editorialHistoryHtml && $editorialHistoryHtml|trim}
			<div class="grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[260px_minmax(0,1fr)] lg:gap-14 lg:items-start">
				{include file="frontend/components/editorial_anchor_aside.tpl"}

				<div class="min-w-0 editorial-prose rounded-2xl border border-rule bg-paper-2/35 p-3.5 sm:p-10" data-editorial-toc-source>
					{$editorialHistoryHtml}
				</div>
			</div>
		{else}
			<div class="max-w-2xl rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:p-8 space-y-4">
				<p class="font-serif text-lg text-ink-2">
					{translate key="plugins.themes.editorial.forReviewersDesc"}
				</p>
				<div class="flex flex-wrap gap-3">
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about"}" class="inline-flex items-center gap-2 border border-ink px-4 py-2.5 text-xs font-medium uppercase tracking-wider text-ink hover:bg-ink hover:text-paper transition-colors">
						{translate key="about.aboutContext"} &rarr;
					</a>
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="contact"}" class="inline-flex items-center gap-2 bg-ink px-4 py-2.5 text-xs font-medium uppercase tracking-wider text-paper hover:bg-accent-deep transition-colors">
						{translate key="about.contact"} &rarr;
					</a>
				</div>
			</div>
		{/if}
	</div>

</div>

{include file="frontend/components/footer.tpl"}
