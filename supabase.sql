-- Base de données de l'application « Laïcité à l'hôpital »
-- À coller dans Supabase > SQL Editor > New query, puis cliquer sur « Run ».

-- 1. Profils des agents (créés automatiquement à l'inscription)
create table if not exists public.profiles (
  id uuid primary key references auth.users on delete cascade,
  email text,
  prenom text,
  nom text,
  service text,
  is_admin boolean not null default false,
  created_at timestamptz not null default now()
);

-- 2. Progression de chaque agent
create table if not exists public.progress (
  user_id uuid primary key references auth.users on delete cascade,
  data jsonb not null default '{}'::jsonb,
  modules int not null default 0,
  score int,
  validated_at timestamptz,
  updated_at timestamptz not null default now()
);

-- 3. Qui est responsable de la formation ?
create or replace function public.is_admin() returns boolean
language sql security definer stable set search_path = public as $$
  select coalesce((select is_admin from public.profiles where id = auth.uid()), false);
$$;

-- 4. Création du profil à l'inscription
--    Pour n'accepter que les adresses de l'hôpital, remplacez '' par 'ch-rodez.fr' (par exemple).
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
declare domaine text := '';
begin
  if domaine <> '' and lower(split_part(new.email, '@', 2)) <> domaine then
    raise exception 'Adresse e-mail non autorisee (domain)';
  end if;
  insert into public.profiles (id, email, prenom, nom, service)
  values (new.id, new.email,
          new.raw_user_meta_data->>'prenom',
          new.raw_user_meta_data->>'nom',
          new.raw_user_meta_data->>'service');
  return new;
end; $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- 5. Règles d'accès : chacun voit ses données, les responsables voient tout
alter table public.profiles enable row level security;
alter table public.progress enable row level security;

drop policy if exists "profil: lecture" on public.profiles;
create policy "profil: lecture" on public.profiles
  for select using (id = auth.uid() or public.is_admin());

drop policy if exists "progression: lecture" on public.progress;
create policy "progression: lecture" on public.progress
  for select using (user_id = auth.uid() or public.is_admin());

drop policy if exists "progression: creation" on public.progress;
create policy "progression: creation" on public.progress
  for insert with check (user_id = auth.uid());

drop policy if exists "progression: mise a jour" on public.progress;
create policy "progression: mise a jour" on public.progress
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());

-- 6. Donner le rôle de responsable à une personne (après son inscription) :
-- update public.profiles set is_admin = true where email = 'adresse@exemple.fr';
