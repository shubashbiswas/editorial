{**
 * plugins/themes/editorial/templates/frontend/pages/orcidAbout.tpl
 *
 * Editorial Tailwind v4 ORCID About page.
 *}
{include file="frontend/components/header.tpl" pageTitle="orcid.about.title" isFullWidth=true}

<div class="page page_message bg-paper">
	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="orcid.about.title"}
			<div class="space-y-2">
				<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
					ORCID iD
				</div>
				<h1>{translate key="orcid.about.title"}</h1>
			</div>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		<div class="grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[260px_minmax(0,1fr)] lg:gap-14 lg:items-start">
			{include file="frontend/components/editorial_anchor_aside.tpl"}

			<div class="min-w-0 editorial-prose rounded-2xl border border-rule bg-paper-2/35 p-3.5 sm:p-10 space-y-4 sm:space-y-6" data-editorial-toc-source>
				<div class="description">
					{translate key="orcid.about.orcidExplanation"}
				</div>
				<h2>{translate key="orcid.about.howAndWhy.title"}</h2>
				<div class="description">
					{if $isMemberApi}
						{translate key="orcid.about.howAndWhyMemberAPI"}
					{else}
						{translate key="orcid.about.howAndWhyPublicAPI"}
					{/if}
				</div>
				<h2>{translate key="orcid.about.display.title"}</h2>
				<div class="description">
					{translate key="orcid.about.display"}
				</div>
			</div>
		</div>
	</div>
</div>

{include file="frontend/components/footer.tpl"}
