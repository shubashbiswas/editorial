{**
 * plugins/themes/editorial/templates/frontend/pages/message.tpl
 *
 * Editorial Tailwind v4 generic message page.
 *}
{include file="frontend/components/header.tpl" isFullWidth=true hideSidebar=true}

<div class="page page_message bg-paper">
	<div class="editorial-wrap py-6 sm:py-14 lg:py-20">
		<div class="mx-auto max-w-2xl rounded-2xl border border-rule border-l-4 border-l-accent bg-paper-2/50 p-3.5 sm:p-10 space-y-4 sm:space-y-6">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey=$pageTitle}
			<h1 class="font-serif text-3xl font-normal tracking-tight text-ink sm:text-4xl">
				{translate key=$pageTitle}
			</h1>
			<div class="description editorial-prose text-ink-2">
				{if $messageTranslated}
					{$messageTranslated}
				{else}
					{translate key=$message}
				{/if}
			</div>
			{if $backLink}
				<div class="cmp_back_link pt-2">
					<a href="{$backLink}" class="inline-flex items-center gap-2 border border-ink px-4 py-2.5 text-sm font-medium text-ink hover:bg-ink hover:text-paper transition-colors">
						<span>{translate key=$backLinkLabel}</span>
						<span aria-hidden="true">&rarr;</span>
					</a>
				</div>
			{/if}
		</div>
	</div>
</div>

{include file="frontend/components/footer.tpl"}
