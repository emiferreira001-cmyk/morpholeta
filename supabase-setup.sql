-- For no-email profiles, enable anonymous sign-ins in Supabase Auth settings.
-- This project setting cannot be enabled from SQL.

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 30),
  avatar_color text not null default 'from-morpho-500 to-morpho-700',
  avatar_url text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  category text not null check (category in ('Desafios', 'NFs', 'Pratos')),
  body text not null default '' check (char_length(body) <= 5000),
  media_type text check (media_type in ('image', 'video')),
  media_url text,
  created_at timestamptz not null default now(),
  check (char_length(body) > 0 or media_url is not null)
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  body text not null check (char_length(body) between 1 and 500),
  created_at timestamptz not null default now()
);

create table if not exists public.likes (
  post_id uuid not null references public.posts (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create table if not exists public.meals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  category text not null check (category in ('Café da Manhã', 'Almoço', 'Lanche', 'Jantar')),
  title text not null check (char_length(title) between 1 and 100),
  description text not null default '' check (char_length(description) <= 1000),
  image_url text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.zigzag_checkins (
  day smallint not null check (day between 1 and 14),
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (day, user_id)
);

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

alter table public.profiles enable row level security;
alter table public.posts enable row level security;
alter table public.comments enable row level security;
alter table public.likes enable row level security;
alter table public.meals enable row level security;
alter table public.zigzag_checkins enable row level security;
alter table public.fasting_participants enable row level security;
alter table public.fasting_results enable row level security;

drop policy if exists "Profiles are publicly readable" on public.profiles;
create policy "Profiles are publicly readable" on public.profiles
  for select using (true);
drop policy if exists "Users create their own profile" on public.profiles;
create policy "Users create their own profile" on public.profiles
  for insert to authenticated with check (id = (select auth.uid()));
drop policy if exists "Users update their own profile" on public.profiles;
create policy "Users update their own profile" on public.profiles
  for update to authenticated using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

drop policy if exists "Posts are publicly readable" on public.posts;
create policy "Posts are publicly readable" on public.posts
  for select using (true);
drop policy if exists "Signed-in users create their own posts" on public.posts;
create policy "Signed-in users create their own posts" on public.posts
  for insert to authenticated with check (user_id = (select auth.uid()));
drop policy if exists "Authors update their own posts" on public.posts;
create policy "Authors update their own posts" on public.posts
  for update to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
drop policy if exists "Authors delete their own posts" on public.posts;
create policy "Authors delete their own posts" on public.posts
  for delete to authenticated using (user_id = (select auth.uid()));

drop policy if exists "Comments are publicly readable" on public.comments;
create policy "Comments are publicly readable" on public.comments
  for select using (true);
drop policy if exists "Signed-in users create their own comments" on public.comments;
create policy "Signed-in users create their own comments" on public.comments
  for insert to authenticated with check (user_id = (select auth.uid()));
drop policy if exists "Authors delete their own comments" on public.comments;
create policy "Authors delete their own comments" on public.comments
  for delete to authenticated using (user_id = (select auth.uid()));

drop policy if exists "Likes are publicly readable" on public.likes;
create policy "Likes are publicly readable" on public.likes
  for select using (true);
drop policy if exists "Users add their own likes" on public.likes;
create policy "Users add their own likes" on public.likes
  for insert to authenticated with check (user_id = (select auth.uid()));
drop policy if exists "Users remove their own likes" on public.likes;
create policy "Users remove their own likes" on public.likes
  for delete to authenticated using (user_id = (select auth.uid()));

drop policy if exists "Meals are publicly readable" on public.meals;
create policy "Meals are publicly readable" on public.meals
  for select using (true);
drop policy if exists "Signed-in users create their own meals" on public.meals;
create policy "Signed-in users create their own meals" on public.meals
  for insert to authenticated with check (user_id = (select auth.uid()));
drop policy if exists "Authors update their own meals" on public.meals;
create policy "Authors update their own meals" on public.meals
  for update to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
drop policy if exists "Authors delete their own meals" on public.meals;
create policy "Authors delete their own meals" on public.meals
  for delete to authenticated using (user_id = (select auth.uid()));

drop policy if exists "Zigzag check-ins are publicly readable" on public.zigzag_checkins;
create policy "Zigzag check-ins are publicly readable" on public.zigzag_checkins
  for select using (true);
drop policy if exists "Users create their own zigzag check-ins" on public.zigzag_checkins;
create policy "Users create their own zigzag check-ins" on public.zigzag_checkins
  for insert to authenticated with check (user_id = (select auth.uid()));
drop policy if exists "Users delete their own zigzag check-ins" on public.zigzag_checkins;
create policy "Users delete their own zigzag check-ins" on public.zigzag_checkins
  for delete to authenticated using (user_id = (select auth.uid()));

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

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('community-media', 'community-media', true, 12582912, array['image/jpeg', 'image/png', 'image/webp', 'image/gif'])
on conflict (id) do update set public = true, file_size_limit = 12582912,
  allowed_mime_types = array['image/jpeg', 'image/png', 'image/webp', 'image/gif'];

drop policy if exists "Community media is publicly readable" on storage.objects;
create policy "Community media is publicly readable" on storage.objects
  for select using (bucket_id = 'community-media');
drop policy if exists "Users upload media to their own folder" on storage.objects;
create policy "Users upload media to their own folder" on storage.objects
  for insert to authenticated with check (
    bucket_id = 'community-media'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
drop policy if exists "Users delete media from their own folder" on storage.objects;
create policy "Users delete media from their own folder" on storage.objects
  for delete to authenticated using (
    bucket_id = 'community-media'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

grant usage on schema public to anon, authenticated;
grant select on public.profiles, public.posts, public.comments, public.likes, public.meals, public.zigzag_checkins, public.fasting_participants, public.fasting_results to anon, authenticated;
grant insert, update on public.profiles to authenticated;
grant insert, update, delete on public.posts, public.comments, public.likes, public.meals to authenticated;
grant insert, delete on public.zigzag_checkins to authenticated;
grant insert, update on public.fasting_participants to authenticated;
grant insert on public.fasting_results to authenticated;
