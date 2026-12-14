/**
 * OJS Editorial Theme — WebMCP Client-Side Tool Registration
 *
 * Exposes read-only publisher, journal portfolio, and recent publication metadata
 * to browser AI agents via the W3C WebMCP imperative API
 * (document.modelContext / navigator.modelContext) from an external script for CSP safety.
 */
(function () {
  'use strict';

  function getModelContext() {
    if (document.modelContext && typeof document.modelContext.registerTool === 'function') {
      return document.modelContext;
    }
    if (navigator.modelContext && typeof navigator.modelContext.registerTool === 'function') {
      return navigator.modelContext;
    }
    return null;
  }

  function readPayload() {
    const dataEl = document.getElementById('editorialWebMcpData');
    if (!dataEl || !dataEl.textContent) {
      return null;
    }

    let payload;
    try {
      payload = JSON.parse(dataEl.textContent);
    } catch (error) {
      console.error('WebMCP context JSON parse failed:', error);
      return null;
    }

    if (!payload || typeof payload !== 'object') {
      return null;
    }

    return payload;
  }

  function formatToolResult(data) {
    return {
      content: [
        {
          type: 'text',
          text: JSON.stringify(data, null, 2)
        }
      ],
      structuredContent: data
    };
  }

  let toolsRegistered = false;

  function registerAllTools() {
    if (toolsRegistered) {
      return true;
    }

    const context = getModelContext();
    if (!context) {
      return false;
    }

    const payload = readPayload();
    if (!payload) {
      return false;
    }

    function registerSafeTool(toolDefinition) {
      try {
        Promise.resolve(context.registerTool(toolDefinition)).catch(function (error) {
          console.error('WebMCP registration failed:', error);
        });
      } catch (error) {
        console.error('WebMCP registration failed:', error);
      }
    }

    const overview = payload.overview && typeof payload.overview === 'object'
      ? payload.overview
      : null;
    const recentPublications = Array.isArray(payload.recentPublications)
      ? payload.recentPublications
      : [];

    if (overview) {
      const label = overview.publisher || overview.journalName || document.title || 'OJS Publishing Site';
      const description = overview.scope === 'journal'
        ? 'Returns live metadata for ' + label + ', including ISSN, open access policy, peer-review method, indexing, and publication counts.'
        : 'Returns an overview of ' + label + ' and its active scholarly journal portfolio.';

      registerSafeTool({
        name: 'get_journal_overview',
        description: description,
        inputSchema: {
          type: 'object',
          properties: {},
          additionalProperties: false
        },
        annotations: {
          readOnlyHint: true
        },
        execute: async function () {
          return formatToolResult(overview);
        }
      });
    }

    if (recentPublications.length > 0) {
      const publisherLabel = (overview && (overview.publisher || overview.journalName)) || document.title || 'OJS';
      registerSafeTool({
        name: 'get_recent_publications',
        description: 'Returns recently published scholarly articles on ' + publisherLabel + ', optionally filtered by journal acronym.',
        inputSchema: {
          type: 'object',
          properties: {
            journalAcronym: {
              type: 'string',
              description: 'Optional journal acronym filter (case-insensitive).'
            }
          },
          additionalProperties: false
        },
        annotations: {
          readOnlyHint: true
        },
        execute: async function (args) {
          const filter = args && typeof args.journalAcronym === 'string'
            ? args.journalAcronym.trim().toUpperCase()
            : '';
          const publications = filter
            ? recentPublications.filter(function (item) {
                return String(item.journalAcronym || '').toUpperCase() === filter;
              })
            : recentPublications;

          return formatToolResult({
            publisher: publisherLabel,
            count: publications.length,
            publications: publications
          });
        }
      });
    }

    const article = payload.article && typeof payload.article === 'object'
      ? payload.article
      : null;

    if (article) {
      registerSafeTool({
        name: 'get_article_details',
        description: 'Returns complete structured bibliographic metadata, authors, ORCID iDs, abstract, keywords, DOI, galleys, and suggested citation for the currently viewed article.',
        inputSchema: {
          type: 'object',
          properties: {},
          additionalProperties: false
        },
        annotations: {
          readOnlyHint: true
        },
        execute: async function () {
          return formatToolResult(article);
        }
      });
    }

    toolsRegistered = true;
    return true;
  }

  if (!registerAllTools() && document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', registerAllTools, { once: true });
  }
})();
