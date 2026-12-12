{**
 * plugins/themes/editorial/templates/frontend/pages/userRegisterComplete.tpl
 *
 * Editorial Tailwind v4 post-registration landing page.
 *}
{include file="frontend/components/header.tpl" isFullWidth=true hideSidebar=true}

<div class="page page_register_complete bg-paper">
	<div class="editorial-wrap py-6 sm:py-14 lg:py-20">
		<div class="mx-auto max-w-2xl rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:p-10 space-y-4 sm:space-y-6">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey=$pageTitle}
			<h1 class="font-serif text-3xl font-normal tracking-tight text-ink sm:text-4xl">
				{translate key=$pageTitle}
			</h1>
			<p class="editorial-prose text-ink-2">
				{translate key="user.login.registrationComplete.instructions"}
			</p>
			<ul class="registration_complete_actions grid gap-3 sm:grid-cols-2">
				{if array_intersect(array(PKP\security\Role::ROLE_ID_MANAGER, PKP\security\Role::ROLE_ID_SUB_EDITOR, PKP\security\Role::ROLE_ID_ASSISTANT, PKP\security\Role::ROLE_ID_REVIEWER), (array)$userRoles)}
					<li class="view_submissions">
						<a href="{url page="submissions"}" class="flex items-center justify-between rounded-xl border border-rule bg-paper px-4 py-3 text-sm font-medium text-ink hover:border-accent hover:text-accent-deep transition-colors">
							<span>{translate key="user.login.registrationComplete.manageSubmissions"}</span>
							<span aria-hidden="true">&rarr;</span>
						</a>
					</li>
				{/if}
				{if $currentContext}
					<li class="new_submission">
						<a href="{url page="submission"}" class="flex items-center justify-between rounded-xl border border-rule bg-paper px-4 py-3 text-sm font-medium text-ink hover:border-accent hover:text-accent-deep transition-colors">
							<span>{translate key="user.login.registrationComplete.newSubmission"}</span>
							<span aria-hidden="true">&rarr;</span>
						</a>
					</li>
				{/if}
				<li class="edit_profile">
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="user" op="profile"}" class="flex items-center justify-between rounded-xl border border-rule bg-paper px-4 py-3 text-sm font-medium text-ink hover:border-accent hover:text-accent-deep transition-colors">
						<span>{translate key="user.editMyProfile"}</span>
						<span aria-hidden="true">&rarr;</span>
					</a>
				</li>
				<li class="browse">
					<a href="{if $currentContext}{url context=$currentContext->getPath() router=PKP\core\PKPApplication::ROUTE_PAGE}{else}{url context="index" router=PKP\core\PKPApplication::ROUTE_PAGE}{/if}" class="flex items-center justify-between rounded-xl border border-rule bg-paper px-4 py-3 text-sm font-medium text-ink hover:border-accent hover:text-accent-deep transition-colors">
						<span>{translate key="user.login.registrationComplete.continueBrowsing"}</span>
						<span aria-hidden="true">&rarr;</span>
					</a>
				</li>
			</ul>
		</div>
	</div>
</div>

{include file="frontend/components/footer.tpl"}
