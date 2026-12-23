-- PROOFLOOP — esquema PostgreSQL + RLS preparado para Supabase.
-- NO ejecutado todavía: requiere el proyecto Supabase del propietario.
-- Ejecutar en el SQL Editor de Supabase y revisar las políticas antes de abrir registro público.

create extension if not exists pgcrypto;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null check (username ~ '^[a-z0-9_]{3,30}$'),
  display_name text not null,
  bio text default '',
  focus text default '',
  role text not null default 'user' check (role in ('user','admin')),
  plan text not null default 'free' check (plan in ('free','pro','business')),
  blocked boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name text not null,
  created_at timestamptz not null default now()
);

create table public.goals (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  description text default '',
  target_date date,
  status text not null default 'active' check (status in ('active','completed','archived')),
  created_at timestamptz not null default now()
);
create index goals_profile_idx on public.goals(profile_id, created_at desc);

create table public.proofs (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  goal_id uuid references public.goals(id) on delete set null,
  category_id uuid references public.categories(id) on delete set null,
  title text not null,
  body text default '',
  evidence text default '',
  image_path text,
  privacy text not null default 'public' check (privacy in ('public','followers','private')),
  hidden boolean not null default false,
  views integer not null default 0 check (views >= 0),
  proof_date date not null default current_date,
  created_at timestamptz not null default now()
);
create index proofs_feed_idx on public.proofs(privacy, hidden, created_at desc);
create index proofs_profile_idx on public.proofs(profile_id, created_at desc);

create table public.comments (
  id uuid primary key default gen_random_uuid(),
  proof_id uuid not null references public.proofs(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 1000),
  hidden boolean not null default false,
  created_at timestamptz not null default now()
);
create index comments_proof_idx on public.comments(proof_id, created_at);

create table public.reactions (
  proof_id uuid not null references public.proofs(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  kind text not null default 'proof',
  created_at timestamptz not null default now(),
  primary key (proof_id, profile_id)
);

create table public.follows (
  follower_id uuid not null references public.profiles(id) on delete cascade,
  following_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (follower_id, following_id),
  check (follower_id <> following_id)
);

create table public.blocks (
  blocker_id uuid not null references public.profiles(id) on delete cascade,
  blocked_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);

create table public.challenges (
  id uuid primary key default gen_random_uuid(),
  creator_id uuid not null references public.profiles(id) on delete cascade,
  category_id uuid references public.categories(id) on delete set null,
  title text not null,
  description text default '',
  duration_days integer not null check (duration_days in (7,30,90)),
  starts_on date not null default current_date,
  created_at timestamptz not null default now()
);

create table public.challenge_participants (
  challenge_id uuid not null references public.challenges(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  progress integer not null default 0 check (progress >= 0),
  completed_at timestamptz,
  joined_at timestamptz not null default now(),
  primary key (challenge_id, profile_id)
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  kind text not null,
  payload jsonb not null default '{}'::jsonb,
  read_at timestamptz,
  created_at timestamptz not null default now()
);
create index notifications_profile_idx on public.notifications(profile_id, created_at desc);

create table public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  target_type text not null check (target_type in ('proof','profile','comment')),
  target_id uuid not null,
  reason text not null,
  status text not null default 'open' check (status in ('open','resolved','dismissed')),
  created_at timestamptz not null default now()
);

create table public.invites (
  id uuid primary key default gen_random_uuid(),
  creator_id uuid not null references public.profiles(id) on delete cascade,
  code text unique not null,
  redeemed_by uuid references public.profiles(id) on delete set null,
  redeemed_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.settings (
  key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- RLS: activar en todas las tablas. Las políticas finas (seguidores/bloqueos/admin)
-- deben revisarse con el modelo de autenticación real antes del lanzamiento público.
alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.goals enable row level security;
alter table public.proofs enable row level security;
alter table public.comments enable row level security;
alter table public.reactions enable row level security;
alter table public.follows enable row level security;
alter table public.blocks enable row level security;
alter table public.challenges enable row level security;
alter table public.challenge_participants enable row level security;
alter table public.notifications enable row level security;
alter table public.reports enable row level security;
alter table public.invites enable row level security;
alter table public.settings enable row level security;

create policy "profiles public read" on public.profiles for select using (true);
create policy "own profile write" on public.profiles for all using (auth.uid() = id) with check (auth.uid() = id);
create policy "categories public read" on public.categories for select using (true);
create policy "public proofs read" on public.proofs for select
  using (hidden = false and (privacy = 'public' or profile_id = auth.uid()));
create policy "own proofs write" on public.proofs for all
  using (profile_id = auth.uid()) with check (profile_id = auth.uid());
create policy "own goals" on public.goals for all
  using (profile_id = auth.uid()) with check (profile_id = auth.uid());
create policy "comments read" on public.comments for select using (hidden = false);
create policy "own comments" on public.comments for all
  using (profile_id = auth.uid()) with check (profile_id = auth.uid());
create policy "own reactions" on public.reactions for all
  using (profile_id = auth.uid()) with check (profile_id = auth.uid());
create policy "own follows" on public.follows for all
  using (follower_id = auth.uid()) with check (follower_id = auth.uid());
create policy "own blocks" on public.blocks for all
  using (blocker_id = auth.uid()) with check (blocker_id = auth.uid());
create policy "challenges public read" on public.challenges for select using (true);
create policy "own challenges" on public.challenges for all
  using (creator_id = auth.uid()) with check (creator_id = auth.uid());
create policy "participants read" on public.challenge_participants for select using (true);
create policy "own participation" on public.challenge_participants for all
  using (profile_id = auth.uid()) with check (profile_id = auth.uid());
create policy "own notifications" on public.notifications for all
  using (profile_id = auth.uid()) with check (profile_id = auth.uid());
create policy "create reports" on public.reports for insert with check (reporter_id = auth.uid());
create policy "own invites" on public.invites for all
  using (creator_id = auth.uid()) with check (creator_id = auth.uid());

-- Categorías iniciales (8)
insert into public.categories (slug, name) values
  ('fitness','Fitness'),('salud','Salud'),('estudio','Estudio'),('trabajo','Trabajo'),
  ('dinero','Dinero'),('creatividad','Creatividad'),('habitos','Hábitos'),('deporte','Deporte')
on conflict (slug) do nothing;

-- Perfil automático al registrarse
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare base text; uname text;
begin
  base := lower(regexp_replace(split_part(new.email,'@',1),'[^a-z0-9_]','','g'));
  if base is null or length(base) < 3 then base := 'user'; end if;
  uname := left(base, 24);
  if exists (select 1 from public.profiles where username = uname) then
    uname := left(base, 20) || '_' || left(replace(new.id::text,'-',''), 6);
  end if;
  insert into public.profiles (id, username, display_name)
  values (new.id, uname, coalesce(new.raw_user_meta_data->>'display_name', uname))
  on conflict (id) do nothing;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- Pruebas de seguidores visibles para quien sigue al autor
drop policy if exists "public proofs read" on public.proofs;
create policy "proofs read by privacy" on public.proofs for select using (
  hidden = false and (
    privacy = 'public'
    or profile_id = auth.uid()
    or (privacy = 'followers' and exists (
      select 1 from public.follows f
      where f.follower_id = auth.uid() and f.following_id = proofs.profile_id))
  )
);

-- Permisos de la API de datos (RLS sigue filtrando filas)
grant select on public.categories, public.profiles, public.goals, public.proofs,
  public.comments, public.reactions, public.follows, public.challenges,
  public.challenge_participants to anon, authenticated;
grant select, insert, update, delete on public.profiles, public.goals, public.proofs,
  public.comments, public.reactions, public.follows, public.blocks,
  public.challenges, public.challenge_participants, public.notifications,
  public.reports, public.invites, public.settings to authenticated;

-- Rol de perfil (user/admin); nadie puede auto-ascenderse desde la API
alter table public.profiles add column if not exists role text not null default 'user'
  check (role in ('user','admin'));
revoke update on public.profiles from authenticated;
grant update (username, display_name, avatar_url, bio) on public.profiles to authenticated;
