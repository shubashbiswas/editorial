{**
 * plugins/themes/editorial/templates/frontend/pages/aboutThisPublishingSystem.tpl
 *
 * Editorial Tailwind v4 About this Publishing System page.
 *}
{include file="frontend/components/header.tpl" pageTitle="about.aboutSoftware" isFullWidth=true}

<div class="page page_about_publishing_system bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="about.aboutSoftware"}
			<div class="space-y-2">
				<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
					Open Journal Systems
				</div>
				<h1>{translate key="about.aboutSoftware"}</h1>
			</div>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		<div class="editorial-prose max-w-3xl rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:p-10">
			<p>
				{if $currentContext}
					{translate key="about.aboutOJSJournal" ojsVersion=$appVersion contactUrl=$contactUrl}
				{else}
					{translate key="about.aboutOJSSite" ojsVersion=$appVersion}
				{/if}
			</p>
		</div>
	</div>

</div>

{include file="frontend/components/footer.tpl"}
