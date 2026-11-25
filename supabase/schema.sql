-- =====================================================================
-- App Treino Academia - schema do banco (Supabase / PostgreSQL)
-- Como usar: Supabase Dashboard > SQL Editor > New query > cole este
-- arquivo inteiro > Run. Pode ser executado mais de uma vez.
--
-- Requisito 5 (CRUD): tabela public.treinos (cadastrar, listar, editar,
--   excluir). Dados COMPARTILHADOS entre todos os usuários logados:
--   não há filtro por usuário nas políticas.
-- Requisito 6 (segurança): RLS ligado e políticas só para o papel
--   "authenticated". O papel "anon" (quem não fez login) não acessa nada.
-- Requisito 7 (filtros): colunas nome, grupo_muscular e dia_semana,
--   com índices, usadas nos filtros da consulta.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Tabela principal do CRUD: treinos
-- ---------------------------------------------------------------------
create table if not exists public.treinos (
  id               bigint generated always as identity primary key,
  nome             text        not null
                   check (char_length(btrim(nome)) between 2 and 80),
  -- Valores aceitos espelham lib/models/grupo_muscular.dart
  grupo_muscular   text        not null
                   check (grupo_muscular in (
                     'peito', 'costas', 'pernas', 'ombros', 'bracos',
                     'abdomen', 'gluteos', 'cardio', 'corpo_inteiro')),
  -- 1 = segunda-feira ... 7 = domingo (igual a DateTime.weekday do Dart)
  dia_semana       smallint    not null check (dia_semana between 1 and 7),
  duracao_minutos  integer     not null default 60
                   check (duracao_minutos between 5 and 300),
  observacoes      text        check (char_length(observacoes) <= 500),
  -- Apenas informativo (quem cadastrou). NÃO é usado para separar dados.
  criado_por_email text        default (auth.jwt() ->> 'email'),
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

comment on table public.treinos is
  'Treinos da academia, compartilhados entre os usuários logados.';

-- Índices que ajudam os filtros do requisito 7
create index if not exists treinos_grupo_muscular_idx on public.treinos (grupo_muscular);
create index if not exists treinos_dia_semana_idx     on public.treinos (dia_semana);

-- Atualiza updated_at a cada UPDATE
create or replace function public.definir_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists treinos_updated_at on public.treinos;
create trigger treinos_updated_at
  before update on public.treinos
  for each row execute function public.definir_updated_at();

-- ---------------------------------------------------------------------
-- 2. Tabela OPCIONAL: exercícios de cada treino
--    (só se o grupo tiver tempo; o requisito 5 já é atendido por treinos)
--    wger_exercicio_id guarda o id do exercício escolhido no catálogo
--    da API wger (requisito 3), ligando as duas partes do app.
-- ---------------------------------------------------------------------
create table if not exists public.exercicios_do_treino (
  id                 bigint generated always as identity primary key,
  treino_id          bigint      not null
                     references public.treinos (id) on delete cascade,
  nome               text        not null
                     check (char_length(btrim(nome)) between 2 and 120),
  series             smallint    not null default 3 check (series between 1 and 20),
  repeticoes         smallint    not null default 12 check (repeticoes between 1 and 100),
  carga_kg           numeric(6,2) check (carga_kg >= 0),
  wger_exercicio_id  integer,
  ordem              smallint    not null default 0,
  created_at         timestamptz not null default now()
);

create index if not exists exercicios_do_treino_treino_idx
  on public.exercicios_do_treino (treino_id);

-- ---------------------------------------------------------------------
-- 3. Segurança (requisito 6): RLS ligado + acesso só para authenticated
-- ---------------------------------------------------------------------
alter table public.treinos              enable row level security;
alter table public.exercicios_do_treino enable row level security;

-- Defesa extra: o papel anon não recebe nenhum privilégio nas tabelas.
revoke all on public.treinos              from anon;
revoke all on public.exercicios_do_treino from anon;
grant select, insert, update, delete on public.treinos              to authenticated;
grant select, insert, update, delete on public.exercicios_do_treino to authenticated;

-- treinos: qualquer usuário LOGADO lê e escreve (dados compartilhados)
drop policy if exists "treinos_select_autenticados" on public.treinos;
create policy "treinos_select_autenticados" on public.treinos
  for select to authenticated using (true);

drop policy if exists "treinos_insert_autenticados" on public.treinos;
create policy "treinos_insert_autenticados" on public.treinos
  for insert to authenticated with check (true);

drop policy if exists "treinos_update_autenticados" on public.treinos;
create policy "treinos_update_autenticados" on public.treinos
  for update to authenticated using (true) with check (true);

drop policy if exists "treinos_delete_autenticados" on public.treinos;
create policy "treinos_delete_autenticados" on public.treinos
  for delete to authenticated using (true);

-- exercicios_do_treino: mesma regra
drop policy if exists "exercicios_select_autenticados" on public.exercicios_do_treino;
create policy "exercicios_select_autenticados" on public.exercicios_do_treino
  for select to authenticated using (true);

drop policy if exists "exercicios_insert_autenticados" on public.exercicios_do_treino;
create policy "exercicios_insert_autenticados" on public.exercicios_do_treino
  for insert to authenticated with check (true);

drop policy if exists "exercicios_update_autenticados" on public.exercicios_do_treino;
create policy "exercicios_update_autenticados" on public.exercicios_do_treino
  for update to authenticated using (true) with check (true);

drop policy if exists "exercicios_delete_autenticados" on public.exercicios_do_treino;
create policy "exercicios_delete_autenticados" on public.exercicios_do_treino
  for delete to authenticated using (true);

-- ---------------------------------------------------------------------
-- 4. Conferência (rode separadamente e tire print para a apresentação)
-- ---------------------------------------------------------------------
-- RLS ligado? (relrowsecurity deve ser true nas duas tabelas)
--   select relname, relrowsecurity
--   from pg_class
--   where relname in ('treinos', 'exercicios_do_treino');
--
-- Políticas criadas (roles deve ser {authenticated}):
--   select tablename, policyname, cmd, roles
--   from pg_policies
--   where schemaname = 'public'
--   order by tablename, cmd;
