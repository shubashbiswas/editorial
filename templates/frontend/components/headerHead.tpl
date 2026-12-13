{**
 * plugins/themes/editorial/templates/frontend/components/headerHead.tpl
 *}
<head>
	<meta charset="{$defaultCharset|escape}">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<script>{literal}
		(function(){try{var m=localStorage.getItem('editorial-color-mode');if(m==='light'||m==='dark'){document.documentElement.setAttribute('data-color-mode',m);}}catch(e){}})();
	{/literal}</script>
	<title>{$pageTitleTranslated|strip_tags|strip|escape}{if $requestedPage|escape|default:"index" != 'index'}{if $currentContext && $currentContext->getLocalizedName()} | {$currentContext->getLocalizedName()|strip_tags|strip|escape}{elseif $siteTitle} | {$siteTitle|strip_tags|strip|escape}{/if}{/if}</title>

	<link rel="preconnect" href="https://fonts.googleapis.com">
	<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
	{if $editorialFontsUrl}
		<link rel="preload" as="style" href="{$editorialFontsUrl|escape}">
		<link rel="stylesheet" href="{$editorialFontsUrl|escape}" media="print" onload="this.media='all'">
		<noscript><link rel="stylesheet" href="{$editorialFontsUrl|escape}"></noscript>
	{/if}

	{load_header context="frontend"}
	{load_stylesheet context="frontend"}
</head>
