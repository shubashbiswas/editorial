{**
 * plugins/themes/editorial/templates/frontend/pages/purchaseIndividualSubscription.tpl
 *
 * Editorial Tailwind v4 Purchase Individual Subscription form page.
 *}
{include file="frontend/components/header.tpl" pageTitle="user.subscriptions.purchaseIndividualSubscription" isFullWidth=true}

<div class="pkp_page_content pkp_page_purchaseIndividualSubscription bg-paper">
	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="user.subscriptions.purchaseIndividualSubscription"}
			<h1>{translate key="user.subscriptions.purchaseIndividualSubscription"}</h1>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		<div class="editorial-auth-card mx-auto max-w-2xl rounded-2xl border border-rule bg-paper-2/40 p-3.5 sm:p-8">
			<form class="cmp_form purchase_subscription space-y-5" method="post" id="subscriptionForm" action="{url op="payPurchaseSubscription" path="individual"|to_array:$subscriptionId}">
				{csrf}

				<fieldset>
					<legend>
						{translate key="payment.subscription.purchase"}
					</legend>
					<div class="fields">
						<div class="subscription_type">
							<label for="typeId">
								<span class="label">
									{translate key="user.subscriptions.form.typeId"}
								</span>
								<select name="typeId" id="typeId">
									{foreach name=types from=$subscriptionTypes key=thisTypeId item=subscriptionType}
										<option value="{$thisTypeId|escape}"{if $typeId == $thisTypeId} selected{/if}>{$subscriptionType|escape}</option>
									{/foreach}
								</select>
							</label>
						</div>
						<div class="subscription_membership">
							<label for="membership">
								<span class="label">
									{translate key="user.subscriptions.form.membership"}
								</span>
								<input type="text" name="membership" id="membership" value="{$membership|escape}">
							</label>
						</div>
					</div>
				</fieldset>

				<div class="buttons pt-2">
					<button class="submit w-full sm:w-auto bg-ink py-2.5 text-sm font-medium text-paper hover:bg-accent-deep transition-colors" type="submit">
						{translate key="common.save"} &rarr;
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
