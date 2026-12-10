{**
 * plugins/themes/editorial/templates/frontend/pages/about.tpl
 *
 * Editorial Tailwind v4 About the Journal page with sticky "On This Page" TOC.
 *}
{include file="frontend/components/header.tpl" pageTitle="about.aboutContext" isFullWidth=true}

<div class="page page_about bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-5">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="about.aboutContext"}

			<div class="flex flex-wrap items-end justify-between gap-4">
				<div class="space-y-3">
					<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
						{if $currentContext}
							{$currentContext->getLocalizedAcronym()|default:$currentContext->getLocalizedName()|escape}
						{else}
							{translate key="about.aboutContext"}
						{/if}
					</div>
					<h1>{translate key="about.aboutContext"}</h1>
				</div>

				{include file="frontend/components/editLink.tpl" page="management" op="settings" path="context" anchor="masthead" sectionTitleKey="about.aboutContext"}
			</div>

			{if $currentContext}
				<div class="flex flex-wrap gap-3 pt-1">
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="editorialMasthead"}" class="inline-flex items-center gap-2 bg-accent px-4 py-2.5 text-xs font-semibold uppercase tracking-wider text-paper hover:bg-accent-deep transition-colors">
						<span>{translate key="common.editorialMasthead"}</span>
						<span aria-hidden="true">&rarr;</span>
					</a>
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="submissions"}" class="inline-flex items-center gap-2 border border-ink px-4 py-2.5 text-xs font-semibold uppercase tracking-wider text-ink hover:bg-ink hover:text-paper transition-colors">
						<span>{translate key="about.submissions"}</span>
						<span aria-hidden="true">&rarr;</span>
					</a>
				</div>
			{/if}
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		<div class="grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[260px_minmax(0,1fr)] lg:gap-14 lg:items-start">

			{include file="frontend/components/editorial_anchor_aside.tpl"}

			<div class="min-w-0 editorial-prose rounded-2xl border border-rule bg-paper-2/35 p-3.5 sm:p-10" data-editorial-toc-source>
				{$currentContext->getLocalizedData('about')}
			</div>

		</div>
	</div>

</div>

{include file="frontend/components/footer.tpl"}
