-- ZÄYYÄ DEV database setup for Supabase Auth (UUID user IDs).
-- Run this in Supabase Dashboard > SQL Editor. Safe to run again.
create table if not exists public.zayya_admin_permissions(
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'user' check(role in ('super_admin','admin','user')),
  suspended boolean not null default false,
  created_at timestamptz not null default now()
);
create table if not exists public.zayya_users(
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text,
  name text,
  image_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.profiles(id int primary key default 1 check(id=1),full_name text,username text,title text,location text,lead text,about text,goals text,avatar_url text,roles text,follow_text text,follow_url text);
create table if not exists public.site_settings(id int primary key default 1 check(id=1),site_name text,description text,logo_url text,theme text default 'dark',primary_color text default '#8b5cf6',secondary_color text default '#3b82f6',contact_email text,telegram_link text,footer_text text,seo_title text,seo_description text,seeded boolean not null default false);
create table if not exists public.projects(id uuid primary key default gen_random_uuid(),title text not null,description text,category text,icon text,grad text default '#8b5cf6,#3b82f6',demo_url text,image_url text,published boolean not null default true,sort int default 0,created_at timestamptz default now());
create table if not exists public.social_links(id uuid primary key default gen_random_uuid(),platform text not null,username text,url text not null,icon text,color text default '#8b5cf6',enabled boolean not null default true,sort int default 0,created_at timestamptz default now());
create table if not exists public.skills(id uuid primary key default gen_random_uuid(),name text not null,level int not null default 50 check(level between 0 and 100),sort int default 0,created_at timestamptz default now());
create table if not exists public.experience(id uuid primary key default gen_random_uuid(),title text not null,org text,description text,sort int default 0,created_at timestamptz default now());
create table if not exists public.interests(id uuid primary key default gen_random_uuid(),name text not null,sort int default 0,created_at timestamptz default now());
create table if not exists public.messages(id uuid primary key default gen_random_uuid(),name text not null check(char_length(name)<=120),email text not null check(char_length(email)<=200),message text not null check(char_length(message)<=4000),is_read boolean not null default false,created_at timestamptz default now());

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public, auth
as $$
  select auth.uid() is not null and exists(
    select 1 from public.zayya_admin_permissions
    where user_id = auth.uid() and role in ('admin','super_admin') and not suspended
  );
$$;
create or replace function public.is_super() returns boolean
language sql stable security definer set search_path = public, auth
as $$
  select auth.uid() is not null and exists(
    select 1 from public.zayya_admin_permissions
    where user_id = auth.uid() and role = 'super_admin' and not suspended
  );
$$;
revoke all on function public.is_admin() from public;
revoke all on function public.is_super() from public;
grant execute on function public.is_admin() to anon, authenticated;
grant execute on function public.is_super() to authenticated;

-- Enable RLS and recreate the content policies.
alter table public.profiles enable row level security;
drop policy if exists "public read" on public.profiles;
drop policy if exists "admin write" on public.profiles;
create policy "public read" on public.profiles for select to anon, authenticated using (true);
create policy "admin write" on public.profiles for all to authenticated using (public.is_admin()) with check (public.is_admin());

alter table public.site_settings enable row level security;
drop policy if exists "public read" on public.site_settings;
drop policy if exists "admin write" on public.site_settings;
create policy "public read" on public.site_settings for select to anon, authenticated using (true);
create policy "admin write" on public.site_settings for all to authenticated using (public.is_admin()) with check (public.is_admin());

do $$
declare t text;
begin
  foreach t in array array['skills','experience','interests'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "public read" on public.%I', t);
    execute format('drop policy if exists "admin write" on public.%I', t);
    execute format('create policy "public read" on public.%I for select to anon, authenticated using (true)', t);
    execute format('create policy "admin write" on public.%I for all to authenticated using (public.is_admin()) with check (public.is_admin())', t);
  end loop;
end $$;

alter table public.projects enable row level security;
drop policy if exists "read published" on public.projects;
drop policy if exists "admin write" on public.projects;
create policy "read published" on public.projects for select to anon, authenticated using (published or public.is_admin());
create policy "admin write" on public.projects for all to authenticated using (public.is_admin()) with check (public.is_admin());

alter table public.social_links enable row level security;
drop policy if exists "read enabled" on public.social_links;
drop policy if exists "admin write" on public.social_links;
create policy "read enabled" on public.social_links for select to anon, authenticated using (enabled or public.is_admin());
create policy "admin write" on public.social_links for all to authenticated using (public.is_admin()) with check (public.is_admin());

alter table public.messages enable row level security;
drop policy if exists "anyone can send" on public.messages;
drop policy if exists "admin manage" on public.messages;
create policy "anyone can send" on public.messages for insert to anon, authenticated with check (true);
create policy "admin manage" on public.messages for all to authenticated using (public.is_admin()) with check (public.is_admin());

alter table public.zayya_users enable row level security;
drop policy if exists "own or admin read" on public.zayya_users;
drop policy if exists "own insert" on public.zayya_users;
drop policy if exists "own update" on public.zayya_users;
create policy "own or admin read" on public.zayya_users for select to authenticated using (user_id = (select auth.uid()) or public.is_admin());
create policy "own insert" on public.zayya_users for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own update" on public.zayya_users for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

alter table public.zayya_admin_permissions enable row level security;
drop policy if exists "own or admin read" on public.zayya_admin_permissions;
drop policy if exists "only super admin writes" on public.zayya_admin_permissions;
create policy "own or admin read" on public.zayya_admin_permissions for select to authenticated using (user_id = (select auth.uid()) or public.is_admin());
create policy "only super admin writes" on public.zayya_admin_permissions for all to authenticated using (public.is_super()) with check (public.is_super());

-- Public image bucket; only admins can upload, replace or delete files.
insert into storage.buckets(id,name,public) values('site-images','site-images',true) on conflict do nothing;
drop policy if exists "admin upload" on storage.objects;
drop policy if exists "admin update" on storage.objects;
drop policy if exists "admin delete" on storage.objects;
create policy "admin upload" on storage.objects for insert to authenticated with check (bucket_id='site-images' and public.is_admin());
create policy "admin update" on storage.objects for update to authenticated using (bucket_id='site-images' and public.is_admin()) with check (bucket_id='site-images' and public.is_admin());
create policy "admin delete" on storage.objects for delete to authenticated using (bucket_id='site-images' and public.is_admin());

-- IMPORTANT: Do not add an admin in this file. First create your account on the website.
-- Then follow README step 4 to promote your own auth.users UUID to super_admin.
