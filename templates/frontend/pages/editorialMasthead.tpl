{**
 * plugins/themes/editorial/templates/frontend/pages/editorialMasthead.tpl
 *
 * Editorial Tailwind v4 Editorial Masthead & Peer Reviewers directory.
 *}
{include file="frontend/components/header.tpl" pageTitle="common.editorialMasthead" isFullWidth=true}

<div class="page page_masthead bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="common.editorialMasthead"}

			<div class="flex flex-wrap items-end justify-between gap-4">
				<div class="space-y-2">
					<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
						{if $currentContext}
							{$currentContext->getLocalizedAcronym()|default:$currentContext->getLocalizedName()|escape}
						{else}
							{translate key="common.editorialMasthead"}
						{/if}
					</div>
					<h1>{translate key="common.editorialMasthead"}</h1>
				</div>

				<a href="{url page="about" op="editorialHistory" router=\PKP\core\PKPApplication::ROUTE_PAGE}" class="border-b border-ink pb-0.5 font-mono text-xs uppercase tracking-wider text-ink hover:border-accent-deep hover:text-accent-deep transition-colors">
					{translate key="common.editorialHistory"} &rarr;
				</a>
			</div>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		<div class="grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[260px_minmax(0,1fr)] lg:gap-14 lg:items-start">
			{include file="frontend/components/editorial_anchor_aside.tpl"}

			<div class="min-w-0 space-y-8 sm:space-y-12" data-editorial-toc-source>

		{foreach from=$mastheadRoles item="mastheadRole"}
			{if array_key_exists($mastheadRole->id, $mastheadUsers)}
				<section class="space-y-4 sm:space-y-6">
					<div class="flex flex-wrap items-baseline justify-between gap-3 border-b border-ink pb-3">
						<h2 class="font-serif text-2xl font-medium text-ink sm:text-3xl">
							{$mastheadRole->getLocalizedData('name')|escape}
						</h2>
						<span class="font-mono text-xs text-ink-3">
							{$mastheadUsers[$mastheadRole->id]|@count}
						</span>
					</div>

					<ul class="user_listing grid grid-cols-[minmax(0,1fr)] gap-3.5 sm:gap-5 sm:grid-cols-2 xl:grid-cols-3" role="list">
						{foreach from=$mastheadUsers[$mastheadRole->id] item="mastheadUser"}
							{assign var="memberName" value=$mastheadUser['user']->getFullName()|trim}
							<li class="flex items-start gap-3 rounded-2xl border border-rule bg-paper-2/50 p-3.5 sm:gap-4 sm:p-5 transition-colors hover:border-rule-2 hover:bg-paper-2">
								<div class="editorial-avatar" aria-hidden="true">
									{$memberName|substr:0:1|upper|escape}
								</div>
								<div class="min-w-0 flex-1 space-y-1">
									{if !empty($mastheadUser['dateStart'])}
										<div class="date_start font-mono text-[10px] uppercase tracking-[0.12em] text-accent-deep">
											{translate key="common.fromUntil" from=$mastheadUser['dateStart'] until=""}
										</div>
									{/if}
									<div class="name font-serif text-lg font-medium leading-snug text-ink">
										{$memberName|escape}
										{if $mastheadUser['user']->getData('orcid') && $mastheadUser['user']->hasVerifiedOrcid()}
											<span class="orcid inline-block align-middle ml-1">
												<a href="{$mastheadUser['user']->getData('orcid')|escape}" target="_blank" rel="noopener" aria-label="{translate|escape key="common.editorialHistory.page.orcidLink" name=$memberName}">
													{$orcidIcon}
												</a>
											</span>
										{/if}
									</div>
									{if !empty($mastheadUser['user']->getLocalizedData('affiliation'))}
										<div class="affiliation text-xs leading-relaxed text-ink-3">
											{$mastheadUser['user']->getLocalizedData('affiliation')|escape}
										</div>
									{/if}
								</div>
							</li>
						{/foreach}
					</ul>
				</section>
			{/if}
		{/foreach}

		{* Link to Editorial History *}
		<div class="rounded-2xl border-l-4 border-l-accent border border-rule bg-paper-2 p-3.5 sm:p-6 flex flex-wrap items-center justify-between gap-3 sm:gap-4">
			<div class="text-sm text-ink-2">
				{capture assign=editorialHistoryUrl}{url page="about" op="editorialHistory" router=\PKP\core\PKPApplication::ROUTE_PAGE}{/capture}
				{translate key="about.editorialMasthead.linkToEditorialHistory" url=$editorialHistoryUrl}
			</div>
			<a href="{$editorialHistoryUrl}" class="inline-flex items-center gap-2 bg-ink px-4 py-2.5 text-xs font-medium uppercase tracking-wider text-paper hover:bg-accent-deep transition-colors">
				<span>{translate key="common.editorialHistory"}</span>
				<span aria-hidden="true">&rarr;</span>
			</a>
		</div>

		{* Peer Reviewers Section *}
		{if $reviewers->count()}
			<section class="space-y-4 sm:space-y-6 border-t border-rule pt-6 sm:pt-10">
				<div class="space-y-2 border-b border-ink pb-4">
					<h2 class="font-serif text-2xl font-medium text-ink sm:text-3xl">
						{translate key="common.editorialMasthead.peerReviewers"}
					</h2>
					<p class="text-sm text-ink-2">
						{translate key="common.editorialMasthead.peerReviewers.description" year=$previousYear}
					</p>
				</div>

				<ul class="user_listing grid grid-cols-[minmax(0,1fr)] gap-4 sm:grid-cols-2 xl:grid-cols-3" role="list">
					{foreach from=$reviewers item="reviewer"}
						{assign var="revName" value=$reviewer->getFullName()|trim}
						<li class="flex items-start gap-3.5 rounded-xl border border-rule bg-paper-2/40 p-4">
							<div class="editorial-avatar !h-10 !w-10 !text-base" aria-hidden="true">
								{$revName|substr:0:1|upper|escape}
							</div>
							<div class="min-w-0 flex-1 space-y-1">
								<div class="name font-serif text-base font-medium leading-snug text-ink">
									{$revName|escape}
									{if $reviewer->getData('orcid') && $reviewer->getData('orcidAccessToken')}
										<span class="orcid inline-block align-middle ml-1">
											<a href="{$reviewer->getData('orcid')|escape}" target="_blank" rel="noopener" aria-label="{translate|escape key="common.editorialHistory.page.orcidLink" name=$revName}">
												{$orcidIcon}
											</a>
										</span>
									{/if}
								</div>
								{if !empty($reviewer->getLocalizedData('affiliation'))}
									<div class="affiliation text-xs text-ink-3">
										{$reviewer->getLocalizedData('affiliation')|escape}
									</div>
								{/if}
							</div>
						</li>
					{/foreach}
				</ul>
			</section>
		{/if}

			</div>
		</div>
	</div>
</div>

{include file="frontend/components/footer.tpl"}
