{**
 * plugins/themes/editorial/templates/frontend/components/pagination.tpl
 *
 * Editorial pagination bar.
 *}
{if $prevUrl || $nextUrl}
	<nav class="cmp_pagination flex flex-wrap items-center justify-between gap-3 border-t border-rule pt-4 sm:gap-4 sm:pt-6" aria-label="{translate|escape key="common.pagination.label"}">
		<div>
			{if $prevUrl}
				<a class="prev inline-flex min-h-11 items-center gap-2 rounded-lg border border-rule-2 bg-paper px-4 py-2.5 font-mono text-xs font-medium uppercase tracking-wider text-ink hover:border-accent hover:text-accent-deep transition-colors" href="{$prevUrl}">
					<span aria-hidden="true">&larr;</span>
					<span>{translate key="help.previous"}</span>
				</a>
			{/if}
		</div>

		<span class="current font-mono text-xs text-ink-3">
			{translate key="common.pagination" start=$showingStart end=$showingEnd total=$total}
		</span>

		<div>
			{if $nextUrl}
				<a class="next inline-flex min-h-11 items-center gap-2 rounded-lg border border-rule-2 bg-paper px-4 py-2.5 font-mono text-xs font-medium uppercase tracking-wider text-ink hover:border-accent hover:text-accent-deep transition-colors" href="{$nextUrl}">
					<span>{translate key="help.next"}</span>
					<span aria-hidden="true">&rarr;</span>
				</a>
			{/if}
		</div>
	</nav>
{/if}
