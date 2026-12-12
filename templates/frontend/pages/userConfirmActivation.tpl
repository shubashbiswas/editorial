{**
 * plugins/themes/editorial/templates/frontend/pages/userConfirmActivation.tpl
 *
 * Editorial Tailwind v4 user account activation confirmation page.
 *}
{include file="frontend/components/header.tpl" isFullWidth=true hideSidebar=true}

<div class="page user_confirm_activation bg-paper">
	<div class="editorial-wrap py-6 sm:py-14 lg:py-20">
		<div class="mx-auto max-w-lg rounded-2xl border border-rule bg-paper-2/50 p-3.5 sm:p-10 space-y-4 sm:space-y-6">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey=$pageTitle}
			<h1 class="font-serif text-3xl font-normal tracking-tight text-ink">
				{translate key=$pageTitle}
			</h1>
			<p class="editorial-prose text-ink-2">{translate key="user.login.activate.description"}</p>
			<div>
				<a href="{$activationUrl}" class="button pkp_button inline-flex items-center gap-2 bg-ink px-5 py-3 text-sm font-medium text-paper hover:bg-accent-deep transition-colors">
					{translate key="user.login.activate"} &rarr;
				</a>
			</div>
		</div>
	</div>
</div>

{include file="frontend/components/footer.tpl"}
