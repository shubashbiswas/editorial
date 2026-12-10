{**
 * plugins/themes/editorial/templates/frontend/pages/purchaseInstitutionalSubscription.tpl
 *
 * Editorial Tailwind v4 Purchase Institutional Subscription form page.
 *}
{include file="frontend/components/header.tpl" pageTitle="user.subscriptions.purchaseInstitutionalSubscription" isFullWidth=true}

<div class="pkp_page_content pkp_page_purchaseInstitutionalSubscription bg-paper">
	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="user.subscriptions.purchaseInstitutionalSubscription"}
			<h1 class="page_title">
				{translate key="user.subscriptions.purchaseInstitutionalSubscription"}
			</h1>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		<div class="editorial-auth-card mx-auto max-w-3xl rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:p-8">
			{assign var="formPath" value="institutional"}
			{if $subscriptionId}
				{assign var="formPath" value="institutional"|to_array:$subscriptionId}
			{/if}
			<form class="cmp_form purchase_subscription space-y-6" method="post" id="subscriptionForm" action="{url op="payPurchaseSubscription" path=$formPath}">
				{csrf}

				{include file="common/formErrors.tpl"}

				<fieldset>
					<legend>
						{translate key="payment.subscription.purchase"}
					</legend>
					<div class="fields grid grid-cols-1 gap-4 sm:grid-cols-2">
						<div class="subscription_type">
							<label for="typeId">
								<span class="label">
									{translate key="user.subscriptions.form.typeId"}
									<span class="required" aria-hidden="true">*</span>
									<span class="pkp_screen_reader">{translate key="common.required"}</span>
								</span>
								<select name="typeId" id="typeId" required>
									{foreach name=types from=$subscriptionTypes item=subscriptionType}
										<option value="{$subscriptionType->getId()}"{if $typeId == $subscriptionType->getId()} selected{/if}>{$subscriptionType->getSummaryString()|escape}</option>
									{/foreach}
								</select>
							</label>
						</div>
						<div class="subscription_membership">
							<label for="membership">
								<span class="label">
									{translate key="user.subscriptions.form.membership"}
								</span>
								<input type="text" name="membership" id="membership" value="{$membership|escape}" aria-describedby="subscriptionMembershipDescription">
							</label>
							<p class="description mt-1 text-xs text-ink-3" id="subscriptionMembershipDescription">{translate key="user.subscriptions.form.membershipInstructions"}</p>
						</div>
						<div class="subscription_institution sm:col-span-2">
							<label for="institutionName">
								<span class="label">
									{translate key="user.subscriptions.form.institutionName"}
								</span>
								<input type="text" name="institutionName" id="institutionName" value="{$institutionName|escape}">
							</label>
						</div>
						<div class="subscription_address sm:col-span-2">
							<label for="institutionMailingAddress">
								<span class="label">
									{translate key="user.subscriptions.form.institutionMailingAddress"}
								</span>
								<textarea name="institutionMailingAddress" id="institutionMailingAddress" rows="3">{$institutionMailingAddress|escape}</textarea>
							</label>
						</div>
					</div>
				</fieldset>

				<fieldset>
					<div class="fields grid grid-cols-1 gap-4 sm:grid-cols-2">
						<div class="subscription_domain">
							<label for="domain">
								<span class="label">
									{translate key="user.subscriptions.form.domain"}
								</span>
								<input type="text" name="domain" id="domain" value="{$domain|escape}" aria-describedby="subscriptionDomainDescription">
							</label>
							<p class="description mt-1 text-xs text-ink-3" id="subscriptionDomainDescription">{translate key="user.subscriptions.form.domainInstructions"}</p>
						</div>
						<div class="subscription_ips">
							<label for="ipRanges">
								<span class="label">
									{translate key="user.subscriptions.form.ipRange"}
								</span>
								<textarea name="ipRanges" id="ipRanges" rows="3">{$ipRanges|escape}</textarea>
							</label>
							<p class="description mt-1 text-xs text-ink-3" id="subscriptionIPDescription">{translate key="user.subscriptions.form.ipRangeInstructions"}</p>
						</div>
					</div>
				</fieldset>

				<div class="buttons pt-2">
					<button class="submit w-full sm:w-auto bg-ink py-2.5 text-sm font-medium text-paper hover:bg-accent-deep transition-colors" type="submit">
						{translate key="common.continue"} &rarr;
					</button>
					<a class="cmp_button_link inline-flex items-center py-2 text-sm font-medium text-accent-deep hover:underline" href="{url page="user" op="subscriptions"}">
						{translate key="common.cancel"}
					</a>
				</div>
			</form>
		</div>
	</div>
</div>

{include file="frontend/components/footer.tpl"}
