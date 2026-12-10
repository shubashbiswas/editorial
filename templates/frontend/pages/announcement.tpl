{**
 * plugins/themes/editorial/templates/frontend/pages/announcement.tpl
 *
 * Editorial Tailwind v4 single announcement page.
 *}
{include file="frontend/components/header.tpl" pageTitleTranslated=$announcement->getLocalizedData('title')|escape isFullWidth=true}

<div class="page page_announcement bg-paper">

	<div class="border-b border-rule bg-paper-2/60">
		<div class="editorial-wrap py-3.5">
			{include file="frontend/components/breadcrumbs_announcement.tpl" currentTitle=$announcement->getLocalizedData('title')|escape}
		</div>
	</div>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		{include file="frontend/objects/announcement_full.tpl"}
	</div>

</div>

{include file="frontend/components/footer.tpl"}
