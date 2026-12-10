# OJS 3.5 Local Workspace & Agentic Workflow Guide

This folder documents the local Laragon environment, database state, and the custom Tailwind v4 theme workflow so future coding/agent sessions can pick up immediately without re-discovering setup details.

## 1. Local Environment Snapshot

| Component | Path / Version | Notes |
| :--- | :--- | :--- |
| **Workspace** | `C:\laragon\www\ojs` | OJS `3.5.0.7` (upgraded/extracted from tarball; not a git repo) |
| **Web URL** | `http://ojs.test/` (Apache vhost) | Configured in `C:\laragon\etc\apache2\sites-enabled\auto.ojs.test.conf` |
| **PHP Runtime** | `8.5.10` NTS (`mod_fcgid`) | `C:\laragon\bin\php\php-8.5.10-nts-Win32-vs17-x64\php.ini` (`extension=ftp` enabled) |
| **Apache FastCGI** | `httpd-2.4.71` | `C:\laragon\etc\apache2\fcgid.conf` (`FcgidMaxRequestLen 2147483647`) |
| **Database** | MariaDB `11.8.10` (`u223277328_journal`) | `163` tables imported from `F:\Website\Backup\OJS 3.5.0-7\backup_u223277328_ojs.sql` |
| **Node.js / npm** | `v24.14.0` / `11.17.0` | `C:\laragon\bin\nodejs\node-v24` |
| **PHP Error Log** | `C:\laragon\tmp\php_errors.log` | Primary log for debugging PHP/OJS runtime errors |
| **Apache Logs** | `C:\laragon\bin\apache\httpd-2.4.71-261112-Win64-VS18\logs\` | `access_log` and `error_log` (`LogLevel error` in `httpd.conf`) |

## 2. Current State & Pending Local Fixes

### Completed
1. Enabled `extension=ftp` in PHP 8.5 `php.ini` so Composer's `platform_check.php` (`league/flysystem-ftp`) passes.
2. Increased `FcgidMaxRequestLen` in `fcgid.conf` to `2147483647` (~2 GiB) to match `php.ini` upload limits.
3. Imported the ~157 MiB production SQL dump into `u223277328_journal` (`163` tables, OJS `3.5.0.7`).
4. Scaffolded the Tailwind v4 theme under `plugins/themes/editorial/` and compiled `styles/dist/output.css`.

### Pending Before Full Local Preview
1. **Clear stale production cache**: `cache/frontEndCache/` and `cache/1-*.css` currently contain cached HTML/CSS referencing `https://scholarsjournal.net/...` from the backup. Clear `cache/frontEndCache/*`, `cache/t_compile/*`, `cache/t_cache/*`, and `cache/*.css` (keep `.htaccess` / folders) so OJS generates dynamic URLs for `http://ojs.test/`.
2. **Update `config.inc.php` for Windows local dev**:
   - Update `files_dir` (currently `/home/u223277328/domains/scholarsjournal.net/files`) to a local directory with forward slashes (e.g., `C:/laragon/ojs_files`) if testing submission/file downloads.
   - Review `base_url` (`http://localhost/ojs/`) vs. `http://ojs.test/` (note `.htaccess` uses `RewriteBase /`, matching `http://ojs.test/`).
3. **Reload Apache in Laragon** (if not reloaded since the `fcgid.conf` update).
4. **Enable & Activate the Editorial Theme** in OJS Dashboard:
   - **Website Settings → Plugins → Installed Plugins** → enable **Editorial Tailwind Theme**
   - **Website Settings → Appearance → Theme** → select **Editorial Tailwind Theme**

## 3. Agentic Session Checklist (For Next Session)

When starting the next prompt, follow this sequence:
1. Read `docs/agentic/theme-workflow.md` for theme file layout, CSS tokens, and OJS constraints.
1. Read `plugins/themes/editorial/theme-workflow.md` for theme file layout, CSS tokens, and OJS constraints.
2. When modifying `.tpl` or `styles/input.css`, always run `npm run build` in `plugins/themes/editorial/` (or keep `npm run dev` running).
3. Verify PHP changes with `php -l` and check `C:\laragon\tmp\php_errors.log` after testing pages.
4. Keep credentials and `.env`/database passwords out of docs and commits; `node_modules/` is ignored via `plugins/themes/editorial/.gitignore`.

## 4. Docs in This Folder

- [`README.md`](./README.md) — Environment snapshot, current status, and session handoff checklist.
- [`theme-workflow.md`](./theme-workflow.md) — Tailwind v4 + OJS 3.5 theme architecture, Smarty map, and next design tasks.
- [`plugins/themes/editorial/theme-workflow.md`](../../plugins/themes/editorial/theme-workflow.md) — Tailwind v4 + OJS 3.5 theme architecture, Smarty map, and next design tasks.
