{**
 * plugins/themes/editorial/templates/frontend/pages/navigationMenuItemViewContent.tpl
 *
 * Editorial Tailwind v4 Navigation Menu Item custom content page.
 *}
{include file="frontend/components/header.tpl" pageTitleTranslated=$title isFullWidth=true}

<div class="page page_nav_content bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitle=$title}
			<h1 class="page_title">{$title|escape}</h1>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		<div class="grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[260px_minmax(0,1fr)] lg:gap-14 lg:items-start">
			{include file="frontend/components/editorial_anchor_aside.tpl"}

			<div class="min-w-0 editorial-prose rounded-2xl border border-rule bg-paper-2/35 p-3.5 sm:p-10" data-editorial-toc-source>
				{$content}
			</div>
		</div>
	</div>

</div>

{include file="frontend/components/footer.tpl"}
