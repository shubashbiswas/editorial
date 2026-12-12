{**
 * plugins/themes/editorial/templates/frontend/pages/userLogin.tpl
 *
 * Editorial split-shell login page preserving OpenID, reCAPTCHA, and Altcha hooks/blocks.
 *}
{include file="frontend/components/header.tpl" pageTitle="user.login" isFullWidth=true hideSidebar=true}

<div class="page page_login bg-paper sm:bg-paper-2/40 py-3 sm:py-8 lg:py-10">
	<div class="editorial-wrap">
		<div class="editorial-auth-shell editorial-auth-shell--login sm:rounded-2xl sm:border sm:border-rule sm:bg-paper sm:shadow-sm sm:overflow-hidden">

		{* Left Dark Editorial Brand Showcase *}
		<aside class="hidden lg:flex flex-col justify-between bg-accent-dark p-6 xl:p-7 text-paper border-r border-rule">
			<div class="space-y-4">
				<div class="flex items-center gap-3">
					{capture assign="loginBrandName"}
						{if $currentContext}
							{$currentContext->getLocalizedAcronym()|default:$currentContext->getLocalizedName()|escape}
						{else}
							{$siteTitle|default:$applicationName|escape}
						{/if}
					{/capture}
					{assign var="loginBrandName" value=$loginBrandName|trim}
					<div class="editorial-mono-mark !bg-paper !text-ink shrink-0" aria-hidden="true">
						{$loginBrandName|substr:0:1|upper|escape}
					</div>
					<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-paper/70">
						{translate key="plugins.themes.editorial.openAccess"} &middot; {translate key="plugins.themes.editorial.peerReviewed"}
					</div>
				</div>

				<h2 class="font-serif text-2xl font-normal leading-snug text-paper">
					{if $currentContext}
						{$currentContext->getLocalizedName()|escape}
					{else}
						{$siteTitle|escape}
					{/if}
				</h2>

				{if $currentContext && $currentContext->getLocalizedData('description')}
					<div class="prose prose-sm prose-invert max-w-md text-paper/75 line-clamp-4">
						{$currentContext->getLocalizedData('description')}
					</div>
				{else}
					<ul class="space-y-2.5 pt-1 text-xs leading-relaxed text-paper/80">
						<li class="relative pl-5 before:absolute before:left-0 before:top-2 before:h-px before:w-2.5 before:bg-gold">{translate key="plugins.themes.editorial.authorRoleFeature1"}</li>
						<li class="relative pl-5 before:absolute before:left-0 before:top-2 before:h-px before:w-2.5 before:bg-gold">{translate key="plugins.themes.editorial.authorRoleFeature2"}</li>
						<li class="relative pl-5 before:absolute before:left-0 before:top-2 before:h-px before:w-2.5 before:bg-gold">{translate key="plugins.themes.editorial.authorRoleFeature3"}</li>
					</ul>
				{/if}
			</div>

			<div class="space-y-2.5 border-t border-paper/15 pt-4 font-mono text-[11px] uppercase tracking-[0.1em] text-paper/65">
				<div class="flex flex-wrap items-center gap-x-4 gap-y-1.5">
					{if $currentContext && $currentContext->getData('printIssn')}
						<span>ISSN {$currentContext->getData('printIssn')|escape}</span>
					{/if}
					{if $currentContext && $currentContext->getData('onlineIssn')}
						<span>eISSN {$currentContext->getData('onlineIssn')|escape}</span>
					{/if}
					<a href="{if $currentContext}{url context=$currentContext->getPath() router=PKP\core\PKPApplication::ROUTE_PAGE}{else}{url context="index" router=PKP\core\PKPApplication::ROUTE_PAGE}{/if}" class="text-paper/85 hover:text-paper transition-colors">&larr; {translate key="navigation.home"}</a>
					{if $currentContext}
						<a href="{url page="about" op="submissions" router=PKP\core\PKPApplication::ROUTE_PAGE}" class="text-paper/85 hover:text-paper transition-colors">{translate key="about.submissions"}</a>
					{/if}
				</div>
				<div class="text-paper/45">{translate key="plugins.themes.editorial.builtOnOjs"}</div>
			</div>
		</aside>

		{* Right Auth Card *}
		<div class="flex min-w-0 items-center p-0 sm:p-6 lg:p-10">
			<div class="editorial-auth-card w-full min-w-0 space-y-4">
				<div class="space-y-1.5 border-b border-rule pb-3">
					<div class="flex flex-wrap items-center justify-between gap-2">
						{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="user.login"}
						<span class="font-mono text-[11px] uppercase tracking-[0.12em] text-accent-deep">
							{translate key="plugins.themes.editorial.memberAccess"}
						</span>
					</div>
					<div class="flex flex-wrap items-baseline justify-between gap-2">
						<h1 class="font-serif text-2xl sm:text-3xl font-normal tracking-tight text-ink">
							{translate key="user.login"}
						</h1>
						<span class="text-xs text-ink-3">
							{translate key="common.requiredField"}
						</span>
					</div>
				</div>

				{call_hook name="Templates::User::Login::BeforeForm"}

				{block name="userLoginForm"}
					{if $loginMessage}
						<div class="cmp_notification">
							{translate key=$loginMessage}
						</div>
					{/if}

					<form class="cmp_form login space-y-4" id="login" method="post" action="{$loginUrl}" role="form">
						{csrf}

						{if $error}
							<div class="pkp_form_error" role="alert">
								{translate key=$error reason=$reason}
							</div>
						{/if}

						<input type="hidden" name="source" value="{$source|default:""|escape}" />

						<fieldset class="fields space-y-4">
							<legend class="pkp_screen_reader">{translate key="user.login"}</legend>

							<div class="username">
								<label for="username" class="block space-y-1.5">
									<span class="label block">
										{translate key="user.usernameOrEmail"}
										<span class="required" aria-hidden="true">*</span>
										<span class="pkp_screen_reader">{translate key="common.required"}</span>
									</span>
									<input type="text" name="username" id="username" value="{$username|default:""|escape}" required aria-required="true" autocomplete="username" autofocus>
								</label>
							</div>

							<div class="password space-y-1.5">
								<div class="flex flex-wrap items-center justify-between gap-2">
									<label for="password" class="label">
										{translate key="user.password"}
										<span class="required" aria-hidden="true">*</span>
										<span class="pkp_screen_reader">{translate key="common.required"}</span>
									</label>
									<a href="{url page="login" op="lostPassword"}" class="inline-flex min-h-11 items-center px-1 py-2 text-xs font-medium text-accent-deep hover:underline underline-offset-4">
										{translate key="user.login.forgotPassword"}
									</a>
								</div>
								<div class="relative">
									<input type="password" name="password" id="password" value="{$password|default:""|escape}" password="true" maxlength="32" required aria-required="true" autocomplete="current-password" class="pr-12">
									<button
										type="button"
										data-editorial-password-toggle
										aria-controls="password"
										aria-pressed="false"
										aria-label="{translate|escape key="plugins.themes.editorial.showPassword"}"
										data-show-label="{translate|escape key="plugins.themes.editorial.showPassword"}"
										data-hide-label="{translate|escape key="plugins.themes.editorial.hidePassword"}"
										class="absolute right-0.5 top-1/2 -translate-y-1/2 inline-flex h-11 w-11 items-center justify-center rounded-md text-ink-3 hover:bg-paper-2 hover:text-ink focus-visible:outline focus-visible:outline-2 focus-visible:outline-accent cursor-pointer transition-colors"
									>
										<svg data-eye-show width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
											<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7Z"/>
											<circle cx="12" cy="12" r="3"/>
										</svg>
										<svg data-eye-hide class="hidden" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
											<path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/>
											<path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c6.5 0 10 7 10 7a13.16 13.16 0 0 1-1.67 2.68"/>
											<path d="M6.61 6.61A13.53 13.53 0 0 0 2 12s3.5 7 10 7a9.74 9.74 0 0 0 5.39-1.61"/>
											<line x1="2" y1="2" x2="22" y2="22"/>
										</svg>
									</button>
								</div>
							</div>

							<div class="remember checkbox pt-0.5">
								<label for="remember" class="min-h-11 !items-center">
									<input type="checkbox" name="remember" id="remember" value="1" class="!mt-0" {if $remember}checked="checked"{/if}>
									<span class="text-sm text-ink-2">
										{translate key="user.login.rememberUsernameAndPassword"}
									</span>
								</label>
							</div>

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

							<div class="buttons flex-col !items-stretch gap-2.5 pt-1">
								<button class="submit w-full justify-center rounded-lg bg-ink py-2.5 text-sm font-medium text-paper hover:bg-accent-deep transition-colors" type="submit">
									<span>{translate key="user.login"}</span>
									<span class="ml-1.5" aria-hidden="true">&rarr;</span>
								</button>

								{if !$disableUserReg}
									{capture assign=registerUrl}{url page="user" op="register" source=$source}{/capture}
									<div class="flex flex-wrap items-center justify-center gap-1.5 text-center text-sm text-ink-3">
										<span>{translate key="plugins.themes.editorial.newAccountPrompt"}</span>
										<a href="{$registerUrl}" class="register inline-flex items-center py-0.5 font-medium text-accent-deep hover:underline underline-offset-4">
											{translate key="user.login.registerNewAccount"}
										</a>
									</div>
								{/if}
							</div>
						</fieldset>
					</form>
				{/block}

				{call_hook name="Templates::User::Login::AfterForm"}
			</div>
		</div>

		</div>
	</div>
</div>

{include file="frontend/components/footer.tpl"}
