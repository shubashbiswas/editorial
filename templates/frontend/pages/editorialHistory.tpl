{**
 * plugins/themes/editorial/templates/frontend/pages/editorialHistory.tpl
 *
 * Editorial Tailwind v4 Editorial History timeline page.
 *}
{include file="frontend/components/header.tpl" pageTitle="common.editorialHistory" isFullWidth=true}

<div class="page page_masthead bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="common.editorialHistory"}

			<div class="flex flex-wrap items-end justify-between gap-4">
				<div class="space-y-3">
					<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
						{translate key="common.editorialMasthead"}
					</div>
					<h1>{translate key="common.editorialHistory.page"}</h1>
					<p class="editorial-lede">{translate key="common.editorialHistory.page.description"}</p>
				</div>

				{include file="frontend/components/editLink.tpl" page="management" op="settings" path="context" anchor="masthead" sectionTitleKey="common.editorialHistory"}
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
					<h2 class="border-b border-ink pb-3 font-serif text-2xl font-medium text-ink sm:text-3xl">
						{$mastheadRole->getLocalizedData('name')|escape}
					</h2>

					<ul class="editorial-timeline" role="list">
						{foreach from=$mastheadUsers[$mastheadRole->id] item="mastheadUser"}
							<li class="editorial-tl-item">
								<div class="date_start font-mono text-xs uppercase tracking-[0.14em] text-accent-deep">
									{foreach name="services" from=$mastheadUser['services'] item="service"}
										{translate key="common.fromUntil" from=$service['dateStart'] until=$service['dateEnd']}
										{if !$smarty.foreach.services.last}{translate key="common.commaListSeparator"}{/if}
									{/foreach}
								</div>
								<h3 class="mt-1.5 font-serif text-xl font-medium text-ink">
									{$mastheadUser['user']->getFullName()|escape}
									{if $mastheadUser['user']->getData('orcid') && $mastheadUser['user']->hasVerifiedOrcid()}
										<span class="orcid inline-block align-middle ml-1.5">
											<a href="{$mastheadUser['user']->getData('orcid')|escape}" target="_blank" rel="noopener" aria-label="{translate|escape key="common.editorialHistory.page.orcidLink" name=$mastheadUser['user']->getFullName()}">
												{$orcidIcon}
											</a>
										</span>
									{/if}
								</h3>
								{if !empty($mastheadUser['user']->getLocalizedData('affiliation'))}
									<p class="affiliation mt-1 text-sm text-ink-3">
										{$mastheadUser['user']->getLocalizedData('affiliation')|escape}
									</p>
								{/if}
							</li>
						{/foreach}
					</ul>
				</section>
			{/if}
		{/foreach}

		{if $currentContext && $currentContext->getLocalizedData('editorialHistory')}
			<section class="editorial-prose rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:p-10">
				{$currentContext->getLocalizedData('editorialHistory')}
			</section>
		{/if}

			</div>
		</div>
	</div>
</div>

{include file="frontend/components/footer.tpl"}
