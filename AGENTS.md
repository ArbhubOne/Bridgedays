<!-- BEGIN:nextjs-agent-rules -->
# This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` before writing any code. Heed deprecation notices.
<!-- END:nextjs-agent-rules -->

# Bridgedays — Projektkontext

**Phase A (aktuell):** Live deployt sind statische Mocks in `public/` — `landing-mock.html` (= die Landingpage), `dashboard-mock.html`, `onboarding-mock.html`. Deploy via **Cloudflare Pages auto-deploy aus `main`** (Repo: `github.com/ArbhubOne/Bridgedays`, kein GitHub-Actions-Workflow mehr). Ein `git push origin main` = Deploy.

**Auth-Gate ist LIVE:** Die ganze Site ist während der Mock-Phase per HTTP Basic Auth geschützt — Logik + **hardcodierte Credentials** in `src/middleware.ts` (Cloudflare reicht keine ENV-Vars an die Edge-Middleware). Entfernen, sobald Impressum/Datenschutz live sind und die Site öffentlich werden darf.

**Phase B (offen):** Mocks → echte Next.js/React-Pages. Stand: `layout.tsx` (Branding/SEO) + `globals.css` (Design-Tokens) fertig, `src/app/landing.css` portiert aber **noch nicht importiert**, `page.tsx` noch Next.js-Boilerplate. Diese Migration ist uncommittet im Working Tree.

**Design-Quelle liegt AUSSERHALB des Repos:** Originale der Mocks + Strategie-Briefing in `~/Library/Mobile Documents/com~apple~CloudDocs/Claude/Travel-Scanner/` (kein Git) — v. a. `landingpage-bridgedays-curated.html` und `CLAUDE.md` (~62 KB). Wird nicht auto-geladen, ist aber les-/zugreifbar.

**Wichtig:** `public/landing-mock.html` ist inzwischen **weiterentwickelt** und ist die maßgebliche Version — nicht mehr eine bloße Kopie der `curated.html`. Enthält: Editorial-Hierarchie (dringendstes Brückentag-Fenster als Feature-Card), Hebel-Fokus (Urlaubstage→freie Tage), Tabular-Figures, Scroll-Reveal + Count-up (Vanilla-JS, reduced-motion- und `document.hidden`-sicher), Sweet-Spot-Spotlight, Social-Proof-Zeile. Bei der React-Migration ist DIESE Datei die Vorlage.

Mehr Setup-/Migrations-Details in `README.md` (teils veraltet: listet noch GitHub Actions).
