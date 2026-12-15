{**
 * plugins/themes/editorial/templates/frontend/objects/article_details.tpl
 *
 * Editorial 3-column article landing layout:
 * - Full-width article hero & metadata bar
 * - Preserves exact `<ul class="authors">` markup for CreditPlugin & PflPlugin output filters
 * - Left sticky "In This Article" TOC (xl+)
 * - Center prose body (Abstract, Keywords, Main hook, Usage stats, Bios, References)
 * - Right sticky action & metadata rail (Galleys, Cite/Share actions, Metadata, Data availability, Plugins, License)
 *}
{if !$heading}
	{assign var="heading" value="h3"}
{/if}

{assign var=doiObject value=$publication->getData('doiObject')|default:$article->getCurrentPublication()->getData('doiObject')}
{assign var=keywords value=$publication->getLocalizedData('keywords')}
{assign var=datePublished value=$publication->getData('datePublished')}
{assign var=isArticleOpenAccess value=($currentContext && ($currentContext->getData('publishingMode') == APP\journal\Journal::PUBLISHING_MODE_OPEN || $publication->getData('accessStatus') == APP\submission\Submission::ARTICLE_ACCESS_OPEN))}

<article class="obj_article_details">

	{* Preview or outdated version notices *}
	{if $publication->getData('status') !== PKP\submission\PKPSubmission::STATUS_PUBLISHED}
		<div class="editorial-wrap pt-4 sm:pt-6">
			<div class="cmp_notification notice">
				{capture assign="submissionUrl"}{url page="dashboard" op="editorial" workflowSubmissionId=$article->getId()}{/capture}
				{translate key="submission.viewingPreview" url=$submissionUrl}
			</div>
		</div>
	{elseif $currentPublication->getId() !== $publication->getId()}
		<div class="editorial-wrap pt-4 sm:pt-6">
			<div class="cmp_notification notice">
				{capture assign="latestVersionUrl"}{url page="article" op="view" path=$article->getBestId()}{/capture}
				{translate key="submission.outdatedVersion"
					datePublished=$publication->getData('datePublished')|date_format:$dateFormatShort
					urlRecentVersion=$latestVersionUrl|escape
				}
			</div>
		</div>
	{/if}

	{* Article Masthead Hero *}
	<header class="border-b border-rule bg-gradient-to-b from-paper-2/60 to-paper py-5 sm:py-10 lg:py-12">
		<div class="editorial-wrap space-y-4 sm:space-y-5">
			<div class="flex flex-wrap items-center gap-2.5">
				{if $section}
					<span class="inline-flex items-center rounded-full bg-accent-soft px-3 py-1 font-mono text-[11px] font-medium uppercase tracking-wider text-accent-deep">
						{$section->getLocalizedTitle()|escape}
					</span>
				{/if}
				{if $editorialArticleMeta && $editorialArticleMeta.type}
					<span class="inline-flex items-center rounded-full border border-rule bg-paper px-3 py-1 font-mono text-[11px] uppercase tracking-wider text-ink-2">
						{$editorialArticleMeta.type|escape}
					</span>
				{/if}
				{if $isArticleOpenAccess}
					<span class="inline-flex items-center gap-1.5 rounded-full border border-rule bg-paper px-3 py-1 font-mono text-[11px] uppercase tracking-wider text-accent-deep">
						<span class="h-1.5 w-1.5 rounded-full bg-accent" aria-hidden="true"></span>
						{translate key="plugins.themes.editorial.openAccess"}
					</span>
				{/if}
				{if $issue}
					<a href="{url page="issue" op="view" path=$issue->getBestIssueId()}" class="inline-flex items-center rounded-full border border-rule bg-paper px-3 py-1 font-mono text-[11px] text-ink-2 hover:border-accent hover:text-accent-deep transition-colors">
						{$issue->getIssueIdentification()|escape}
					</a>
				{/if}
				{if count($article->getPublishedPublications()) > 1}
					<span class="inline-flex items-center rounded-full border border-rule-2 bg-paper px-3 py-1 font-mono text-[11px] font-medium text-ink">
						v{$publication->getData('version')|escape} &middot; {translate key="submission.versions"}
					</span>
				{/if}
			</div>

			<h1 class="page_title font-serif text-[1.625rem] font-normal leading-[1.12] tracking-tight text-ink sm:text-4xl sm:leading-[1.08] lg:text-5xl">
				{$publication->getLocalizedTitle(null, 'html')|strip_unsafe_html}
			</h1>

			{if $publication->getLocalizedData('subtitle')}
				<h2 class="subtitle font-serif text-xl font-normal leading-snug text-ink-2 sm:text-2xl">
					{$publication->getLocalizedSubTitle(null, 'html')|strip_unsafe_html}
				</h2>
			{/if}

			{if $publication->getData('authors')}
				<section class="item authors pt-2">
					<h2 class="pkp_screen_reader">{translate key="article.authors"}</h2>
					{* Exact `<ul class="authors">` required by CreditPlugin and PflPlugin output filters *}
					<ul class="authors">
						{foreach from=$publication->getData('authors') item=author}
							{assign var="authorId" value=$author->getId()}
							{assign var="aMeta" value=$editorialAuthorMeta[$authorId]|default:[]}
							<li>
								<div class="flex flex-wrap items-center gap-2">
									<span class="name font-semibold text-ink">
										{$author->getFullName()|escape}
									</span>
									{if $aMeta.isCorresponding}
										<span class="rounded-full bg-accent-soft px-2.5 py-0.5 font-mono text-[11px] font-medium uppercase tracking-wider text-accent-deep">
											{translate key="plugins.themes.editorial.article.corresponding"}
										</span>
									{/if}
									{assign var=authorUserGroup value=$userGroupsById[$author->getData('userGroupId')]}
									{if $authorUserGroup && $authorUserGroup->showTitle}
										<span class="userGroup rounded bg-paper px-1.5 py-0.5 font-mono text-[11px] text-ink-3 border border-rule">
											{$authorUserGroup->getLocalizedData('name')|escape}
										</span>
									{/if}
									{if $author->getData('orcid')}
										<span class="orcid inline-flex max-w-full flex-wrap items-center gap-1.5 font-mono text-xs text-accent-deep">
											{if $author->hasVerifiedOrcid()}
												{$orcidIcon}
											{else}
												{$orcidUnauthenticatedIcon}
											{/if}
											<a href="{$author->getData('orcid')|escape}" target="_blank" rel="noopener" class="break-all hover:underline">
												{$author->getOrcidDisplayValue()|escape}
											</a>
										</span>
									{/if}
									{if $aMeta.url}
										<a href="{$aMeta.url|escape}" target="_blank" rel="noopener" class="inline-flex min-h-9 items-center px-1.5 font-mono text-[11px] uppercase tracking-wider text-ink-3 hover:text-accent-deep hover:underline" aria-label="{$author->getFullName()|escape}">
											Web &nearr;
										</a>
									{/if}
								</div>
								{if count($author->getAffiliations()) > 0 || $aMeta.countryName}
									<span class="affiliation mt-1 block text-xs text-ink-3">
										{assign var="renderedAffiliation" value=false}
										{foreach from=$author->getAffiliations() item="affiliation"}
											{if $affiliation->getLocalizedName() || $affiliation->getRor()}
												{if $renderedAffiliation}{translate key="common.commaListSeparator"}{/if}
												{if $affiliation->getLocalizedName()}<span>{$affiliation->getLocalizedName()|escape}</span>{/if}
												{if $affiliation->getRor()}<a href="{$affiliation->getRor()|escape}" target="_blank" rel="noopener" class="inline-block align-middle ml-0.5">{$rorIdIcon}</a>{/if}
												{assign var="renderedAffiliation" value=true}
											{/if}
										{/foreach}
										{if $aMeta.countryName}
											{if $renderedAffiliation} &middot; {/if}<span>{$aMeta.countryName|escape}</span>
										{/if}
									</span>
								{/if}
							</li>
						{/foreach}
					</ul>
				</section>
			{/if}
		</div>
	</header>

	{* Horizontal Article Metadata Bar *}
	<div class="border-b border-rule bg-paper">
		<div class="editorial-wrap">
			<div class="editorial-art-meta-bar border-x border-rule">
				{if $editorialShowArticleTimeline && $editorialArticleTimeline && $editorialArticleTimeline.submitted}
					<div>
						<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.article.received"}</div>
						<div class="mt-1 font-mono text-xs font-medium text-ink">{$editorialArticleTimeline.submitted|date_format:$dateFormatShort}</div>
					</div>
				{/if}
				{if $editorialShowArticleTimeline && $editorialArticleTimeline && $editorialArticleTimeline.accepted}
					<div>
						<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.article.accepted"}</div>
						<div class="mt-1 font-mono text-xs font-medium text-ink">{$editorialArticleTimeline.accepted|date_format:$dateFormatShort}</div>
					</div>
				{/if}
				{if $datePublished}
					<div>
						<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="submissions.published"}</div>
						<div class="mt-1 font-mono text-xs font-medium text-ink">{$datePublished|date_format:$dateFormatShort}</div>
					</div>
				{/if}
				{if $issue}
					<div>
						<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="issue.issue"}</div>
						<div class="mt-1 font-mono text-xs font-medium text-ink">
							<a href="{url page="issue" op="view" path=$issue->getBestIssueId()}" class="text-accent-deep hover:underline">{$issue->getIssueIdentification()|escape}</a>
						</div>
					</div>
				{/if}
				{if $publication->getData('pages')}
					<div>
						<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="editor.issues.pages"}</div>
						<div class="mt-1 font-mono text-xs font-medium text-ink">{$publication->getData('pages')|escape}</div>
					</div>
				{/if}
				{if $doiObject}
					{assign var="doiUrl" value=$doiObject->getData('resolvingUrl')|escape}
					<div>
						<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="doi.readerDisplayName"}</div>
						<div class="mt-1 font-mono text-xs font-medium text-accent-deep break-all">
							<a href="{$doiUrl}" class="hover:underline">{$doiUrl}</a>
						</div>
					</div>
				{/if}
				{if $publication->getData('licenseUrl')}
					<div>
						<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="submission.license"}</div>
						<div class="mt-1 font-mono text-xs font-medium text-ink">
							<a href="{$publication->getData('licenseUrl')|escape}" target="_blank" rel="noopener" class="text-accent-deep hover:underline">
								{translate key="submission.license"} &nearr;
							</a>
						</div>
					</div>
				{/if}
			</div>
		</div>
	</div>

	{* Mobile Quick Actions Strip (immediate PDF/Galley download & jump to Cite/Export above full-text scroll) *}
	<div class="border-b border-rule bg-paper-2/50 py-3 lg:hidden">
		<div class="editorial-wrap flex flex-wrap items-center gap-2">
			{if $primaryGalleys}
				{foreach from=$primaryGalleys item=galley}
					{include file="frontend/objects/galley_link.tpl" parent=$article publication=$publication galley=$galley purchaseFee=$currentJournal->getData('purchaseArticleFee') purchaseCurrency=$currentJournal->getData('currency')}
				{/foreach}
			{/if}
			<a href="#articleActionsCard" class="inline-flex min-h-11 items-center gap-1.5 rounded-full border border-rule-2 bg-paper px-4 py-2 font-mono text-xs font-medium text-ink hover:border-ink transition-colors">
				<span>{translate key="plugins.themes.editorial.citeArticle"} / {translate key="plugins.themes.editorial.shareArticle"}</span>
				<span aria-hidden="true">&darr;</span>
			</a>
		</div>
	</div>

	{* 3-Column Body: Sticky TOC (xl+) | Main Article Content | Sticky Action & Metadata Rail *}
	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		<div class="editorial-art-body">

			{* Left Sticky "In This Article" TOC (horizontal sticky chips < xl, left sticky rail xl+) *}
			<aside class="editorial-art-toc-aside editorial-anchor-aside">
				<nav class="editorial-anchor-nav" aria-label="{translate|escape key="plugins.themes.editorial.inThisArticle"}">
					<div class="hidden pb-2 font-mono text-[11px] font-semibold uppercase tracking-[0.14em] text-ink-3 xl:block">
						{translate key="plugins.themes.editorial.inThisArticle"}
					</div>
					<ul id="editorialTocList" class="contents xl:block xl:space-y-1"></ul>
				</nav>
			</aside>

			{* Main Entry Column *}
			<div class="main_entry min-w-0 space-y-6 sm:space-y-10" id="editorialArtContent">

				{* Abstract *}
				{if $publication->getLocalizedData('abstract')}
					<section class="item abstract space-y-4">
						<div class="flex flex-wrap items-center justify-between gap-2 border-b border-rule pb-2.5">
							<h2 class="editorial-toc-heading label font-serif text-2xl font-medium text-ink">
								{translate key="article.abstract"}
							</h2>
							<div class="flex items-center gap-2.5">
								{if $editorialArticleMeta && $editorialArticleMeta.abstractWordCount > 0}
									<span class="font-mono text-xs text-ink-3">
										{translate key="plugins.themes.editorial.article.wordsCount" count=$editorialArticleMeta.abstractWordCount total=$editorialArticleMeta.abstractWordCount}
									</span>
								{/if}
								<button
									type="button"
									data-editorial-copy-target="#editorialAbstractBody"
									data-copy-label="{translate|escape key="plugins.themes.editorial.article.copyAbstract"}"
									data-copied-label="{translate|escape key="plugins.themes.editorial.copied"}"
									class="inline-flex min-h-9 items-center rounded-md border border-rule-2 bg-paper-2 px-2.5 py-1 font-mono text-[11px] uppercase tracking-wider text-ink-2 hover:border-ink hover:text-ink cursor-pointer transition-colors"
								>
									{translate key="plugins.themes.editorial.article.copyAbstract"}
								</button>
							</div>
						</div>
						<div id="editorialAbstractBody" class="editorial-prose text-ink-2">
							{$publication->getLocalizedData('abstract')|strip_unsafe_html}
						</div>
					</section>
				{/if}

				{* Keywords, Subjects & Disciplines *}
				{if !empty($keywords) || ($editorialArticleMeta && ($editorialArticleMeta.subjects|@count || $editorialArticleMeta.disciplines|@count))}
					<section class="item keywords space-y-3 border-t border-rule pt-5 sm:pt-7">
						<h2 class="editorial-toc-heading label font-mono text-xs font-semibold uppercase tracking-widest text-ink-3">
							{translate key="article.subject"}
						</h2>
						<div class="value flex flex-wrap gap-2">
							{foreach from=$keywords item="keyword"}
								<span class="inline-flex items-center rounded-full border border-rule bg-paper-2 px-3 py-1 font-mono text-xs text-ink-2">
									{$keyword.name|escape}
								</span>
							{/foreach}
							{if $editorialArticleMeta}
								{foreach from=$editorialArticleMeta.subjects item="subjectName"}
									<span class="inline-flex items-center rounded-full border border-rule bg-paper px-3 py-1 font-mono text-xs text-ink-2">
										{$subjectName|escape}
									</span>
								{/foreach}
								{foreach from=$editorialArticleMeta.disciplines item="disciplineName"}
									<span class="inline-flex items-center rounded-full bg-accent-soft px-3 py-1 font-mono text-xs text-accent-deep">
										{$disciplineName|escape}
									</span>
								{/foreach}
							{/if}
						</div>
					</section>
				{/if}

				{* Funding & Supporting Agencies (#funding-data integrates with PflPlugin jump links) *}
				{if $editorialArticleMeta && $editorialArticleMeta.supportingAgencies|@count}
					<section class="item funding space-y-3 border-t border-rule pt-5 sm:pt-7" id="funding-data">
						<h2 class="editorial-toc-heading label font-serif text-2xl font-medium text-ink">
							{translate key="submission.supportingAgencies"}
						</h2>
						<ul class="grid grid-cols-1 gap-2.5 sm:grid-cols-2">
							{foreach from=$editorialArticleMeta.supportingAgencies item="agency"}
								<li class="rounded-xl border border-rule bg-paper-2/50 p-3.5 text-sm">
									<div class="font-medium text-ink">{$agency.name|escape}</div>
									{if $agency.identifier || $agency.source}
										<div class="mt-1 font-mono text-[11px] text-ink-3 break-all">
											{if $agency.source}{$agency.source|escape}{/if}
											{if $agency.source && $agency.identifier} &middot; {/if}
											{if $agency.identifier}{$agency.identifier|escape}{/if}
										</div>
									{/if}
								</li>
							{/foreach}
						</ul>
					</section>
				{/if}

				{* Declarations & Additional Metadata (renders author CI fallback when PflPlugin is inactive) *}
				{assign var="showCiFallback" value=(!$editorialHasPfl && $editorialArticleMeta && $editorialArticleMeta.hasCompetingInterests)}
				{if $showCiFallback || ($editorialArticleMeta && ($editorialArticleMeta.rights || $editorialArticleMeta.coverage || $editorialArticleMeta.source))}
					<section class="item declarations space-y-4 border-t border-rule pt-5 sm:pt-7">
						<h2 class="editorial-toc-heading label font-serif text-2xl font-medium text-ink">
							{translate key="plugins.themes.editorial.article.declarations"}
						</h2>

						{if $showCiFallback}
							<div class="rounded-2xl border border-rule bg-paper-2/50 p-3.5 sm:p-5 space-y-2.5">
								<h3 class="font-mono text-xs font-semibold uppercase tracking-widest text-ink-3">
									{translate key="author.competingInterests"}
								</h3>
								<ul class="space-y-2 text-sm text-ink-2">
									{foreach from=$publication->getData('authors') item=author}
										{assign var="aId" value=$author->getId()}
										{assign var="aCi" value=$editorialAuthorMeta[$aId].competingInterests|default:""}
										{if $aCi}
											<li>
												<span class="font-semibold text-ink">{$author->getFullName()|escape}:</span>
												<span class="editorial-prose text-sm text-ink-2">{$aCi|strip_unsafe_html}</span>
											</li>
										{/if}
									{/foreach}
								</ul>
							</div>
						{/if}

						{if $editorialArticleMeta && ($editorialArticleMeta.rights || $editorialArticleMeta.coverage || $editorialArticleMeta.source)}
							<dl class="grid grid-cols-1 gap-3 sm:grid-cols-2 text-sm">
								{if $editorialArticleMeta.rights}
									<div class="min-w-0 rounded-xl border border-rule bg-paper-2/40 p-3.5 space-y-1">
										<dt class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="submission.rights"}</dt>
										<dd class="text-ink-2 break-words">{$editorialArticleMeta.rights|escape}</dd>
									</div>
								{/if}
								{if $editorialArticleMeta.coverage}
									<div class="min-w-0 rounded-xl border border-rule bg-paper-2/40 p-3.5 space-y-1">
										<dt class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="manager.setup.metadata.coverage"}</dt>
										<dd class="text-ink-2 break-words">{$editorialArticleMeta.coverage|escape}</dd>
									</div>
								{/if}
								{if $editorialArticleMeta.source}
									<div class="min-w-0 rounded-xl border border-rule bg-paper-2/40 p-3.5 space-y-1 sm:col-span-2">
										<dt class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="submission.source"}</dt>
										<dd class="text-ink-2 break-all">{$editorialArticleMeta.source|escape}</dd>
									</div>
								{/if}
							</dl>
						{/if}
					</section>
				{/if}

				{* Plugin Hook: Main (e.g. Viewcounter badge) *}
				{capture assign="articleMainHook"}{call_hook name="Templates::Article::Main"}{/capture}
				{if $articleMainHook|trim}
					<div class="item editorial-hook-main border-t border-rule pt-4 sm:pt-6">
						{$articleMainHook}
					</div>
				{/if}

				{* Usage statistics chart (only when theme option enabled) *}
				{if $activeTheme && $activeTheme->getOption('displayStats') && $activeTheme->getOption('displayStats') != 'none'}
					{$activeTheme->displayUsageStatsGraph($article->getId())}
					<section class="item downloads_chart rounded-2xl border border-rule bg-paper-2 p-3.5 sm:p-6 space-y-3" data-has-viewcounter="{if $articleMainHook|trim}1{else}0{/if}">
						<h2 class="editorial-toc-heading label font-mono text-xs font-semibold uppercase tracking-widest text-ink-3">
							{translate key="plugins.themes.editorial.displayStats.downloads"}
						</h2>
						<div class="value">
							<canvas class="usageStatsGraph" data-object-type="Submission" data-object-id="{$article->getId()|escape}"></canvas>
							<div class="usageStatsUnavailable text-xs text-ink-3" data-object-type="Submission" data-object-id="{$article->getId()|escape}">
								{translate key="plugins.themes.editorial.displayStats.noStats"}
							</div>
						</div>
					</section>
				{/if}

				{* Author biographies *}
				{assign var="hasBiographies" value=0}
				{foreach from=$publication->getData('authors') item=author}
					{if $author->getLocalizedData('biography')}
						{assign var="hasBiographies" value=$hasBiographies+1}
					{/if}
				{/foreach}
				{if $hasBiographies}
					<section class="item author_bios space-y-3 sm:space-y-4 border-t border-rule pt-5 sm:pt-7">
						<h2 class="editorial-toc-heading label font-serif text-2xl font-medium text-ink">
							{if $hasBiographies > 1}
								{translate key="submission.authorBiographies"}
							{else}
								{translate key="submission.authorBiography"}
							{/if}
						</h2>
						<ul class="authors divide-y divide-rule rounded-2xl border border-rule bg-paper-2/50">
							{foreach from=$publication->getData('authors') item=author}
								{if $author->getLocalizedData('biography')}
									<li class="sub_item p-3.5 sm:p-5 space-y-1.5">
										<div class="label text-sm font-semibold text-ink">
											{if $author->getLocalizedAffiliationNamesAsString()}
												{capture assign="authorName"}{$author->getFullName()|escape}{/capture}
												{capture assign="authorAffiliations"}{$author->getLocalizedAffiliationNamesAsString(null, ', ')|escape}{/capture}
												{translate key="submission.authorWithAffiliation" name=$authorName affiliation=$authorAffiliations}
											{else}
												{$author->getFullName()|escape}
											{/if}
										</div>
										<div class="value editorial-prose text-sm text-ink-2">
											{$author->getLocalizedData('biography')|strip_unsafe_html}
										</div>
									</li>
								{/if}
							{/foreach}
						</ul>
					</section>
				{/if}

				{* References *}
				{if count($parsedCitations) || (string) $publication->getData('citationsRaw')}
					<section class="item references space-y-3 sm:space-y-4 border-t border-rule pt-5 sm:pt-7">
						<div class="flex flex-wrap items-baseline justify-between gap-2">
							<h2 class="editorial-toc-heading label font-serif text-2xl font-medium text-ink">
								{translate key="submission.citations"}
							</h2>
							{if $editorialArticleMeta && $editorialArticleMeta.referenceCount > 0}
								<span class="font-mono text-xs text-ink-3" data-editorial-ref-count data-total="{$editorialArticleMeta.referenceCount}">
									{translate key="plugins.themes.editorial.article.referencesCount" count=$editorialArticleMeta.referenceCount total=$editorialArticleMeta.referenceCount}
								</span>
							{/if}
						</div>
						{if count($parsedCitations) >= 6}
							<div class="flex items-center gap-2" data-editorial-ref-filter>
								<label for="editorialRefFilterInput" class="pkp_screen_reader">{translate key="plugins.themes.editorial.article.filterReferences"}</label>
								<input
									id="editorialRefFilterInput"
									type="search"
									data-editorial-ref-filter-input
									placeholder="{translate|escape key="plugins.themes.editorial.article.filterReferences"}"
									class="w-full min-h-11 rounded-lg border border-rule-2 bg-paper px-3.5 py-2 text-base sm:text-sm text-ink placeholder:text-ink-3 focus:border-accent focus:outline-none"
								>
							</div>
						{/if}
						<div class="value rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:p-6 text-sm leading-relaxed text-ink-2">
							{if count($parsedCitations)}
								<ol class="list-decimal pl-5 space-y-3" data-editorial-ref-list>
									{foreach from=$parsedCitations item="parsedCitation"}
										<li class="border-b border-rule/60 pb-2.5 last:border-b-0 last:pb-0 pl-1">
											{$parsedCitation->getCitationWithLinks()|strip_unsafe_html}
											{call_hook name="Templates::Article::Details::Reference" citation=$parsedCitation}
										</li>
									{/foreach}
								</ol>
								<p class="hidden text-xs text-ink-3 pt-1" data-editorial-ref-empty>
									{translate key="plugins.themes.editorial.article.noMatchingReferences"}
								</p>
							{else}
								<div class="space-y-2">
									{$publication->getData('citationsRaw')|escape|nl2br}
								</div>
							{/if}
						</div>
					</section>
				{/if}

			</div><!-- .main_entry -->

			{* Sticky Right Action & Metadata Rail *}
			<aside class="entry_details editorial-sticky-aside">
				<div class="space-y-4 sm:space-y-5">

					{* Primary & Supplementary Galleys + Cite/Share Card *}
					<div id="articleActionsCard" class="editorial-scroll-target rounded-2xl border border-rule bg-paper-2 p-3.5 sm:p-5 space-y-3.5 sm:space-y-4 shadow-sm">
						<h2 class="font-mono text-xs font-semibold uppercase tracking-widest text-ink-3">
							{translate key="plugins.themes.editorial.articleActions"}
						</h2>

						{if $primaryGalleys}
							<div class="item galleys space-y-2">
								<h3 class="pkp_screen_reader">{translate key="submission.downloads"}</h3>
								<ul class="value galleys_links flex flex-col gap-2">
									{foreach from=$primaryGalleys item=galley}
										<li>
											{include file="frontend/objects/galley_link.tpl" parent=$article publication=$publication galley=$galley purchaseFee=$currentJournal->getData('purchaseArticleFee') purchaseCurrency=$currentJournal->getData('currency')}
										</li>
									{/foreach}
								</ul>
							</div>
						{/if}

						<div class="grid grid-cols-1 min-[360px]:grid-cols-3 gap-2 pt-1">
							<button type="button" data-editorial-cite-btn{if !$editorialHasCsl && $editorialFallbackCitation} aria-expanded="false" aria-controls="editorialFallbackCiteBox"{/if} class="inline-flex min-h-11 items-center justify-center gap-1.5 rounded-lg border border-rule-2 bg-paper px-2.5 py-2.5 text-xs font-medium text-ink hover:border-ink transition-colors cursor-pointer">
								<span>&ldquo;&rdquo;</span>
								<span>{translate key="plugins.themes.editorial.citeArticle"}</span>
							</button>
							<button type="button" data-editorial-share-btn data-copied-label="{translate|escape key="plugins.themes.editorial.linkCopied"}" class="inline-flex min-h-11 items-center justify-center gap-1.5 rounded-lg border border-rule-2 bg-paper px-2.5 py-2.5 text-xs font-medium text-ink hover:border-ink transition-colors cursor-pointer">
								<span aria-hidden="true">&nearr;</span>
								<span data-share-label>{translate key="plugins.themes.editorial.shareArticle"}</span>
							</button>
							<button type="button" data-editorial-print-btn class="inline-flex min-h-11 items-center justify-center gap-1.5 rounded-lg border border-rule-2 bg-paper px-2.5 py-2.5 text-xs font-medium text-ink hover:border-ink transition-colors cursor-pointer">
								<span>{translate key="plugins.themes.editorial.article.print"}</span>
							</button>
						</div>

						{if !$editorialHasCsl && $editorialFallbackCitation}
							<div id="editorialFallbackCiteBox" data-editorial-fallback-cite="{$editorialFallbackCitation.payload|escape}" class="hidden rounded-xl border border-rule bg-paper p-3.5 space-y-3">
								<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">
									{translate key="plugins.themes.editorial.article.howToCite"}
								</div>
								<p id="editorialFallbackCitationText" class="text-xs leading-relaxed text-ink-2 select-all break-words">
									{$editorialFallbackCitation.formatted|escape}
								</p>
								<div class="flex flex-wrap items-center gap-2 pt-0.5">
									<button type="button" data-editorial-copy-fallback data-copy-label="{translate|escape key="plugins.themes.editorial.copyCitation"}" data-copied-label="{translate|escape key="plugins.themes.editorial.copied"}" class="inline-flex min-h-11 items-center rounded-md border border-rule-2 bg-paper-2 px-3.5 py-2 font-mono text-xs uppercase tracking-wider text-accent-deep hover:border-accent cursor-pointer">
										{translate key="plugins.themes.editorial.copyCitation"}
									</button>
									<button type="button" data-editorial-download-cite="ris" class="inline-flex min-h-11 items-center rounded-md border border-rule-2 bg-paper-2 px-3.5 py-2 font-mono text-xs uppercase tracking-wider text-ink-2 hover:border-ink cursor-pointer">
										RIS
									</button>
									<button type="button" data-editorial-download-cite="bib" class="inline-flex min-h-11 items-center rounded-md border border-rule-2 bg-paper-2 px-3.5 py-2 font-mono text-xs uppercase tracking-wider text-ink-2 hover:border-ink cursor-pointer">
										BibTeX
									</button>
								</div>
							</div>
						{/if}

						{if $supplementaryGalleys}
							<div class="item galleys space-y-2.5 border-t border-rule pt-4">
								<h3 class="font-mono text-xs font-semibold uppercase tracking-widest text-ink-3">
									{translate key="submission.additionalFiles"}
								</h3>
								<ul class="value supplementary_galleys_links flex flex-wrap gap-2">
									{foreach from=$supplementaryGalleys item=galley}
										<li>
											{include file="frontend/objects/galley_link.tpl" parent=$article publication=$publication galley=$galley isSupplementary="1"}
										</li>
									{/foreach}
								</ul>
							</div>
						{/if}
					</div>

					{* Article or Issue Cover Image *}
					{if $publication->getLocalizedData('coverImage') || ($issue && $issue->getLocalizedCoverImage())}
						<div class="item cover_image overflow-hidden rounded-2xl border border-rule bg-paper-2 p-3">
							<div class="sub_item overflow-hidden rounded-xl border border-rule bg-paper">
								{if $publication->getLocalizedData('coverImage')}
									{assign var="coverImage" value=$publication->getLocalizedData('coverImage')}
									<img
										src="{$publication->getLocalizedCoverImageUrl($article->getData('contextId'))|escape}"
										alt="{$coverImage.altText|escape|default:''}"
										class="w-full h-auto object-cover"
									>
								{else}
									<a href="{url page="issue" op="view" path=$issue->getBestIssueId()}" class="block">
										<img src="{$issue->getLocalizedCoverImageUrl()|escape}" alt="{$issue->getLocalizedCoverImageAltText()|escape|default:''}" class="w-full h-auto object-cover hover:scale-[1.02] transition-transform duration-300">
									</a>
								{/if}
							</div>
						</div>
					{/if}

					{* Structured Metadata Card *}
					<div class="rounded-2xl border border-rule bg-paper-2 p-3.5 sm:p-5 space-y-3.5 sm:space-y-4">
						<div class="font-mono text-xs font-semibold uppercase tracking-widest text-ink-3">
							{translate key="plugins.themes.editorial.articleMetadata"}
						</div>

						<dl class="divide-y divide-rule border-t border-rule text-sm">
							{if $doiObject}
								{assign var="doiValue" value=$doiObject->getData('doi')}
								{assign var="doiUrl" value=$doiObject->getData('resolvingUrl')}
								<div class="item doi py-3 space-y-1.5">
									<div class="flex items-center justify-between gap-2">
										<dt class="label font-mono text-[11px] uppercase tracking-wider text-ink-3">
											{translate key="doi.readerDisplayName"}
										</dt>
										<button
											type="button"
											data-editorial-copy-value="{$doiUrl|escape}"
											data-copy-label="{translate|escape key="plugins.themes.editorial.article.copyDoi"}"
											data-copied-label="{translate|escape key="plugins.themes.editorial.copied"}"
											class="inline-flex min-h-8 items-center rounded border border-rule-2 bg-paper px-2 py-0.5 font-mono text-[10px] uppercase tracking-wider text-ink-2 hover:border-ink hover:text-ink cursor-pointer"
										>
											{translate key="plugins.themes.editorial.article.copyDoi"}
										</button>
									</div>
									<dd class="value font-mono text-xs break-all">
										<a href="{$doiUrl|escape}" class="text-accent-deep hover:underline">{$doiUrl|escape}</a>
									</dd>
								</div>
								{if $doiValue}
									<div class="item indexing py-3 space-y-1.5">
										<dt class="label font-mono text-[11px] uppercase tracking-wider text-ink-3">
											{translate key="plugins.themes.editorial.article.indexingLookup"}
										</dt>
										<dd class="flex flex-wrap gap-1.5 pt-0.5">
											<a href="https://search.crossref.org/?from_ui=yes&amp;q={$doiValue|escape:"url"}" target="_blank" rel="noopener" class="inline-flex min-h-8 items-center rounded-md border border-rule bg-paper px-2.5 py-1 font-mono text-[11px] text-ink-2 hover:border-accent hover:text-accent-deep transition-colors">Crossref &nearr;</a>
											<a href="https://openalex.org/works/https://doi.org/{$doiValue|escape:"url"}" target="_blank" rel="noopener" class="inline-flex min-h-8 items-center rounded-md border border-rule bg-paper px-2.5 py-1 font-mono text-[11px] text-ink-2 hover:border-accent hover:text-accent-deep transition-colors">OpenAlex &nearr;</a>
											<a href="https://scholar.google.com/scholar?q={$doiValue|escape:"url"}" target="_blank" rel="noopener" class="inline-flex min-h-8 items-center rounded-md border border-rule bg-paper px-2.5 py-1 font-mono text-[11px] text-ink-2 hover:border-accent hover:text-accent-deep transition-colors">Google Scholar &nearr;</a>
											<a href="https://app.dimensions.ai/discover/publication?search_text={$doiValue|escape:"url"}" target="_blank" rel="noopener" class="inline-flex min-h-8 items-center rounded-md border border-rule bg-paper px-2.5 py-1 font-mono text-[11px] text-ink-2 hover:border-accent hover:text-accent-deep transition-colors">Dimensions &nearr;</a>
										</dd>
									</div>
								{/if}
							{/if}

							{if $editorialShowArticleTimeline && $editorialArticleTimeline && $editorialArticleTimeline.submitted}
								<div class="item timeline py-3 space-y-1">
									<dt class="label font-mono text-[11px] uppercase tracking-wider text-ink-3">
										{translate key="plugins.themes.editorial.article.provenance"}
									</dt>
									<dd class="value space-y-1 text-xs text-ink-2">
										<div class="flex justify-between gap-2">
											<span class="text-ink-3">{translate key="plugins.themes.editorial.article.received"}</span>
											<span class="font-mono text-ink">{$editorialArticleTimeline.submitted|date_format:$dateFormatShort}</span>
										</div>
										{if $editorialArticleTimeline.accepted}
											<div class="flex justify-between gap-2">
												<span class="text-ink-3">{translate key="plugins.themes.editorial.article.accepted"}</span>
												<span class="font-mono text-ink">{$editorialArticleTimeline.accepted|date_format:$dateFormatShort}</span>
											</div>
										{/if}
										{if $datePublished}
											<div class="flex justify-between gap-2">
												<span class="text-ink-3">{translate key="submissions.published"}</span>
												<span class="font-mono text-ink">{$datePublished|date_format:$dateFormatShort}</span>
											</div>
										{/if}
									</dd>
								</div>
							{/if}

							{if $datePublished}
								<div class="item published py-3 space-y-1">
									<dt class="label font-mono text-[11px] uppercase tracking-wider text-ink-3">
										{translate key="submissions.published"}
									</dt>
									<dd class="value font-medium text-ink">
										{if $firstPublication->getId() === $publication->getId()}
											<span>{$firstPublication->getData('datePublished')|date_format:$dateFormatShort}</span>
										{else}
											<span>{translate key="submission.updatedOn" datePublished=$firstPublication->getData('datePublished')|date_format:$dateFormatShort dateUpdated=$publication->getData('datePublished')|date_format:$dateFormatShort}</span>
										{/if}
									</dd>
								</div>
							{/if}

							{if count($article->getPublishedPublications()) > 1}
								<div class="sub_item versions py-3 space-y-1.5">
									<dt class="label font-mono text-[11px] uppercase tracking-wider text-ink-3">
										{translate key="submission.versions"}
									</dt>
									<dd>
										<ul class="value space-y-1 text-xs">
											{foreach from=array_reverse($article->getPublishedPublications()) item=iPublication}
												{capture assign="name"}{translate key="submission.versionIdentity" datePublished=$iPublication->getData('datePublished')|date_format:$dateFormatShort version=$iPublication->getData('version')}{/capture}
												<li>
													{if $iPublication->getId() === $publication->getId()}
														<span class="font-semibold text-ink">{$name}</span>
													{elseif $iPublication->getId() === $currentPublication->getId()}
														<a href="{url page="article" op="view" path=$article->getBestId()}" class="text-accent-deep hover:underline">{$name}</a>
													{else}
														<a href="{url page="article" op="view" path=$article->getBestId()|to_array:"version":$iPublication->getId()}" class="text-accent-deep hover:underline">{$name}</a>
													{/if}
												</li>
											{/foreach}
										</ul>
									</dd>
								</div>
							{/if}

							{if $issue}
								<div class="sub_item py-3 space-y-1">
									<dt class="label font-mono text-[11px] uppercase tracking-wider text-ink-3">
										{translate key="issue.issue"}
									</dt>
									<dd class="value">
										<a class="title font-medium text-accent-deep hover:underline" href="{url page="issue" op="view" path=$issue->getBestIssueId()}">
											{$issue->getIssueIdentification()|escape}
										</a>
									</dd>
								</div>
							{/if}

							{if $section}
								<div class="sub_item py-3 space-y-1">
									<dt class="label font-mono text-[11px] uppercase tracking-wider text-ink-3">
										{translate key="section.section"}
									</dt>
									<dd class="value font-medium text-ink">
										{$section->getLocalizedTitle()|escape}
									</dd>
								</div>
							{/if}

							{if $categories}
								<div class="sub_item py-3 space-y-1">
									<dt class="label font-mono text-[11px] uppercase tracking-wider text-ink-3">
										{translate key="category.category"}
									</dt>
									<dd class="value">
										<ul class="categories flex flex-wrap gap-1.5">
											{foreach from=$categories item=category}
												<li>
													<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="catalog" op="category" path=$category->getPath()|escape}" class="inline-block rounded border border-rule bg-paper px-2 py-0.5 text-xs text-accent-deep hover:border-accent">
														{$category->getLocalizedTitle()|escape}
													</a>
												</li>
											{/foreach}
										</ul>
									</dd>
								</div>
							{/if}

							{foreach from=$pubIdPlugins item=pubIdPlugin}
								{if $pubIdPlugin->getPubIdType() == 'doi'}
									{continue}
								{/if}
								{assign var=pubId value=$publication->getStoredPubId($pubIdPlugin->getPubIdType())}
								{if $pubId}
									<div class="item pubid py-3 space-y-1">
										<dt class="label font-mono text-[11px] uppercase tracking-wider text-ink-3">
											{$pubIdPlugin->getPubIdDisplayType()|escape}
										</dt>
										<dd class="value font-mono text-xs break-all">
											{if $pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}
												<a id="pub-id::{$pubIdPlugin->getPubIdType()|escape}" href="{$pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}" class="text-accent-deep hover:underline">
													{$pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}
												</a>
											{else}
												{$pubId|escape}
											{/if}
										</dd>
									</div>
								{/if}
							{/foreach}
						</dl>
					</div>

					{* Data Availability Statement *}
					{if $publication->getLocalizedData('dataAvailability')}
						<section class="item dataAvailability rounded-2xl border border-rule bg-paper-2 p-3.5 sm:p-5 space-y-2" id="data-availability-statement">
							<h2 class="label font-mono text-xs font-semibold uppercase tracking-widest text-ink-3">
								{translate key="submission.dataAvailability"}
							</h2>
							<div class="editorial-prose text-sm text-ink-2">
								{$publication->getLocalizedData('dataAvailability')|strip_unsafe_html}
							</div>
						</section>
					{/if}

					{* Plugin Hook: Details (CitationStyleLanguage, PFL, etc.) *}
					{capture assign="articleDetailsHook"}{call_hook name="Templates::Article::Details"}{/capture}
					{if $articleDetailsHook|trim}
						<div
							class="editorial-details-plugins space-y-5"
							data-copy-label="{translate|escape key="plugins.themes.editorial.copyCitation"}"
							data-copied-label="{translate|escape key="plugins.themes.editorial.copied"}"
						>
							{$articleDetailsHook}
						</div>
					{/if}

					{* Licensing info *}
					{if $currentContext->getLocalizedData('licenseTerms') || $publication->getData('licenseUrl')}
						<div class="item copyright rounded-2xl border border-rule bg-paper-2 p-3.5 sm:p-5 space-y-2.5 text-xs text-ink-2">
							<h2 class="label font-mono text-xs font-semibold uppercase tracking-widest text-ink-3">
								{translate key="submission.license"}
							</h2>
							{if $publication->getData('licenseUrl')}
								{if $ccLicenseBadge}
									{if $publication->getLocalizedData('copyrightHolder')}
										<p class="font-medium text-ink">{translate|escape key="submission.copyrightStatement" copyrightHolder=$publication->getLocalizedData('copyrightHolder') copyrightYear=$publication->getData('copyrightYear')}</p>
									{/if}
									<div class="pt-0.5">{$ccLicenseBadge}</div>
								{else}
									<a href="{$publication->getData('licenseUrl')|escape}" class="copyright inline-block font-medium text-accent-deep hover:underline">
										{if $publication->getLocalizedData('copyrightHolder')}
											{translate|escape key="submission.copyrightStatement" copyrightHolder=$publication->getLocalizedData('copyrightHolder') copyrightYear=$publication->getData('copyrightYear')}
										{else}
											{translate key="submission.license"}
										{/if}
									</a>
								{/if}
							{/if}
							{if $currentContext->getLocalizedData('licenseTerms')}
								<div class="editorial-prose text-xs text-ink-3">
									{$currentContext->getLocalizedData('licenseTerms')}
								</div>
							{/if}
						</div>
					{/if}

				</div>
			</aside><!-- .entry_details -->
		</div><!-- .editorial-art-body -->
	</div>

</article>
