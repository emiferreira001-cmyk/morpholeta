create table if not exists public.fasting_participants (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  active boolean not null default true,
  updated_at timestamptz not null default now()
);

create table if not exists public.fasting_results (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  mode text not null check (mode in ('together', 'solo')),
  minutes integer not null check (minutes between 1 and 10080),
  created_at timestamptz not null default now()
);

alter table public.fasting_participants enable row level security;
alter table public.fasting_results enable row level security;

drop policy if exists "Fasting participants are publicly readable" on public.fasting_participants;
create policy "Fasting participants are publicly readable" on public.fasting_participants
  for select using (true);
drop policy if exists "Users manage their fasting participation" on public.fasting_participants;
create policy "Users manage their fasting participation" on public.fasting_participants
  for all to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

drop policy if exists "Fasting results are publicly readable" on public.fasting_results;
create policy "Fasting results are publicly readable" on public.fasting_results
  for select using (true);
drop policy if exists "Users create their own fasting results" on public.fasting_results;
create policy "Users create their own fasting results" on public.fasting_results
  for insert to authenticated with check (user_id = (select auth.uid()));

grant select on public.fasting_participants, public.fasting_results to anon, authenticated;
grant insert, update on public.fasting_participants to authenticated;
grant insert on public.fasting_results to authenticated;
