-- Meditrue Visual Aid team workspace
-- Run ONLY in a NEW, DEDICATED Supabase project for Visual Aid.
-- Do not reuse the Billing ERP database. Never expose a service_role key in browser code.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  role text not null default 'mr' check (role in ('admin','mr')),
  territory text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.doctor_visits (
  id uuid primary key default gen_random_uuid(),
  mr_id uuid not null references public.profiles(id) on delete restrict,
  doctor_name text not null check (char_length(doctor_name) between 1 and 120),
  area text not null default '',
  visited_on date not null default current_date,
  brands text[] not null default '{}',
  discussion text not null check (char_length(discussion) between 1 and 3000),
  next_follow_up date,
  status text not null default 'Detailed',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists doctor_visits_mr_date_idx on public.doctor_visits(mr_id, visited_on desc);
create index if not exists doctor_visits_followup_idx on public.doctor_visits(next_follow_up);

create or replace function public.current_member_is_admin()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin' and active = true
  );
$$;

create or replace function public.current_member_is_active()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and active = true
  );
$$;

create or replace function public.handle_new_visual_aid_user()
returns trigger language plpgsql security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, role, active)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    'mr',
    true
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_visual_aid_user_created on auth.users;
create trigger on_visual_aid_user_created
after insert on auth.users
for each row execute procedure public.handle_new_visual_aid_user();

create or replace function public.set_doctor_visit_updated_at()
returns trigger language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists doctor_visits_updated_at on public.doctor_visits;
create trigger doctor_visits_updated_at
before update on public.doctor_visits
for each row execute procedure public.set_doctor_visit_updated_at();

alter table public.profiles enable row level security;
alter table public.doctor_visits enable row level security;

drop policy if exists "Members read own profile or admins read all" on public.profiles;
create policy "Members read own profile or admins read all"
on public.profiles for select to authenticated
using (id = auth.uid() or public.current_member_is_admin());

drop policy if exists "Admins update team profiles" on public.profiles;
create policy "Admins update team profiles"
on public.profiles for update to authenticated
using (public.current_member_is_admin())
with check (public.current_member_is_admin());

drop policy if exists "Active members read permitted visits" on public.doctor_visits;
create policy "Active members read permitted visits"
on public.doctor_visits for select to authenticated
using (
  public.current_member_is_active()
  and (mr_id = auth.uid() or public.current_member_is_admin())
);

drop policy if exists "Active members create own visits" on public.doctor_visits;
create policy "Active members create own visits"
on public.doctor_visits for insert to authenticated
with check (
  public.current_member_is_active()
  and mr_id = auth.uid()
);

drop policy if exists "Members update own visits; admins update all" on public.doctor_visits;
create policy "Members update own visits; admins update all"
on public.doctor_visits for update to authenticated
using (
  public.current_member_is_active()
  and (mr_id = auth.uid() or public.current_member_is_admin())
)
with check (
  public.current_member_is_active()
  and (mr_id = auth.uid() or public.current_member_is_admin())
);

drop policy if exists "Members delete own visits; admins delete all" on public.doctor_visits;
create policy "Members delete own visits; admins delete all"
on public.doctor_visits for delete to authenticated
using (
  public.current_member_is_active()
  and (mr_id = auth.uid() or public.current_member_is_admin())
);

grant usage on schema public to authenticated;
grant select on public.profiles to authenticated;\ngrant update (full_name, role, territory, active) on public.profiles to authenticated;
grant select, insert, update, delete on public.doctor_visits to authenticated;

-- FIRST ADMIN: after you create your own user in Supabase Authentication > Users,
-- run this once, replacing the email with your own login email:
-- update public.profiles p
-- set role = 'admin', full_name = 'Meditrue Owner'
-- from auth.users u
-- where p.id = u.id and lower(u.email) = lower('YOUR_ADMIN_EMAIL');

-- Invite MRs from Authentication > Users. New profiles default to role='mr'.
-- Assign their name and territory in Table Editor > profiles.
