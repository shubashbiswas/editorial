{**
 * plugins/themes/editorial/templates/frontend/pages/orcidVerify.tpl
 *
 * Editorial Tailwind v4 ORCID verification result page.
 *}
{include file="frontend/components/header.tpl" pageTitle="orcid.verify.title" isFullWidth=true}

<div class="page page_message bg-paper">
	<div class="editorial-wrap py-6 sm:py-14 lg:py-20">
		<div class="mx-auto max-w-2xl rounded-2xl border border-rule border-l-4 border-l-accent bg-paper-2/50 p-3.5 sm:p-10 space-y-5">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="orcid.verify.title"}

			<div class="space-y-1.5 border-b border-rule pb-4">
				<div class="font-mono text-xs uppercase tracking-[0.16em] text-accent-deep">
					ORCID iD
				</div>
				<h1 class="font-serif text-3xl font-normal tracking-tight text-ink sm:text-4xl">
					{translate key="orcid.verify.title"}
				</h1>
			</div>

			<div class="description editorial-prose space-y-4 text-ink-2">
				{if $verifySuccess}
					<p>
						<span class="orcid inline-flex flex-wrap items-center gap-2 font-mono text-sm text-accent-deep">
							<a href="{$orcid|escape}" target="_blank" rel="noopener" class="inline-flex items-center gap-2 hover:underline">
								{$orcidIcon}
								<span>{$orcid|escape}</span>
							</a>
						</span>
					</p>
					<div class="orcid-success cmp_notification !mb-0 border-l-4 !border-l-accent">
						{translate key="orcid.verify.success"}
					</div>
					{if $sendSubmission}
						{if $sendSubmissionSuccess}
							<div class="orcid-success cmp_notification !mb-0 border-l-4 !border-l-accent">
								{translate key="orcid.verify.sendSubmissionToOrcid.success"}
							</div>
						{else}
							<div class="orcid-failure cmp_notification !mb-0 border-l-4 !border-l-err">
								{translate key="orcid.verify.sendSubmissionToOrcid.failure"}
							</div>
						{/if}
					{elseif $submissionNotPublished}
						<p>{translate key="orcid.verify.sendSubmissionToOrcid.notpublished"}</p>
					{/if}
					<div class="orcid-redirect font-medium text-ink">
						{translate key="orcid.verify.success.redirect" contextName=$contextName}
					</div>
				{else}
					<div class="orcid-failure cmp_notification !mb-0 border-l-4 !border-l-err">
						{if $orcidAPIError}
							{$orcidAPIError|escape}
						{/if}
						{if $invalidClient}
							{translate key="orcid.invalidClient"}
						{elseif $duplicateOrcid}
							{translate key="orcid.verify.duplicateOrcid"}
						{elseif $denied}
							{translate key="orcid.verify.denied"}
						{elseif $authFailure}
							{translate key="orcid.authFailure"}
						{else}
							{translate key="orcid.verify.failure"}
						{/if}
					</div>
					<p>{translate key="orcid.failure.contact"}</p>
				{/if}
			</div>
		</div>
	</div>
</div>

{if $verifySuccess}
	<script type="text/javascript">
		setTimeout(function() {
			window.location.href = {$currentUrl|@json_encode};
		}, 10000);
	</script>
{/if}

{include file="frontend/components/footer.tpl"}
