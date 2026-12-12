-- Tablas de la malla interactiva: opiniones, votos de "útil", reportes y banco de recursos.
-- Pégalo en Supabase → SQL Editor → Run. Se puede volver a ejecutar sin perder datos.
-- Antes: Authentication → Sign In / Providers → activa "Allow anonymous sign-ins".

-- ===== Opiniones =====
create table if not exists public.resenas (
  id          bigint generated always as identity primary key,
  curso       text not null check (char_length(curso) <= 120),         -- nombre normalizado del curso (compartido entre planes)
  plan        text not null check (plan in ('2018','2023')),             -- plan con el que lo llevó quien opina
  uid         uuid not null default auth.uid() references auth.users on delete cascade,
  alias       text check (char_length(alias) <= 40),
  periodo     text check (char_length(periodo) <= 12),
  estrellas   int  not null check (estrellas between 1 and 5),
  dificultad  int  not null check (dificultad between 1 and 5),
  texto       text check (char_length(texto) <= 600),
  oculto      boolean not null default false,                            -- para moderar sin borrar
  creado      timestamptz not null default now(),
  unique (curso, uid)                                                    -- una opinión por persona y curso (se edita)
);
alter table public.resenas add column if not exists etiquetas text[] not null default '{}'
  check (cardinality(etiquetas) <= 4);

alter table public.resenas enable row level security;
drop policy if exists "leer" on public.resenas;
drop policy if exists "crear" on public.resenas;
drop policy if exists "editar" on public.resenas;
drop policy if exists "borrar" on public.resenas;
create policy "leer"   on public.resenas for select using (not oculto or uid = auth.uid());
create policy "crear"  on public.resenas for insert with check (uid = auth.uid() and oculto = false);
create policy "editar" on public.resenas for update using (uid = auth.uid()) with check (uid = auth.uid() and oculto = false);
create policy "borrar" on public.resenas for delete using (uid = auth.uid());

-- ===== Votos de "útil" (clave = 'r:<curso>|<uid del autor>') =====
create table if not exists public.votos (
  clave  text not null check (char_length(clave) <= 200),
  uid    uuid not null default auth.uid() references auth.users on delete cascade,
  creado timestamptz not null default now(),
  primary key (clave, uid)
);
alter table public.votos enable row level security;
drop policy if exists "leer" on public.votos;
drop policy if exists "crear" on public.votos;
drop policy if exists "borrar" on public.votos;
create policy "leer"   on public.votos for select using (true);
create policy "crear"  on public.votos for insert with check (uid = auth.uid());
create policy "borrar" on public.votos for delete using (uid = auth.uid());

-- ===== Reportes (3 reportes de personas distintas ocultan el comentario o recurso en la página) =====
create table if not exists public.reportes (
  clave  text not null check (char_length(clave) <= 200),
  uid    uuid not null default auth.uid() references auth.users on delete cascade,
  motivo text check (char_length(motivo) <= 60),
  creado timestamptz not null default now(),
  primary key (clave, uid)
);
alter table public.reportes enable row level security;
drop policy if exists "leer" on public.reportes;
drop policy if exists "crear" on public.reportes;
drop policy if exists "editar" on public.reportes;
create policy "leer"   on public.reportes for select using (true);
create policy "crear"  on public.reportes for insert with check (uid = auth.uid());
create policy "editar" on public.reportes for update using (uid = auth.uid()) with check (uid = auth.uid());

-- ===== Banco de recursos =====
create table if not exists public.recursos (
  id      bigint generated always as identity primary key,
  curso   text not null check (char_length(curso) <= 120),
  uid     uuid not null default auth.uid() references auth.users on delete cascade,
  titulo  text not null check (char_length(titulo) between 3 and 100),
  url     text not null check (url like 'https://%' and char_length(url) <= 500),
  tipo    text not null check (tipo in ('apuntes','examen','video','libro','software','otro')),
  oculto  boolean not null default false,
  creado  timestamptz not null default now()
);
alter table public.recursos enable row level security;
drop policy if exists "leer" on public.recursos;
drop policy if exists "crear" on public.recursos;
drop policy if exists "borrar" on public.recursos;
create policy "leer"   on public.recursos for select using (not oculto or uid = auth.uid());
create policy "crear"  on public.recursos for insert with check (uid = auth.uid() and oculto = false);
create policy "borrar" on public.recursos for delete using (uid = auth.uid());

-- Moderar: en Table Editor pon oculto = true en la fila de "resenas" o "recursos" que quieras esconder.
-- Para ver qué revisar primero:
--   select clave, count(*) as reportes, array_agg(motivo) from public.reportes group by clave order by 2 desc;
