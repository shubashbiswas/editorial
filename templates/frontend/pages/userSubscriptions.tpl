{**
 * plugins/themes/editorial/templates/frontend/pages/userSubscriptions.tpl
 *
 * Editorial Tailwind v4 User Subscriptions management page.
 *}
{include file="frontend/components/header.tpl" pageTitle="user.subscriptions.mySubscriptions" isFullWidth=true}

<div class="page page_user_subscriptions bg-paper">
	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="user.subscriptions.mySubscriptions"}
			<div class="space-y-2">
				<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
					{translate key="plugins.themes.editorial.memberAccess"}
				</div>
				<h1>{translate key="user.subscriptions.mySubscriptions"}</h1>
			</div>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		<div class="grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[260px_minmax(0,1fr)] lg:gap-14 lg:items-start">
			{include file="frontend/components/editorial_anchor_aside.tpl"}

			<div class="min-w-0 space-y-6 sm:space-y-10" data-editorial-toc-source>
				<div class="rounded-2xl border border-rule bg-paper-2/50 p-3.5 sm:p-8 editorial-prose">
					{include file="frontend/components/subscriptionContact.tpl"}
				</div>

				{if $paymentsEnabled}
					<section class="my_subscription_payments space-y-4">
						<h2 class="font-serif text-2xl font-medium text-ink">{translate key="user.subscriptions.subscriptionStatus"}</h2>
						<p class="text-sm text-ink-2">{translate key="user.subscriptions.statusInformation"}</p>
						<div class="overflow-x-auto">
							<table class="cmp_table">
								<thead>
									<tr>
										<th>{translate key="user.subscriptions.status"}</th>
										<th>{translate key="user.subscriptions.statusDescription"}</th>
									</tr>
								</thead>
								<tbody>
									<tr>
										<td>{translate key="subscriptions.status.needsInformation"}</td>
										<td>{translate key="user.subscriptions.status.needsInformationDescription"}</td>
									</tr>
									<tr>
										<td>{translate key="subscriptions.status.needsApproval"}</td>
										<td>{translate key="user.subscriptions.status.needsApprovalDescription"}</td>
									</tr>
									<tr>
										<td>{translate key="subscriptions.status.awaitingManualPayment"}</td>
										<td>{translate key="user.subscriptions.status.awaitingManualPaymentDescription"}</td>
									</tr>
									<tr>
										<td>{translate key="subscriptions.status.awaitingOnlinePayment"}</td>
										<td>{translate key="user.subscriptions.status.awaitingOnlinePaymentDescription"}</td>
									</tr>
								</tbody>
							</table>
						</div>
					</section>
				{/if}

				{if $individualSubscriptionTypesExist}
					<section class="my_subscription_individual space-y-4">
						<h2 class="font-serif text-2xl font-medium text-ink">{translate key="user.subscriptions.individualSubscriptions"}</h2>
						<p class="text-sm text-ink-2">{translate key="subscriptions.individualDescription"}</p>
						{if $userIndividualSubscription}
							<div class="overflow-x-auto">
								<table class="cmp_table">
									<thead>
										<tr>
											<th>{translate key="user.subscriptions.form.typeId"}</th>
											<th>{translate key="subscriptions.status"}</th>
											{if $paymentsEnabled}
												<th></th>
											{/if}
										</tr>
									</thead>
									<tbody>
										<tr>
											<td>{$userIndividualSubscription->getSubscriptionTypeName()|escape}</td>
											<td>
												{assign var="subscriptionStatus" value=$userIndividualSubscription->getStatus()}
												{assign var="isNonExpiring" value=$userIndividualSubscription->isNonExpiring()}
												{if $paymentsEnabled && $subscriptionStatus == \APP\subscription\Subscription::SUBSCRIPTION_STATUS_AWAITING_ONLINE_PAYMENT}
													<span class="subscription_disabled font-medium text-ink-3">{translate key="subscriptions.status.awaitingOnlinePayment"}</span>
												{elseif $paymentsEnabled && $subscriptionStatus == \APP\subscription\Subscription::SUBSCRIPTION_STATUS_AWAITING_MANUAL_PAYMENT}
													<span class="subscription_disabled font-medium text-ink-3">{translate key="subscriptions.status.awaitingManualPayment"}</span>
												{elseif $subscriptionStatus != \APP\subscription\Subscription::SUBSCRIPTION_STATUS_ACTIVE}
													<span class="subscription_disabled font-medium text-ink-3">{translate key="subscriptions.inactive"}</span>
												{else}
													{if $isNonExpiring}
														<span class="font-medium text-accent-deep">{translate key="subscriptionTypes.nonExpiring"}</span>
													{else}
														{assign var="isExpired" value=$userIndividualSubscription->isExpired()}
														{if $isExpired}
															<span class="subscription_disabled font-medium text-ink-3">{translate key="user.subscriptions.expired" date=$userIndividualSubscription->getDateEnd()|date_format:$dateFormatShort}</span>
														{else}
															<span class="subscription_active font-medium text-accent-deep">{translate key="user.subscriptions.expires" date=$userIndividualSubscription->getDateEnd()|date_format:$dateFormatShort}</span>
														{/if}
													{/if}
												{/if}
											</td>
											{if $paymentsEnabled}
												<td class="space-x-2">
													{if $subscriptionStatus == \APP\subscription\Subscription::SUBSCRIPTION_STATUS_AWAITING_ONLINE_PAYMENT}
														<a class="cmp_button" href="{url op="completePurchaseSubscription" path="individual"|to_array:$userIndividualSubscription->getId()}">{translate key="user.subscriptions.purchase"}</a>
													{elseif $subscriptionStatus == \APP\subscription\Subscription::SUBSCRIPTION_STATUS_ACTIVE}
														{if !$isNonExpiring}
															<a class="cmp_button" href="{url op="payRenewSubscription" path="individual"|to_array:$userIndividualSubscription->getId()}">{translate key="user.subscriptions.renew"}</a>
														{/if}
														<a class="cmp_button" href="{url op="purchaseSubscription" path="individual"|to_array:$userIndividualSubscription->getId()}">{translate key="user.subscriptions.purchase"}</a>
													{/if}
												</td>
											{/if}
										</tr>
									</tbody>
								</table>
							</div>
						{elseif $paymentsEnabled}
							<div>
								<a class="action inline-flex items-center gap-2 bg-ink px-5 py-2.5 text-sm font-medium text-paper hover:bg-accent-deep transition-colors" href="{url op="purchaseSubscription" path="individual"}">
									{translate key="user.subscriptions.purchaseNewSubscription"} &rarr;
								</a>
							</div>
						{else}
							<p>
								<a class="font-medium text-accent-deep hover:underline" href="{url page="about" op="subscriptions" anchor="subscriptionTypes"}">
									{translate key="user.subscriptions.viewSubscriptionTypes"} &rarr;
								</a>
							</p>
						{/if}
					</section>
				{/if}

				{if $institutionalSubscriptionTypesExist}
					<section class="my_subscriptions_institutional space-y-4">
						<h2 class="font-serif text-2xl font-medium text-ink">{translate key="user.subscriptions.institutionalSubscriptions"}</h2>
						<p class="text-sm text-ink-2">
							{translate key="subscriptions.institutionalDescription"}
							{if $paymentsEnabled}
								{translate key="subscriptions.institutionalOnlinePaymentDescription"}
							{/if}
						</p>
						{if $userInstitutionalSubscriptions}
							<div class="overflow-x-auto">
								<table class="cmp_table">
									<thead>
										<tr>
											<th>{translate key="user.subscriptions.form.typeId"}</th>
											<th>{translate key="user.subscriptions.form.institutionName"}</th>
											<th>{translate key="subscriptions.status"}</th>
											{if $paymentsEnabled}
												<th></th>
											{/if}
										</tr>
									</thead>
									<tbody>
										{foreach from=$userInstitutionalSubscriptions item=userInstitutionalSubscription}
											<tr>
												<td>{$userInstitutionalSubscription->getSubscriptionTypeName()|escape}</td>
												<td>{$institutions[$userInstitutionalSubscription->getId()]->getLocalizedName()|escape}</td>
												<td>
													{assign var="subscriptionStatus" value=$userInstitutionalSubscription->getStatus()}
													{assign var="isNonExpiring" value=$userInstitutionalSubscription->isNonExpiring()}
													{if $paymentsEnabled && $subscriptionStatus == \APP\subscription\Subscription::SUBSCRIPTION_STATUS_AWAITING_ONLINE_PAYMENT}
														<span class="subscription_disabled font-medium text-ink-3">{translate key="subscriptions.status.awaitingOnlinePayment"}</span>
													{elseif $paymentsEnabled && $subscriptionStatus == \APP\subscription\Subscription::SUBSCRIPTION_STATUS_AWAITING_MANUAL_PAYMENT}
														<span class="subscription_disabled font-medium text-ink-3">{translate key="subscriptions.status.awaitingManualPayment"}</span>
													{elseif $paymentsEnabled && $subscriptionStatus == \APP\subscription\Subscription::SUBSCRIPTION_STATUS_NEEDS_APPROVAL}
														<span class="subscription_disabled font-medium text-ink-3">{translate key="subscriptions.status.needsApproval"}</span>
													{elseif $subscriptionStatus != \APP\subscription\Subscription::SUBSCRIPTION_STATUS_ACTIVE}
														<span class="subscription_disabled font-medium text-ink-3">{translate key="subscriptions.inactive"}</span>
													{else}
														{if $isNonExpiring}
															<span class="subscription_active font-medium text-accent-deep">{translate key="subscriptionTypes.nonExpiring"}</span>
														{else}
															{assign var="isExpired" value=$userInstitutionalSubscription->isExpired()}
															{if $isExpired}
																<span class="subscription_disabled font-medium text-ink-3">{translate key="user.subscriptions.expired" date=$userInstitutionalSubscription->getDateEnd()|date_format:$dateFormatShort}</span>
															{else}
																<span class="subscription_enabled font-medium text-accent-deep">{translate key="user.subscriptions.expires" date=$userInstitutionalSubscription->getDateEnd()|date_format:$dateFormatShort}</span>
															{/if}
														{/if}
													{/if}
												</td>
												{if $paymentsEnabled}
													<td class="space-x-2">
														{if $subscriptionStatus == \APP\subscription\Subscription::SUBSCRIPTION_STATUS_AWAITING_ONLINE_PAYMENT}
															<a class="cmp_button" href="{url op="completePurchaseSubscription" path="institutional"|to_array:$userInstitutionalSubscription->getId()}">{translate key="user.subscriptions.purchase"}</a>
														{elseif $subscriptionStatus == \APP\subscription\Subscription::SUBSCRIPTION_STATUS_ACTIVE}
															{if !$isNonExpiring}
																<a class="cmp_button" href="{url op="payRenewSubscription" path="institutional"|to_array:$userInstitutionalSubscription->getId()}">{translate key="user.subscriptions.renew"}</a>
															{/if}
															<a class="cmp_button" href="{url op="purchaseSubscription" path="institutional"|to_array:$userInstitutionalSubscription->getId()}">{translate key="user.subscriptions.purchase"}</a>
														{/if}
													</td>
												{/if}
											</tr>
										{/foreach}
									</tbody>
								</table>
							</div>
						{/if}
						<div>
							{if $paymentsEnabled}
								<a class="action inline-flex items-center gap-2 bg-ink px-5 py-2.5 text-sm font-medium text-paper hover:bg-accent-deep transition-colors" href="{url page="user" op="purchaseSubscription" path="institutional"}">
									{translate key="user.subscriptions.purchaseNewSubscription"} &rarr;
								</a>
							{else}
								<a class="font-medium text-accent-deep hover:underline" href="{url page="about" op="subscriptions" anchor="subscriptionTypes"}">
									{translate key="user.subscriptions.viewSubscriptionTypes"} &rarr;
								</a>
							{/if}
						</div>
					</section>
				{/if}
			</div>
		</div>
	</div>
</div>

{include file="frontend/components/footer.tpl"}
