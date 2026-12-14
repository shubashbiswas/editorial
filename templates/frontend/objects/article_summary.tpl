{**
 * plugins/themes/editorial/templates/frontend/objects/article_summary.tpl
 *}
{assign var=publication value=$article->getCurrentPublication()}
{assign var=articlePath value=$publication->getData('urlPath')|default:$article->getId()}
{if !$heading}
	{assign var="heading" value="h2"}
{/if}

{if (!$section.hideAuthor && $publication->getData('hideAuthor') == APP\submission\Submission::AUTHOR_TOC_DEFAULT) || $publication->getData('hideAuthor') == APP\submission\Submission::AUTHOR_TOC_SHOW}
	{assign var="showAuthor" value=true}
{/if}

{if $journal}
	{capture assign="articleUrl"}{url router=PKP\core\PKPApplication::ROUTE_PAGE journal=$journal->getPath() page="article" op="view" path=$articlePath}{/capture}
{else}
	{capture assign="articleUrl"}{url router=PKP\core\PKPApplication::ROUTE_PAGE page="article" op="view" path=$articlePath}{/capture}
{/if}

<article class="group grid min-w-0 grid-cols-[minmax(0,1fr)] gap-3 border-b border-rule py-3.5 sm:py-5 transition-colors hover:bg-paper-2/60 sm:grid-cols-[3rem_minmax(0,1fr)_auto] sm:items-start sm:gap-5 sm:px-3" data-editorial-issue-article{if $section && $section.title} data-editorial-section="{$section.title|escape}"{/if}>
	{* Row number *}
	<div class="hidden font-mono text-xs font-medium tracking-wider text-ink-3 pt-1 sm:block">
		{if $articleIndex}
			{$articleIndex|string_format:"%02d"}
		{else}
			&bull;
		{/if}
	</div>

	<div class="min-w-0 space-y-1.5">
		{if $section && $section.title}
			<div class="font-mono text-[11px] uppercase tracking-widest text-accent-deep">
				{$section.title|escape}
			</div>
		{/if}

		<{$heading} class="font-serif text-lg font-medium leading-snug text-ink sm:text-xl">
			<a id="article-{$article->getId()}" href="{$articleUrl}" class="hover:text-accent-deep transition-colors">
				{if $currentContext}
					{$publication->getLocalizedTitle(null, 'html')|strip_unsafe_html}
					{assign var=localizedSubtitle value=$publication->getLocalizedSubtitle(null, 'html')|strip_unsafe_html}
					{if $localizedSubtitle}
						<span class="block font-sans text-sm font-normal text-ink-3 mt-0.5">{$localizedSubtitle}</span>
					{/if}
				{else}
					{$publication->getLocalizedFullTitle(null, 'html')|strip_unsafe_html}
					{if $journal}
						<span class="block font-sans text-sm font-normal text-ink-3 mt-0.5">{$journal->getLocalizedName()|escape}</span>
					{/if}
				{/if}
			</a>
		</{$heading}>

		{assign var=submissionPages value=$publication->getData('pages')}
		{assign var=submissionDatePublished value=$publication->getData('datePublished')}
		{assign var=summaryDoiObject value=$publication->getData('doiObject')}
		{assign var=summaryIsOa value=($currentContext && ($currentContext->getSetting('publishingMode') == APP\journal\Journal::PUBLISHING_MODE_OPEN || $publication->getData('accessStatus') == APP\submission\Submission::ARTICLE_ACCESS_OPEN))}
		{if $showAuthor || ($submissionDatePublished && $showDatePublished) || $summaryDoiObject || $summaryIsOa}
			<div class="flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-ink-2">
				{if $showAuthor}
					<span>{$publication->getAuthorString($authorUserGroups)|escape}</span>
				{/if}
				{if $showDatePublished && $submissionDatePublished}
					<span class="font-mono text-xs text-ink-3">{$submissionDatePublished|date_format:$dateFormatShort}</span>
				{/if}
				{if $summaryIsOa && $currentContext->getSetting('publishingMode') != APP\journal\Journal::PUBLISHING_MODE_OPEN}
					<span class="inline-flex items-center rounded-full bg-accent-soft px-2 py-0.5 font-mono text-[11px] uppercase tracking-wider text-accent-deep">
						{translate key="plugins.themes.editorial.openAccess"}
					</span>
				{/if}
				{if $summaryDoiObject}
					{assign var=summaryDoiUrl value=$summaryDoiObject->getData('resolvingUrl')}
					<a href="{$summaryDoiUrl|escape}" class="font-mono text-[11px] text-accent-deep hover:underline underline-offset-4 break-all">
						doi:{$summaryDoiObject->getData('doi')|escape}
					</a>
				{/if}
			</div>
		{/if}

		{if !$hideGalleys && $publication->getData('galleys')}
			<ul class="flex flex-wrap items-center gap-2 pt-1.5">
				{foreach from=$publication->getData('galleys') item=galley}
					{if $primaryGenreIds}
						{assign var="file" value=$galley->getFile()}
						{if !$galley->getData('urlRemote') && !($file && in_array($file->getGenreId(), $primaryGenreIds))}
							{continue}
						{/if}
					{/if}
					<li>
						{assign var="hasArticleAccess" value=$hasAccess}
						{if $currentContext && ($currentContext->getSetting('publishingMode') == APP\journal\Journal::PUBLISHING_MODE_OPEN || $publication->getData('accessStatus') == APP\submission\Submission::ARTICLE_ACCESS_OPEN)}
							{assign var="hasArticleAccess" value=1}
						{/if}
						{assign var="id" value="article-{$article->getId()}-galley-{$galley->getId()}"}
						{include file="frontend/objects/galley_link.tpl" parent=$article publication=$publication id=$id labelledBy="{$id} article-{$article->getId()}" hasAccess=$hasArticleAccess purchaseFee=$currentJournal->getData('purchaseArticleFee') purchaseCurrency=$currentJournal->getData('currency')}
					</li>
				{/foreach}
			</ul>
		{/if}

		{call_hook name="Templates::Issue::Issue::Article"}
	</div>

	{if $submissionPages}
		<div class="font-mono text-xs text-ink-3 sm:pt-1 sm:text-right whitespace-nowrap">
			pp. {$submissionPages|escape}
		</div>
	{/if}
</article>
