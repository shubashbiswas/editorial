{**
 * plugins/themes/editorial/templates/frontend/pages/article.tpl
 *
 * Editorial Tailwind v4 full-width article landing page with reading progress bar.
 *}
{assign var="editorialPageTitle" value=$publication|default:$article->getCurrentPublication()}
{include file="frontend/components/header.tpl" pageTitleTranslated=$editorialPageTitle->getLocalizedFullTitle(null, 'text') isFullWidth=true}

<div class="editorial-art-progress" aria-hidden="true">
	<div class="editorial-art-progress-bar" id="editorialArtBar"></div>
</div>

<div class="page page_article bg-paper">
	<div class="border-b border-rule bg-paper-2/60">
		<div class="editorial-wrap py-3.5">
			{if $section}
				{include file="frontend/components/breadcrumbs_article.tpl" currentTitle=$section->getLocalizedTitle()}
			{else}
				{include file="frontend/components/breadcrumbs_article.tpl" currentTitleKey="common.publication"}
			{/if}
		</div>
	</div>

	{include file="frontend/objects/article_details.tpl"}

	{capture assign="articlePageFooter"}{call_hook name="Templates::Article::Footer::PageFooter"}{/capture}
	{if $articlePageFooter|trim}
		<div class="editorial-wrap pb-8 sm:pb-14">
			<div class="border-t border-rule pt-6 sm:pt-10">
				{$articlePageFooter}
			</div>
		</div>
	{/if}
</div>

{include file="frontend/components/footer.tpl"}
