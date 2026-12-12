{**
 * plugins/themes/editorial/templates/frontend/pages/userRegister.tpl
 *
 * Editorial split-shell registration page preserving OpenID, ORCID, reCAPTCHA, and Altcha hooks/blocks.
 *}
{include file="frontend/components/header.tpl" pageTitle="user.register" isFullWidth=true hideSidebar=true}

{assign var="siteContextId" value=PKP\core\PKPApplication::SITE_CONTEXT_ID|intval}

<div class="page page_register bg-paper sm:bg-paper-2/40 py-3 sm:py-8 lg:py-10">
	<div class="editorial-wrap">
		<div class="editorial-auth-shell editorial-auth-shell--register sm:rounded-2xl sm:border sm:border-rule sm:bg-paper sm:shadow-sm sm:overflow-hidden">

		{* Left Dark Editorial Brand Showcase *}
		<aside class="hidden lg:flex flex-col justify-between bg-accent-dark p-6 xl:p-7 text-paper border-r border-rule">
			<div class="space-y-4">
				<div class="flex items-center gap-3">
					{capture assign="regBrandName"}
						{if $currentContext}
							{$currentContext->getLocalizedAcronym()|default:$currentContext->getLocalizedName()|escape}
						{else}
							{$siteTitle|default:$applicationName|escape}
						{/if}
					{/capture}
					{assign var="regBrandName" value=$regBrandName|trim}
					<div class="editorial-mono-mark !bg-paper !text-ink shrink-0" aria-hidden="true">
						{$regBrandName|substr:0:1|upper|escape}
					</div>
					<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-paper/70">
						{translate key="plugins.themes.editorial.createAccount"}
					</div>
				</div>
				<h2 class="font-serif text-2xl font-normal leading-snug text-paper">
					{if $currentContext}
						{$currentContext->getLocalizedName()|escape}
					{else}
						{$siteTitle|escape}
					{/if}
				</h2>
				<p class="text-xs leading-relaxed text-paper/80">
					{translate key="plugins.themes.editorial.forAuthorsDesc"}
				</p>
			</div>

			<div class="space-y-2.5 border-t border-paper/15 pt-4 font-mono text-[11px] uppercase tracking-[0.1em] text-paper/65">
				<div class="flex flex-wrap items-center gap-x-4 gap-y-1.5">
					<a href="{if $currentContext}{url context=$currentContext->getPath() router=PKP\core\PKPApplication::ROUTE_PAGE}{else}{url context="index" router=PKP\core\PKPApplication::ROUTE_PAGE}{/if}" class="text-paper/85 hover:text-paper transition-colors">&larr; {translate key="navigation.home"}</a>
					<a href="{url page="login" router=PKP\core\PKPApplication::ROUTE_PAGE}" class="text-paper/85 hover:text-paper transition-colors">{translate key="user.login"}</a>
				</div>
				<div class="text-paper/45">{$editorialAccessLabel|default:"Open Access"|escape} &middot; {$editorialReviewLabel|default:"Peer Reviewed"|escape}</div>
			</div>
		</aside>

		{* Right Registration Card *}
		<div class="flex min-w-0 items-start p-0 sm:p-6 lg:p-10">
			<div class="editorial-auth-card w-full min-w-0 space-y-4">
				<div class="space-y-1.5 border-b border-rule pb-3">
					<div class="flex flex-wrap items-center justify-between gap-2">
						{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="user.register"}
						<span class="font-mono text-[11px] uppercase tracking-[0.12em] text-accent-deep">
							{translate key="plugins.themes.editorial.memberAccess"}
						</span>
					</div>
					<div class="flex flex-wrap items-baseline justify-between gap-2">
						<h1 class="font-serif text-2xl sm:text-3xl font-normal tracking-tight text-ink">
							{translate key="user.register"}
						</h1>
						<span class="text-xs text-ink-3">
							{translate key="common.requiredField"}
						</span>
					</div>
				</div>

				{call_hook name="Templates::User::Register::BeforeForm"}

				{block name="userRegisterForm"}
					<form
						class="cmp_form register space-y-4"
						id="register"
						method="post"
						action="{url op="register"}"
						role="form"
						data-show-password="{translate|escape key="plugins.themes.editorial.showPassword"}"
						data-hide-password="{translate|escape key="plugins.themes.editorial.hidePassword"}"
					>
						{if $orcidEnabled}
							{include file="form/orcidProfile.tpl"}
						{/if}

						{csrf}

						{if $source}
							<input type="hidden" name="source" value="{$source|escape}" />
						{/if}

						{include file="common/formErrors.tpl"}

						{include file="frontend/components/registrationForm.tpl"}

						{if $currentContext}
							<fieldset class="consent space-y-3">
								{if $currentContext->getData('privacyStatement')}
									<legend class="pkp_screen_reader">{translate key="user.register.form.privacyConsentLabel"}</legend>
									<div class="fields">
										<div class="optin optin-privacy">
											<label>
												<input type="checkbox" name="privacyConsent" value="1"{if $privacyConsent} checked="checked"{/if}>
												<span>
													{capture assign="privacyUrl"}{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="privacy"}{/capture}
													{translate key="user.register.form.privacyConsent" privacyUrl=$privacyUrl}
												</span>
											</label>
										</div>
									</div>
								{/if}
								<div class="fields">
									<div class="optin optin-email">
										<label>
											<input type="checkbox" name="emailConsent" value="1"{if $emailConsent} checked="checked"{/if}>
											<span>{translate key="user.register.form.emailConsent"}</span>
										</label>
									</div>
								</div>
							</fieldset>

							{assign var=contextId value=$currentContext->getId()}
							{assign var=userCanRegisterReviewer value=0}
							{foreach from=$reviewerUserGroups[$contextId] item=userGroup}
								{if $userGroup->permitSelfRegistration}
									{assign var=userCanRegisterReviewer value=$userCanRegisterReviewer+1}
								{/if}
							{/foreach}
							{if $userCanRegisterReviewer}
								<fieldset class="reviewer">
									{if $userCanRegisterReviewer > 1}
										<legend>{translate key="user.reviewerPrompt"}</legend>
										{capture assign="checkboxLocaleKey"}user.reviewerPrompt.userGroup{/capture}
									{else}
										<legend>{translate key="plugins.themes.editorial.forReviewers"}</legend>
										{capture assign="checkboxLocaleKey"}user.reviewerPrompt.optin{/capture}
									{/if}
									<div class="fields">
										<div id="reviewerOptinGroup" class="optin space-y-2">
											{foreach from=$reviewerUserGroups[$contextId] item=userGroup}
												{if $userGroup->permitSelfRegistration}
													<label>
														{assign var="userGroupId" value=$userGroup->id}
														<input type="checkbox" name="reviewerGroup[{$userGroupId}]" value="1"{if in_array($userGroupId, $userGroupIds)} checked="checked"{/if}>
														<span>{translate key=$checkboxLocaleKey userGroup=$userGroup->getLocalizedData('name')}</span>
													</label>
												{/if}
											{/foreach}
										</div>
										<div id="reviewerInterests" class="reviewer_interests">
											<label>
												<span class="label">{translate key="user.interests"}</span>
												<input type="text" name="interests" id="interests" value="{$interests|default:""|escape}">
											</label>
										</div>
									</div>
								</fieldset>
							{/if}
						{/if}

						{include file="frontend/components/registrationFormContexts.tpl"}

						{if !$currentContext}
							<div class="fields">
								<div class="reviewer_nocontext_interests">
									<label>
										<span class="label">{translate key="user.register.noContextReviewerInterests"}</span>
										<input type="text" name="interests" id="interests" value="{$interests|default:""|escape}">
									</label>
								</div>
							</div>

							{if $siteWidePrivacyStatement}
								<div class="fields">
									<div class="optin optin-privacy">
										<label>
											<input type="checkbox" name="privacyConsent[{$siteContextId}]" id="privacyConsent[{$siteContextId}]" value="1"{if $privacyConsent[$siteContextId]} checked="checked"{/if}>
											<span>
												{capture assign="privacyUrl"}{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="privacy"}{/capture}
												{translate key="user.register.form.privacyConsent" privacyUrl=$privacyUrl}
											</span>
										</label>
									</div>
								</div>
							{/if}

							<div class="fields">
								<div class="optin optin-email">
									<label>
										<input type="checkbox" name="emailConsent" value="1"{if $emailConsent} checked="checked"{/if}>
										<span>{translate key="user.register.form.emailConsent"}</span>
									</label>
								</div>
							</div>
						{/if}

						{if $recaptchaPublicKey}
							<fieldset class="recaptcha_wrapper">
								<div class="fields">
									<div class="recaptcha">
										<div class="g-recaptcha" data-sitekey="{$recaptchaPublicKey|escape}"></div>
										<label for="g-recaptcha-response" style="display:none;" hidden>Recaptcha response</label>
									</div>
								</div>
							</fieldset>
						{/if}

						{if $altchaEnabled}
							<fieldset class="altcha_wrapper">
								<div class="fields">
									<altcha-widget challengejson="{$altchaChallenge|@json_encode|escape}" floating></altcha-widget>
								</div>
							</fieldset>
						{/if}

						<div class="buttons flex-col !items-stretch sm:flex-row sm:!items-center sm:justify-between gap-3 pt-1">
							<button class="submit min-h-11 w-full sm:w-auto sm:min-w-44 justify-center rounded-lg bg-ink px-6 py-2.5 text-sm font-medium text-paper hover:bg-accent-deep transition-colors" type="submit">
								<span>{translate key="user.register"}</span>
								<span class="ml-1.5" aria-hidden="true">&rarr;</span>
							</button>

							{capture assign="rolesProfileUrl"}{url page="user" op="profile" path="roles"}{/capture}
							<div class="flex flex-wrap items-center justify-center gap-1.5 text-sm text-ink-3">
								<span>{translate key="plugins.themes.editorial.alreadyRegistered"}</span>
								<a href="{url page="login" source=$rolesProfileUrl}" class="login inline-flex min-h-11 items-center px-1 py-2 font-medium text-accent-deep hover:underline underline-offset-4">{translate key="user.login"}</a>
							</div>
						</div>
					</form>
				{/block}

				{call_hook name="Templates::User::Register::AfterForm"}
			</div>
		</div>

		</div>
	</div>
</div>

{include file="frontend/components/footer.tpl"}
