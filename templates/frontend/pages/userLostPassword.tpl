{**
 * plugins/themes/editorial/templates/frontend/pages/userLostPassword.tpl
 *
 * Editorial Tailwind v4 Lost Password page.
 *}
{include file="frontend/components/header.tpl" pageTitle="user.login.resetPassword" isFullWidth=true hideSidebar=true}

<div class="page page_lost_password bg-paper">
	<div class="editorial-wrap py-6 sm:py-14 lg:py-20">
		<div class="editorial-auth-card mx-auto max-w-md rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:p-10 space-y-4 sm:space-y-6">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="user.login.resetPassword"}

			<div class="space-y-2">
				<div class="font-mono text-xs uppercase tracking-[0.16em] text-accent-deep">
					{translate key="plugins.themes.editorial.memberAccess"}
				</div>
				<h1 class="font-serif text-3xl font-normal tracking-tight text-ink">
					{translate key="user.login.resetPassword"}
				</h1>
				<p class="text-sm leading-relaxed text-ink-2">
					{translate key="user.login.resetPasswordInstructions"}
				</p>
			</div>

			<form class="cmp_form lost_password space-y-5" id="lostPasswordForm" action="{url page="login" op="requestResetPassword"}" method="post" role="form">
				{csrf}
				{if $error}
					<div class="pkp_form_error">
						{translate key=$error reason=$reason}
					</div>
				{/if}

				<div class="fields">
					<div class="email">
						<label>
							<span class="label">
								{translate key="user.login.registeredEmail"}
								<span class="required" aria-hidden="true">*</span>
								<span class="pkp_screen_reader">{translate key="common.required"}</span>
							</span>
							<input type="email" name="email" id="email" value="{$email|escape}" required aria-required="true" autocomplete="email">
						</label>
					</div>

					{if $altchaEnabled}
						<fieldset class="altcha_wrapper">
							<div class="fields">
								<altcha-widget challengejson="{$altchaChallenge|@json_encode|escape}" floating></altcha-widget>
							</div>
						</fieldset>
					{/if}

					<div class="buttons">
						<button class="submit w-full justify-center bg-ink py-3 text-sm font-medium text-paper hover:bg-accent-deep transition-colors" type="submit">
							{translate key="user.login.resetPassword"} &rarr;
						</button>

						{if !$disableUserReg}
							{capture assign=registerUrl}{url page="user" op="register" source=$source}{/capture}
							<a href="{$registerUrl}" class="register">{translate key="user.login.registerNewAccount"}</a>
						{/if}
					</div>
				</div>
			</form>
		</div>
	</div>
</div>

{include file="frontend/components/footer.tpl"}
