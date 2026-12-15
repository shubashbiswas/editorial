{**
 * plugins/themes/editorial/templates/frontend/components/navigationMenu.tpl
 *
 * Editorial navigation menu template:
 * - Deduplicates dropdown parent URLs when a visible child links to the exact same URL.
 * - Appends Verify Reviewer Certificate under Policies/For Reviewers on journals when enabled.
 *}
{if $navigationMenu}
	{assign var="isPrimaryMenu" value=($id === 'navigationPrimary' || $id === 'navigationPrimaryMobile')}
	{assign var="certVerifyUrl" value=$editorialJournalCustomPages.certificateVerify|default:""}
	{assign var="hasCertVerifyInMenu" value=false}

	{if $isPrimaryMenu && $currentContext && $certVerifyUrl}
		{assign var="normCertUrl" value=$certVerifyUrl|trim|rtrim:"/"}
		{foreach from=$navigationMenu->menuTree item=scanAssignment}
			{if !$scanAssignment->navigationMenuItem->getIsDisplayed()}
				{continue}
			{/if}
			{assign var="scanParentUrl" value=$scanAssignment->navigationMenuItem->getUrl()|default:""|trim|rtrim:"/"}
			{if $scanParentUrl === $normCertUrl || ($scanParentUrl|strstr:"/certificate/verify")}
				{assign var="hasCertVerifyInMenu" value=true}
			{/if}
			{if $scanAssignment->navigationMenuItem->getIsChildVisible()}
				{foreach from=$scanAssignment->children item=scanChild}
					{if $scanChild->navigationMenuItem->getIsDisplayed()}
						{assign var="scanChildUrl" value=$scanChild->navigationMenuItem->getUrl()|default:""|trim|rtrim:"/"}
						{if $scanChildUrl === $normCertUrl || ($scanChildUrl|strstr:"/certificate/verify")}
							{assign var="hasCertVerifyInMenu" value=true}
						{/if}
					{/if}
				{/foreach}
			{/if}
		{/foreach}
	{/if}

	{assign var="certVerifyInserted" value=false}
	<ul id="{$id|escape}" class="{$ulClass|escape} pkp_nav_list">
		{foreach key=field item=navigationMenuItemAssignment from=$navigationMenu->menuTree}
			{if !$navigationMenuItemAssignment->navigationMenuItem->getIsDisplayed()}
				{continue}
			{/if}

			{assign var="parentItem" value=$navigationMenuItemAssignment->navigationMenuItem}
			{assign var="parentUrl" value=$parentItem->getUrl()|default:""}
			{assign var="normParentUrl" value=$parentUrl|trim|rtrim:"/"}
			{assign var="hasChildren" value=($parentItem->getIsChildVisible() && $navigationMenuItemAssignment->children|@count > 0)}
			{assign var="hasDuplicateChildUrl" value=false}
			{assign var="hasForReviewersChild" value=false}
			{assign var="hasPoliciesChild" value=false}

			{if $isPrimaryMenu && $hasChildren}
				{foreach from=$navigationMenuItemAssignment->children item=chkChild}
					{if $chkChild->navigationMenuItem->getIsDisplayed()}
						{assign var="chkUrl" value=$chkChild->navigationMenuItem->getUrl()|default:""|trim|rtrim:"/"}
						{if $normParentUrl && $chkUrl === $normParentUrl}
							{assign var="hasDuplicateChildUrl" value=true}
						{/if}
						{if $chkUrl|strstr:"/for-reviewers"}
							{assign var="hasForReviewersChild" value=true}
						{/if}
						{if $chkUrl|strstr:"/policies"}
							{assign var="hasPoliciesChild" value=true}
						{/if}
					{/if}
				{/foreach}
			{/if}

			<li class="{$liClass|escape}">
				{if $hasDuplicateChildUrl}
					<a href="#editorial-submenu-{$parentItem->getId()|escape}" data-editorial-submenu-trigger>
						{$parentItem->getLocalizedTitle()}
					</a>
				{else}
					<a href="{$parentUrl|escape}">
						{$parentItem->getLocalizedTitle()}
					</a>
				{/if}

				{if $hasChildren}
					<ul>
						{foreach key=childField item=childNavigationMenuItemAssignment from=$navigationMenuItemAssignment->children}
							{if $childNavigationMenuItemAssignment->navigationMenuItem->getIsDisplayed()}
								{assign var="childUrl" value=$childNavigationMenuItemAssignment->navigationMenuItem->getUrl()|default:""}
								<li class="{$liClass|escape}">
									<a href="{$childUrl|escape}">
										{$childNavigationMenuItemAssignment->navigationMenuItem->getLocalizedTitle()}
									</a>
								</li>
								{if $isPrimaryMenu && $currentContext && $certVerifyUrl && !$hasCertVerifyInMenu && !$certVerifyInserted && ($childUrl|strstr:"/for-reviewers")}
									{assign var="certVerifyInserted" value=true}
									<li class="{$liClass|escape}">
										<a href="{$certVerifyUrl|escape}">
											{translate key="plugins.themes.editorial.footer.verifyCertificate"}
										</a>
									</li>
								{/if}
							{/if}
						{/foreach}
						{if $isPrimaryMenu && $currentContext && $certVerifyUrl && !$hasCertVerifyInMenu && !$certVerifyInserted && !$hasForReviewersChild && $hasPoliciesChild}
							{assign var="certVerifyInserted" value=true}
							<li class="{$liClass|escape}">
								<a href="{$certVerifyUrl|escape}">
									{translate key="plugins.themes.editorial.footer.verifyCertificate"}
								</a>
							</li>
						{/if}
					</ul>
				{/if}
			</li>
		{/foreach}
	</ul>
{/if}
