-- Crossway Members Portal database setup. Run in Supabase SQL Editor.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '', email text not null,
 status text not null default 'pending' check(status in ('pending','approved','rejected')),
 role text not null default 'member' check(role in ('member','admin')),
 avatar_url text, created_at timestamptz not null default now()
);
create table if not exists public.posts (
 id uuid primary key default gen_random_uuid(), author_id uuid not null references public.profiles(id) on delete cascade, author_name text not null default 'Crossway Member',
 body text not null check(char_length(body) between 1 and 5000), created_at timestamptz not null default now()
);
create table if not exists public.events (
 id uuid primary key default gen_random_uuid(), title text not null, description text, location text,
 starts_at timestamptz not null, created_by uuid references public.profiles(id), created_at timestamptz not null default now()
);
create table if not exists public.team_members (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id) on delete cascade,
 team_name text not null, created_at timestamptz not null default now(), unique(user_id,team_name)
);
create or replace function public.is_approved_member() returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles where id=auth.uid() and status='approved'); $$;
create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles where id=auth.uid() and status='approved' and role='admin'); $$;
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public
as $$ begin
 insert into public.profiles(id,full_name,email,status,role)
 values(new.id,coalesce(new.raw_user_meta_data->>'full_name',''),new.email,'pending','member') on conflict(id) do nothing;
 return new; end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.posts enable row level security;
alter table public.events enable row level security;
alter table public.team_members enable row level security;

-- Profiles: users see their own profile; approved members and admins can see the directory.
drop policy if exists "profiles read" on public.profiles;
create policy "profiles read" on public.profiles for select to authenticated using(id=auth.uid() or public.is_admin());
drop policy if exists "admins update profiles" on public.profiles;
create policy "admins update profiles" on public.profiles for update to authenticated using(public.is_admin()) with check(public.is_admin());

-- Feed
drop policy if exists "approved members read posts" on public.posts;
create policy "approved members read posts" on public.posts for select to authenticated using(public.is_approved_member());
drop policy if exists "approved members create posts" on public.posts;
create policy "approved members create posts" on public.posts for insert to authenticated with check(public.is_approved_member() and author_id=auth.uid());
drop policy if exists "authors or admins delete posts" on public.posts;
create policy "authors or admins delete posts" on public.posts for delete to authenticated using(author_id=auth.uid() or public.is_admin());

-- Events
drop policy if exists "approved members read events" on public.events;
create policy "approved members read events" on public.events for select to authenticated using(public.is_approved_member());
drop policy if exists "admins manage events" on public.events;
create policy "admins manage events" on public.events for all to authenticated using(public.is_admin()) with check(public.is_admin());

-- Team registrations
drop policy if exists "members read team registrations" on public.team_members;
create policy "members read team registrations" on public.team_members for select to authenticated using(user_id=auth.uid() or public.is_admin());
drop policy if exists "members join own teams" on public.team_members;
create policy "members join own teams" on public.team_members for insert to authenticated with check(user_id=auth.uid() and public.is_approved_member());
drop policy if exists "members leave own teams" on public.team_members;
create policy "members leave own teams" on public.team_members for delete to authenticated using(user_id=auth.uid() or public.is_admin());

-- After the first user signs up, promote that account manually:
-- update public.profiles set status='approved', role='admin' where email='YOUR_EMAIL_ADDRESS';
