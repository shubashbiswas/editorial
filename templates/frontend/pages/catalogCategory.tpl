{**
 * plugins/themes/editorial/templates/frontend/pages/catalogCategory.tpl
 *
 * Editorial Tailwind v4 Catalog Category page.
 *}
{include file="frontend/components/header.tpl" pageTitleTranslated=$category->getLocalizedTitle()|escape isFullWidth=true}

<div class="page page_catalog_category bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs_catalog.tpl" type="category" parent=$parentCategory currentTitle=$category->getLocalizedTitle()}
			<div class="flex flex-wrap items-end justify-between gap-4">
				<h1>{$category->getLocalizedTitle()|escape}</h1>
				<div class="article_count font-mono text-xs uppercase tracking-wider text-ink-3">
					{translate key="catalog.browseTitles" numTitles=$total}
				</div>
			</div>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14 space-y-6 sm:space-y-10">
		{assign var="image" value=$category->getImage()}
		{assign var="description" value=$category->getLocalizedDescription()|strip_unsafe_html}
		{if $image || $description}
			<div class="about_section grid grid-cols-[minmax(0,1fr)] gap-5 md:grid-cols-[auto_minmax(0,1fr)] items-start rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:gap-8 sm:p-8">
				{if $image}
					<div class="cover overflow-hidden rounded-xl border border-rule bg-paper max-w-[220px]">
						<img src="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="catalog" op="thumbnail" type="category" id=$category->getId()}" alt="{$category->getLocalizedTitle()|escape}" class="w-full h-auto object-cover" />
					</div>
				{/if}
				{if $description}
					<div class="description editorial-prose text-ink-2">
						{$description|strip_unsafe_html}
					</div>
				{/if}
			</div>
		{/if}

		{if $subcategories|@count}
			<nav class="subcategories space-y-3" role="navigation">
				<h2 class="font-mono text-xs font-semibold uppercase tracking-widest text-ink-3">
					{translate key="catalog.category.subcategories"}
				</h2>
				<ul class="flex flex-wrap gap-2">
					{foreach from=$subcategories item=subcategory}
						<li>
							<a href="{url op="category" path=$subcategory->getPath()}" class="inline-flex items-center rounded-full border border-rule bg-paper-2 px-4 py-2.5 text-sm font-medium text-ink hover:border-accent hover:text-accent-deep transition-colors">
								{$subcategory->getLocalizedTitle()|escape}
							</a>
						</li>
					{/foreach}
				</ul>
			</nav>
		{/if}

		<section class="space-y-4 sm:space-y-6">
			<h2 class="title border-b border-ink pb-3 font-serif text-2xl font-medium text-ink">
				{translate key="catalog.category.heading"}
			</h2>

			{if empty($publishedSubmissions)}
				<p class="text-sm text-ink-3">{translate key="catalog.category.noItems"}</p>
			{else}
				<ul class="cmp_article_list articles">
					{assign var="catArticleIdx" value=0}
					{foreach from=$publishedSubmissions item=article}
						{assign var="catArticleIdx" value=$catArticleIdx+1}
						<li>
							{include file="frontend/objects/article_summary.tpl" article=$article hideGalleys=true heading="h3" articleIndex=$catArticleIdx}
						</li>
					{/foreach}
				</ul>

				{if $prevPage > 1}
					{capture assign=prevUrl}{url router=PKP\core\PKPApplication::ROUTE_PAGE page="catalog" op="category" path=$category->getPath()|to_array:$prevPage}{/capture}
				{elseif $prevPage === 1}
					{capture assign=prevUrl}{url router=PKP\core\PKPApplication::ROUTE_PAGE page="catalog" op="category" path=$category->getPath()}{/capture}
				{/if}
				{if $nextPage}
					{capture assign=nextUrl}{url router=PKP\core\PKPApplication::ROUTE_PAGE page="catalog" op="category" path=$category->getPath()|to_array:$nextPage}{/capture}
				{/if}
				<div class="mt-6 sm:mt-8">
					{include
						file="frontend/components/pagination.tpl"
						prevUrl=$prevUrl
						nextUrl=$nextUrl
						showingStart=$showingStart
						showingEnd=$showingEnd
						total=$total
					}
				</div>
			{/if}
		</section>
	</div>

</div>

{include file="frontend/components/footer.tpl"}
