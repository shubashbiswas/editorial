{**
 * plugins/themes/editorial/templates/frontend/pages/indexSite.tpl
 *}
{include file="frontend/components/header.tpl" isFullWidth=true}

<div class="page_index_site">

	{* Publishing House Hero *}
	<section class="border-b border-rule bg-gradient-to-b from-paper-2/80 to-paper">
		<div class="editorial-wrap py-6 sm:py-12 lg:py-16">
			<div class="max-w-3xl space-y-5">
				<div class="inline-flex items-center gap-2 rounded-full bg-accent-soft px-3 py-1 font-mono text-xs font-medium text-accent-deep">
					<span class="h-1.5 w-1.5 rounded-full bg-accent"></span>
					<span>{translate key="context.contexts"}</span>
				</div>

				<h2 class="font-serif text-4xl font-medium leading-[1.1] tracking-tight text-ink sm:text-5xl">
					{$siteTitle|escape}
				</h2>

				{if $about}
					<div class="prose prose-base max-w-none text-ink-2">
						{$about}
					</div>
				{/if}
			</div>
		</div>
	</section>

	{if $highlights && $highlights->count()}
		<section class="editorial-wrap pt-6 sm:pt-10">
			{include file="frontend/components/highlights.tpl" highlights=$highlights}
		</section>
	{/if}

	{if $announcements|@count && $numAnnouncementsHomepage}
		<section class="editorial-wrap pt-6 sm:pt-10">
			{include file="frontend/objects/announcements_list.tpl" numAnnouncements=$numAnnouncementsHomepage}
		</section>
	{/if}

	{* Journals Grid *}
	<section class="editorial-wrap py-7 sm:py-14">
		<div class="mb-5 flex items-baseline justify-between border-b border-rule pb-3 sm:mb-8 sm:pb-4">
			<h2 class="font-serif text-3xl font-medium text-ink">
				{translate key="context.contexts"}
			</h2>
			<span class="font-mono text-xs text-ink-3">
				{$journals|@count}
			</span>
		</div>

		{if !$journals|@count}
			<p class="text-sm text-ink-2">{translate key="site.noJournals"}</p>
		{else}
			<div class="grid grid-cols-[minmax(0,1fr)] gap-4 sm:gap-6 md:grid-cols-2">
				{foreach from=$journals item=journal}
					{capture assign="url"}{url journal=$journal->getPath()}{/capture}
					{assign var="thumb" value=$journal->getLocalizedData('journalThumbnail')}
					{assign var="description" value=$journal->getLocalizedDescription()}

					<article class="flex flex-col justify-between gap-4 rounded-2xl border border-rule bg-paper-2/50 p-3.5 transition-colors hover:border-rule-2 hover:bg-paper-2 sm:flex-row sm:gap-5 sm:p-6">
						{if $thumb}
							<a href="{$url}" class="shrink-0 overflow-hidden rounded-xl border border-rule bg-paper sm:w-36 sm:h-48">
								<img src="{$journalFilesPath}{$journal->getId()}/{$thumb.uploadName|escape:"url"}"{if $thumb.altText} alt="{$thumb.altText|escape|default:''}"{/if} class="h-full w-full object-cover">
							</a>
						{/if}

						<div class="flex min-w-0 flex-1 flex-col justify-between gap-4">
							<div class="space-y-2">
								{if $journal->getLocalizedAcronym()}
									<div class="font-mono text-xs uppercase tracking-widest text-accent-deep">
										{$journal->getLocalizedAcronym()|escape}
									</div>
								{/if}
								<h3 class="font-serif text-2xl font-medium leading-snug text-ink">
									<a href="{$url}" rel="bookmark" class="hover:text-accent-deep transition-colors">
										{$journal->getLocalizedName()|escape}
									</a>
								</h3>
								{if $description}
									<div class="prose prose-sm max-w-none text-ink-2 line-clamp-4">
										{$description}
									</div>
								{/if}
							</div>

							<div class="flex flex-wrap items-center gap-3 pt-2">
								<a href="{$url}" class="inline-flex items-center gap-1.5 rounded-lg bg-accent px-4 py-2.5 text-xs font-semibold text-paper hover:bg-accent-deep transition-colors">
									{translate key="site.journalView"} &rarr;
								</a>
								<a href="{url journal=$journal->getPath() page="issue" op="current"}" class="inline-flex items-center rounded-lg border border-rule-2 bg-paper px-4 py-2.5 text-xs font-semibold text-ink hover:border-ink transition-colors">
									{translate key="site.journalCurrent"}
								</a>
							</div>
						</div>
					</article>
				{/foreach}
			</div>
		{/if}
	</section>

</div>

{include file="frontend/components/footer.tpl"}
