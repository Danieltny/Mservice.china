-- Portal do cliente MS Services China
-- Rode este arquivo no SQL Editor do Supabase (uma vez, em projeto novo).

-- 1. Administradores (você). Só quem está aqui pode criar/editar conteúdo.
create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

-- 2. Projetos de pesquisa de produto, cada um pertence a um cliente (login do Supabase Auth).
create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  summary text,
  status text not null default 'em andamento',
  created_at timestamptz not null default now()
);

-- 3. Atualizações de cada projeto. Cada uma pertence a uma etapa (0 a 3).
create table if not exists public.updates (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  stage_index int not null default 0 check (stage_index between 0 and 3),
  title text not null,
  body text,
  created_at timestamptz not null default now()
);

-- 4. Amostras de cada projeto.
create table if not exists public.samples (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  name text not null,
  notes text,
  created_at timestamptz not null default now()
);

-- 5. Fotos das amostras (arquivos ficam no Storage; aqui guardamos o caminho).
create table if not exists public.sample_photos (
  id uuid primary key default gen_random_uuid(),
  sample_id uuid not null references public.samples(id) on delete cascade,
  storage_path text not null,
  created_at timestamptz not null default now()
);

-- Função auxiliar: o usuário logado é administrador?
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;

-- Função auxiliar: o usuário logado é dono deste projeto?
create or replace function public.owns_project(p_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.projects where id = p_id and client_id = auth.uid()
  );
$$;

-- Row Level Security: ativa em todas as tabelas.
alter table public.admins enable row level security;
alter table public.projects enable row level security;
alter table public.updates enable row level security;
alter table public.samples enable row level security;
alter table public.sample_photos enable row level security;

-- admins: ninguém lê a lista pelo site; só o próprio admin verifica se é admin.
create policy "admins: ver a própria linha"
  on public.admins for select
  using (user_id = auth.uid());

-- projects: cliente vê os próprios; admin vê e gerencia todos.
create policy "projects: cliente lê os próprios"
  on public.projects for select
  using (client_id = auth.uid() or public.is_admin());

create policy "projects: admin escreve"
  on public.projects for all
  using (public.is_admin())
  with check (public.is_admin());

-- updates, samples: cliente lê se for dono do projeto; admin escreve.
create policy "updates: cliente lê"
  on public.updates for select
  using (public.owns_project(project_id) or public.is_admin());

create policy "updates: admin escreve"
  on public.updates for all
  using (public.is_admin())
  with check (public.is_admin());

create policy "samples: cliente lê"
  on public.samples for select
  using (public.owns_project(project_id) or public.is_admin());

create policy "samples: admin escreve"
  on public.samples for all
  using (public.is_admin())
  with check (public.is_admin());

-- sample_photos: cliente lê se a amostra pertencer a um projeto dele.
create policy "sample_photos: cliente lê"
  on public.sample_photos for select
  using (
    public.is_admin() or exists (
      select 1 from public.samples s
      where s.id = sample_photos.sample_id
        and public.owns_project(s.project_id)
    )
  );

create policy "sample_photos: admin escreve"
  on public.sample_photos for all
  using (public.is_admin())
  with check (public.is_admin());

-- 6. Storage: bucket privado para as fotos.
-- Caminho dos arquivos: <project_id>/<sample_id>/<nome-do-arquivo>
insert into storage.buckets (id, name, public)
values ('sample-photos', 'sample-photos', false)
on conflict (id) do nothing;

create policy "fotos: cliente lê as do próprio projeto"
  on storage.objects for select
  using (
    bucket_id = 'sample-photos' and (
      public.is_admin() or public.owns_project(((storage.foldername(name))[1])::uuid)
    )
  );

create policy "fotos: admin envia"
  on storage.objects for insert
  with check (bucket_id = 'sample-photos' and public.is_admin());

create policy "fotos: admin altera"
  on storage.objects for update
  using (bucket_id = 'sample-photos' and public.is_admin());

create policy "fotos: admin apaga"
  on storage.objects for delete
  using (bucket_id = 'sample-photos' and public.is_admin());

-- Depois de criar seu usuário admin pelo painel (Authentication > Users),
-- rode, trocando o e-mail pelo seu:
--   insert into public.admins (user_id)
--   select id from auth.users where email = 'seu-email@exemplo.com';
