{**
 * plugins/themes/editorial/templates/frontend/components/editorial_anchor_aside.tpl
 *
 * Reusable sticky left "On This Page" auto-TOC rail (collapses cleanly via JS when 0 headings exist).
 *}
<aside class="editorial-anchor-aside">
	<nav class="editorial-anchor-nav" aria-label="{translate|escape key="plugins.themes.editorial.onThisPage"}">
		<div class="hidden pb-2 font-mono text-[11px] font-semibold uppercase tracking-[0.14em] text-ink-3 lg:block">
			{translate key="plugins.themes.editorial.onThisPage"}
		</div>
		<div data-editorial-auto-toc class="contents lg:grid lg:gap-1"></div>
	</nav>
</aside>
