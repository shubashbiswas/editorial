
(() => {
  // ── 1. Mobile navigation drawer ───────────────────────────────
  const toggleBtn = document.querySelector('[data-editorial-menu-toggle]');
  const closeBtn = document.querySelector('[data-editorial-menu-close]');
  const mobileDrawer = document.querySelector('[data-editorial-mobile-nav]');

  const getFocusableInDrawer = () => {
    if (!mobileDrawer) return [];
    return Array.from(
      mobileDrawer.querySelectorAll('a[href], button:not([disabled]), input:not([disabled]), [tabindex]:not([tabindex="-1"])')
    ).filter((el) => el.offsetParent !== null);
  };

  const setMobileMenuOpen = (isOpen) => {
    if (!mobileDrawer) return;
    mobileDrawer.classList.toggle('hidden', !isOpen);
    document.body.classList.toggle('overflow-hidden', isOpen);
    if (toggleBtn) toggleBtn.setAttribute('aria-expanded', String(isOpen));
    if (isOpen && closeBtn) closeBtn.focus();
    else if (!isOpen && toggleBtn) toggleBtn.focus();
  };

  if (toggleBtn && mobileDrawer) {
    toggleBtn.addEventListener('click', () => {
      const expanded = toggleBtn.getAttribute('aria-expanded') === 'true';
      setMobileMenuOpen(!expanded);
    });
  }
  if (closeBtn && mobileDrawer) {
    closeBtn.addEventListener('click', () => setMobileMenuOpen(false));
  }
  if (mobileDrawer) {
    mobileDrawer.addEventListener('keydown', (e) => {
      if (e.key !== 'Tab' || mobileDrawer.classList.contains('hidden')) return;
      const focusable = getFocusableInDrawer();
      if (!focusable.length) return;
      const first = focusable[0];
      const last = focusable[focusable.length - 1];
      if (e.shiftKey && document.activeElement === first) {
        e.preventDefault();
        last.focus();
      } else if (!e.shiftKey && document.activeElement === last) {
        e.preventDefault();
        first.focus();
      }
    });

    mobileDrawer.addEventListener('click', (e) => {
      const submenuTrigger = e.target.closest('a[data-editorial-submenu-trigger]');
      if (submenuTrigger) {
        e.preventDefault();
        const li = submenuTrigger.closest('li');
        if (li) {
          const open = li.classList.toggle('is-open');
          const subBtn = li.querySelector(':scope > .editorial-mobile-sub-toggle');
          if (subBtn) {
            subBtn.setAttribute('aria-expanded', String(open));
            subBtn.textContent = open ? '−' : '+';
          }
        }
        return;
      }
      const link = e.target.closest('a[href^="#"]');
      if (link) setMobileMenuOpen(false);
    });
  }

  // Collapse mobile submenus by default behind +/- accordion toggles
  document.querySelectorAll('.editorial-mobile-primary-nav > li, .editorial-mobile-user-nav > li').forEach((item) => {
    const submenu = item.querySelector(':scope > ul');
    const trigger = item.querySelector(':scope > a');
    if (!submenu || !trigger) return;

    const btn = document.createElement('button');
    btn.type = 'button';
    btn.className = 'editorial-mobile-sub-toggle';
    btn.setAttribute('aria-expanded', 'false');
    btn.setAttribute('aria-label', `${trigger.textContent.trim()} submenu`);
    btn.textContent = '+';

    btn.addEventListener('click', () => {
      const open = item.classList.toggle('is-open');
      btn.setAttribute('aria-expanded', String(open));
      btn.textContent = open ? '−' : '+';
    });

    trigger.after(btn);
  });

  // ── 2. Desktop submenus & active nav link ─────────────────────
  document.querySelectorAll('.editorial-nav-list > li, .editorial-util-user-nav > li').forEach((item) => {
    const submenu = item.querySelector(':scope > ul');
    const trigger = item.querySelector(':scope > a');
    if (!submenu || !trigger) return;

    item.classList.add('has-sub');
    trigger.setAttribute('aria-haspopup', 'true');
    trigger.setAttribute('aria-expanded', 'false');

    trigger.addEventListener('keydown', (e) => {
      if (e.key === 'Escape') {
        item.classList.remove('is-open');
        trigger.setAttribute('aria-expanded', 'false');
      }
    });

    if (trigger.hasAttribute('data-editorial-lang-trigger') || trigger.hasAttribute('data-editorial-submenu-trigger')) {
      trigger.addEventListener('click', (e) => {
        e.preventDefault();
        e.stopPropagation();
        const wasOpen = item.classList.contains('is-open');
        document.querySelectorAll('.editorial-nav-list > li.is-open, .editorial-util-user-nav > li.is-open').forEach((other) => {
          if (other !== item) {
            other.classList.remove('is-open');
            const otherLink = other.querySelector(':scope > a');
            if (otherLink) otherLink.setAttribute('aria-expanded', 'false');
          }
        });
        const isOpen = !wasOpen;
        item.classList.toggle('is-open', isOpen);
        trigger.setAttribute('aria-expanded', String(isOpen));
      });
    }
  });

  document.addEventListener('click', (e) => {
    document.querySelectorAll('.editorial-nav-list > li.is-open, .editorial-util-user-nav > li.is-open').forEach((item) => {
      if (!item.contains(e.target)) {
        item.classList.remove('is-open');
        const link = item.querySelector(':scope > a');
        if (link) link.setAttribute('aria-expanded', 'false');
      }
    });
  });

  const stripIndexPhp = (pathname) => pathname.replace(/^\/index\.php(?=\/|$)/i, '') || '/';

  const normalizeComparablePath = (href, originHome = '') => {
    if (!href || href.startsWith('#') || href.startsWith('javascript:')) return '';
    try {
      const parsed = new URL(href, window.location.origin);
      const rawPath = stripIndexPhp(parsed.pathname).replace(/\/+$/, '') || '/';
      if (parsed.origin !== window.location.origin) {
        if (!originHome || (rawPath !== originHome && !rawPath.startsWith(`${originHome}/`))) {
          return '';
        }
      }
      if (originHome && rawPath === `${originHome}/index`) {
        return originHome;
      }
      return rawPath;
    } catch {
      return '';
    }
  };

  const homeAnchor = document.querySelector('[data-editorial-home-link]');
  const rawHome = homeAnchor ? normalizeComparablePath(homeAnchor.getAttribute('href') || '') : '';
  const homePath = rawHome ? (rawHome.replace(/\/index$/i, '') || '/') : '';
  const currentPath = normalizeComparablePath(window.location.href, homePath);

  const scoreMatch = (targetPath) => {
    if (!targetPath || !currentPath) return -1;
    if (currentPath === targetPath) return targetPath.length + 100000;
    if (homePath && targetPath === homePath && currentPath === `${homePath}/index`) {
      return targetPath.length + 100000;
    }
    if (targetPath !== homePath && targetPath !== '/' && currentPath.startsWith(`${targetPath}/`)) {
      return targetPath.length;
    }
    return -1;
  };

  const markContainerActiveLinks = (containerSelector, options = {}) => {
    const { markTopParent = true, exactOnly = false, autoOpenMobileParent = false } = options;
    document.querySelectorAll(containerSelector).forEach((container) => {
      const anchors = Array.from(container.querySelectorAll('a[href]'));
      if (!anchors.length) return;

      let bestScore = -1;
      const bestAnchors = [];
      anchors.forEach((anchor) => {
        const targetPath = normalizeComparablePath(anchor.getAttribute('href') || '', homePath);
        const s = scoreMatch(targetPath);
        if (exactOnly && s < 100000) return;
        if (s > bestScore) {
          bestScore = s;
          bestAnchors.length = 0;
          bestAnchors.push(anchor);
        } else if (s > -1 && s === bestScore) {
          bestAnchors.push(anchor);
        }
      });

      if (bestScore < 0) return;

      bestAnchors.forEach((activeAnchor) => {
        activeAnchor.classList.add('is-active');
        if (bestScore >= 100000) {
          activeAnchor.setAttribute('aria-current', 'page');
        }
        const topItem = activeAnchor.closest(`${containerSelector} > li`);
        if (topItem) {
          const topAnchor = topItem.querySelector(':scope > a');
          if (markTopParent && topAnchor && topAnchor !== activeAnchor) {
            topAnchor.classList.add('is-active');
          }
          if (autoOpenMobileParent && activeAnchor.closest('ul') !== container) {
            topItem.classList.add('is-open');
            const toggle = topItem.querySelector(':scope > .editorial-mobile-sub-toggle');
            if (toggle) {
              toggle.setAttribute('aria-expanded', 'true');
              toggle.textContent = '−';
            }
          }
        }
      });
    });
  };

  if (homeAnchor && homePath && currentPath === homePath) {
    homeAnchor.setAttribute('aria-current', 'page');
  }

  markContainerActiveLinks('.editorial-nav-list', { markTopParent: true });
  markContainerActiveLinks('.editorial-mobile-primary-nav', { markTopParent: true, autoOpenMobileParent: true });
  markContainerActiveLinks('.editorial-mobile-user-nav', { markTopParent: true, autoOpenMobileParent: true });
  markContainerActiveLinks('.editorial-util', { markTopParent: true });
  markContainerActiveLinks('.editorial-footer ul', { markTopParent: false });

  // ── 3. Header Search Overlay & Sidebar Resources Drawer ───────
  const sidebarDrawer = document.querySelector('[data-editorial-sidebar-drawer]');
  const sidebarToggleBtn = document.querySelector('[data-editorial-sidebar-toggle]');
  const sidebarCloseBtns = document.querySelectorAll('[data-editorial-sidebar-close]');

  const getFocusableInSidebar = () => {
    if (!sidebarDrawer) return [];
    return Array.from(
      sidebarDrawer.querySelectorAll('a[href], button:not([disabled]), input:not([disabled]), select:not([disabled]), [tabindex]:not([tabindex="-1"])')
    ).filter((el) => el.offsetParent !== null);
  };

  const setSidebarDrawerOpen = (isOpen) => {
    if (!sidebarDrawer) return;
    sidebarDrawer.classList.toggle('hidden', !isOpen);
    document.body.classList.toggle('overflow-hidden', isOpen);
    if (sidebarToggleBtn) sidebarToggleBtn.setAttribute('aria-expanded', String(isOpen));
    if (isOpen) {
      const closeBtnEl = sidebarDrawer.querySelector('button[data-editorial-sidebar-close]');
      if (closeBtnEl) closeBtnEl.focus();
      requestAnimationFrame(() => window.dispatchEvent(new Event('resize')));
    } else if (sidebarToggleBtn) {
      sidebarToggleBtn.focus();
    }
  };

  if (sidebarToggleBtn && sidebarDrawer) {
    sidebarToggleBtn.addEventListener('click', () => {
      const expanded = sidebarToggleBtn.getAttribute('aria-expanded') === 'true';
      setSidebarDrawerOpen(!expanded);
    });
  }
  sidebarCloseBtns.forEach((btn) => btn.addEventListener('click', () => setSidebarDrawerOpen(false)));
  if (sidebarDrawer) {
    sidebarDrawer.addEventListener('keydown', (e) => {
      if (e.key !== 'Tab' || sidebarDrawer.classList.contains('hidden')) return;
      const focusable = getFocusableInSidebar();
      if (!focusable.length) return;
      const first = focusable[0];
      const last = focusable[focusable.length - 1];
      if (e.shiftKey && document.activeElement === first) {
        e.preventDefault();
        last.focus();
      } else if (!e.shiftKey && document.activeElement === last) {
        e.preventDefault();
        first.focus();
      }
    });
  }

  const searchOverlay = document.querySelector('[data-editorial-search-overlay]');
  const searchInput = document.querySelector('[data-editorial-search-input]');
  const searchTriggers = document.querySelectorAll('[data-editorial-search-trigger]');
  const searchClose = document.querySelector('[data-editorial-search-close]');

  const setSearchOpen = (isOpen) => {
    if (!searchOverlay) return;
    searchOverlay.classList.toggle('hidden', !isOpen);
    if (isOpen && searchInput) requestAnimationFrame(() => searchInput.focus());
  };

  searchTriggers.forEach((trigger) => {
    trigger.addEventListener('click', (e) => {
      if (e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
      e.preventDefault();
      setSearchOpen(true);
    });
  });
  if (searchClose) searchClose.addEventListener('click', () => setSearchOpen(false));
  if (searchOverlay) {
    searchOverlay.addEventListener('click', (e) => {
      if (e.target === searchOverlay) setSearchOpen(false);
    });
  }

  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
      if (searchOverlay && !searchOverlay.classList.contains('hidden')) setSearchOpen(false);
      if (mobileDrawer && !mobileDrawer.classList.contains('hidden')) setMobileMenuOpen(false);
      if (sidebarDrawer && !sidebarDrawer.classList.contains('hidden')) setSidebarDrawerOpen(false);
      return;
    }

    if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'k') {
      e.preventDefault();
      setSearchOpen(true);
      return;
    }

    const activeTag = document.activeElement ? document.activeElement.tagName : '';
    const isEditable = ['INPUT', 'TEXTAREA', 'SELECT'].includes(activeTag) ||
      (document.activeElement && document.activeElement.isContentEditable);
    if (e.key === '/' && !isEditable) {
      e.preventDefault();
      setSearchOpen(true);
    }
  });

  // ── 4. Sticky Header Offset, Shared Auto-TOC & Scroll Spy ────
  const masthead = document.getElementById('headerNavigationContainer');
  let lastHeaderHeight = 0;
  const syncStickyHeaderHeight = () => {
    if (!masthead) return;
    const h = Math.ceil(masthead.getBoundingClientRect().height);
    if (h > 0 && h !== lastHeaderHeight) {
      lastHeaderHeight = h;
      document.documentElement.style.setProperty('--editorial-header-h', `${h}px`);
    }
  };
  syncStickyHeaderHeight();
  window.addEventListener('resize', syncStickyHeaderHeight, { passive: true });
  if (masthead && typeof ResizeObserver !== 'undefined') {
    new ResizeObserver(syncStickyHeaderHeight).observe(masthead);
  }

  const bindScrollSpy = (entries) => {
    if (!entries.length) return;
    let rafPending = false;
    const updateActive = () => {
      rafPending = false;
      const offset = (lastHeaderHeight || (masthead ? masthead.getBoundingClientRect().height : 76)) + 64;
      let current = entries[0];
      for (const entry of entries) {
        if (entry.heading.getBoundingClientRect().top <= offset) {
          current = entry;
        }
      }
      entries.forEach(({ link }) => link.classList.toggle('is-on', link === current?.link));
    };
    const onScroll = () => {
      if (rafPending) return;
      rafPending = true;
      requestAnimationFrame(updateActive);
    };
    window.addEventListener('scroll', onScroll, { passive: true });
    updateActive();
  };

  const buildToc = (sourceEl, listEl, selector = 'h2, h3') => {
    if (!sourceEl || !listEl) return [];
    const headings = Array.from(sourceEl.querySelectorAll(selector)).filter((h) => {
      return !h.classList.contains('pkp_screen_reader') && h.textContent.trim().length > 0;
    });
    if (!headings.length) {
      const aside = listEl.closest('aside');
      if (aside) {
        aside.classList.add('hidden');
        const grid = aside.parentElement;
        if (grid && listEl.hasAttribute('data-editorial-auto-toc')) {
          grid.classList.add('!grid-cols-[minmax(0,1fr)]');
        } else if (grid && listEl.id === 'editorialTocList') {
          grid.classList.add('editorial-art-body--no-toc');
        }
      }
      return [];
    }

    const links = [];
    headings.forEach((heading, idx) => {
      if (!heading.id) {
        const slug = heading.textContent.trim().toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
        heading.id = slug ? `sec-${slug}-${idx}` : `sec-${idx}`;
      }
      const link = document.createElement('a');
      link.href = `#${heading.id}`;
      link.textContent = heading.textContent.trim();
      if (listEl.tagName === 'UL') {
        const li = document.createElement('li');
        li.appendChild(link);
        listEl.appendChild(li);
      } else {
        listEl.appendChild(link);
      }
      links.push({ heading, link });
    });

    bindScrollSpy(links);
    return links;
  };

  // Article reading progress bar + TOC
  const artBar = document.getElementById('editorialArtBar');
  const artContent = document.getElementById('editorialArtContent');
  const artTocList = document.getElementById('editorialTocList');
  if (artContent && artTocList) {
    buildToc(artContent, artTocList, 'h2.editorial-toc-heading, h2.label');
  }
  if (artBar && artContent) {
    let progressRaf = false;
    const updateProgress = () => {
      progressRaf = false;
      const rect = artContent.getBoundingClientRect();
      const total = Math.max(1, artContent.offsetHeight - window.innerHeight * 0.6);
      const passed = Math.min(total, Math.max(0, -rect.top + 120));
      artBar.style.width = `${Math.round((passed / total) * 100)}%`;
    };
    const onProgressScroll = () => {
      if (progressRaf) return;
      progressRaf = true;
      requestAnimationFrame(updateProgress);
    };
    window.addEventListener('scroll', onProgressScroll, { passive: true });
    updateProgress();
  }

  // Generic Auto "On This Page" TOC (About, Privacy, Information, Masthead, History, Subscriptions, ORCID)
  const autoTocNav = document.querySelector('[data-editorial-auto-toc]');
  const autoTocSource = document.querySelector('[data-editorial-toc-source]');
  if (autoTocNav && autoTocSource) {
    buildToc(autoTocSource, autoTocNav, 'h2, h3');
  }

  // Static anchor link scroll spy (e.g. Submissions left rail)
  document.querySelectorAll('[data-editorial-scrollspy]').forEach((navEl) => {
    const entries = [];
    navEl.querySelectorAll('a[href^="#"]').forEach((link) => {
      const targetId = link.getAttribute('href').slice(1);
      const target = targetId ? document.getElementById(targetId) : null;
      if (target) entries.push({ heading: target, link });
    });
    bindScrollSpy(entries);
  });

  // ── 5. Article Cite & Share Rail Actions ──────────────────────
  const citeBtn = document.querySelector('[data-editorial-cite-btn]');
  const fallbackCiteBox = document.querySelector('[data-editorial-fallback-cite]');
  if (citeBtn) {
    citeBtn.addEventListener('click', () => {
      const target = document.getElementById('citationOutput') || document.querySelector('.editorial-details-plugins .citation');
      if (target) {
        target.scrollIntoView({ behavior: 'smooth', block: 'center' });
        const fmtBtn = document.querySelector('[aria-controls="cslCitationFormats"]');
        if (fmtBtn && fmtBtn.getAttribute('aria-expanded') !== 'true') {
          fmtBtn.click();
        }
        return;
      }
      if (fallbackCiteBox) {
        const isHidden = fallbackCiteBox.classList.toggle('hidden');
        citeBtn.setAttribute('aria-expanded', String(!isHidden));
      }
    });
  }

  const copyToClipboard = async (text, onSuccess, fallbackPrompt) => {
    const cleanText = String(text || '').trim();
    if (!cleanText) return;
    try {
      await navigator.clipboard.writeText(cleanText);
      if (typeof onSuccess === 'function') onSuccess();
    } catch {
      window.prompt(fallbackPrompt || 'Copy text:', cleanText);
    }
  };

  const bindCopyTrigger = (btn, getText, labelTarget = btn) => {
    if (!btn || !labelTarget) return;
    const defaultLabel = btn.getAttribute('data-copy-label') || labelTarget.textContent || 'Copy';
    const copiedLabel = btn.getAttribute('data-copied-label') || 'Copied';
    btn.addEventListener('click', () => {
      copyToClipboard(getText(), () => {
        labelTarget.textContent = copiedLabel;
        setTimeout(() => { labelTarget.textContent = defaultLabel; }, 2000);
      }, defaultLabel);
    });
  };

  if (fallbackCiteBox) {
    const copyFallbackBtn = fallbackCiteBox.querySelector('[data-editorial-copy-fallback]');
    const fallbackTextEl = document.getElementById('editorialFallbackCitationText');
    if (copyFallbackBtn && fallbackTextEl) {
      bindCopyTrigger(copyFallbackBtn, () => (fallbackTextEl.textContent || '').replace(/\s+/g, ' ').trim());
    }

    const cleanRis = (val) => String(val || '').replace(/[\r\n]+/g, ' ').trim();
    const cleanBib = (val) => String(val || '')
      .replace(/[\r\n]+/g, ' ')
      .replace(/\\/g, '\\textbackslash{}')
      .replace(/([{}])/g, '\\$1')
      .trim();

    const buildCitationFile = (format, meta) => {
      const safeId = String(meta.id || 'article').replace(/[^a-zA-Z0-9_-]+/g, '-');
      if (format === 'ris') {
        const lines = [
          'TY  - JOUR',
          meta.title ? `TI  - ${cleanRis(meta.title)}` : '',
          ...(Array.isArray(meta.authors) ? meta.authors.map((a) => `AU  - ${cleanRis(a)}`) : []),
          meta.year ? `PY  - ${cleanRis(meta.year)}` : '',
          meta.datePublished ? `DA  - ${cleanRis(meta.datePublished).replace(/-/g, '/')}` : '',
          meta.journal ? `JO  - ${cleanRis(meta.journal)}` : '',
          meta.volume ? `VL  - ${cleanRis(meta.volume)}` : '',
          meta.issue ? `IS  - ${cleanRis(meta.issue)}` : '',
          meta.pages ? `SP  - ${cleanRis(meta.pages)}` : '',
          meta.issn ? `SN  - ${cleanRis(meta.issn)}` : '',
          meta.doi ? `DO  - ${cleanRis(meta.doi)}` : '',
          meta.url ? `UR  - ${cleanRis(meta.url)}` : '',
          'ER  - ',
        ].filter(Boolean);
        return { filename: `${safeId}.ris`, mime: 'application/x-research-info-systems;charset=utf-8', content: `${lines.join('\r\n')}\r\n` };
      }

      const authorsBib = Array.isArray(meta.bibAuthors) && meta.bibAuthors.length
        ? meta.bibAuthors.map((a) => cleanBib(a)).join(' and ')
        : cleanBib(meta.journal || '');
      const bibFields = [
        meta.title ? `  title = {${cleanBib(meta.title)}}` : '',
        authorsBib ? `  author = {${authorsBib}}` : '',
        meta.journal ? `  journal = {${cleanBib(meta.journal)}}` : '',
        meta.year ? `  year = {${cleanBib(meta.year)}}` : '',
        meta.volume ? `  volume = {${cleanBib(meta.volume)}}` : '',
        meta.issue ? `  number = {${cleanBib(meta.issue)}}` : '',
        meta.pages ? `  pages = {${cleanBib(meta.pages)}}` : '',
        meta.doi ? `  doi = {${cleanBib(meta.doi)}}` : '',
        meta.url ? `  url = {${cleanBib(meta.url)}}` : '',
      ].filter(Boolean);
      const bib = `@article{editorial_${safeId},\n${bibFields.join(',\n')}\n}\n`;
      return { filename: `${safeId}.bib`, mime: 'application/x-bibtex;charset=utf-8', content: bib };
    };

    fallbackCiteBox.querySelectorAll('[data-editorial-download-cite]').forEach((dlBtn) => {
      dlBtn.addEventListener('click', () => {
        const format = dlBtn.getAttribute('data-editorial-download-cite');
        const raw = fallbackCiteBox.getAttribute('data-editorial-fallback-cite');
        if (!format || !raw) return;
        try {
          const meta = JSON.parse(raw);
          const file = buildCitationFile(format, meta);
          const blob = new Blob([file.content], { type: file.mime });
          const blobUrl = URL.createObjectURL(blob);
          const anchor = document.createElement('a');
          anchor.href = blobUrl;
          anchor.download = file.filename;
          document.body.appendChild(anchor);
          anchor.click();
          anchor.remove();
          setTimeout(() => URL.revokeObjectURL(blobUrl), 1000);
        } catch {
          // Ignore malformed fallback payload
        }
      });
    });
  }

  const shareBtn = document.querySelector('[data-editorial-share-btn]');
  if (shareBtn) {
    const labelEl = shareBtn.querySelector('[data-share-label]');
    if (labelEl && !shareBtn.hasAttribute('data-copy-label')) {
      shareBtn.setAttribute('data-copy-label', labelEl.textContent || 'Share');
    }
    bindCopyTrigger(shareBtn, () => window.location.href, labelEl || shareBtn);
  }

  document.querySelectorAll('[data-editorial-copy-value]').forEach((btn) => {
    bindCopyTrigger(btn, () => btn.getAttribute('data-editorial-copy-value') || '');
  });

  document.querySelectorAll('[data-editorial-copy-target]').forEach((btn) => {
    const selector = btn.getAttribute('data-editorial-copy-target');
    const targetEl = selector ? document.querySelector(selector) : null;
    if (targetEl) {
      bindCopyTrigger(btn, () => (targetEl.textContent || '').replace(/\s+/g, ' ').trim());
    }
  });

  document.querySelectorAll('[data-editorial-print-btn]').forEach((btn) => {
    btn.addEventListener('click', () => window.print());
  });

  // ── 6. Issue Archive Controls (Grid/List + Year filter) ───────
  const archiveControls = document.querySelector('[data-editorial-archive-controls]');
  if (archiveControls) {
    const viewButtons = archiveControls.querySelectorAll('[data-archive-view]');
    const yearSelect = archiveControls.querySelector('[data-editorial-archive-year]');
    const countLabel = archiveControls.querySelector('[data-editorial-archive-count]');
    const issueCards = Array.from(document.querySelectorAll('[data-editorial-issue-card]'));

    viewButtons.forEach((btn) => {
      btn.addEventListener('click', () => {
        const mode = btn.getAttribute('data-archive-view');
        const isList = mode === 'list';
        document.body.classList.toggle('editorial-archive-list-mode', isList);
        viewButtons.forEach((b) => {
          const active = b === btn;
          b.classList.toggle('bg-ink', active);
          b.classList.toggle('text-paper', active);
          b.classList.toggle('text-ink-2', !active);
          b.setAttribute('aria-pressed', String(active));
        });
      });
    });

    if (yearSelect) {
      yearSelect.addEventListener('change', () => {
        const selected = yearSelect.value;
        let visible = 0;
        issueCards.forEach((card) => {
          const cardYear = card.getAttribute('data-issue-year') || '';
          const show = selected === 'all' || cardYear === selected;
          card.classList.toggle('hidden', !show);
          if (show) visible++;
        });
        if (countLabel) {
          const singular = countLabel.getAttribute('data-singular') || 'issue';
          const plural = countLabel.getAttribute('data-plural') || 'issues';
          countLabel.textContent = `${visible} ${visible === 1 ? singular : plural}`;
        }
      });
    }
  }

  // ── 7. Auth Password Visibility Toggle (Login + Progressive Register) ──
  const wirePasswordToggle = (btn, input) => {
    const showIcon = btn.querySelector('[data-eye-show]');
    const hideIcon = btn.querySelector('[data-eye-hide]');
    const showLabel = btn.getAttribute('data-show-label') || 'Show password';
    const hideLabel = btn.getAttribute('data-hide-label') || 'Hide password';

    btn.addEventListener('click', () => {
      const reveal = input.type === 'password';
      input.type = reveal ? 'text' : 'password';
      btn.setAttribute('aria-pressed', String(reveal));
      btn.setAttribute('aria-label', reveal ? hideLabel : showLabel);
      if (showIcon) showIcon.classList.toggle('hidden', reveal);
      if (hideIcon) hideIcon.classList.toggle('hidden', !reveal);
      input.focus();
    });
  };

  document.querySelectorAll('[data-editorial-password-toggle]').forEach((btn) => {
    const targetId = btn.getAttribute('aria-controls');
    const input = targetId ? document.getElementById(targetId) : null;
    if (input) wirePasswordToggle(btn, input);
  });

  const registerForm = document.getElementById('register');
  if (registerForm) {
    const showTxt = registerForm.getAttribute('data-show-password') || 'Show password';
    const hideTxt = registerForm.getAttribute('data-hide-password') || 'Hide password';
    registerForm.querySelectorAll('input[type="password"]').forEach((pwInput) => {
      if (!pwInput.id || pwInput.closest('.relative')?.querySelector('[data-editorial-password-toggle]')) return;
      const wrapper = document.createElement('div');
      wrapper.className = 'relative';
      pwInput.parentNode.insertBefore(wrapper, pwInput);
      wrapper.appendChild(pwInput);
      pwInput.classList.add('pr-11');

      const btn = document.createElement('button');
      btn.type = 'button';
      btn.setAttribute('data-editorial-password-toggle', '');
      btn.setAttribute('aria-controls', pwInput.id);
      btn.setAttribute('aria-pressed', 'false');
      btn.setAttribute('aria-label', showTxt);
      btn.setAttribute('data-show-label', showTxt);
      btn.setAttribute('data-hide-label', hideTxt);
      btn.className = 'absolute right-1.5 top-1/2 -translate-y-1/2 inline-flex h-9 w-9 items-center justify-center rounded-md text-ink-3 hover:bg-paper-2 hover:text-ink focus-visible:outline focus-visible:outline-2 focus-visible:outline-accent cursor-pointer transition-colors';
      btn.innerHTML = '<svg data-eye-show width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/></svg><svg data-eye-hide class="hidden" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"/><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c6.5 0 10 7 10 7a13.16 13.16 0 0 1-1.67 2.68"/><path d="M6.61 6.61A13.53 13.53 0 0 0 2 12s3.5 7 10 7a9.74 9.74 0 0 0 5.39-1.61"/><line x1="2" y1="2" x2="22" y2="22"/></svg>';
      wrapper.appendChild(btn);
      wirePasswordToggle(btn, pwInput);
    });
  }

  // ── 8. One-Click Copy Citation Text ─────────────────────────
  const pluginRail = document.querySelector('.editorial-details-plugins');
  const citationOut = document.getElementById('citationOutput');
  if (pluginRail && citationOut) {
    const copyLabel = pluginRail.getAttribute('data-copy-label') || 'Copy citation';
    const copiedLabel = pluginRail.getAttribute('data-copied-label') || 'Copied';
    const copyBtn = document.createElement('button');
    copyBtn.type = 'button';
    copyBtn.className = 'editorial-copy-cite-btn';
    copyBtn.textContent = copyLabel;
    copyBtn.setAttribute('data-copy-label', copyLabel);
    copyBtn.setAttribute('data-copied-label', copiedLabel);
    bindCopyTrigger(copyBtn, () => (citationOut.textContent || '').replace(/\s+/g, ' ').trim());
    citationOut.after(copyBtn);
  }

  // ── 9. Highlights Carousel Controls & Back-to-Top ─────────────
  document.querySelectorAll('.highlights').forEach((wrap) => {
    const track = wrap.querySelector('.swiper-wrapper');
    const slides = track ? track.querySelectorAll('.swiper-slide') : [];
    const prevBtn = wrap.querySelector('.swiper-button-prev');
    const nextBtn = wrap.querySelector('.swiper-button-next');
    if (!track || slides.length <= 3 || !prevBtn || !nextBtn) return;

    wrap.classList.add('is-scrollable');
    prevBtn.type = 'button';
    nextBtn.type = 'button';
    prevBtn.setAttribute('aria-label', 'Previous');
    nextBtn.setAttribute('aria-label', 'Next');
    const stepPx = () => Math.max(280, Math.round(track.clientWidth * 0.75));
    const smoothOpt = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth';
    prevBtn.addEventListener('click', () => track.scrollBy({ left: -stepPx(), behavior: smoothOpt }));
    nextBtn.addEventListener('click', () => track.scrollBy({ left: stepPx(), behavior: smoothOpt }));
  });

  const backToTopBtn = document.querySelector('[data-editorial-back-to-top]');
  if (backToTopBtn) {
    let backToTopRaf = false;
    const toggleBackToTop = () => {
      backToTopRaf = false;
      backToTopBtn.classList.toggle('hidden', window.scrollY < 420);
    };
    const onBackToTopScroll = () => {
      if (backToTopRaf) return;
      backToTopRaf = true;
      requestAnimationFrame(toggleBackToTop);
    };
    window.addEventListener('scroll', onBackToTopScroll, { passive: true });
    toggleBackToTop();
    backToTopBtn.addEventListener('click', () => {
      const behavior = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth';
      window.scrollTo({ top: 0, behavior });
    });
  }

  // ── 10. Header Dark / Light Mode Toggle & UsageStats Chart Theme ─
  const rootEl = document.documentElement;
  const darkMedia = window.matchMedia ? window.matchMedia('(prefers-color-scheme: dark)') : null;
  const isDarkActive = () => {
    const mode = rootEl.getAttribute('data-color-mode') || 'light';
    return mode === 'dark' || (mode === 'auto' && Boolean(darkMedia && darkMedia.matches));
  };

  const chartColorProbeCtx = document.createElement('canvas').getContext('2d', { willReadFrequently: true });
  const toChartRgba = (cssColor, alpha = 1) => {
    if (!chartColorProbeCtx || !cssColor) return cssColor;
    chartColorProbeCtx.clearRect(0, 0, 1, 1);
    chartColorProbeCtx.fillStyle = '#000000';
    chartColorProbeCtx.fillStyle = cssColor;
    chartColorProbeCtx.fillRect(0, 0, 1, 1);
    const [r, g, b] = chartColorProbeCtx.getImageData(0, 0, 1, 1).data;
    return alpha < 1 ? `rgba(${r}, ${g}, ${b}, ${alpha})` : `rgb(${r}, ${g}, ${b})`;
  };

  const applyEditorialChartOptions = (options) => {
    if (!options) return;
    const dark = isDarkActive();
    const styles = getComputedStyle(rootEl);
    const accentToken = styles.getPropertyValue(dark ? '--accent-deep' : '--accent').trim();
    const inkToken = styles.getPropertyValue('--ink').trim();
    const ink2Token = styles.getPropertyValue('--ink-2').trim();
    const ruleToken = styles.getPropertyValue('--rule').trim();
    const rule2Token = styles.getPropertyValue('--rule-2').trim();
    const paperToken = styles.getPropertyValue('--paper').trim();
    const paper2Token = styles.getPropertyValue('--paper-2').trim();

    const lineColor = toChartRgba(accentToken);
    const lineFill = toChartRgba(accentToken, 0.22);
    const barFill = toChartRgba(accentToken, 0.75);
    const tickColor = toChartRgba(ink2Token);
    const gridColor = toChartRgba(ruleToken, dark ? 0.65 : 0.85);
    const pointBg = toChartRgba(paper2Token);

    options.elements = options.elements || {};
    options.elements.line = options.elements.line || {};
    options.elements.line.borderColor = lineColor;
    options.elements.line.backgroundColor = lineFill;

    options.elements.bar = options.elements.bar || {};
    options.elements.bar.backgroundColor = barFill;
    options.elements.bar.borderColor = lineColor;
    options.elements.bar.borderWidth = 1;

    options.elements.point = options.elements.point || {};
    options.elements.point.borderColor = lineColor;
    options.elements.point.backgroundColor = pointBg;

    options.scales = options.scales || {};
    if (options.scales.x) {
      options.scales.x.ticks = options.scales.x.ticks || {};
      options.scales.x.ticks.color = tickColor;
      if (options.scales.x.grid && options.scales.x.grid.color !== 'transparent') {
        options.scales.x.grid.color = gridColor;
      }
    }
    if (options.scales.y) {
      options.scales.y.ticks = options.scales.y.ticks || {};
      options.scales.y.ticks.color = tickColor;
      if (options.scales.y.grid) {
        options.scales.y.grid.color = gridColor;
      }
    }

    options.plugins = options.plugins || {};
    options.plugins.tooltip = options.plugins.tooltip || {};
    options.plugins.tooltip.backgroundColor = toChartRgba(paperToken);
    options.plugins.tooltip.borderColor = toChartRgba(rule2Token);
    options.plugins.tooltip.borderWidth = 1;
    options.plugins.tooltip.titleColor = toChartRgba(inkToken);
    options.plugins.tooltip.bodyColor = tickColor;
  };

  const syncUsageStatsCharts = () => {
    const charts = window.pkpUsageStats && window.pkpUsageStats.charts
      ? Object.values(window.pkpUsageStats.charts)
      : [];
    charts.forEach((chart) => {
      const targetOptions = (chart && chart.config && chart.config.options) || (chart && chart.options);
      if (!targetOptions) return;
      applyEditorialChartOptions(targetOptions);
      if (typeof chart.update === 'function') {
        chart.update('none');
      }
    });
  };

  document.addEventListener('usageStatsChartOptions.pkp', (event) => {
    applyEditorialChartOptions(event.chartOptions);
  });
  document.addEventListener('usageStatsChartLoaded.pkp', (event) => {
    const loadedSection = event.target && event.target.closest ? event.target.closest('.downloads_chart') : null;
    if (loadedSection) {
      loadedSection.hidden = false;
    }
    syncUsageStatsCharts();
  });
  syncUsageStatsCharts();

  const hideRedundantEmptyUsageCharts = () => {
    document.querySelectorAll('.downloads_chart[data-has-viewcounter="1"]').forEach((section) => {
      const hasNotice = section.querySelector('.usageStatsUnavailable');
      if (!hasNotice) return;
      const canvas = section.querySelector('canvas.usageStatsGraph');
      const objId = canvas ? canvas.getAttribute('data-object-id') : null;
      const subData = window.pkpUsageStats && window.pkpUsageStats.data && window.pkpUsageStats.data.Submission && objId
        ? window.pkpUsageStats.data.Submission[objId]
        : null;
      const hasChartData = Boolean(subData && typeof subData.data !== 'undefined');
      if (!hasChartData) {
        section.hidden = true;
      }
    });
  };
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', hideRedundantEmptyUsageCharts);
  } else {
    hideRedundantEmptyUsageCharts();
  }

  const themeToggleBtn = document.querySelector('[data-editorial-theme-toggle]');
  if (themeToggleBtn) {
    const syncThemeButton = () => {
      const dark = isDarkActive();
      const label = dark
        ? (themeToggleBtn.getAttribute('data-light-label') || 'Switch to light mode')
        : (themeToggleBtn.getAttribute('data-dark-label') || 'Switch to dark mode');
      themeToggleBtn.setAttribute('aria-pressed', String(dark));
      themeToggleBtn.setAttribute('aria-label', label);
      themeToggleBtn.setAttribute('title', label);
    };

    syncThemeButton();
    themeToggleBtn.addEventListener('click', () => {
      const nextMode = isDarkActive() ? 'light' : 'dark';
      rootEl.setAttribute('data-color-mode', nextMode);
      try {
        localStorage.setItem('editorial-color-mode', nextMode);
      } catch {
        // Ignore storage errors in restricted browsing contexts
      }
      syncThemeButton();
      syncUsageStatsCharts();
    });

    if (darkMedia && typeof darkMedia.addEventListener === 'function') {
      darkMedia.addEventListener('change', () => {
        syncThemeButton();
        syncUsageStatsCharts();
      });
    }
  }

  // ── 11. Site-Level Recent Publications Filter ─────────────────
  const siteFilterBar = document.querySelector('[data-editorial-site-filter]');
  if (siteFilterBar) {
    const filterButtons = Array.from(siteFilterBar.querySelectorAll('[data-journal-filter]'));
    const articleCards = Array.from(document.querySelectorAll('[data-editorial-site-article]'));

    filterButtons.forEach((btn) => {
      btn.addEventListener('click', () => {
        const selected = btn.getAttribute('data-journal-filter') || 'all';
        filterButtons.forEach((b) => {
          const active = b === btn;
          b.classList.toggle('bg-ink', active);
          b.classList.toggle('text-paper', active);
          b.classList.toggle('border-ink', active);
          b.classList.toggle('bg-paper', !active);
          b.classList.toggle('text-ink-2', !active);
          b.classList.toggle('border-rule-2', !active);
          b.setAttribute('aria-pressed', String(active));
        });
        articleCards.forEach((card) => {
          const cardJournal = card.getAttribute('data-journal-path') || '';
          card.classList.toggle('hidden', selected !== 'all' && cardJournal !== selected);
        });
      });
    });
  }

  // ── 12. Issue TOC Live Filter & Reference List Filter ─────────
  document.querySelectorAll('[data-editorial-issue-toc]').forEach((tocEl) => {
    const inputEl = tocEl.querySelector('[data-editorial-issue-filter-input]');
    if (!inputEl) return;
    const clearBtn = tocEl.querySelector('[data-editorial-issue-clear]');
    const countEl = tocEl.querySelector('[data-editorial-issue-count]');
    const emptyEl = tocEl.querySelector('[data-editorial-issue-empty]');
    const sections = Array.from(tocEl.querySelectorAll('[data-editorial-issue-section]'));
    const articles = Array.from(tocEl.querySelectorAll('[data-editorial-issue-article]'));
    const totalCount = Number(countEl?.getAttribute('data-total') || articles.length);
    const countTpl = countEl?.getAttribute('data-template') || '{$visible} / {$total}';
    const initialCountText = countEl ? countEl.textContent : '';

    const applyIssueFilter = () => {
      const q = inputEl.value.trim().toLowerCase();
      let visibleCount = 0;

      articles.forEach((article) => {
        const hay = `${article.getAttribute('data-editorial-section') || ''} ${article.textContent || ''}`.toLowerCase();
        const match = q === '' || hay.includes(q);
        article.classList.toggle('hidden', !match);
        if (match) visibleCount++;
      });

      sections.forEach((section) => {
        const hasVisible = section.querySelector('[data-editorial-issue-article]:not(.hidden)') !== null;
        section.classList.toggle('hidden', !hasVisible);
      });

      if (clearBtn) {
        clearBtn.classList.toggle('hidden', q === '');
        clearBtn.classList.toggle('inline-flex', q !== '');
      }
      if (emptyEl) {
        emptyEl.classList.toggle('hidden', visibleCount > 0);
      }
      if (countEl) {
        countEl.textContent = q === ''
          ? initialCountText
          : countTpl.replace('{$visible}', String(visibleCount)).replace('{$total}', String(totalCount));
      }
    };

    inputEl.addEventListener('input', applyIssueFilter);
    if (clearBtn) {
      clearBtn.addEventListener('click', () => {
        inputEl.value = '';
        applyIssueFilter();
        inputEl.focus();
      });
    }
  });

  const refFilterInput = document.querySelector('[data-editorial-ref-filter-input]');
  const refList = document.querySelector('[data-editorial-ref-list]');
  if (refFilterInput && refList) {
    const refItems = Array.from(refList.querySelectorAll(':scope > li'));
    const refEmptyEl = document.querySelector('[data-editorial-ref-empty]');
    const refCountEl = document.querySelector('[data-editorial-ref-count]');
    const refTotal = Number(refCountEl?.getAttribute('data-total') || refItems.length);
    const initialRefCountText = refCountEl ? refCountEl.textContent : '';

    refFilterInput.addEventListener('input', () => {
      const q = refFilterInput.value.trim().toLowerCase();
      let shown = 0;
      refItems.forEach((li) => {
        const match = q === '' || (li.textContent || '').toLowerCase().includes(q);
        li.classList.toggle('hidden', !match);
        if (match) shown++;
      });
      if (refEmptyEl) refEmptyEl.classList.toggle('hidden', shown > 0);
      if (refCountEl) {
        refCountEl.textContent = q === '' ? initialRefCountText : `${shown} / ${refTotal}`;
      }
    });
  }
})();
