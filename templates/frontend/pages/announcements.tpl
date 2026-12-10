{**
 * plugins/themes/editorial/templates/frontend/pages/announcements.tpl
 *
 * Editorial Tailwind v4 Announcements list page.
 *}
{include file="frontend/components/header.tpl" pageTitle="announcement.announcements" isFullWidth=true}

<div class="page page_announcements bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="announcement.announcements"}

			<div class="flex flex-wrap items-end justify-between gap-4">
				<div class="space-y-3">
					<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
						{if $currentContext}
							{$currentContext->getLocalizedAcronym()|default:$currentContext->getLocalizedName()|escape}
						{else}
							{translate key="announcement.announcements"}
						{/if}
					</div>
					<h1>{translate key="announcement.announcements"}</h1>
				</div>

				{include file="frontend/components/editLink.tpl" page="management" op="settings" path="announcements" anchor="announcements" sectionTitleKey="announcement.announcements"}
			</div>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14 space-y-6 sm:space-y-10">
		{if $announcementsIntroduction}
			<div class="editorial-prose w-full rounded-2xl border border-rule bg-paper-2/35 p-3.5 sm:p-8">
				{$announcementsIntroduction}
			</div>
		{/if}

		{if empty($announcements)}
			<p class="font-serif text-xl italic text-ink-3">
				{translate key="announcement.noneExist"}
			</p>
		{else}
			{include file="frontend/components/announcements.tpl"}
		{/if}
	</div>

</div>

{include file="frontend/components/footer.tpl"}
