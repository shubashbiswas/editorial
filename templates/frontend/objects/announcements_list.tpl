{**
 * plugins/themes/editorial/templates/frontend/objects/announcements_list.tpl
 *
 * Homepage / embedded editorial announcements section.
 *}
{if $numAnnouncements && $announcements|@count}
	<section class="cmp_announcements highlight_first space-y-4 sm:space-y-6">
		<a id="homepageAnnouncements"></a>

		<div class="flex flex-wrap items-end justify-between gap-4 border-b border-ink pb-4">
			<div>
				<div class="font-mono text-[11px] font-medium uppercase tracking-[0.14em] text-accent-deep">
					{translate key="plugins.themes.editorial.nowPublishing"}
				</div>
				<h2 class="mt-1 font-serif text-2xl font-medium text-ink sm:text-3xl">
					{translate key="announcement.announcements"}
				</h2>
			</div>
			<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="announcement"}" class="border-b border-ink pb-0.5 text-sm font-medium text-ink hover:border-accent-deep hover:text-accent-deep transition-colors">
				{translate key="common.view"} &rarr;
			</a>
		</div>

		<div class="grid grid-cols-[minmax(0,1fr)] gap-4 sm:gap-6 lg:grid-cols-3">
			{foreach name=announcements from=$announcements item=announcement}
				{if $smarty.foreach.announcements.iteration > $numAnnouncements}
					{break}
				{/if}
				<div class="{if $smarty.foreach.announcements.iteration == 1 && $numAnnouncements > 1}lg:col-span-2{/if} flex">
					{include file="frontend/objects/announcement_summary.tpl" heading="h3"}
				</div>
			{/foreach}
		</div>
	</section>
{/if}
