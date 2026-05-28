# Bridgedays

Persönliches Cockpit für Brückentage. Für berufstätige Pärchen in Süddeutschland.

**Stand:** 28. Mai 2026 · Phase Setup
**Stack:** Next.js (App Router) · Supabase · Cloudflare Pages · GitHub Actions
**Domain:** bridgedays.de (bei Strato registriert)

---

## Was hier liegt

```
bridgedays/
├── public/                          # Mock-HTMLs als Übergangslösung
│   ├── landing-mock.html           # Landingpage (Tablet-Hotels-Vibe)
│   ├── onboarding-mock.html        # 5-Schritt-Onboarding (M5)
│   ├── dashboard-mock.html         # Entry + Home + Brückentag-Detail (M10)
│   └── components-sheet.html       # Framer-Komponenten-Spec
├── src/
│   ├── app/                        # Next.js App Router
│   │   └── login/page.tsx          # Login-Stub (Auth folgt)
│   ├── lib/supabase/               # Supabase Clients (Browser + Server + Middleware)
│   └── middleware.ts               # Route-Protection
├── supabase/migrations/            # DB-Schema (11 Entities aus CLAUDE.md)
├── .github/workflows/deploy.yml    # CF Pages Auto-Deploy
├── wrangler.toml                   # CF Pages Config
└── next.config.ts                  # Redirects → Mocks
```

---

## Setup — Schritte für Daniel

### 1. GitHub-Repo anlegen (5 Min)

1. Auf [github.com](https://github.com) einloggen
2. Neues Repo `bridgedays` erstellen — **privat** erstmal
3. Lokales Repo verbinden:
   ```bash
   cd /Users/daniel/code/bridgedays
   git remote add origin git@github.com:DEIN-USERNAME/bridgedays.git
   git add .
   git commit -m "chore: initial setup (Next.js + Supabase + CF Pages)"
   git branch -M main
   git push -u origin main
   ```

### 2. Supabase-Projekt anlegen (10 Min)

1. Auf [supabase.com](https://supabase.com) einloggen oder Account erstellen
2. New Project: Name `bridgedays`, Region `eu-central-1` (Frankfurt), Strong Password
3. Warten bis Projekt provisioniert ist (~2 Min)
4. **Settings → API kopieren:**
   - Project URL → `NEXT_PUBLIC_SUPABASE_URL`
   - anon public key → `NEXT_PUBLIC_SUPABASE_ANON_KEY`
5. Schema einspielen:
   - SQL Editor öffnen
   - Inhalt von `supabase/migrations/0001_initial_schema.sql` einfügen und ausführen

### 3. Cloudflare-Setup (15 Min)

1. Auf [cloudflare.com](https://cloudflare.com) einloggen oder Account erstellen
2. Domain `bridgedays.de` hinzufügen → Cloudflare zeigt 2 Nameserver
3. **Bei Strato:** Domain-Verwaltung → bridgedays.de → Nameserver → Cloudflare-Nameserver eintragen (DNS-Propagation 1–24 h)
4. Cloudflare Pages → Create Project → Connect to Git → bridgedays-Repo wählen
5. Framework: `Next.js` · Build command: `npx @cloudflare/next-on-pages` · Output: `.vercel/output/static`
6. Environment Variables setzen:
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`
7. **GitHub Secrets** für Actions-Deploy (Repo → Settings → Secrets):
   - `CF_API_TOKEN` (Cloudflare → My Profile → API Tokens → Edit Cloudflare Pages template)
   - `CF_ACCOUNT_ID` (Cloudflare Dashboard → Sidebar Account ID kopieren)
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`

### 4. Lokale Entwicklung

```bash
cd /Users/daniel/code/bridgedays
cp .env.example .env.local
# Werte aus Supabase eintragen
npm run dev
# → http://localhost:3000 (redirect zu /landing-mock.html)
```

---

## Migrations-Pfad

| Phase | Was passiert |
|---|---|
| **A — jetzt** | HTML-Mocks als statische Dateien in `/public`, Next.js redirected dorthin. Public erreichbar unter `bridgedays.de` |
| **B — nach Pricing-Klärung** | Echte Next.js-Pages aus den Mocks ableiten, Auth-Flow mit Supabase, Onboarding schreibt in DB |
| **C — Premium-Launch** | Stripe-Integration, MailerLite-Webhook, Affiliate-Tracking |

---

## Wichtige Befehle

```bash
npm run dev        # Lokaler Dev-Server
npm run build      # Production-Build
npm run lint       # ESLint
npx @cloudflare/next-on-pages   # Build für Cloudflare
npx wrangler pages dev .vercel/output/static   # Lokaler CF-Preview
```

---

## Referenzen

- **Strategie-Briefing:** `/Users/daniel/Library/Mobile Documents/com~apple~CloudDocs/Claude/Travel-Scanner/CLAUDE.md`
- **Dashboard-Plan:** im Travel-Scanner: `dashboard-bridgedays-plan.md`
- **Framer-Komponenten-Liste:** im Travel-Scanner: `framer-komponenten-liste.md` (für Vergleich falls Framer-Track parallel)
