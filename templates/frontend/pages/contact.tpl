{**
 * plugins/themes/editorial/templates/frontend/pages/contact.tpl
 *
 * Editorial Tailwind v4 Contact Us page with numbered channels & editorial office card.
 *}
{include file="frontend/components/header.tpl" pageTitle="about.contact" isFullWidth=true}

<div class="page page_contact bg-paper">

	<header class="editorial-page-hero">
		<div class="editorial-wrap space-y-4">
			{include file="frontend/components/breadcrumbs.tpl" currentTitleKey="about.contact"}

			<div class="flex flex-wrap items-end justify-between gap-4">
				<div class="space-y-3">
					<div class="font-mono text-xs font-medium uppercase tracking-widest text-accent-deep">
						{translate key="plugins.themes.editorial.directChannels"}
					</div>
					<h1>{translate key="about.contact"}</h1>
				</div>

				{include file="frontend/components/editLink.tpl" page="management" op="settings" path="context" anchor="contact" sectionTitleKey="about.contact"}
			</div>
		</div>
	</header>

	<div class="editorial-wrap py-5 sm:py-10 lg:py-14">
		<div class="contact_section grid grid-cols-[minmax(0,1fr)] gap-6 sm:gap-10 lg:grid-cols-[minmax(0,1.2fr)_minmax(0,0.8fr)] lg:gap-14 lg:items-start">

			{* Direct Contact Channels *}
			<div class="min-w-0 space-y-4 sm:space-y-6">
				{assign var="channelIdx" value=0}

				{if $contactTitle || $contactName || $contactAffiliation || $contactPhone || $contactEmail}
					{assign var="channelIdx" value=$channelIdx+1}
					<section class="contact primary flex gap-3.5 rounded-2xl border border-rule bg-paper-2/50 p-3.5 sm:gap-6 sm:p-8">
						<div class="hidden font-mono text-xs font-medium text-accent-deep pt-1 sm:block">
							{$channelIdx|string_format:"%02d"}
						</div>
						<div class="min-w-0 flex-1 space-y-3">
							<h2 class="font-serif text-2xl font-medium text-ink">
								{translate key="about.contact.principalContact"}
							</h2>

							<div class="space-y-1 text-sm text-ink-2">
								{if $contactName}
									<div class="name text-base font-semibold text-ink">{$contactName|escape}</div>
								{/if}
								{if $contactTitle}
									<div class="title text-ink-2">{$contactTitle|escape}</div>
								{/if}
								{if $contactAffiliation}
									<div class="affiliation text-ink-3">{$contactAffiliation|strip_unsafe_html}</div>
								{/if}
							</div>

							<div class="flex flex-wrap items-center gap-3 pt-2 text-sm">
								{if $contactEmail}
									<div class="email inline-flex max-w-full min-w-0 items-center rounded-lg border border-rule-2 bg-paper px-3.5 py-2.5 font-medium text-accent-deep break-all">
										{mailto address=$contactEmail encode='javascript'}
									</div>
								{/if}
								{if $contactPhone}
									<div class="phone inline-flex max-w-full flex-wrap items-center gap-2 rounded-lg border border-rule bg-paper px-3.5 py-2.5 font-mono text-xs text-ink-2">
										<span class="label text-ink-3">{translate key="about.contact.phone"}:</span>
										<span class="value text-ink">{$contactPhone|escape}</span>
									</div>
								{/if}
							</div>
						</div>
					</section>
				{/if}

				{if $supportName || $supportPhone || $supportEmail}
					{assign var="channelIdx" value=$channelIdx+1}
					<section class="contact support flex gap-3.5 rounded-2xl border border-rule bg-paper-2/50 p-3.5 sm:gap-6 sm:p-8">
						<div class="hidden font-mono text-xs font-medium text-accent-deep pt-1 sm:block">
							{$channelIdx|string_format:"%02d"}
						</div>
						<div class="min-w-0 flex-1 space-y-3">
							<h2 class="font-serif text-2xl font-medium text-ink">
								{translate key="about.contact.supportContact"}
							</h2>

							{if $supportName}
								<div class="name text-base font-semibold text-ink">{$supportName|escape}</div>
							{/if}

							<div class="flex flex-wrap items-center gap-3 pt-1 text-sm">
								{if $supportEmail}
									<div class="email inline-flex max-w-full min-w-0 items-center rounded-lg border border-rule-2 bg-paper px-3.5 py-2.5 font-medium text-accent-deep break-all">
										{mailto address=$supportEmail encode='javascript'}
									</div>
								{/if}
								{if $supportPhone}
									<div class="phone inline-flex max-w-full flex-wrap items-center gap-2 rounded-lg border border-rule bg-paper px-3.5 py-2.5 font-mono text-xs text-ink-2">
										<span class="label text-ink-3">{translate key="about.contact.phone"}:</span>
										<span class="value text-ink">{$supportPhone|escape}</span>
									</div>
								{/if}
							</div>
						</div>
					</section>
				{/if}
			</div>

			{* Right Column: Mailing Address & Quick Desk Links *}
			<aside class="min-w-0 space-y-4 sm:space-y-6">
				<div class="rounded-2xl border border-rule bg-accent-dark p-4 text-paper sm:p-8 space-y-4 sm:space-y-6">
					<div class="space-y-2">
						<div class="font-mono text-[11px] uppercase tracking-[0.14em] text-paper/65">
							{translate key="plugins.themes.editorial.editorialOffice"}
						</div>
						<h3 class="font-serif text-2xl font-medium text-paper">
							{if $currentContext}
								{$currentContext->getLocalizedName()|escape}
							{else}
								{$siteTitle|escape}
							{/if}
						</h3>
					</div>

					{if $mailingAddress}
						<div class="address border-t border-paper/15 pt-5 space-y-1.5">
							<div class="font-mono text-[10px] uppercase tracking-[0.14em] text-paper/60">
								{translate key="plugins.themes.editorial.mailingAddress"}
							</div>
							<div class="text-sm leading-relaxed text-paper/85">
								{$mailingAddress|nl2br|strip_unsafe_html}
							</div>
						</div>
					{/if}

					{if $currentContext}
						<div class="border-t border-paper/15 pt-5 space-y-2.5 text-sm">
							<div class="font-mono text-[10px] uppercase tracking-[0.14em] text-paper/60">
								{translate key="plugins.themes.editorial.quickLinks"}
							</div>
							<ul class="space-y-2 text-paper/85">
								<li><a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="submissions"}" class="hover:text-paper underline underline-offset-4">{translate key="about.submissions"} &rarr;</a></li>
								<li><a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about" op="editorialMasthead"}" class="hover:text-paper underline underline-offset-4">{translate key="common.editorialMasthead"} &rarr;</a></li>
								<li><a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="about"}" class="hover:text-paper underline underline-offset-4">{translate key="about.aboutContext"} &rarr;</a></li>
							</ul>
						</div>
					{/if}
				</div>
			</aside>

		</div>
	</div>

</div>

{include file="frontend/components/footer.tpl"}
