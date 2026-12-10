{**
 * plugins/themes/editorial/templates/frontend/components/announcements.tpl
 *
 * Responsive editorial card grid of announcements.
 *}
<ul class="cmp_announcements grid grid-cols-[minmax(0,1fr)] gap-4 sm:gap-6 sm:grid-cols-2 lg:grid-cols-3">
	{foreach from=$announcements item=announcement}
		<li class="flex">
			{include file="frontend/objects/announcement_summary.tpl"}
		</li>
	{/foreach}
</ul>
