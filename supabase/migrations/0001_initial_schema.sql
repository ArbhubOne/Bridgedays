-- =============================================================
-- Bridgedays · Initial Schema
-- Basiert auf den 11 Entities (E1–E11) aus CLAUDE.md
-- Stand: 28. Mai 2026
-- =============================================================

-- Entity E3: Cluster (Phasen-Typen)
create type public.cluster_type as enum (
  'premium_wellness_alpen',
  'ski_premium',
  'stadt_hotellerie',
  'flug_kurzstrecke'
);

-- Entity E7: Phasen
create type public.phase_name as enum (
  'traeumen',
  'sweet_spot',
  'entscheiden',
  'letzte_chance',
  'zu_spaet',
  'laeuft_jetzt'
);

create type public.travel_category as enum (
  'wellness', 'natur', 'stadt', 'sport', 'kulinarik'
);

create type public.travel_party as enum (
  'allein', 'paerchen', 'familie'
);

create type public.transport_mode as enum (
  'auto', 'flug', 'bahn'
);

-- =============================================================
-- E1 · Nutzer (Profil, verknüpft mit auth.users)
-- =============================================================
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  plz text,
  bundesland text,
  party public.travel_party default 'paerchen',
  vacation_days_year int default 30 check (vacation_days_year between 0 and 60),
  budget_per_trip int default 500 check (budget_per_trip > 0),
  preferred_categories public.travel_category[] default array['wellness', 'stadt', 'kulinarik']::public.travel_category[],
  newsletter_enabled boolean default false,
  subscription_tier text default 'free' check (subscription_tier in ('free', 'premium')),
  onboarded_at timestamptz,
  created_at timestamptz default now() not null,
  updated_at timestamptz default now() not null
);

-- =============================================================
-- E2 · Brückentag
-- =============================================================
create table public.brueckentage (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  date_start date not null,
  date_end date not null,
  bundeslaender text[] not null,
  vacation_days_needed int not null check (vacation_days_needed >= 0),
  free_days_total int not null check (free_days_total > 0),
  year int not null,
  created_at timestamptz default now() not null
);

create index brueckentage_year_idx on public.brueckentage (year);
create index brueckentage_date_idx on public.brueckentage (date_start);

-- =============================================================
-- E3 · Cluster (Phasen-Schwellen pro Cluster-Typ)
-- =============================================================
create table public.clusters (
  id uuid primary key default gen_random_uuid(),
  type public.cluster_type not null unique,
  display_name text not null,
  description text,
  created_at timestamptz default now() not null
);

-- =============================================================
-- E7 · Phasen-Regel (cluster-spezifische Phasen-Längen)
-- =============================================================
create table public.phase_rules (
  id uuid primary key default gen_random_uuid(),
  cluster_id uuid not null references public.clusters(id) on delete cascade,
  phase public.phase_name not null,
  weeks_from int not null,
  weeks_to int not null,
  action_text text,
  urgency text check (urgency in ('low', 'medium', 'high', 'urgent', 'over')),
  created_at timestamptz default now() not null,
  unique (cluster_id, phase)
);

-- =============================================================
-- E4 · Ziel (Pilot-Destinationen, 59 für München-Pilot)
-- =============================================================
create table public.destinations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  ring int not null check (ring in (1, 2, 3, 4)),
  drive_time_min int,
  theme public.travel_category not null,
  cluster_id uuid references public.clusters(id),
  description text,
  geo_lat numeric(9,6),
  geo_lng numeric(9,6),
  tags text[] default array[]::text[],
  suitable_brueckentage uuid[] default array[]::uuid[],
  created_at timestamptz default now() not null
);

create index destinations_theme_idx on public.destinations (theme);
create index destinations_ring_idx on public.destinations (ring);

-- =============================================================
-- E6 · Affiliate-Partner
-- =============================================================
create table public.affiliate_partners (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  commission_rate numeric(5,2),
  cookie_days int,
  status text default 'pending' check (status in ('pending', 'active', 'blocked')),
  signup_date date,
  requirements text,
  contact_info text,
  created_at timestamptz default now() not null
);

-- =============================================================
-- E5 · Hotel
-- =============================================================
create table public.hotels (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  destination_id uuid not null references public.destinations(id) on delete cascade,
  stars int check (stars between 1 and 5),
  category text check (category in ('top', 'standard')),
  property_type text check (property_type in ('hotel', 'apartment', 'chalet', 'fewo', 'pension', 'b&b')),
  selbstversorger boolean default false,
  affiliate_partner_id uuid references public.affiliate_partners(id),
  booking_property_id text,
  booking_url text,
  direct_url text,
  vibes_tags text[] default array[]::text[],
  is_cluster_anchor boolean default false,
  description text,
  created_at timestamptz default now() not null
);

create index hotels_destination_idx on public.hotels (destination_id);
create index hotels_anchor_idx on public.hotels (is_cluster_anchor) where is_cluster_anchor = true;

-- =============================================================
-- E8 · Trip-Vorschlag
-- =============================================================
create table public.trip_proposals (
  id uuid primary key default gen_random_uuid(),
  brueckentag_id uuid not null references public.brueckentage(id) on delete cascade,
  persona_segment text,
  destination_id uuid not null references public.destinations(id),
  hotel_id uuid references public.hotels(id),
  price_estimate int,
  transport public.transport_mode,
  phase_at_creation public.phase_name,
  newsletter_issue_id uuid,
  created_at timestamptz default now() not null
);

-- =============================================================
-- E9 · Newsletter-Versand
-- =============================================================
create table public.newsletter_issues (
  id uuid primary key default gen_random_uuid(),
  send_date date not null,
  segment text not null,
  subject text,
  trip_proposals uuid[] default array[]::uuid[],
  open_rate numeric(5,2),
  click_rate numeric(5,2),
  unsubscribes int default 0,
  created_at timestamptz default now() not null
);

-- =============================================================
-- E10 · Vermittelte Buchung
-- =============================================================
create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  booking_date date not null,
  hotel_id uuid not null references public.hotels(id),
  affiliate_partner_id uuid not null references public.affiliate_partners(id),
  commission_amount numeric(10,2),
  source text check (source in ('newsletter', 'website', 'dashboard', 'direct')),
  user_id uuid references public.profiles(id) on delete set null,
  created_at timestamptz default now() not null
);

-- =============================================================
-- E11 · SEO-Artikel
-- =============================================================
create table public.seo_articles (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  bundesland_focus text,
  brueckentag_id uuid references public.brueckentage(id),
  published_at timestamptz,
  target_keyword text,
  status text default 'draft' check (status in ('draft', 'live', 'archived')),
  page_views int default 0,
  ranking_position int,
  created_at timestamptz default now() not null
);

-- =============================================================
-- Nutzer-spezifische Trip-Planung (E8 × E1 join)
-- =============================================================
create table public.user_trips (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  brueckentag_id uuid not null references public.brueckentage(id),
  hotel_id uuid references public.hotels(id),
  status text default 'considered' check (status in ('considered', 'shortlisted', 'booked', 'completed', 'cancelled')),
  notes text,
  booked_at timestamptz,
  created_at timestamptz default now() not null,
  updated_at timestamptz default now() not null
);

create index user_trips_user_idx on public.user_trips (user_id);

-- =============================================================
-- RLS aktivieren auf allen public-Tabellen
-- =============================================================
alter table public.profiles enable row level security;
alter table public.user_trips enable row level security;

-- Profiles: jeder Nutzer sieht/ändert nur sein eigenes Profil
create policy "profile_own_read"  on public.profiles for select using (auth.uid() = id);
create policy "profile_own_write" on public.profiles for update using (auth.uid() = id);
create policy "profile_own_insert" on public.profiles for insert with check (auth.uid() = id);

-- User-Trips: jeder Nutzer sieht/ändert nur seine eigenen Trips
create policy "user_trips_own_all" on public.user_trips for all using (auth.uid() = user_id);

-- Read-only Public-Daten (Kataloge): RLS aktiv, aber Lesen erlaubt für authentifizierte Nutzer
alter table public.brueckentage enable row level security;
alter table public.clusters enable row level security;
alter table public.phase_rules enable row level security;
alter table public.destinations enable row level security;
alter table public.hotels enable row level security;
alter table public.affiliate_partners enable row level security;
alter table public.trip_proposals enable row level security;
alter table public.newsletter_issues enable row level security;
alter table public.bookings enable row level security;
alter table public.seo_articles enable row level security;

create policy "katalog_read_brueckentage"  on public.brueckentage  for select using (true);
create policy "katalog_read_clusters"      on public.clusters      for select using (true);
create policy "katalog_read_phase_rules"   on public.phase_rules   for select using (true);
create policy "katalog_read_destinations"  on public.destinations  for select using (true);
create policy "katalog_read_hotels"        on public.hotels        for select using (true);
create policy "katalog_read_proposals"     on public.trip_proposals for select using (true);
create policy "katalog_read_seo"           on public.seo_articles  for select using (status = 'live');

-- Affiliate-Partner + Bookings: nur Admin (service_role) liest
-- (Keine SELECT-Policy für anon/authenticated — bleibt geblockt)

-- =============================================================
-- Auto-Profile bei Sign-up
-- =============================================================
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email)
  values (new.id, new.email);
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
