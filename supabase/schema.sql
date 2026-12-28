-- ============================================================================
-- Revanth Ply — Supabase PostgreSQL Schema, RLS Policies, Indexes & Seed Data
-- Run this script in your Supabase SQL Editor:
--   Dashboard -> SQL Editor -> New Query -> Paste & Run
-- ============================================================================

begin;

-- ----------------------------------------------------------------------------
-- 1. SITE SETTINGS (Header, Footer, Contact Info, Logo, Socials, Location)
-- ----------------------------------------------------------------------------
create table if not exists public.site_settings (
  id bigint generated always as identity primary key,
  brand_name text not null,
  brand_highlight text not null,
  brand_subtitle text not null,
  logo_url text,
  tagline text not null,
  motto text not null,
  certification_text text not null default 'IS : 710 & ISO 9001:2015 Certified Manufacturing',
  copyright_text text not null,
  made_in_text text not null,
  phone_primary text not null,
  phone_secondary text,
  whatsapp_number text not null,
  whatsapp_cta_text text not null,
  email_primary text not null,
  email_sales text,
  email_response_note text,
  address_line1 text not null,
  address_line2 text not null,
  country text not null default 'India',
  working_hours text not null,
  map_lat numeric(9,6) not null default 18.380740,
  map_lng numeric(9,6) not null default 83.464721,
  map_directions_url text not null,
  map_embed_url text,
  location_title text not null,
  location_summary text not null,
  location_image_url text,
  location_highlights jsonb not null default '[]'::jsonb,
  catalogue_title text not null,
  catalogue_image_url text,
  catalogue_url text not null,
  factory_tour_url text not null,
  header_cta_label text not null default 'Enquire Now',
  social_facebook text,
  social_instagram text,
  social_linkedin text,
  social_youtube text,
  privacy_url text,
  terms_url text,
  updated_at timestamptz not null default now()
);

-- Ensure new columns exist if table was created by an earlier run
alter table public.site_settings
  add column if not exists logo_url text,
  add column if not exists certification_text text not null default 'IS : 710 & ISO 9001:2015 Certified Manufacturing',
  add column if not exists location_image_url text,
  add column if not exists catalogue_image_url text,
  add column if not exists map_embed_url text;

-- ----------------------------------------------------------------------------
-- 2. NAVIGATION ITEMS (Shared Header & Footer Quick Links)
-- ----------------------------------------------------------------------------
create table if not exists public.navigation_items (
  id bigint generated always as identity primary key,
  label text not null,
  route text not null unique,
  sort_order integer not null default 0,
  show_in_header boolean not null default true,
  show_in_footer boolean not null default true,
  is_active boolean not null default true
);

create index if not exists navigation_items_sort_idx
  on public.navigation_items (sort_order)
  where is_active = true;

-- ----------------------------------------------------------------------------
-- 3. PAGE HEROES (Dynamic Hero Banners for All Pages)
-- ----------------------------------------------------------------------------
create table if not exists public.page_heroes (
  id bigint generated always as identity primary key,
  page_key text not null unique,
  eyebrow text,
  title_white text not null,
  title_green text,
  title_orange text,
  subtitle text not null,
  breadcrumb text,
  background_image_url text not null,
  inset_image_url text,
  primary_cta_label text,
  primary_cta_route text,
  secondary_cta_label text,
  secondary_cta_route text,
  highlights jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 4. TRUST BADGES (Shared Footer Strip & Per-Page Feature Strips)
-- ----------------------------------------------------------------------------
create table if not exists public.trust_badges (
  id bigint generated always as identity primary key,
  section_key text not null,
  icon_name text not null,
  title text not null,
  subtitle text,
  accent_color text not null default 'green',
  sort_order integer not null default 0,
  is_active boolean not null default true
);

create index if not exists trust_badges_section_sort_idx
  on public.trust_badges (section_key, sort_order)
  where is_active = true;

-- ----------------------------------------------------------------------------
-- 5. PRODUCTS CATALOGUE
-- ----------------------------------------------------------------------------
create table if not exists public.products (
  id bigint generated always as identity primary key,
  name text not null,
  slug text not null unique,
  category text not null,
  grade text not null,
  thickness_range text not null,
  thickness_options text[] not null default '{}',
  finish_options text[] not null default '{}',
  short_tagline text not null,
  highlight_text text not null,
  highlight_icon text not null default 'verified',
  description text not null,
  price_per_sqft numeric(10,2) not null check (price_per_sqft >= 0),
  price_unit text not null default '/ sq.ft onwards',
  badge_label text,
  badge_color text,
  image_url text not null,
  is_featured boolean not null default false,
  show_in_footer boolean not null default false,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists products_category_idx on public.products (category) where is_active = true;
create index if not exists products_grade_idx on public.products (grade) where is_active = true;
create index if not exists products_sort_idx on public.products (sort_order) where is_active = true;

-- ----------------------------------------------------------------------------
-- 6. PRICE LIST ITEMS
-- ----------------------------------------------------------------------------
create table if not exists public.price_list_items (
  id bigint generated always as identity primary key,
  product_id bigint references public.products(id) on delete set null,
  product_name text not null,
  category text not null,
  subtitle text not null,
  grade text not null,
  grade_color text not null default 'green',
  thickness_label text not null,
  size_feet text not null default '8 x 4',
  price_per_sheet numeric(10,2) not null check (price_per_sheet >= 0),
  price_per_sqft numeric(10,2) not null check (price_per_sqft >= 0),
  stock_status text not null default 'In Stock'
    check (stock_status in ('In Stock', 'Limited Stock', 'Out of Stock')),
  image_url text not null,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  updated_at timestamptz not null default now()
);

create index if not exists price_list_items_product_id_idx on public.price_list_items (product_id);
create index if not exists price_list_items_category_idx on public.price_list_items (category) where is_active = true;
create index if not exists price_list_items_grade_idx on public.price_list_items (grade) where is_active = true;
create index if not exists price_list_items_sort_idx on public.price_list_items (sort_order) where is_active = true;

-- ----------------------------------------------------------------------------
-- 7. COMPANY STATS (About, Manufacturing, Home)
-- ----------------------------------------------------------------------------
create table if not exists public.company_stats (
  id bigint generated always as identity primary key,
  section_key text not null,
  value_text text not null,
  label text not null,
  subtitle text,
  accent_color text not null default 'orange',
  sort_order integer not null default 0,
  is_active boolean not null default true
);

create index if not exists company_stats_section_idx
  on public.company_stats (section_key, sort_order)
  where is_active = true;

-- ----------------------------------------------------------------------------
-- 8. ABOUT SECTIONS (Story, Mission, Vision, Values, Quality, Promise, CTA)
-- ----------------------------------------------------------------------------
create table if not exists public.about_sections (
  id bigint generated always as identity primary key,
  section_key text not null unique,
  eyebrow text,
  title text not null,
  title_highlight text,
  subtitle text,
  body text,
  secondary_body text,
  image_url text,
  inset_image_url text,
  badge_text text,
  signature_text text,
  cta_label text,
  cta_route text,
  secondary_cta_label text,
  secondary_cta_route text,
  items jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 9. TEAM MEMBERS (About Us Leadership)
-- ----------------------------------------------------------------------------
create table if not exists public.team_members (
  id bigint generated always as identity primary key,
  name text not null,
  role text not null,
  image_url text not null,
  sort_order integer not null default 0,
  is_active boolean not null default true
);

create index if not exists team_members_sort_idx
  on public.team_members (sort_order)
  where is_active = true;

-- ----------------------------------------------------------------------------
-- 10. MANUFACTURING STAGES (7-Step Process)
-- ----------------------------------------------------------------------------
create table if not exists public.manufacturing_stages (
  id bigint generated always as identity primary key,
  step_number integer not null unique check (step_number > 0),
  title text not null,
  description text not null,
  highlight_label text not null,
  highlight_icon text not null default 'verified',
  image_url text not null,
  is_active boolean not null default true
);

-- ----------------------------------------------------------------------------
-- 11. MANUFACTURING HIGHLIGHTS (Technology Meets Craftsmanship)
-- ----------------------------------------------------------------------------
create table if not exists public.manufacturing_highlights (
  id bigint generated always as identity primary key,
  section_key text not null default 'tech_craftsmanship',
  title text not null,
  subtitle text not null,
  icon_name text not null,
  accent_color text not null default 'green',
  sort_order integer not null default 0,
  is_active boolean not null default true
);

create index if not exists manufacturing_highlights_section_idx
  on public.manufacturing_highlights (section_key, sort_order)
  where is_active = true;

-- ----------------------------------------------------------------------------
-- 12. GALLERY ITEMS
-- ----------------------------------------------------------------------------
create table if not exists public.gallery_items (
  id bigint generated always as identity primary key,
  title text not null,
  subtitle text not null,
  category text not null,
  description text,
  image_url text not null,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists gallery_items_category_idx
  on public.gallery_items (category)
  where is_active = true;

create index if not exists gallery_items_sort_idx
  on public.gallery_items (sort_order)
  where is_active = true;

-- ----------------------------------------------------------------------------
-- 13. ENQUIRIES (Contact Form, Price Callback, Quick Enquiry Submissions)
-- ----------------------------------------------------------------------------
create table if not exists public.enquiries (
  id bigint generated always as identity primary key,
  enquiry_type text not null default 'contact'
    check (enquiry_type in ('contact', 'price_callback', 'product_enquiry', 'quick_enquiry')),
  full_name text not null,
  phone text not null,
  email text,
  city_state text,
  interested_in text,
  size_quantity text,
  message text,
  agreed_to_contact boolean not null default true,
  source_page text not null default 'contact',
  status text not null default 'new'
    check (status in ('new', 'contacted', 'closed')),
  created_at timestamptz not null default now()
);

create index if not exists enquiries_created_at_idx on public.enquiries (created_at desc);

-- ----------------------------------------------------------------------------
-- 14. JOB OPENINGS (Careers Page)
-- ----------------------------------------------------------------------------
create table if not exists public.job_openings (
  id bigint generated always as identity primary key,
  title text not null,
  department text not null,
  location text not null,
  employment_type text not null default 'Full-Time'
    check (employment_type in ('Full-Time', 'Part-Time', 'Contract', 'Internship')),
  experience_required text not null,
  summary text not null,
  responsibilities text[] not null default '{}',
  requirements text[] not null default '{}',
  is_urgent boolean not null default false,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists job_openings_dept_idx
  on public.job_openings (department)
  where is_active = true;

create index if not exists job_openings_sort_idx
  on public.job_openings (sort_order)
  where is_active = true;

-- ----------------------------------------------------------------------------
-- 15. CAREER APPLICATIONS (Job Application Submissions)
-- ----------------------------------------------------------------------------
create table if not exists public.career_applications (
  id bigint generated always as identity primary key,
  job_id bigint references public.job_openings(id) on delete set null,
  job_title text not null,
  full_name text not null,
  email text not null,
  phone text not null,
  current_city text,
  experience_years text,
  resume_link text,
  cover_note text,
  status text not null default 'submitted'
    check (status in ('submitted', 'reviewed', 'shortlisted', 'closed')),
  created_at timestamptz not null default now()
);

create index if not exists career_applications_job_id_idx
  on public.career_applications (job_id);

create index if not exists career_applications_created_at_idx
  on public.career_applications (created_at desc);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS), DATABASE FIREWALL & ANTI-FLOOD PROTECTION
-- ============================================================================
-- 1. Least privilege: revoke default broad access from PUBLIC
revoke create on schema public from public;
revoke all on all tables in schema public from public;

grant usage on schema public to anon, authenticated;

-- 2. Strict payload-size & format firewall constraints (idempotent)
alter table public.enquiries
  drop constraint if exists enquiries_name_len_chk,
  drop constraint if exists enquiries_phone_fmt_chk,
  drop constraint if exists enquiries_email_fmt_chk,
  drop constraint if exists enquiries_msg_len_chk;

alter table public.enquiries
  add constraint enquiries_name_len_chk check (char_length(trim(full_name)) between 2 and 120),
  add constraint enquiries_phone_fmt_chk check (trim(phone) ~ '^[0-9+\-\s()]{7,20}$'),
  add constraint enquiries_email_fmt_chk check (email is null or trim(email) = '' or (char_length(email) <= 150 and email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$')),
  add constraint enquiries_msg_len_chk check (message is null or char_length(message) <= 2000);

alter table public.career_applications
  drop constraint if exists career_apps_name_len_chk,
  drop constraint if exists career_apps_phone_fmt_chk,
  drop constraint if exists career_apps_email_fmt_chk,
  drop constraint if exists career_apps_resume_url_chk,
  drop constraint if exists career_apps_note_len_chk;

alter table public.career_applications
  add constraint career_apps_name_len_chk check (char_length(trim(full_name)) between 2 and 120),
  add constraint career_apps_phone_fmt_chk check (trim(phone) ~ '^[0-9+\-\s()]{7,20}$'),
  add constraint career_apps_email_fmt_chk check (char_length(email) <= 150 and email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  add constraint career_apps_resume_url_chk check (resume_link is null or trim(resume_link) = '' or (char_length(resume_link) <= 400 and resume_link ~* '^https://')),
  add constraint career_apps_note_len_chk check (cover_note is null or char_length(cover_note) <= 2000);

-- 3. Non-exposed private schema for DB-level anti-flood rate-limit trigger
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create or replace function private.enforce_enquiry_rate_limit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  recent_count integer;
begin
  select count(*) into recent_count
  from public.enquiries
  where phone = new.phone
    and created_at > now() - interval '10 minutes';

  if recent_count >= 5 then
    raise exception 'Rate limit exceeded. Please wait before submitting another enquiry.'
      using errcode = 'P0001';
  end if;
  return new;
end;
$$;

create or replace function private.enforce_career_app_rate_limit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  recent_count integer;
begin
  select count(*) into recent_count
  from public.career_applications
  where (phone = new.phone or lower(email) = lower(new.email))
    and created_at > now() - interval '10 minutes';

  if recent_count >= 5 then
    raise exception 'Rate limit exceeded. Please wait before submitting another application.'
      using errcode = 'P0001';
  end if;
  return new;
end;
$$;

revoke all on function private.enforce_enquiry_rate_limit() from public, anon, authenticated;
revoke all on function private.enforce_career_app_rate_limit() from public, anon, authenticated;

drop trigger if exists trg_enquiries_rate_limit on public.enquiries;
create trigger trg_enquiries_rate_limit
  before insert on public.enquiries
  for each row execute function private.enforce_enquiry_rate_limit();

drop trigger if exists trg_career_apps_rate_limit on public.career_applications;
create trigger trg_career_apps_rate_limit
  before insert on public.career_applications
  for each row execute function private.enforce_career_app_rate_limit();

-- Public read-only tables
grant select on
  public.site_settings,
  public.navigation_items,
  public.page_heroes,
  public.trust_badges,
  public.products,
  public.price_list_items,
  public.company_stats,
  public.about_sections,
  public.team_members,
  public.manufacturing_stages,
  public.manufacturing_highlights,
  public.gallery_items,
  public.job_openings
to anon, authenticated;

-- Public write-only submission tables (visitors can submit, cannot read others' records)
grant insert on public.enquiries, public.career_applications to anon, authenticated;
grant usage, select on sequence public.enquiries_id_seq to anon, authenticated;
grant usage, select on sequence public.career_applications_id_seq to anon, authenticated;

-- Enable RLS on EVERY exposed table
alter table public.site_settings enable row level security;
alter table public.navigation_items enable row level security;
alter table public.page_heroes enable row level security;
alter table public.trust_badges enable row level security;
alter table public.products enable row level security;
alter table public.price_list_items enable row level security;
alter table public.company_stats enable row level security;
alter table public.about_sections enable row level security;
alter table public.team_members enable row level security;
alter table public.manufacturing_stages enable row level security;
alter table public.manufacturing_highlights enable row level security;
alter table public.gallery_items enable row level security;
alter table public.enquiries enable row level security;
alter table public.job_openings enable row level security;
alter table public.career_applications enable row level security;

-- Drop existing policies cleanly so script can be re-run safely
drop policy if exists "Public read site_settings" on public.site_settings;
drop policy if exists "Public read navigation_items" on public.navigation_items;
drop policy if exists "Public read page_heroes" on public.page_heroes;
drop policy if exists "Public read trust_badges" on public.trust_badges;
drop policy if exists "Public read products" on public.products;
drop policy if exists "Public read price_list_items" on public.price_list_items;
drop policy if exists "Public read company_stats" on public.company_stats;
drop policy if exists "Public read about_sections" on public.about_sections;
drop policy if exists "Public read team_members" on public.team_members;
drop policy if exists "Public read manufacturing_stages" on public.manufacturing_stages;
drop policy if exists "Public read manufacturing_highlights" on public.manufacturing_highlights;
drop policy if exists "Public read gallery_items" on public.gallery_items;
drop policy if exists "Public read job_openings" on public.job_openings;
drop policy if exists "Public insert enquiries" on public.enquiries;
drop policy if exists "Public insert career_applications" on public.career_applications;

create policy "Public read site_settings"
  on public.site_settings for select to anon, authenticated using (true);

create policy "Public read navigation_items"
  on public.navigation_items for select to anon, authenticated using (is_active = true);

create policy "Public read page_heroes"
  on public.page_heroes for select to anon, authenticated using (true);

create policy "Public read trust_badges"
  on public.trust_badges for select to anon, authenticated using (is_active = true);

create policy "Public read products"
  on public.products for select to anon, authenticated using (is_active = true);

create policy "Public read price_list_items"
  on public.price_list_items for select to anon, authenticated using (is_active = true);

create policy "Public read company_stats"
  on public.company_stats for select to anon, authenticated using (is_active = true);

create policy "Public read about_sections"
  on public.about_sections for select to anon, authenticated using (true);

create policy "Public read team_members"
  on public.team_members for select to anon, authenticated using (is_active = true);

create policy "Public read manufacturing_stages"
  on public.manufacturing_stages for select to anon, authenticated using (is_active = true);

create policy "Public read manufacturing_highlights"
  on public.manufacturing_highlights for select to anon, authenticated using (is_active = true);

create policy "Public read gallery_items"
  on public.gallery_items for select to anon, authenticated using (is_active = true);

create policy "Public read job_openings"
  on public.job_openings for select to anon, authenticated using (is_active = true);

create policy "Public insert enquiries"
  on public.enquiries for insert to anon, authenticated
  with check (
    length(trim(full_name)) >= 2
    and length(trim(phone)) >= 7
  );

create policy "Public insert career_applications"
  on public.career_applications for insert to anon, authenticated
  with check (
    length(trim(full_name)) >= 2
    and length(trim(phone)) >= 7
    and length(trim(email)) >= 5
  );

-- ============================================================================
-- SEED DATA (Clean refresh for content tables; preserves enquiries & applications)
-- ============================================================================
truncate table
  public.site_settings,
  public.navigation_items,
  public.page_heroes,
  public.trust_badges,
  public.price_list_items,
  public.products,
  public.company_stats,
  public.about_sections,
  public.team_members,
  public.manufacturing_stages,
  public.manufacturing_highlights,
  public.gallery_items,
  public.job_openings
restart identity cascade;

-- 1. SITE SETTINGS
insert into public.site_settings (
  brand_name, brand_highlight, brand_subtitle, logo_url, tagline, motto,
  certification_text, copyright_text, made_in_text,
  phone_primary, phone_secondary, whatsapp_number, whatsapp_cta_text,
  email_primary, email_sales, email_response_note,
  address_line1, address_line2, country, working_hours,
  map_lat, map_lng, map_directions_url, map_embed_url,
  location_title, location_summary, location_image_url, location_highlights,
  catalogue_title, catalogue_image_url, catalogue_url, factory_tour_url,
  header_cta_label,
  social_facebook, social_instagram, social_linkedin, social_youtube,
  privacy_url, terms_url
) values (
  'REVANTH', 'PLY', 'THE REAL PLY', null,
  'Your trusted partner for premium plywood, block boards & laminates. Built strong. Built to last.',
  '"Strong Sheets. Beautiful Spaces."',
  'IS : 710 & ISO 9001:2015 Certified Manufacturing',
  '© 2025 Revanth Ply. All Rights Reserved.',
  'Made with Strength in India',
  '+91 9440729410', null, '919440729410',
  'Chat with us for quick product & price details.',
  'info@revanthply.com', null, 'We usually reply within 24 hours.',
  'Garbham Village, Merakamudhidam Mandalam', 'Vizianagaram Dt., AP - 535102', 'India',
  'Mon – Sat : 9 AM – 7 PM',
  18.380740, 83.464721,
  'https://maps.app.goo.gl/Q3us8ReEqFTJxtFA6',
  'https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d506.2766768526025!2d83.4647207400553!3d18.380739864348136!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x3a3b8d09b7db0265%3A0xb774b8bd4c45656f!2sRevanth%20ply!5e0!3m2!1sen!2sin!4v1798453087129!5m2!1sen!2sin',
  'Our Location',
  'Located at Garbham Village, Merakamudhidam Mandalam, Vizianagaram Dt., AP - 535102. Ample parking & loading facility available for bulk orders.',
  'assets/images/crops/contact_location_wood.jpg',
  '[
    {"icon": "local_shipping", "title": "Easy Dispatch", "subtitle": "Pan-India Delivery"},
    {"icon": "factory", "title": "Factory & Stockyard", "subtitle": "Garbham, Vizianagaram"},
    {"icon": "schedule", "title": "Open", "subtitle": "Mon – Sat, 9 AM – 7 PM"}
  ]'::jsonb,
  'Download Price Catalogue 2025',
  'assets/images/crops/pricelist_catalogue.jpg',
  'https://tzwakrqshmqnwybwxcnb.supabase.co/storage/v1/object/public/catalogues/revanth-ply-catalogue-2025.pdf',
  'https://www.youtube.com/results?search_query=plywood+manufacturing+factory+tour',
  'Enquire Now',
  'https://facebook.com', 'https://instagram.com', 'https://linkedin.com', 'https://youtube.com',
  '/privacy', '/terms'
);

-- 2. NAVIGATION ITEMS (Careers placed right between About Us and Products)
insert into public.navigation_items (label, route, sort_order, show_in_header, show_in_footer) values
  ('Home', '/', 1, true, true),
  ('About Us', '/about', 2, true, true),
  ('Careers', '/careers', 3, true, true),
  ('Products', '/products', 4, true, true),
  ('Manufacturing', '/manufacturing', 5, true, true),
  ('Gallery', '/gallery', 6, true, true),
  ('Price List', '/price-list', 7, true, true),
  ('Contact', '/contact', 8, true, true);

-- 3. PAGE HEROES
insert into public.page_heroes (
  page_key, eyebrow, title_white, title_green, title_orange, subtitle, breadcrumb,
  background_image_url, inset_image_url,
  primary_cta_label, primary_cta_route, secondary_cta_label, secondary_cta_route, highlights
) values
(
  'home',
  'THE REAL PLY — SINCE 2010',
  'Strong Sheets.', 'Beautiful', 'Spaces.',
  'India''s trusted manufacturer of IS:710 BWP Marine Ply, MR Commercial Plywood, Block Boards, Flush Doors & Decorative Laminates — engineered at our Vizianagaram, Andhra Pradesh facility.',
  'Home',
  'assets/images/crops/hero_about.jpg',
  'assets/images/crops/pricelist_inset.jpg',
  'Explore Our Products', '/products',
  'View Price List', '/price-list',
  '[
    {"icon": "verified", "title": "IS:710 & IS:303 Certified", "subtitle": "100% Tested Sheets"},
    {"icon": "eco", "title": "Eco-Friendly Timber", "subtitle": "Sustainably Sourced"},
    {"icon": "local_shipping", "title": "Pan-India Dispatch", "subtitle": "18+ States Served"}
  ]'::jsonb
),
(
  'about',
  'OUR STORY',
  'About', 'Us', null,
  'Built on trust. Grown with quality. Crafted for homes that last generations. Since 2010, Revanth Ply has been delivering strong, reliable plywood from our state-of-the-art facility in Vizianagaram, Andhra Pradesh to builders, architects and families across India.',
  'Home > About Us',
  'assets/images/crops/hero_about.jpg',
  null,
  'Explore Our Products', '/products',
  'Watch Factory Tour', '/manufacturing',
  '[
    {"icon": "star", "title": "Trusted Since 2010", "subtitle": "15+ Years of Trust & Performance"}
  ]'::jsonb
),
(
  'careers',
  'JOIN OUR TEAM',
  'Build Your Career', 'With', 'Us',
  'Be part of a growing manufacturing and distribution team at Garbham Village, Vizianagaram, AP. We welcome skilled engineers, technicians, quality specialists, and sales leaders who take pride in craftsmanship.',
  'Home > Careers',
  'assets/images/crops/mfg_factory_wide.jpg',
  null,
  'Explore Open Roles', '/careers',
  'About Revanth Ply', '/about',
  '[
    {"icon": "groups", "title": "People-First Culture", "subtitle": "Safe, modern & growth-focused workplace"},
    {"icon": "workspace_premium", "title": "Skill Development", "subtitle": "Hands-on training & career progression"},
    {"icon": "location_on", "title": "Vizianagaram, AP", "subtitle": "Garbham Manufacturing Plant & Regional Sales"}
  ]'::jsonb
),
(
  'products',
  'OUR RANGE',
  'Our', 'Products', null,
  'Premium Plywood, Block Board & Laminates For Every Need',
  'Home > Products',
  'assets/images/crops/hero_products.jpg',
  null,
  null, null, null, null,
  '[
    {"icon": "verified", "title": "100% Genuine Veneer", "subtitle": ""},
    {"icon": "eco", "title": "Eco Friendly Timber", "subtitle": ""},
    {"icon": "water_drop", "title": "BWR & BWP Grade", "subtitle": ""},
    {"icon": "workspace_premium", "title": "ISI Certified", "subtitle": ""}
  ]'::jsonb
),
(
  'manufacturing',
  'OUR MANUFACTURING',
  'From Timber To', 'Trusted', 'Ply',
  'Our state-of-the-art facility at Garbham Village, Vizianagaram ensures precision at every step — from sustainably sourced timber to final quality-checked sheets you can trust.',
  'Home > Manufacturing',
  'assets/images/crops/hero_manufacturing.jpg',
  null,
  'Explore Products', '/products',
  'Watch Factory Tour', '/gallery',
  '[
    {"icon": "check", "title": "Precision.", "subtitle": "SINCE 2010"},
    {"icon": "check", "title": "Consistency.", "subtitle": ""},
    {"icon": "check", "title": "Quality In Every Sheet.", "subtitle": ""},
    {"icon": "verified", "title": "ISO 9001:2015 Certified Facility", "subtitle": "badge"}
  ]'::jsonb
),
(
  'gallery',
  'OUR WORK IN PICTURES',
  'Gallery', null, null,
  'Inside our factory, our craft, and the spaces built with Revanth Ply.',
  'Home > Gallery',
  'assets/images/crops/hero_gallery.jpg',
  null,
  null, null, null, null,
  '[
    {"icon": "layers", "title": "500+", "subtitle": "Happy Dealers"},
    {"icon": "inventory_2", "title": "10,000+", "subtitle": "Sheets Delivered Monthly"},
    {"icon": "photo_camera", "title": "Real Factory.", "subtitle": "Real Work."}
  ]'::jsonb
),
(
  'price_list',
  'HOME > PRICE LIST',
  'Price', 'List', null,
  'Transparent pricing for every thickness and grade. Quality you can trust, at prices that build value.',
  'Home > Price List',
  'assets/images/crops/hero_contact.jpg',
  'assets/images/crops/pricelist_inset.jpg',
  null, null, null, null,
  '[
    {"icon": "layers", "title": "MR & BWP Grades", "subtitle": ""},
    {"icon": "calendar_today", "title": "Updated May 2025", "subtitle": ""},
    {"icon": "verified", "title": "GST Invoice Available", "subtitle": ""}
  ]'::jsonb
),
(
  'contact',
  'GET IN TOUCH',
  'Contact', 'Us', null,
  'We''d love to hear from you. Reach out for product enquiries, dealership, bulk orders or support — our team responds quickly.',
  'Home > Contact Us',
  'assets/images/crops/hero_contact.jpg',
  null,
  null, null, null, null,
  '[]'::jsonb
);

-- 4. TRUST BADGES
insert into public.trust_badges (section_key, icon_name, title, subtitle, accent_color, sort_order) values
  -- Shared Footer Trust Strip (appears consistently above the shared footer across all pages)
  ('global_footer', 'local_shipping', 'Pan-India Delivery', 'Across 18+ States', 'orange', 1),
  ('global_footer', 'verified_user', 'Best Price Promise', 'Dealer & Bulk Rates', 'green', 2),
  ('global_footer', 'eco', 'Eco-Friendly Timber', 'Timber Certified & Sustainable', 'green', 3),
  ('global_footer', 'support_agent', 'Expert Guidance', 'On Call & WhatsApp', 'orange', 4),

  -- Careers benefits strip
  ('careers_benefits', 'workspace_premium', 'Competitive Pay & Growth', 'Performance rewards & clear career path', 'orange', 1),
  ('careers_benefits', 'verified_user', 'Safe Modern Facility', 'ISO 9001:2015 compliant manufacturing unit', 'green', 2),
  ('careers_benefits', 'precision_manufacturing', 'Hands-On Training', 'Learn modern plywood & QC technology', 'orange', 3),
  ('careers_benefits', 'handshake', 'Supportive Team Culture', 'Respect, ownership & long-term stability', 'green', 4),

  -- Manufacturing top strip
  ('manufacturing_strip', 'local_shipping', 'Fast Pan-India Delivery', 'Safe & On-Time Supply', 'orange', 1),
  ('manufacturing_strip', 'verified_user', 'Quality Assured', 'Every Sheet Tested', 'green', 2),
  ('manufacturing_strip', 'eco', 'Eco Friendly Timber', 'Sustainably Sourced', 'green', 3),
  ('manufacturing_strip', 'precision_manufacturing', 'Advanced Machinery', 'Precision Engineered', 'orange', 4),

  -- Products bottom dark CTA badges
  ('products_cta', 'local_shipping', 'Fast Pan-India Delivery', 'Safe & On-Time Dispatch', 'orange', 1),
  ('products_cta', 'verified_user', 'Quality Assured', 'Every Sheet Tested', 'orange', 2),
  ('products_cta', 'layers', 'Wide Range', 'For Every Application', 'orange', 3),
  ('products_cta', 'support_agent', 'Expert Support Guide', 'For All Projects', 'orange', 4),

  -- Price list sidebar checklist
  ('price_list_sidebar', 'verified', 'Quality Assured Every Sheet Tested', null, 'green', 1),
  ('price_list_sidebar', 'local_shipping', 'Fast Pan-India Delivery Safe & On-Time Supply', null, 'green', 2),
  ('price_list_sidebar', 'eco', 'Eco Friendly Timber Sustainably Sourced', null, 'green', 3),
  ('price_list_sidebar', 'workspace_premium', 'BWR & BWP Grade IS : 710 Certified', null, 'green', 4),

  -- About promise strip
  ('about_promise', 'local_shipping', 'Pan-India Delivery', null, 'white', 1),
  ('about_promise', 'verified_user', 'Quality Assured', null, 'white', 2),
  ('about_promise', 'eco', 'Eco Friendly', null, 'white', 3),

  -- Gallery CTA badges
  ('gallery_cta', 'workspace_premium', 'IS 710 Certified', null, 'white', 1),
  ('gallery_cta', 'eco', 'Eco Friendly Timber', null, 'white', 2),
  ('gallery_cta', 'local_shipping', 'Pan-India Delivery', null, 'white', 3);

-- 5. PRODUCTS
insert into public.products (
  name, slug, category, grade, thickness_range, thickness_options, finish_options,
  short_tagline, highlight_text, highlight_icon, description,
  price_per_sqft, badge_label, badge_color, image_url, is_featured, show_in_footer, sort_order
) values
(
  'Plywood Sheets', 'plywood-sheets', 'Plywood Sheets', 'BWP Grade', '4mm – 25mm',
  array['4mm','6mm','12mm','16mm','18mm','19mm','25mm'], array['Matte','Natural Veneer'],
  'MR & BWR Grade • 4mm – 25mm', 'Strong & Versatile', 'layers',
  'High-density multi-layered plywood crafted from selected hardwood veneers with zero core gaps and uniform calibrated thickness.',
  62.00, 'BEST SELLER', 'green',
  'assets/images/crops/prod_plywood_sheets.jpg',
  true, true, 1
),
(
  'Marine Ply', 'marine-ply', 'Marine Ply', 'BWP Grade', '6mm – 25mm',
  array['6mm','12mm','16mm','18mm','19mm','25mm'], array['Natural Veneer','Matte'],
  'BWP Grade • Water Proof', 'Boats & Bathrooms', 'water_drop',
  'IS:710 Boiling Water Proof marine grade plywood bonded with phenol-formaldehyde resin for extreme moisture resistance.',
  98.00, 'MARINE USE', 'orange',
  'assets/images/crops/prod_marine_ply.jpg',
  true, true, 2
),
(
  'Block Board', 'block-board', 'Block Board', 'MR Grade', '12mm – 25mm',
  array['12mm','18mm','19mm','25mm'], array['Natural Veneer','Matte'],
  'MR & BWR • 12mm – 25mm', 'Sturdy Core • Ideal For Doors', 'view_week',
  'Seasoned pinewood and hardwood batten core block boards engineered to resist bending, warping, and sagging in tall wardrobes and doors.',
  72.00, 'POPULAR', 'green',
  'assets/images/crops/prod_block_board.jpg',
  true, true, 3
),
(
  'Laminates', 'laminates', 'Laminates', 'Commercial', '0.8mm – 1.0mm',
  array['4mm','6mm'], array['Gloss','Matte','Textured'],
  '1.0mm • High Gloss / Matt', 'Textured Finishes', 'texture',
  'Scratch-resistant decorative high-pressure laminates in contemporary woodgrain, stone, matte, and high-gloss architectural textures.',
  45.00, 'NEW', 'orange',
  'assets/images/crops/prod_laminates.jpg',
  true, true, 4
),
(
  'Hardwood Plywood', 'hardwood-plywood', 'Hardwood Plywood', 'BWR Grade', '6mm – 18mm',
  array['6mm','12mm','16mm','18mm'], array['Natural Veneer','Gloss'],
  'Premium Veneer • 6mm – 18mm', 'Elegant Natural Look', 'park',
  '100% Gurjan and selected hardwood core plywood built for heavy load-bearing furniture, modular kitchens, and luxury panelling.',
  85.00, null, null,
  'assets/images/crops/prod_hardwood_plywood.jpg',
  true, true, 5
),
(
  'Flush Doors', 'flush-doors', 'Flush Doors', 'MR Grade', '25mm – 35mm',
  array['25mm'], array['Matte','Natural Veneer'],
  '25mm – 35mm • MR Grade', 'Ready To Use', 'door_front',
  'Factory-pressed solid core IS:2202 flush doors with high screw-holding capacity, dimensional stability, and borer-proof treatment.',
  110.00, null, null,
  'assets/images/crops/prod_flush_doors.jpg',
  true, false, 6
),
(
  'Commercial Plywood', 'commercial-plywood', 'Plywood Sheets', 'MR Grade', '4mm – 12mm',
  array['4mm','6mm','12mm'], array['Matte'],
  'MR Grade • 4mm – 12mm', 'Value For Money', 'savings',
  'Cost-effective Moisture Resistant IS:303 commercial plywood designed for dry interior partitions, backing panels, and everyday cabinetry.',
  52.00, null, null,
  'assets/images/crops/prod_commercial_plywood.jpg',
  true, false, 7
),
(
  'MDF Boards', 'mdf-boards', 'Laminates', 'Commercial', '12mm – 25mm',
  array['12mm','16mm','18mm','25mm'], array['Matte','Textured'],
  '12mm – 25mm • Pre Laminated', 'Smooth Finish', 'auto_awesome',
  'High-density smooth-surface MDF boards ideal for CNC routing, wall decor, retail fixtures, and seamless painted cabinetry.',
  48.00, null, null,
  'assets/images/crops/prod_mdf_boards.jpg',
  true, false, 8
),
(
  'Calibrated BWP Plywood', 'calibrated-bwp-plywood', 'Plywood Sheets', 'BWP Grade', '12mm – 19mm',
  array['12mm','16mm','18mm','19mm'], array['Matte','Natural Veneer'],
  'BWP Grade • Precision Calibrated', 'Zero Thickness Variation', 'straighten',
  'Double-calibrated plywood sanded on imported wide-belt sanders for modular kitchen factories requiring ±0.2mm tolerance.',
  92.00, 'BEST SELLER', 'green',
  'assets/images/crops/gal_02_stack.jpg',
  false, false, 9
),
(
  'Fire Retardant Marine Ply', 'fire-retardant-marine-ply', 'Marine Ply', 'BWP Grade', '12mm – 19mm',
  array['12mm','18mm','19mm'], array['Natural Veneer'],
  'IS:5509 • Fire & Water Safe', 'Commercial Interiors', 'local_fire_department',
  'Chemically treated fire-retardant marine plywood engineered for hotels, auditoriums, public buildings, and commercial kitchens.',
  124.00, 'MARINE USE', 'orange',
  'assets/images/crops/prod_marine_ply.jpg',
  false, false, 10
),
(
  'Pine Core Block Board', 'pine-core-block-board', 'Block Board', 'BWR Grade', '18mm – 25mm',
  array['18mm','19mm','25mm'], array['Natural Veneer'],
  'BWR Grade • Kiln Seasoned', 'Lightweight & Rigid', 'view_week',
  'Imported kiln-seasoned New Zealand pine batten block board offering superior nail-holding strength and warp-free longevity.',
  84.00, 'POPULAR', 'green',
  'assets/images/crops/prod_block_board.jpg',
  false, false, 11
),
(
  'Acrylic High Gloss Laminate', 'acrylic-high-gloss-laminate', 'Laminates', 'Commercial', '1.0mm – 1.5mm',
  array['4mm'], array['Gloss'],
  '1.5mm • Mirror Finish', 'UV & Stain Resistant', 'auto_awesome',
  'European-grade ultra-gloss acrylic laminates that bring mirror depth and colour stability to contemporary kitchen shutters.',
  68.00, 'NEW', 'orange',
  'assets/images/crops/prod_laminates.jpg',
  false, false, 12
),
(
  'Gurjan Face Hardwood Ply', 'gurjan-face-hardwood-ply', 'Hardwood Plywood', 'BWP Grade', '12mm – 19mm',
  array['12mm','16mm','18mm','19mm'], array['Natural Veneer','Gloss'],
  '100% Gurjan Face • Heavy Duty', 'Lifetime Structural Core', 'park',
  'Premium imported Gurjan face veneer combined with high-density eucalyptus core for heirloom-grade wardrobes and beds.',
  105.00, 'BEST SELLER', 'green',
  'assets/images/crops/prod_hardwood_plywood.jpg',
  false, false, 13
),
(
  'Teak Veneer Flush Door', 'teak-veneer-flush-door', 'Flush Doors', 'BWR Grade', '30mm – 35mm',
  array['25mm'], array['Natural Veneer','Textured'],
  'BWR Grade • Natural Teak Face', 'Luxury Entrance Ready', 'door_front',
  'Water-resistant flush doors finished with natural Burmese teak veneer, chemically treated against termites and borers.',
  138.00, 'POPULAR', 'green',
  'assets/images/crops/prod_flush_doors.jpg',
  false, false, 14
),
(
  'Shuttering Plywood', 'shuttering-plywood', 'Plywood Sheets', 'BWP Grade', '12mm – 18mm',
  array['12mm','16mm','18mm'], array['Gloss','Matte'],
  'Film Faced • 30kg / 34kg', 'High Repetition Concrete', 'layers',
  'Densified phenolic film-faced shuttering plywood engineered for smooth concrete finish and high reuse cycles on construction sites.',
  78.00, null, null,
  'assets/images/crops/prod_commercial_plywood.jpg',
  false, false, 15
),
(
  'Flexible Bendy Plywood', 'flexible-bendy-plywood', 'Hardwood Plywood', 'MR Grade', '6mm – 12mm',
  array['6mm','12mm'], array['Natural Veneer','Matte'],
  'MR Grade • Curved Designs', 'Arch & Column Ready', 'waves',
  'Cross-grain architectural bending plywood that curves cleanly around pillars, reception counters, and custom sculptural interiors.',
  88.00, 'NEW', 'orange',
  'assets/images/crops/gal_06_surface.jpg',
  false, false, 16
);

-- 6. PRICE LIST ITEMS
insert into public.price_list_items (
  product_id, product_name, category, subtitle, grade, grade_color,
  thickness_label, size_feet, price_per_sheet, price_per_sqft, stock_status, image_url, sort_order
) values
(
  (select id from public.products where slug = 'plywood-sheets'),
  'Plywood Sheets', 'Plywood Sheets', 'MR Grade • Interior Use', 'MR', 'green',
  '6 mm', '8 x 4', 1150.00, 36.00, 'In Stock',
  'assets/images/crops/prod_plywood_sheets.jpg', 1
),
(
  (select id from public.products where slug = 'plywood-sheets'),
  'Plywood Sheets', 'Plywood Sheets', 'MR Grade • Interior Use', 'MR', 'green',
  '9 mm', '8 x 4', 1650.00, 52.00, 'In Stock',
  'assets/images/crops/gal_06_surface.jpg', 2
),
(
  (select id from public.products where slug = 'plywood-sheets'),
  'Plywood Sheets', 'Plywood Sheets', 'MR Grade • Interior Use', 'MR', 'green',
  '12 mm', '8 x 4', 2150.00, 67.00, 'In Stock',
  'assets/images/crops/gal_02_stack.jpg', 3
),
(
  (select id from public.products where slug = 'plywood-sheets'),
  'Plywood Sheets', 'Plywood Sheets', 'BWP Grade • Water Resistant', 'BWP', 'orange',
  '6 mm', '8 x 4', 1450.00, 45.00, 'In Stock',
  'assets/images/crops/prod_commercial_plywood.jpg', 4
),
(
  (select id from public.products where slug = 'marine-ply'),
  'Marine Ply', 'Marine Ply', 'BWP Grade • Boats & Bathrooms', 'BWP', 'orange',
  '12 mm', '8 x 4', 2850.00, 89.00, 'In Stock',
  'assets/images/crops/prod_marine_ply.jpg', 5
),
(
  (select id from public.products where slug = 'block-board'),
  'Block Board', 'Block Board', 'MR Grade • For Doors & Furniture', 'MR', 'green',
  '18 mm', '8 x 4', 2450.00, 77.00, 'In Stock',
  'assets/images/crops/prod_block_board.jpg', 6
),
(
  (select id from public.products where slug = 'laminates'),
  'Laminates', 'Laminates', '0.8 mm • Matt & Textured', '0.8 mm', 'slate',
  '0.8 mm', '8 x 4', 950.00, 30.00, 'Limited Stock',
  'assets/images/crops/prod_laminates.jpg', 7
),
(
  (select id from public.products where slug = 'hardwood-plywood'),
  'Hardwood Plywood', 'Hardwood Plywood', 'Premium • For Heavy Furniture', 'MR', 'green',
  '16 mm', '8 x 4', 3250.00, 102.00, 'In Stock',
  'assets/images/crops/prod_hardwood_plywood.jpg', 8
),
(
  (select id from public.products where slug = 'plywood-sheets'),
  'Plywood Sheets', 'Plywood Sheets', 'MR Grade • Heavy Cabinets', 'MR', 'green',
  '18 mm', '8 x 4', 2780.00, 87.00, 'In Stock',
  'assets/images/crops/prod_plywood_sheets.jpg', 9
),
(
  (select id from public.products where slug = 'marine-ply'),
  'Marine Ply', 'Marine Ply', 'BWP Grade • IS:710 Kitchens', 'BWP', 'orange',
  '18 mm', '8 x 4', 3680.00, 115.00, 'In Stock',
  'assets/images/crops/prod_marine_ply.jpg', 10
),
(
  (select id from public.products where slug = 'marine-ply'),
  'Marine Ply', 'Marine Ply', 'BWP Grade • Structural Marine', 'BWP', 'orange',
  '19 mm', '8 x 4', 3890.00, 122.00, 'In Stock',
  'assets/images/crops/prod_marine_ply.jpg', 11
),
(
  (select id from public.products where slug = 'block-board'),
  'Block Board', 'Block Board', 'BWP Grade • Exterior Doors', 'BWP', 'orange',
  '19 mm', '8 x 4', 2960.00, 93.00, 'In Stock',
  'assets/images/crops/prod_block_board.jpg', 12
),
(
  (select id from public.products where slug = 'block-board'),
  'Block Board', 'Block Board', 'BWR Grade • Pine Core', 'BWR', 'blue',
  '25 mm', '8 x 4', 3450.00, 108.00, 'Limited Stock',
  'assets/images/crops/prod_block_board.jpg', 13
),
(
  (select id from public.products where slug = 'laminates'),
  'Laminates', 'Laminates', '1.0 mm • High Gloss Designer', '1.0 mm', 'slate',
  '1.0 mm', '8 x 4', 1380.00, 43.00, 'In Stock',
  'assets/images/crops/prod_laminates.jpg', 14
),
(
  (select id from public.products where slug = 'hardwood-plywood'),
  'Hardwood Plywood', 'Hardwood Plywood', 'BWR Grade • Gurjan Core', 'BWR', 'blue',
  '18 mm', '8 x 4', 3590.00, 112.00, 'In Stock',
  'assets/images/crops/prod_hardwood_plywood.jpg', 15
),
(
  (select id from public.products where slug = 'flush-doors'),
  'Flush Doors', 'Block Board', 'MR Grade • Solid Timber Core', 'MR', 'green',
  '30 mm', '7 x 3', 2890.00, 138.00, 'In Stock',
  'assets/images/crops/prod_flush_doors.jpg', 16
);

-- 7. COMPANY STATS
insert into public.company_stats (section_key, value_text, label, subtitle, accent_color, sort_order) values
  ('about', '15+', 'Years of Experience', 'Serving since 2010', 'orange', 1),
  ('about', '500+', 'Happy Dealers', 'Across India', 'green', 2),
  ('about', '1M+', 'Sheets Delivered', 'With consistent quality', 'orange', 3),
  ('about', '18+', 'States Served', 'Pan-India supply network', 'green', 4),
  ('about', '99%', 'Quality Pass Rate', 'Every batch QC tested', 'orange', 5),

  ('manufacturing', '500+', 'Happy Dealers', null, 'orange', 1),
  ('manufacturing', '1M+', 'Sheets Delivered', null, 'green', 2),
  ('manufacturing', '18+', 'States Served', null, 'orange', 3),
  ('manufacturing', '99%', 'Quality Pass Rate', null, 'green', 4);

-- 8. ABOUT SECTIONS
insert into public.about_sections (
  section_key, eyebrow, title, title_highlight, subtitle, body, secondary_body,
  image_url, inset_image_url, badge_text, signature_text,
  cta_label, cta_route, secondary_cta_label, secondary_cta_route, items
) values
(
  'story',
  'WELCOME TO REVANTH PLY',
  'Strong Sheets. Honest Craft.',
  'Real Value.',
  null,
  'Revanth Ply began with a simple belief — India deserves plywood that performs better and lasts longer. What started as a single manufacturing unit is today a trusted name in premium plywood, block boards and laminates, serving homes, furniture makers and large projects nationwide.',
  'We combine advanced technology, carefully selected timber and strict quality control at every stage — from log selection to final dispatch — so every sheet you receive is strong, stable and ready to build beautiful, long-lasting spaces.',
  'assets/images/crops/about_craftsman.jpg',
  'assets/images/crops/about_ply_inset.jpg',
  'Since 2010',
  'Team Revanth Ply',
  'Know More About Us', '/manufacturing',
  null, null,
  '[
    {"icon": "verified", "title": "100% Genuine Veneer", "subtitle": "Sourced responsibly", "color": "green"},
    {"icon": "eco", "title": "Eco Friendly Timber", "subtitle": "Sustainably managed forests", "color": "orange"},
    {"icon": "precision_manufacturing", "title": "Advanced Technology", "subtitle": "Precision in every layer", "color": "orange"},
    {"icon": "fact_check", "title": "Strict Quality Checks", "subtitle": "Every batch tested", "color": "green"}
  ]'::jsonb
),
(
  'mission',
  'WHAT DRIVES US',
  'Our Mission',
  null,
  null,
  'To manufacture high-quality, durable and affordable plywood that strengthens every home, furniture and commercial space we touch.',
  null, null, null, 'green', null, null, null, null, null,
  '[{"icon": "track_changes"}]'::jsonb
),
(
  'vision',
  'WHAT DRIVES US',
  'Our Vision',
  null,
  null,
  'To become India''s most trusted plywood brand, known for quality, sustainability and customer-first innovation.',
  null, null, null, 'orange', null, null, null, null, null,
  '[{"icon": "visibility"}]'::jsonb
),
(
  'values',
  'WHAT DRIVES US',
  'Our Values',
  null,
  null,
  'Quality without compromise, honesty in every deal, sustainability in sourcing and commitment to our partners and customers.',
  null, null, null, 'green', null, null, null, null, null,
  '[{"icon": "handshake"}]'::jsonb
),
(
  'quality',
  'COMMITMENT TO QUALITY',
  'Quality Is Not Inspected. It Is',
  'Built In.',
  'From the first log to the final sheet, every stage follows strict, documented checks. Our in-house lab tests strength, bonding, moisture and finish — so you get plywood that stays flat, strong and reliable.',
  null, null,
  'assets/images/crops/about_caliper.jpg',
  null,
  'IS : 710 Certified • BWP & BWR Grade',
  null,
  'Our Manufacturing Process', '/manufacturing',
  null, null,
  '[
    "Boiling Water Test",
    "Uniform Thickness",
    "Bond Strength Tested",
    "No Core Gaps",
    "Moisture Controlled",
    "ISI 710 Certified Process"
  ]'::jsonb
),
(
  'promise',
  'OUR PROMISE',
  '"Strong Sheets. Beautiful Spaces."',
  null,
  'A dedicated team of engineers, craftsmen and quality experts who ensure every sheet meets the Revanth promise.',
  null, null,
  'assets/images/crops/about_promise_bg.jpg',
  null, null, null,
  'Get Our Catalogue', '/price-list',
  null, null,
  '[]'::jsonb
),
(
  'products_cta',
  'NOT SURE WHAT TO CHOOSE?',
  'Let Us Help You Find The',
  'Right Ply',
  'Get free guidance from our experts for your home, furniture or project.',
  null, null,
  'assets/images/crops/hero_products.jpg',
  null, null, null,
  'Talk To Our Expert', '/contact',
  'Download Catalogue', '/price-list',
  '[]'::jsonb
),
(
  'gallery_cta',
  'WANT TO SEE MORE?',
  'Strong Sheets.',
  'Beautiful Spaces.',
  'Visit our factory or download our complete product catalogue.',
  null, null,
  'assets/images/crops/hero_contact.jpg',
  null, null, null,
  'Download Catalogue', '/price-list',
  'Watch Factory Tour', '/manufacturing',
  '[]'::jsonb
),
(
  'manufacturing_cta',
  'CRAFTED AT REVANTH PLY, GARBHAM, VIZIANAGARAM — ANDHRA PRADESH',
  'Strong Sheets.',
  'Beautiful Spaces.',
  'Discover our complete range of IS:710 Marine Ply, MR Plywood, Block Boards & Laminates.',
  null, null,
  'assets/images/crops/about_promise_bg.jpg',
  null, null, null,
  'Explore Our Range', '/products',
  null, null,
  '[]'::jsonb
),
(
  'tech_craftsmanship',
  '15+ Years of Crafting Excellence',
  'Technology Meets',
  'Craftsmanship',
  'We combine advanced machinery, strict quality control and skilled workmanship to deliver plywood that performs better and lasts longer — sheet after sheet.',
  null, null,
  'assets/images/crops/mfg_factory_wide.jpg',
  null, null, null, null, null, null, null,
  '[]'::jsonb
);

-- 9. TEAM MEMBERS
insert into public.team_members (name, role, image_url, sort_order) values
  ('Kari Hemaraju', 'Founder & Managing Director', 'assets/images/team_placeholder.png', 1),
  ('Amit Sharma', 'Head of Manufacturing', 'assets/images/team_placeholder.png', 2),
  ('Priya Nair', 'Head of Quality Control', 'assets/images/team_placeholder.png', 3),
  ('Vikram Singh', 'Head of Sales & Distribution', 'assets/images/team_placeholder.png', 4);

-- 10. MANUFACTURING STAGES
insert into public.manufacturing_stages (
  step_number, title, description, highlight_label, highlight_icon, image_url
) values
(
  1, 'Timber Selection',
  'Sustainably sourced premium logs selected for strength and uniform grain.',
  'Certified Forests', 'eco',
  'assets/images/crops/mfg_step1_timber.jpg'
),
(
  2, 'Veneer Peeling',
  'Logs are precisely peeled into thin, even veneer sheets.',
  'Uniform Thickness', 'layers',
  'assets/images/crops/mfg_step2_peeling.jpg'
),
(
  3, 'Drying',
  'Veneer is dried to optimal moisture for superior bonding.',
  'Moisture Controlled', 'water_drop',
  'assets/images/crops/mfg_step3_drying.jpg'
),
(
  4, 'Glue Application',
  'High-grade resin is evenly applied for a strong, lasting bond.',
  'Premium Resin', 'format_paint',
  'assets/images/crops/mfg_step4_glue.jpg'
),
(
  5, 'Hot Pressing',
  'Layers are pressed under heat and pressure for core strength.',
  'High Pressure & Heat', 'compress',
  'assets/images/crops/mfg_step5_hotpress.jpg'
),
(
  6, 'Sanding & Trimming',
  'Sheets are sanded smooth and trimmed for flawless finish.',
  'Smooth Finish', 'auto_awesome',
  'assets/images/crops/mfg_step6_sanding.jpg'
),
(
  7, 'Quality Check',
  'Every sheet is tested for strength, thickness & finish.',
  '100% Checked', 'verified',
  'assets/images/crops/mfg_step7_qc.jpg'
);

-- 11. MANUFACTURING HIGHLIGHTS
insert into public.manufacturing_highlights (section_key, title, subtitle, icon_name, accent_color, sort_order) values
  ('tech_craftsmanship', 'Automated Lines', 'Precision at scale', 'precision_manufacturing', 'green', 1),
  ('tech_craftsmanship', 'Strict QC Checks', 'At every stage', 'verified_user', 'green', 2),
  ('tech_craftsmanship', 'Eco-Conscious Process', 'Less waste, greener ply', 'eco', 'green', 3),
  ('tech_craftsmanship', 'Faster Production', 'Consistent supply', 'speed', 'green', 4);

-- 12. GALLERY ITEMS
insert into public.gallery_items (title, subtitle, category, description, image_url, sort_order) values
(
  'Veneer Peeling Unit', 'Garbham Plant – Line 01', 'Factory',
  'Automated rotary spindleless peeling line producing smooth, uniform hardwood veneers.',
  'assets/images/crops/gal_01_peeling.jpg', 1
),
(
  'Premium Stack Quality', 'MR & BWP Grade Sheets', 'Plywood Sheets',
  'Freshly trimmed calibrated plywood stacks inspected for edge density and core alignment.',
  'assets/images/crops/gal_02_stack.jpg', 2
),
(
  'Bulk Storage Area', 'Sorted & Ready Stock', 'Warehouse',
  'Climate-protected Vizianagaram warehouse maintaining ready-to-dispatch stock across all thicknesses.',
  'assets/images/crops/gal_03_warehouse.jpg', 3
),
(
  'Timber Selection', 'Eco-Friendly Sourced Logs', 'Factory',
  'Carefully graded agro-forestry timber logs checked for grain density and moisture content.',
  'assets/images/crops/gal_04_timber.jpg', 4
),
(
  'Pan-India Dispatch', 'Safe Loading & Transit', 'Loading & Dispatch',
  'Dedicated fleet loading operations ensuring moisture-protected pan-India delivery to 18+ states.',
  'assets/images/crops/gal_05_dispatch.jpg', 5
),
(
  'Surface Finish Check', 'Smooth. Strong. Consistent.', 'Plywood Sheets',
  'Fine grain face veneers verified under angled inspection lights for flawless lamination readiness.',
  'assets/images/crops/gal_06_surface.jpg', 6
),
(
  'Hot Press & Bonding', 'Precision Pressed Sheets', 'Factory',
  'Multi-daylight hydraulic hot press operating under controlled temperature and pressure cycles.',
  'assets/images/crops/gal_07_hotpress.jpg', 7
),
(
  'Living Space Interiors', 'Furniture & Wall Panelling', 'Applications',
  'Modern residential living room crafted with Revanth Ply structural sheets and architectural veneers.',
  'assets/images/crops/gal_08_living.jpg', 8
),
(
  'Quality Testing Lab', 'Every Batch Tested', 'Factory',
  'In-house ISI laboratory conducting boiling water, glue shear strength, and moisture tests on every batch.',
  'assets/images/crops/gal_09_lab.jpg', 9
),
(
  'Forklift Operations', 'Fast & Careful Handling', 'Warehouse',
  'Streamlined material handling preventing edge damage during stacking and order staging.',
  'assets/images/crops/gal_10_forklift.jpg', 10
),
(
  'Modular Kitchen', 'Built To Last', 'Applications',
  'Moisture-resistant BWP Marine Ply modular kitchen cabinetry built for decades of daily use.',
  'assets/images/crops/gal_11_kitchen.jpg', 11
),
(
  'Ready For Delivery', 'Secure Packing & Labelling', 'Loading & Dispatch',
  'Branded, strapped, and weather-wrapped Revanth Ply bundles staged for dealer dispatch.',
  'assets/images/crops/gal_12_delivery.jpg', 12
);

-- 13. JOB OPENINGS (Careers Page)
insert into public.job_openings (
  title, department, location, employment_type, experience_required,
  summary, responsibilities, requirements, is_urgent, sort_order
) values
(
  'Production Supervisor — Hot Press & Peeling',
  'Manufacturing',
  'Garbham Village, Vizianagaram, AP',
  'Full-Time',
  '3–6 Years',
  'Lead daily shift operations across veneer peeling, drying, and multi-daylight hot pressing lines to meet quality and output targets.',
  array[
    'Supervise shift operators on peeling, glue spreading, and hot press stations',
    'Monitor press temperature, pressure cycles, and veneer moisture levels',
    'Ensure workplace safety and zero-defect batch handover'
  ],
  array[
    'Diploma or B.Tech in Mechanical / Industrial Engineering or Wood Science',
    'Hands-on plywood or panel manufacturing shift supervision experience',
    'Strong leadership and production reporting skills'
  ],
  true, 1
),
(
  'Quality Control & ISI Lab Chemist',
  'Quality Control',
  'Garbham Village, Vizianagaram, AP',
  'Full-Time',
  '2–5 Years',
  'Conduct IS:710 BWP boiling water tests, resin viscosity checks, and batch thickness calibration audits in our in-house laboratory.',
  array[
    'Execute boiling water, glue shear strength, and moisture tests on every batch',
    'Maintain BIS / ISO 9001:2015 inspection registers and compliance reports',
    'Coordinate with production supervisors on immediate corrective actions'
  ],
  array[
    'B.Sc / M.Sc in Chemistry or Wood Technology',
    'Familiarity with BIS IS:710, IS:303, and phenol-formaldehyde resin testing',
    'High attention to detail and documentation accuracy'
  ],
  true, 2
),
(
  'Area Sales Manager — Dealer Network',
  'Sales & Distribution',
  'Andhra Pradesh & Telangana',
  'Full-Time',
  '3–7 Years',
  'Expand Revanth Ply''s dealer and distributor network across Andhra Pradesh, Telangana, and neighboring southern states.',
  array[
    'Onboard new plywood dealers, hardware showrooms, and interior contractors',
    'Manage monthly territory sales targets, collections, and dealer relationships',
    'Conduct architect and carpenter meets to drive brand awareness'
  ],
  array[
    'Proven B2B sales track record in plywood, laminates, or building materials',
    'Strong Telugu, Hindi, and English communication skills',
    'Willingness to travel extensively within assigned territory'
  ],
  false, 3
),
(
  'Plant Maintenance Engineer (Electrical & Hydraulics)',
  'Manufacturing',
  'Garbham Village, Vizianagaram, AP',
  'Full-Time',
  '2–5 Years',
  'Maintain boilers, hydraulic hot presses, veneer dryers, and wide-belt sanders to maximize plant uptime.',
  array[
    'Execute preventive and breakdown maintenance of hydraulic and electrical systems',
    'Manage spare parts inventory and vendor coordination',
    'Optimize power consumption and machinery safety interlocks'
  ],
  array[
    'ITI / Diploma / B.Tech in Electrical or Mechanical Engineering',
    'Experience with industrial hydraulics, PLC panels, and thermic fluid boilers',
    'Ability to troubleshoot under shift production timelines'
  ],
  false, 4
),
(
  'Dispatch & Warehouse Coordinator',
  'Logistics',
  'Garbham Village, Vizianagaram, AP',
  'Full-Time',
  '1–4 Years',
  'Coordinate finished goods inventory, bundle labelling, transporter scheduling, and timely pan-India dispatches.',
  array[
    'Track finished stock by grade, thickness, and size in real time',
    'Prepare GST invoices, e-way bills, and loading manifests',
    'Ensure safe strapping, weather-wrapping, and on-time truck dispatch'
  ],
  array[
    'Graduate in Commerce, Supply Chain, or Operations',
    'Proficiency in Tally / Excel and e-way bill portals',
    'Strong coordination skills with transport agencies and dealers'
  ],
  false, 5
),
(
  'Accounts & Billing Executive',
  'Administration',
  'Garbham Village, Vizianagaram, AP',
  'Full-Time',
  '1–3 Years',
  'Handle daily GST invoicing, dealer ledger reconciliation, timber procurement bills, and monthly financial reporting.',
  array[
    'Manage sales billing, purchase entries, and dealer payment reconciliations',
    'Assist with monthly GST filings and statutory compliance',
    'Maintain accurate plant payroll and petty cash records'
  ],
  array[
    'B.Com / M.Com with strong knowledge of GST & Tally Prime',
    'Experience in manufacturing or trading accounts preferred',
    'High integrity and spreadsheet fluency'
  ],
  false, 6
);

commit;
