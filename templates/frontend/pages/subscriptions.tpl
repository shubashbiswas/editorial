{**
 * plugins/themes/editorial/templates/frontend/pages/subscriptions.tpl
 *
 * Editorial Tailwind v4 Subscriptions page.
 *}
{include file="frontend/components/header.tpl" pageTitle="about.subscriptions" isFullWidth=true}

<div class="page page_subscriptions bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="about.subscriptions"}
			<h1>{translate key="about.subscriptions"}</h1>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		<div class="grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[260px_minmax(0,1fr)] lg:gap-14 lg:items-start">
			{include file="frontend/components/editorial_anchor_aside.tpl"}

			<div class="min-w-0 space-y-6 sm:space-y-10" data-editorial-toc-source>
		<div class="rounded-2xl border border-rule bg-paper-2/50 p-3.5 sm:p-8 editorial-prose">
			{include file="frontend/components/subscriptionContact.tpl"}
		</div>

		<a name="subscriptionTypes"></a>
		{if $individualSubscriptionTypes|@count}
			<section class="subscriptions_institutional space-y-4">
				<h2 class="font-serif text-2xl font-medium text-ink">{translate key="about.subscriptions.individual"}</h2>
				<p class="text-sm text-ink-2">{translate key="subscriptions.individualDescription"}</p>
				<div class="overflow-x-auto">
					<table class="cmp_table">
						<thead>
							<tr>
								<th>{translate key="about.subscriptionTypes.name"}</th>
								<th>{translate key="about.subscriptionTypes.format"}</th>
								<th>{translate key="about.subscriptionTypes.duration"}</th>
								<th>{translate key="about.subscriptionTypes.cost"}</th>
							</tr>
						</thead>
						<tbody>
							{foreach from=$individualSubscriptionTypes item=subscriptionType}
								<tr>
									<td>
										<div class="subscription_name font-semibold text-ink">{$subscriptionType->getLocalizedName()|escape}</div>
										<div class="subscription_description text-xs text-ink-3 mt-1">{$subscriptionType->getLocalizedDescription()|strip_unsafe_html}</div>
									</td>
									<td>{translate key=$subscriptionType->getFormatString()}</td>
									<td>{$subscriptionType->getDurationYearsMonths()|escape}</td>
									<td class="font-mono text-xs">{$subscriptionType->getCost()|string_format:"%.2f"}&nbsp;({$subscriptionType->getCurrencyStringShort()|escape})</td>
								</tr>
							{/foreach}
						</tbody>
					</table>
				</div>
				{if $isUserLoggedIn}
					<div class="subscriptions_individual_purchase pt-2">
						<a class="action inline-flex items-center gap-2 bg-ink px-5 py-2.5 text-sm font-medium text-paper hover:bg-accent-deep transition-colors" href="{url page="user" op="purchaseSubscription" path="individual"}">
							{translate key="user.subscriptions.purchaseNewSubscription"} &rarr;
						</a>
					</div>
				{/if}
			</section>
		{/if}

		{if $institutionalSubscriptionTypes|@count}
			<section class="space-y-4">
				<h2 class="font-serif text-2xl font-medium text-ink">{translate key="about.subscriptions.institutional"}</h2>
				<p class="text-sm text-ink-2">{translate key="subscriptions.institutionalDescription"}</p>
				<div class="overflow-x-auto">
					<table class="cmp_table">
						<thead>
							<tr>
								<th>{translate key="about.subscriptionTypes.name"}</th>
								<th>{translate key="about.subscriptionTypes.format"}</th>
								<th>{translate key="about.subscriptionTypes.duration"}</th>
								<th>{translate key="about.subscriptionTypes.cost"}</th>
							</tr>
						</thead>
						<tbody>
							{foreach from=$institutionalSubscriptionTypes item=subscriptionType}
								<tr>
									<td>
										<div class="subscription_name font-semibold text-ink">{$subscriptionType->getLocalizedName()|escape}</div>
										<div class="subscription_description text-xs text-ink-3 mt-1">{$subscriptionType->getLocalizedDescription()|strip_unsafe_html}</div>
									</td>
									<td>{translate key=$subscriptionType->getFormatString()}</td>
									<td>{$subscriptionType->getDurationYearsMonths()|escape}</td>
									<td class="font-mono text-xs">{$subscriptionType->getCost()|string_format:"%.2f"}&nbsp;({$subscriptionType->getCurrencyStringShort()|escape})</td>
								</tr>
							{/foreach}
						</tbody>
					</table>
				</div>
				{if $isUserLoggedIn}
					<div class="subscriptions_institutional_purchase pt-2">
						<a class="action inline-flex items-center gap-2 bg-ink px-5 py-2.5 text-sm font-medium text-paper hover:bg-accent-deep transition-colors" href="{url page="user" op="purchaseSubscription" path="institutional"}">
							{translate key="user.subscriptions.purchaseNewSubscription"} &rarr;
						</a>
					</div>
				{/if}
			</section>
		{/if}
			</div>
		</div>
	</div>

</div>

{include file="frontend/components/footer.tpl"}
