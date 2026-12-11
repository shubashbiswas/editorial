{**
 * plugins/themes/editorial/templates/frontend/objects/announcement_full.tpl
 *
 * Full editorial single announcement view.
 *}
<article class="obj_announcement_full w-full space-y-5 sm:space-y-8">
	<header class="space-y-3 sm:space-y-4 border-b border-rule pb-5 sm:pb-8">
		<div class="date font-mono text-xs uppercase tracking-[0.14em] text-accent-deep">
			{$announcement->datePosted->format($dateFormatShort)}
		</div>
		<h1 class="font-serif text-3xl font-normal leading-[1.08] tracking-tight text-ink sm:text-4xl lg:text-5xl">
			{$announcement->getLocalizedData('title')|escape}
		</h1>
	</header>

	{if $announcement->image}
		<div class="overflow-hidden rounded-2xl border border-rule bg-paper-2">
			<img
				class="obj_announcement_full_image w-full max-h-[480px] object-cover"
				src="{$announcement->imageUrl|escape}"
				alt="{$announcement->imageAltText|escape}"
			/>
		</div>
	{/if}

	<div class="description editorial-prose rounded-2xl border border-rule bg-paper-2/35 p-3.5 sm:p-10">
		{if $announcement->getLocalizedData('description')}
			{$announcement->getLocalizedData('description')|strip_unsafe_html}
		{else}
			{$announcement->getLocalizedData('descriptionShort')|strip_unsafe_html}
		{/if}
	</div>
</article>
