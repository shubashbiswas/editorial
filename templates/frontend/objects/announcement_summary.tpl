{**
 * plugins/themes/editorial/templates/frontend/objects/announcement_summary.tpl
 *
 * Editorial announcement summary card.
 *}
{if !$heading}
	{assign var="heading" value="h2"}
{/if}

<article class="obj_announcement_summary{if $announcement->image} obj_announcement_summary_has_image{/if} group flex w-full flex-col justify-between overflow-hidden rounded-2xl border border-rule bg-paper-2/50 transition-colors hover:border-rule-2 hover:bg-paper-2">
	<div>
		{if $announcement->image}
			<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="announcement" op="view" path=$announcement->id}" class="block aspect-[16/9] overflow-hidden border-b border-rule bg-paper">
				<img
					class="obj_announcement_summary_image h-full w-full object-cover transition-transform duration-300 group-hover:scale-[1.02]"
					src="{$announcement->imageUrl|escape}"
					alt="{$announcement->imageAltText|escape}"
				/>
			</a>
		{/if}

		<div class="obj_announcement_summary_details p-3.5 sm:p-6 space-y-2.5 sm:space-y-3">
			<div class="date font-mono text-[11px] uppercase tracking-[0.12em] text-accent-deep">
				{$announcement->datePosted->format($dateFormatShort)}
			</div>

			<{$heading} class="font-serif text-xl font-medium leading-snug text-ink">
				<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="announcement" op="view" path=$announcement->id}" class="hover:text-accent-deep transition-colors">
					{$announcement->getLocalizedData('title')|escape}
				</a>
			</{$heading}>

			{if $announcement->getLocalizedData('descriptionShort')}
				<div class="summary editorial-prose text-sm text-ink-2">
					{$announcement->getLocalizedData('descriptionShort')|strip_unsafe_html}
				</div>
			{/if}
		</div>
	</div>

	<div class="border-t border-rule px-3.5 py-2 sm:px-6 sm:py-3">
		<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="announcement" op="view" path=$announcement->id}" class="read_more inline-flex items-center gap-1.5 py-1.5 font-mono text-xs font-medium uppercase tracking-wider text-accent-deep hover:underline underline-offset-4">
			<span aria-hidden="true" role="presentation">{translate key="common.readMore"} &rarr;</span>
			<span class="pkp_screen_reader">{translate key="common.readMoreWithTitle" title=$announcement->getLocalizedData('title')|escape}</span>
		</a>
	</div>
</article>
