{**
 * plugins/themes/editorial/templates/frontend/pages/privacy.tpl
 *
 * Editorial Tailwind v4 Privacy Statement page.
 *}
{include file="frontend/components/header.tpl" pageTitle="manager.setup.privacyStatement" isFullWidth=true}

<div class="page page_privacy bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="manager.setup.privacyStatement"}
			<div class="space-y-2">
				<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
					{translate key="plugins.themes.editorial.footerLegal"}
				</div>
				<h1>{translate key="manager.setup.privacyStatement"}</h1>
			</div>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		<div class="grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[260px_minmax(0,1fr)] lg:gap-14 lg:items-start">
			{include file="frontend/components/editorial_anchor_aside.tpl"}

			<div class="min-w-0 editorial-prose rounded-2xl border border-rule bg-paper-2/35 p-3.5 sm:p-10" data-editorial-toc-source>
				{$privacyStatement}
			</div>
		</div>
	</div>

</div>

{include file="frontend/components/footer.tpl"}
