{**
 * plugins/themes/editorial/templates/frontend/pages/submissions.tpl
 *
 * Editorial Tailwind v4 submissions & author guidelines page.
 *}
{include file="frontend/components/header.tpl" pageTitle="about.submissions" isFullWidth=true}

{assign var="hasSectionPolicies" value=false}
{foreach from=$sections item="section"}
	{if $section->getLocalizedPolicy()}
		{assign var="hasSectionPolicies" value=true}
		{break}
	{/if}
{/foreach}

<div class="page page_submissions bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="about.submissions"}

			<div class="space-y-2">
				<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
					{translate key="plugins.themes.editorial.forAuthors"}
				</div>
				<h1>
					{translate key="about.submissions"}
				</h1>
			</div>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-12">
		<div class="grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[340px_minmax(0,1fr)] lg:gap-14 lg:items-start">

			{* Sticky Left Rail: Online Submission Action & Section Navigation *}
			<aside class="editorial-sticky-aside editorial-submissions-aside lg:space-y-5 lg:max-h-[calc(100vh-7rem)] lg:overflow-y-auto">
				<div class="editorial-submissions-cta rounded-2xl border border-rule bg-accent-dark p-4 sm:p-6 text-paper space-y-4 shadow-sm">
						<div class="font-mono text-[11px] uppercase tracking-widest text-paper/70">
							{translate key="plugins.themes.editorial.submissionPortal"}
						</div>

						{if $sections|@count == 0 || $currentContext->getData('disableSubmissions')}
							<p class="text-sm leading-relaxed text-paper/85">
								{translate key="author.submit.notAccepting"}
							</p>
						{elseif $isUserLoggedIn}
							<p class="text-sm leading-relaxed text-paper/85">
								{capture assign="newSubmission"}<a href="{url page="submission"}" class="underline underline-offset-4 text-paper">{translate key="about.onlineSubmissions.newSubmission"}</a>{/capture}
								{capture assign="viewSubmissions"}<a href="{url page="submissions"}" class="underline underline-offset-4 text-paper">{translate key="about.onlineSubmissions.viewSubmissions"}</a>{/capture}
								{translate key="about.onlineSubmissions.submissionActions" newSubmission=$newSubmission viewSubmissions=$viewSubmissions}
							</p>
							<div class="flex flex-col gap-2.5 pt-1">
								<a href="{url page="submission"}" class="inline-flex items-center justify-center gap-2 rounded-lg bg-paper px-4 py-2.5 text-sm font-semibold text-accent-dark hover:bg-paper-2 transition-colors">
									<span>{translate key="about.onlineSubmissions.newSubmission"}</span>
									<span aria-hidden="true">&rarr;</span>
								</a>
								<a href="{url page="submissions"}" class="inline-flex items-center justify-center rounded-lg border border-paper/40 px-4 py-2.5 text-sm font-medium text-paper hover:bg-paper/10 transition-colors">
									{translate key="about.onlineSubmissions.viewSubmissions"}
								</a>
							</div>
						{else}
							<p class="text-sm leading-relaxed text-paper/85">
								{capture assign="login"}<a href="{url page="login"}" class="underline underline-offset-4 text-paper">{translate key="about.onlineSubmissions.login"}</a>{/capture}
								{capture assign="register"}<a href="{url page="user" op="register"}" class="underline underline-offset-4 text-paper">{translate key="about.onlineSubmissions.register"}</a>{/capture}
								{translate key="about.onlineSubmissions.registrationRequired" login=$login register=$register}
							</p>
							<div class="flex flex-wrap gap-2.5 pt-1">
								<a href="{url page="login"}" class="inline-flex flex-1 items-center justify-center rounded-lg bg-paper px-4 py-2.5 text-sm font-semibold text-accent-dark hover:bg-paper-2 transition-colors">
									{translate key="about.onlineSubmissions.login"}
								</a>
								<a href="{url page="user" op="register"}" class="inline-flex flex-1 items-center justify-center rounded-lg border border-paper/40 px-4 py-2.5 text-sm font-medium text-paper hover:bg-paper/10 transition-colors">
									{translate key="about.onlineSubmissions.register"}
								</a>
							</div>
						{/if}
					</div>

					<nav class="editorial-submissions-toc rounded-2xl border border-rule bg-paper-2 p-3.5 sm:p-5 space-y-2.5 sm:space-y-3" data-editorial-scrollspy aria-label="{translate|escape key="about.submissions"}">
						<div class="hidden font-mono text-xs font-semibold uppercase tracking-widest text-ink-3 lg:block">
							{translate key="plugins.themes.editorial.onThisPage"}
						</div>
						<ul class="editorial-submissions-toc-list space-y-1 text-sm">
							{if $editorialShowPolicySummary && $editorialPolicy}
								<li><a href="#complianceSummary" class="block py-1.5 text-ink-2 hover:text-accent-deep transition-colors">{translate key="plugins.themes.editorial.policy.preSubmitTitle"}</a></li>
							{/if}
							{if $currentContext->getLocalizedData('authorGuidelines')}
								<li><a href="#authorGuidelines" class="block py-1.5 text-ink-2 hover:text-accent-deep transition-colors">{translate key="about.authorGuidelines"}</a></li>
							{/if}
							{if $submissionChecklist}
								<li><a href="#submissionChecklist" class="block py-1.5 text-ink-2 hover:text-accent-deep transition-colors">{translate key="about.submissionPreparationChecklist"}</a></li>
							{/if}
							{if $hasSectionPolicies}
								<li><a href="#sectionPolicies" class="block py-1.5 text-ink-2 hover:text-accent-deep transition-colors">{translate key="section.sections"}</a></li>
							{/if}
							{if $currentContext->getLocalizedData('copyrightNotice')}
								<li><a href="#copyrightNotice" class="block py-1.5 text-ink-2 hover:text-accent-deep transition-colors">{translate key="about.copyrightNotice"}</a></li>
							{/if}
							{if $currentContext->getLocalizedData('privacyStatement')}
								<li><a href="#privacyStatement" class="block py-1.5 text-ink-2 hover:text-accent-deep transition-colors">{translate key="about.privacyStatement"}</a></li>
							{/if}
						</ul>
					</nav>
			</aside>

			{* Right Main Column: Compliance Summary, Guidelines, Checklist, Sections, Copyright, Privacy *}
			<div class="order-1 min-w-0 space-y-5 sm:space-y-8 lg:order-none">

				{if $editorialShowPolicySummary && $editorialPolicy}
					<section class="editorial-scroll-target rounded-2xl border border-rule bg-paper-2/50 p-3.5 sm:p-6 space-y-4" id="complianceSummary">
						<div class="flex flex-wrap items-center justify-between gap-2 border-b border-rule pb-3">
							<h2 class="font-serif text-xl sm:text-2xl font-medium text-ink">
								{translate key="plugins.themes.editorial.policy.preSubmitTitle"}
							</h2>
							<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" anchor="publication-ethics"}" class="inline-flex min-h-11 items-center font-mono text-xs uppercase tracking-wider text-accent-deep hover:underline underline-offset-4">
								{translate key="plugins.themes.editorial.policy.ethicsNav"} &rarr;
							</a>
						</div>
						<div class="grid grid-cols-1 gap-3 sm:grid-cols-2 text-sm">
							<div class="min-w-0 rounded-xl border border-rule bg-paper p-3 space-y-1">
								<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.policy.reviewMethod"}</div>
								<div class="font-medium text-ink break-words">{$editorialPolicy.reviewBadgeLabel|escape}</div>
							</div>
							<div class="min-w-0 rounded-xl border border-rule bg-paper p-3 space-y-1">
								<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="about.authorFees"}</div>
								<div class="font-medium text-ink break-words">{$editorialPolicy.apcSummary|escape}</div>
							</div>
							{if $editorialPolicy.copyrightHolderLabel || $editorialPolicy.licenseUrl}
								<div class="min-w-0 rounded-xl border border-rule bg-paper p-3 space-y-1">
									<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="submission.license"}</div>
									<div class="font-medium text-ink break-words">
										{if $editorialPolicy.copyrightHolderLabel}{$editorialPolicy.copyrightHolderLabel|escape}{/if}
										{if $editorialPolicy.licenseUrl}
											<a href="{$editorialPolicy.licenseUrl|escape}" target="_blank" rel="noopener" class="ml-1 font-mono text-xs text-accent-deep hover:underline">&nearr;</a>
										{/if}
									</div>
								</div>
							{/if}
							<div class="min-w-0 rounded-xl border border-rule bg-paper p-3 space-y-1">
								<div class="font-mono text-[11px] uppercase tracking-[0.12em] text-ink-3">{translate key="plugins.themes.editorial.policy.disclosures"}</div>
								<div class="text-xs text-ink-2 break-words">
									{if $editorialPolicy.requireAuthorCi}
										{translate key="plugins.themes.editorial.policy.ciRequiredBadge"}
									{else}
										{translate key="plugins.themes.editorial.policy.ciEncouraged"}
									{/if}
									{if $editorialPolicy.dataAvailabilitySetting && $editorialPolicy.dataAvailabilitySetting != '0'}
										&middot; {translate key="submission.dataAvailability"}
									{/if}
								</div>
							</div>
						</div>
					</section>
				{/if}

				{if $currentContext->getLocalizedData('authorGuidelines')}
					<section class="author_guidelines editorial-scroll-target rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:p-8 space-y-3.5 sm:space-y-4" id="authorGuidelines">
						<div class="flex flex-wrap items-center justify-between gap-3 border-b border-rule pb-3">
							<h2 class="font-serif text-2xl font-medium text-ink">
								{translate key="about.authorGuidelines"}
							</h2>
							{include file="frontend/components/editLink.tpl" page="management" op="settings" path="workflow" anchor="submission/instructions" sectionTitleKey="about.authorGuidelines"}
						</div>
						<div class="editorial-prose text-ink-2">
							{$editorialAuthorGuidelines|default:$currentContext->getLocalizedData('authorGuidelines')}
						</div>
					</section>
				{/if}

				{if $submissionChecklist}
					<section class="submission_checklist editorial-scroll-target rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:p-8 space-y-3.5 sm:space-y-4" id="submissionChecklist">
						<div class="flex flex-wrap items-center justify-between gap-3 border-b border-rule pb-3">
							<h2 class="font-serif text-2xl font-medium text-ink">
								{translate key="about.submissionPreparationChecklist"}
							</h2>
							{include file="frontend/components/editLink.tpl" page="management" op="settings" path="workflow" anchor="submission/instructions" sectionTitleKey="about.submissionPreparationChecklist"}
						</div>
						<div class="editorial-prose text-ink-2">
							{$submissionChecklist}
						</div>
					</section>
				{/if}

				{if $hasSectionPolicies}
					<section class="editorial-scroll-target space-y-4" id="sectionPolicies">
						<div class="border-b border-rule pb-2 font-mono text-xs font-semibold uppercase tracking-widest text-ink-3">
							{translate key="section.sections"}
						</div>
						<div class="space-y-4">
							{foreach from=$sections item="section"}
								{if $section->getLocalizedPolicy()}
									<div class="section_policy rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:p-6 space-y-3">
										<h3 class="font-serif text-xl font-medium text-ink">{$section->getLocalizedTitle()|escape}</h3>
										<div class="editorial-prose text-sm text-ink-2">
											{$section->getLocalizedPolicy()}
										</div>
										{if $isUserLoggedIn}
											{capture assign="sectionSubmissionUrl"}{url page="submission" sectionId=$section->getId()}{/capture}
											<p class="pt-1 text-sm text-accent-deep">
												{translate key="about.onlineSubmissions.submitToSection" name=$section->getLocalizedTitle()|escape url=$sectionSubmissionUrl}
											</p>
										{/if}
									</div>
								{/if}
							{/foreach}
						</div>
					</section>
				{/if}

				{if $currentContext->getLocalizedData('copyrightNotice')}
					<section class="copyright_notice editorial-scroll-target rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:p-8 space-y-3.5 sm:space-y-4" id="copyrightNotice">
						<div class="flex flex-wrap items-center justify-between gap-3 border-b border-rule pb-3">
							<h2 class="font-serif text-2xl font-medium text-ink">
								{translate key="about.copyrightNotice"}
							</h2>
							{include file="frontend/components/editLink.tpl" page="management" op="settings" path="workflow" anchor="submission/instructions" sectionTitleKey="about.copyrightNotice"}
						</div>
						<div class="editorial-prose text-ink-2">
							{$currentContext->getLocalizedData('copyrightNotice')}
						</div>
					</section>
				{/if}

				{if $currentContext->getLocalizedData('privacyStatement')}
					<section class="privacy_statement editorial-scroll-target rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:p-8 space-y-3.5 sm:space-y-4" id="privacyStatement">
						<div class="flex flex-wrap items-center justify-between gap-3 border-b border-rule pb-3">
							<h2 class="font-serif text-2xl font-medium text-ink">
								{translate key="about.privacyStatement"}
							</h2>
							{include file="frontend/components/editLink.tpl" page="management" op="settings" path="website" anchor="setup/privacy" sectionTitleKey="about.privacyStatement"}
						</div>
						<div class="editorial-prose text-ink-2">
							{$currentContext->getLocalizedData('privacyStatement')}
						</div>
					</section>
				{/if}

			</div>
		</div>
	</div>

</div>

{include file="frontend/components/footer.tpl"}
