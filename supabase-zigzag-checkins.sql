create table if not exists public.zigzag_checkins (
  day smallint not null check (day between 1 and 14),
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (day, user_id)
);

alter table public.zigzag_checkins enable row level security;

drop policy if exists "Zigzag check-ins are publicly readable" on public.zigzag_checkins;
create policy "Zigzag check-ins are publicly readable" on public.zigzag_checkins
  for select using (true);
drop policy if exists "Users create their own zigzag check-ins" on public.zigzag_checkins;
create policy "Users create their own zigzag check-ins" on public.zigzag_checkins
  for insert to authenticated with check (user_id = (select auth.uid()));
drop policy if exists "Users delete their own zigzag check-ins" on public.zigzag_checkins;
create policy "Users delete their own zigzag check-ins" on public.zigzag_checkins
  for delete to authenticated using (user_id = (select auth.uid()));

grant usage on schema public to anon, authenticated;
grant select on public.zigzag_checkins to anon, authenticated;
grant insert, delete on public.zigzag_checkins to authenticated;
