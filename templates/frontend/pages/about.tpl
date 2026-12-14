{**
 * plugins/themes/editorial/templates/frontend/pages/about.tpl
 *
 * Editorial Tailwind v4 About the Journal page with sticky "On This Page" TOC.
 *}
{include file="frontend/components/header.tpl" pageTitle="about.aboutContext" isFullWidth=true}

<div class="page page_about bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-5">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="about.aboutContext"}

			<div class="flex flex-wrap items-end justify-between gap-4">
				<div class="space-y-3">
					<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
						{if $currentContext}
							{$currentContext->getLocalizedAcronym()|default:$currentContext->getLocalizedName()|escape}
						{else}
							{translate key="about.aboutContext"}
						{/if}
					</div>
					<h1>{translate key="about.aboutContext"}</h1>
				</div>

				{include file="frontend/components/editLink.tpl" page="management" op="settings" path="context" anchor="masthead" sectionTitleKey="about.aboutContext"}
			</div>

			{if $currentContext}
				<div class="flex flex-wrap gap-3 pt-1">
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="editorialMasthead"}" class="inline-flex items-center gap-2 bg-accent px-4 py-2.5 text-xs font-semibold uppercase tracking-wider text-paper hover:bg-accent-deep transition-colors">
						<span>{translate key="common.editorialMasthead"}</span>
						<span aria-hidden="true">&rarr;</span>
					</a>
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="submissions"}" class="inline-flex items-center gap-2 border border-ink px-4 py-2.5 text-xs font-semibold uppercase tracking-wider text-ink hover:bg-ink hover:text-paper transition-colors">
						<span>{translate key="about.submissions"}</span>
						<span aria-hidden="true">&rarr;</span>
					</a>
				</div>
			{/if}
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		<div class="grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[260px_minmax(0,1fr)] lg:gap-14 lg:items-start">

			{include file="frontend/components/editorial_anchor_aside.tpl"}

			<div class="min-w-0 space-y-6 sm:space-y-8" data-editorial-toc-source>
				{if $editorialAboutHtml || ($currentContext && $currentContext->getLocalizedData('about'))}
					<div class="editorial-prose rounded-2xl border border-rule bg-paper-2/35 p-3.5 sm:p-10">
						{$editorialAboutHtml|default:$currentContext->getLocalizedData('about')}
					</div>
				{/if}

				{if $editorialShowPolicySummary && $editorialPolicy}
					{* 1. Journal Identity & Governance *}
					<section id="journal-identity" class="editorial-scroll-target rounded-2xl border border-rule bg-paper-2/40 p-4 sm:p-8 space-y-5">
						<div class="border-b border-rule pb-3">
							<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-accent-deep">
								{translate key="plugins.themes.editorial.policy.governanceEyebrow"}
							</div>
							<h2 class="mt-1 font-serif text-2xl font-medium text-ink">
								{translate key="plugins.themes.editorial.policy.identityTitle"}
							</h2>
						</div>

						<dl class="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 text-sm">
							<div class="min-w-0 rounded-xl border border-rule bg-paper p-3.5 space-y-1">
								<dt class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.policy.journalTitle"}</dt>
								<dd class="font-medium text-ink break-words">{$currentContext->getLocalizedName()|escape}</dd>
							</div>
							{if $editorialPolicy.publisherName}
								<div class="min-w-0 rounded-xl border border-rule bg-paper p-3.5 space-y-1">
									<dt class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="manager.setup.publisher"}</dt>
									<dd class="font-medium text-ink break-words">
										{if $editorialPolicy.publisherUrl}
											<a href="{$editorialPolicy.publisherUrl|escape}" target="_blank" rel="noopener" class="text-accent-deep hover:underline underline-offset-4 break-words">
												{$editorialPolicy.publisherName|escape} &nearr;
											</a>
										{else}
											{$editorialPolicy.publisherName|escape}
										{/if}
									</dd>
								</div>
							{/if}
							{if $editorialPolicy.countryName}
								<div class="min-w-0 rounded-xl border border-rule bg-paper p-3.5 space-y-1">
									<dt class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="common.country"}</dt>
									<dd class="font-medium text-ink break-words">{$editorialPolicy.countryName|escape}</dd>
								</div>
							{/if}
							{if $editorialPolicy.printIssn}
								<div class="min-w-0 rounded-xl border border-rule bg-paper p-3.5 space-y-1">
									<dt class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="manager.setup.printIssn"}</dt>
									<dd class="font-mono text-xs font-medium text-ink">
										<a href="{$editorialPolicy.printIssnPortalUrl|escape}" target="_blank" rel="noopener" class="text-accent-deep hover:underline">{$editorialPolicy.printIssn|escape} &nearr;</a>
									</dd>
								</div>
							{/if}
							{if $editorialPolicy.onlineIssn}
								<div class="min-w-0 rounded-xl border border-rule bg-paper p-3.5 space-y-1">
									<dt class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="manager.setup.onlineIssn"}</dt>
									<dd class="font-mono text-xs font-medium text-ink">
										<a href="{$editorialPolicy.onlineIssnPortalUrl|escape}" target="_blank" rel="noopener" class="text-accent-deep hover:underline">{$editorialPolicy.onlineIssn|escape} &nearr;</a>
									</dd>
								</div>
							{/if}
							<div class="min-w-0 rounded-xl border border-rule bg-paper p-3.5 space-y-1">
								<dt class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.policy.accessModel"}</dt>
								<dd class="font-medium text-ink break-words">{$editorialPolicy.accessBadgeLabel|escape}</dd>
							</div>
						</dl>
					</section>

					{* 2. Peer Review Process *}
					<section id="peer-review-policy" class="editorial-scroll-target rounded-2xl border border-rule bg-paper-2/40 p-4 sm:p-8 space-y-5">
						<div class="flex flex-wrap items-baseline justify-between gap-2 border-b border-rule pb-3">
							<h2 class="font-serif text-2xl font-medium text-ink">
								{translate key="about.peerReviewProcess"}
							</h2>
							<span class="rounded-full bg-accent-soft px-3 py-1 font-mono text-[11px] font-medium uppercase tracking-wider text-accent-deep">
								{$editorialPolicy.reviewBadgeLabel|escape}
							</span>
						</div>

						<div class="grid grid-cols-1 gap-3 sm:grid-cols-3 text-sm">
							<div class="min-w-0 rounded-xl border border-rule bg-paper p-3.5 space-y-1">
								<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.policy.reviewMethod"}</div>
								<div class="font-medium text-ink break-words">{$editorialPolicy.reviewBadgeLabel|escape}</div>
							</div>
							{if $editorialPolicy.numReviewsPerSubmission > 0}
								<div class="min-w-0 rounded-xl border border-rule bg-paper p-3.5 space-y-1">
									<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.policy.minReviewers"}</div>
									<div class="font-medium text-ink">{translate key="plugins.themes.editorial.policy.reviewersPerSubmission" count=$editorialPolicy.numReviewsPerSubmission total=$editorialPolicy.numReviewsPerSubmission}</div>
								</div>
							{/if}
							{if $editorialPolicy.numWeeksPerReview > 0}
								<div class="min-w-0 rounded-xl border border-rule bg-paper p-3.5 space-y-1">
									<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.policy.targetReviewTime"}</div>
									<div class="font-medium text-ink">{translate key="plugins.themes.editorial.policy.weeksCount" count=$editorialPolicy.numWeeksPerReview total=$editorialPolicy.numWeeksPerReview}</div>
								</div>
							{/if}
						</div>

						{if $editorialJournalMetrics}
							<div class="grid grid-cols-1 gap-3 sm:grid-cols-3 rounded-xl border border-rule bg-paper p-3.5 sm:p-4 text-sm">
								{if $editorialJournalMetrics.acceptanceRate !== null}
									<div class="min-w-0">
										<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.policy.acceptanceRate"}</div>
										<div class="mt-1 font-serif text-2xl font-medium text-ink">{$editorialJournalMetrics.acceptanceRate}%</div>
									</div>
								{/if}
								{if $editorialJournalMetrics.avgDaysToPublish !== null}
									<div class="min-w-0">
										<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.policy.avgDaysToPublish"}</div>
										<div class="mt-1 font-serif text-2xl font-medium text-ink">{$editorialJournalMetrics.avgDaysToPublish} {translate key="plugins.themes.editorial.policy.days"}</div>
									</div>
								{/if}
								{if $editorialJournalMetrics.avgReviewers !== null}
									<div class="min-w-0">
										<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.policy.avgReviewers"}</div>
										<div class="mt-1 font-serif text-2xl font-medium text-ink">{$editorialJournalMetrics.avgReviewers}</div>
									</div>
								{/if}
							</div>
						{/if}

						{if $editorialPolicy.reviewGuidelines}
							<div class="space-y-2 border-t border-rule pt-4">
								<h3 class="font-mono text-xs font-semibold uppercase tracking-widest text-ink-3">
									{translate key="manager.setup.reviewGuidelines"}
								</h3>
								<div class="editorial-prose text-sm text-ink-2">
									{$editorialPolicy.reviewGuidelines}
								</div>
							</div>
						{/if}
					</section>

					{* 3. Open Access, Licensing & Copyright *}
					<section id="open-access-licensing" class="editorial-scroll-target rounded-2xl border border-rule bg-paper-2/40 p-4 sm:p-8 space-y-4">
						<h2 class="border-b border-rule pb-3 font-serif text-2xl font-medium text-ink">
							{translate key="plugins.themes.editorial.policy.openAccessTitle"}
						</h2>

						<p class="text-sm leading-relaxed text-ink-2">
							{$editorialPolicy.accessSummary|escape}
						</p>

						<div class="grid grid-cols-1 gap-3 sm:grid-cols-2 text-sm">
							{if $editorialPolicy.copyrightHolderLabel}
								<div class="min-w-0 rounded-xl border border-rule bg-paper p-3.5 space-y-1">
									<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="submission.copyrightHolder"}</div>
									<div class="font-medium text-ink break-words">{$editorialPolicy.copyrightHolderLabel|escape}</div>
								</div>
							{/if}
							{if $editorialPolicy.licenseUrl}
								<div class="min-w-0 rounded-xl border border-rule bg-paper p-3.5 space-y-1.5">
									<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="submission.license"}</div>
									{if $editorialPolicy.ccBadge}
										<div class="text-xs text-ink-2">{$editorialPolicy.ccBadge}</div>
									{else}
										<a href="{$editorialPolicy.licenseUrl|escape}" target="_blank" rel="noopener" class="font-mono text-xs text-accent-deep hover:underline break-all">
											{$editorialPolicy.licenseUrl|escape} &nearr;
										</a>
									{/if}
								</div>
							{/if}
						</div>

						{if $editorialPolicy.licenseTerms}
							<div class="editorial-prose text-sm text-ink-2 border-t border-rule pt-4">
								{$editorialPolicy.licenseTerms}
							</div>
						{/if}
						{if $editorialPolicy.copyrightNotice}
							<div class="editorial-prose text-sm text-ink-2 border-t border-rule pt-4">
								{$editorialPolicy.copyrightNotice}
							</div>
						{/if}
					</section>

					{* 4. Article Processing Charges (APC) & Fee Transparency *}
					<section id="apc-fees" class="editorial-scroll-target rounded-2xl border border-rule bg-paper-2/40 p-4 sm:p-8 space-y-3">
						<div class="flex flex-wrap items-baseline justify-between gap-2 border-b border-rule pb-3">
							<h2 class="font-serif text-2xl font-medium text-ink">
								{translate key="about.authorFees"}
							</h2>
							{if !$editorialPolicy.hasApcFee}
								<span class="rounded-full bg-accent-soft px-3 py-1 font-mono text-[11px] font-medium uppercase tracking-wider text-accent-deep">
									{translate key="plugins.themes.editorial.policy.apc.zeroFeeBadge"}
								</span>
							{/if}
						</div>
						<p class="text-sm leading-relaxed text-ink-2">
							{$editorialPolicy.apcSummary|escape}
						</p>
					</section>

					{* 5. Publication Ethics, Competing Interests & Data Availability *}
					<section id="publication-ethics" class="editorial-scroll-target rounded-2xl border border-rule bg-paper-2/40 p-4 sm:p-8 space-y-4">
						<h2 class="border-b border-rule pb-3 font-serif text-2xl font-medium text-ink">
							{translate key="plugins.themes.editorial.policy.ethicsTitle"}
						</h2>

						{if $editorialPolicy.ethicsStatement}
							<div class="editorial-prose text-sm text-ink-2">
								{$editorialPolicy.ethicsStatement|nl2br|strip_unsafe_html}
							</div>
						{else}
							<p class="text-sm leading-relaxed text-ink-2">
								{translate key="plugins.themes.editorial.policy.ethicsDefault"}
							</p>
						{/if}

						{if $editorialPolicy.competingInterestsPolicy}
							<div class="space-y-2 border-t border-rule pt-4">
								<h3 class="font-mono text-xs font-semibold uppercase tracking-widest text-ink-3">
									{translate key="author.competingInterests"}
								</h3>
								<div class="editorial-prose text-sm text-ink-2">
									{$editorialPolicy.competingInterestsPolicy}
								</div>
							</div>
						{/if}

						<div class="flex flex-wrap gap-2 pt-1 font-mono text-[11px]">
							{if $editorialPolicy.requireAuthorCi}
								<span class="rounded-full border border-rule bg-paper px-3 py-1 text-ink-2">
									{translate key="plugins.themes.editorial.policy.ciRequiredBadge"}
								</span>
							{/if}
							{if $editorialPolicy.dataAvailabilitySetting && $editorialPolicy.dataAvailabilitySetting != '0'}
								<span class="rounded-full border border-rule bg-paper px-3 py-1 text-ink-2">
									{translate key="submission.dataAvailability"}
								</span>
							{/if}
							{if $editorialHasCredit}
								<span class="rounded-full border border-rule bg-paper px-3 py-1 text-ink-2">
									NISO CRediT
								</span>
							{/if}
						</div>
					</section>

					{* 6. Digital Preservation & Indexing *}
					<section id="archiving-indexing" class="editorial-scroll-target rounded-2xl border border-rule bg-paper-2/40 p-4 sm:p-8 space-y-4">
						<h2 class="border-b border-rule pb-3 font-serif text-2xl font-medium text-ink">
							{translate key="plugins.themes.editorial.policy.archivingTitle"}
						</h2>

						<div class="grid grid-cols-1 gap-3 sm:grid-cols-2 text-sm">
							<div class="min-w-0 rounded-xl border border-rule bg-paper p-3.5 space-y-2">
								<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.policy.preservationNetworks"}</div>
								<ul class="space-y-1.5 text-ink-2">
									{if $editorialPolicy.clockssEnabled && $editorialPolicy.clockssUrl}
										<li><a href="{$editorialPolicy.clockssUrl|escape}" class="text-accent-deep hover:underline">CLOCKSS Publisher Manifest &rarr;</a></li>
									{/if}
									{if $editorialPolicy.lockssEnabled && $editorialPolicy.lockssUrl}
										<li><a href="{$editorialPolicy.lockssUrl|escape}" class="text-accent-deep hover:underline">LOCKSS Publisher Manifest &rarr;</a></li>
									{/if}
									{if $editorialPolicy.plnEnabled}
										<li><a href="https://pkp.sfu.ca/pkp-pn/" target="_blank" rel="noopener" class="text-accent-deep hover:underline">PKP Preservation Network (PN) &nearr;</a></li>
									{/if}
									{if !$editorialPolicy.clockssEnabled && !$editorialPolicy.lockssEnabled && !$editorialPolicy.plnEnabled}
										<li class="text-ink-3">{translate key="plugins.themes.editorial.policy.preservationStandard"}</li>
									{/if}
								</ul>
							</div>

							<div class="min-w-0 rounded-xl border border-rule bg-paper p-3.5 space-y-2">
								<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.policy.metadataHarvesting"}</div>
								{if $editorialPolicy.oaiEnabled && $editorialPolicy.oaiUrl}
									<p class="text-xs text-ink-2">
										{translate key="plugins.themes.editorial.policy.oaiDesc"}
									</p>
									<a href="{$editorialPolicy.oaiUrl|escape}" class="inline-block font-mono text-xs text-accent-deep hover:underline break-all">
										{$editorialPolicy.oaiUrl|escape}
									</a>
								{else}
									<p class="text-xs text-ink-3">{translate key="plugins.themes.editorial.indexedPreserved"}</p>
								{/if}
							</div>
						</div>

						{if $editorialIndexingItems && $editorialIndexingItems|@count}
							<div class="flex flex-wrap gap-2 pt-1">
								{foreach from=$editorialIndexingItems item=indexer}
									{if $indexer.url}
										<a href="{$indexer.url|escape}" target="_blank" rel="noopener" class="inline-flex items-center gap-1.5 rounded-full border border-rule-2 bg-paper px-3 py-1 font-mono text-xs text-accent-deep hover:border-accent transition-colors">
											<span>{$indexer.label|escape}</span>
											<span aria-hidden="true">&nearr;</span>
										</a>
									{else}
										<span class="inline-flex items-center rounded-full border border-rule bg-paper px-3 py-1 font-mono text-xs text-ink-2">
											{$indexer.label|escape}
										</span>
									{/if}
								{/foreach}
							</div>
						{/if}
					</section>
				{/if}
			</div>

		</div>
	</div>

</div>

{include file="frontend/components/footer.tpl"}
