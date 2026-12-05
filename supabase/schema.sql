-- =====================================================================
-- muque - schema do banco (Supabase / PostgreSQL)
-- Como usar: Supabase Dashboard > SQL Editor > New query > cole este
-- arquivo inteiro > Run. Pode ser executado mais de uma vez: num banco
-- novo ele cria tudo; num banco da versão anterior (treinos
-- compartilhados) ele migra para dados por usuário.
--
-- Cada usuário tem o seu perfil, os seus treinos e os exercícios de cada
-- treino. Quem garante isso é o RLS: as políticas só liberam as linhas
-- do próprio usuário logado (auth.uid()). O papel "anon" não acessa nada.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Função comum: atualiza updated_at a cada UPDATE
-- ---------------------------------------------------------------------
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

-- ---------------------------------------------------------------------
-- Função comum: nome do perfil a partir do cadastro (nome do Google ou
-- do formulário; na falta, o começo do e-mail). Fica sempre dentro do
-- CHECK de perfis (2 a 80 caracteres): se o CHECK falhasse dentro do
-- trigger, o cadastro inteiro seria recusado.
-- ---------------------------------------------------------------------
create or replace function public.nome_do_cadastro(meta jsonb, email text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  nome text := left(btrim(coalesce(
    nullif(btrim(meta ->> 'full_name'), ''),
    nullif(btrim(meta ->> 'name'), ''),
    split_part(email, '@', 1),
    ''
  )), 80);
begin
  if char_length(nome) < 2 then
    return 'Atleta';
  end if;
  return nome;
end;
$$;

-- Só o banco usa (trigger e backfill): não fica exposta na API.
revoke all on function public.nome_do_cadastro(jsonb, text) from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- 1. Perfis: dados básicos de cada usuário (1 para 1 com auth.users)
--    Valores de objetivo e nível espelham lib/models/perfil.dart
-- ---------------------------------------------------------------------
create table if not exists public.perfis (
  id              uuid        primary key references auth.users (id) on delete cascade,
  nome            text        not null check (char_length(btrim(nome)) between 2 and 80),
  objetivo        text        check (objetivo in (
                    'hipertrofia', 'emagrecimento', 'condicionamento', 'forca', 'saude')),
  nivel           text        check (nivel in ('iniciante', 'intermediario', 'avancado')),
  peso_kg         numeric(5,1) check (peso_kg between 20 and 400),
  altura_cm       smallint    check (altura_cm between 100 and 250),
  data_nascimento date        check (data_nascimento between '1900-01-01' and current_date),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);

drop trigger if exists perfis_updated_at on public.perfis;
create trigger perfis_updated_at
  before update on public.perfis
  for each row execute function public.definir_updated_at();

-- O perfil de quem se cadastra é criado pelo trigger da seção 5.
-- Usuários que já existiam antes desta versão também ganham perfil.
insert into public.perfis (id, nome)
select u.id, public.nome_do_cadastro(u.raw_user_meta_data, u.email)
from auth.users u
on conflict (id) do nothing;

-- ---------------------------------------------------------------------
-- 2. Treinos: cada um pertence a um usuário (user_id)
-- ---------------------------------------------------------------------
create table if not exists public.treinos (
  id               bigint generated always as identity primary key,
  user_id          uuid        default auth.uid()
                   references auth.users (id) on delete cascade,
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
  criado_por_email text        default (auth.jwt() ->> 'email'),
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

-- Migração da versão anterior (treinos compartilhados, sem dono):
-- a coluna passa a existir e cada treino vai para quem o cadastrou.
alter table public.treinos
  add column if not exists user_id uuid default auth.uid()
  references auth.users (id) on delete cascade;

update public.treinos t
set user_id = u.id
from auth.users u
where t.user_id is null and u.email = t.criado_por_email;

-- Treinos sem dono (ex.: os do seed antigo, inseridos pelo SQL Editor)
-- não seriam vistos por ninguém com o RLS por usuário: saem do banco.
delete from public.treinos where user_id is null;

alter table public.treinos alter column user_id set not null;

comment on table public.treinos is 'Treinos da semana de cada usuário.';

create index if not exists treinos_user_idx           on public.treinos (user_id);
create index if not exists treinos_grupo_muscular_idx on public.treinos (grupo_muscular);
create index if not exists treinos_dia_semana_idx     on public.treinos (dia_semana);

drop trigger if exists treinos_updated_at on public.treinos;
create trigger treinos_updated_at
  before update on public.treinos
  for each row execute function public.definir_updated_at();

-- ---------------------------------------------------------------------
-- 3. Exercícios de cada treino
--    wger_exercicio_id guarda o exercício escolhido no catálogo da API
--    wger, quando o usuário escolhe por lá em vez de digitar o nome.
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
-- 4. Segurança: RLS ligado, cada usuário só vê e altera o que é dele
-- ---------------------------------------------------------------------
alter table public.perfis               enable row level security;
alter table public.treinos              enable row level security;
alter table public.exercicios_do_treino enable row level security;

-- Defesa extra: o papel anon não recebe nenhum privilégio nas tabelas.
revoke all on public.perfis               from anon;
revoke all on public.treinos              from anon;
revoke all on public.exercicios_do_treino from anon;
grant select, insert, update         on public.perfis               to authenticated;
grant select, insert, update, delete on public.treinos              to authenticated;
grant select, insert, update, delete on public.exercicios_do_treino to authenticated;

-- Remove as políticas da versão anterior (dados compartilhados).
drop policy if exists "treinos_select_autenticados"    on public.treinos;
drop policy if exists "treinos_insert_autenticados"    on public.treinos;
drop policy if exists "treinos_update_autenticados"    on public.treinos;
drop policy if exists "treinos_delete_autenticados"    on public.treinos;
drop policy if exists "exercicios_select_autenticados" on public.exercicios_do_treino;
drop policy if exists "exercicios_insert_autenticados" on public.exercicios_do_treino;
drop policy if exists "exercicios_update_autenticados" on public.exercicios_do_treino;
drop policy if exists "exercicios_delete_autenticados" on public.exercicios_do_treino;

-- perfis: só o próprio perfil
drop policy if exists "perfis_select_dono" on public.perfis;
create policy "perfis_select_dono" on public.perfis
  for select to authenticated using (id = auth.uid());

drop policy if exists "perfis_insert_dono" on public.perfis;
create policy "perfis_insert_dono" on public.perfis
  for insert to authenticated with check (id = auth.uid());

drop policy if exists "perfis_update_dono" on public.perfis;
create policy "perfis_update_dono" on public.perfis
  for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

-- treinos: só os treinos do usuário logado
drop policy if exists "treinos_select_dono" on public.treinos;
create policy "treinos_select_dono" on public.treinos
  for select to authenticated using (user_id = auth.uid());

drop policy if exists "treinos_insert_dono" on public.treinos;
create policy "treinos_insert_dono" on public.treinos
  for insert to authenticated with check (user_id = auth.uid());

drop policy if exists "treinos_update_dono" on public.treinos;
create policy "treinos_update_dono" on public.treinos
  for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "treinos_delete_dono" on public.treinos;
create policy "treinos_delete_dono" on public.treinos
  for delete to authenticated using (user_id = auth.uid());

-- exercicios_do_treino: só os exercícios de treinos do usuário logado
drop policy if exists "exercicios_select_dono" on public.exercicios_do_treino;
create policy "exercicios_select_dono" on public.exercicios_do_treino
  for select to authenticated using (
    exists (select 1 from public.treinos t
            where t.id = treino_id and t.user_id = auth.uid()));

drop policy if exists "exercicios_insert_dono" on public.exercicios_do_treino;
create policy "exercicios_insert_dono" on public.exercicios_do_treino
  for insert to authenticated with check (
    exists (select 1 from public.treinos t
            where t.id = treino_id and t.user_id = auth.uid()));

drop policy if exists "exercicios_update_dono" on public.exercicios_do_treino;
create policy "exercicios_update_dono" on public.exercicios_do_treino
  for update to authenticated
  using (exists (select 1 from public.treinos t
                 where t.id = treino_id and t.user_id = auth.uid()))
  with check (exists (select 1 from public.treinos t
                      where t.id = treino_id and t.user_id = auth.uid()));

drop policy if exists "exercicios_delete_dono" on public.exercicios_do_treino;
create policy "exercicios_delete_dono" on public.exercicios_do_treino
  for delete to authenticated using (
    exists (select 1 from public.treinos t
            where t.id = treino_id and t.user_id = auth.uid()));

-- ---------------------------------------------------------------------
-- 5. Plano sugerido: toda conta começa com 5 treinos (segunda a sexta),
--    cada um com os seus exercícios. O usuário edita ou apaga à vontade.
--    Cada exercício já vem ligado ao da wger (último número: id do
--    exerciseinfo/), para o app mostrar como se faz.
-- ---------------------------------------------------------------------
create or replace function public.montar_plano_sugerido(dono uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  with novos as (
    insert into public.treinos
      (user_id, nome, grupo_muscular, dia_semana, duracao_minutos, observacoes)
    values
      (dono, 'Peito e tríceps',  'peito',         1, 60, 'Aqueça com 2 séries leves no supino.'),
      (dono, 'Costas e bíceps',  'costas',        2, 60, null),
      (dono, 'Pernas completo',  'pernas',        3, 75, 'Alongue antes e depois.'),
      (dono, 'Ombros e abdômen', 'ombros',        4, 50, null),
      (dono, 'Corpo inteiro',    'corpo_inteiro', 5, 60, 'Termine com 15 min de cardio leve.')
    returning id, dia_semana
  )
  insert into public.exercicios_do_treino
    (treino_id, nome, series, repeticoes, carga_kg, ordem, wger_exercicio_id)
  select n.id, e.nome, e.series, e.reps, e.carga, e.ordem, e.wger
  from novos n
  join (values
    (1, 'Supino reto',            4, 10,  40.0, 0,   73),
    (1, 'Supino inclinado',       3, 12,  30.0, 1,  538),
    (1, 'Crucifixo com halteres', 3, 12,  12.0, 2,  238),
    (1, 'Tríceps corda',          3, 15,  20.0, 3, 1900),
    (1, 'Tríceps francês',        3, 12,  10.0, 4, 1519),
    (2, 'Puxada frontal',         4, 10,  45.0, 0,  723),
    (2, 'Remada curvada',         3, 10,  35.0, 1,   83),
    (2, 'Remada unilateral',      3, 12,  16.0, 2,   81),
    (2, 'Rosca direta',           3, 12,  20.0, 3,   91),
    (2, 'Rosca martelo',          3, 12,  10.0, 4,  272),
    (3, 'Agachamento livre',      4,  8,  60.0, 0, 1801),
    (3, 'Leg press',              4, 12, 120.0, 1,  371),
    (3, 'Cadeira extensora',      3, 15,  35.0, 2,  369),
    (3, 'Stiff',                  3, 10,  40.0, 3,  627),
    (3, 'Panturrilha em pé',      4, 15,  50.0, 4,  622),
    (4, 'Desenvolvimento',        4, 10,  18.0, 0,  567),
    (4, 'Elevação lateral',       3, 15,   8.0, 1,  348),
    (4, 'Elevação frontal',       3, 12,   8.0, 2,  256),
    (4, 'Abdominal supra',        3, 20,  null, 3,  167),
    (4, 'Prancha (segundos)',     3, 45,  null, 4,  458),
    (5, 'Levantamento terra',     4,  6,  70.0, 0,  184),
    (5, 'Barra fixa',             3,  8,  null, 1,  152),
    (5, 'Flexão de braço',        3, 15,  null, 2, 1551),
    (5, 'Afundo com halteres',    3, 10,  12.0, 3,  206),
    (5, 'Elevação pélvica',       3, 12,  50.0, 4,  294)
  ) as e(dia, nome, series, reps, carga, ordem, wger) on e.dia = n.dia_semana;
end;
$$;

-- Só o banco chama essa função (ela recebe o dono como parâmetro).
revoke all on function public.montar_plano_sugerido(uuid) from public, anon, authenticated;

-- Chamada pelo app (botão "Usar plano sugerido"): monta o plano para o
-- usuário logado, e só se ele não tiver nenhum treino.
create or replace function public.usar_plano_sugerido()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'Entre na sua conta para usar o plano sugerido.';
  end if;
  if not exists (select 1 from public.treinos where user_id = auth.uid()) then
    perform public.montar_plano_sugerido(auth.uid());
  end if;
end;
$$;

revoke all on function public.usar_plano_sugerido() from public, anon;
grant execute on function public.usar_plano_sugerido() to authenticated;

-- Conta nova (e-mail ou Google): cria o perfil, com o nome que veio do
-- cadastro ou, na falta, o começo do e-mail, e já monta o plano sugerido.
create or replace function public.criar_perfil_do_usuario()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.perfis (id, nome)
  values (new.id, public.nome_do_cadastro(new.raw_user_meta_data, new.email))
  on conflict (id) do nothing;
  perform public.montar_plano_sugerido(new.id);
  return new;
end;
$$;

drop trigger if exists usuarios_criar_perfil on auth.users;
create trigger usuarios_criar_perfil
  after insert on auth.users
  for each row execute function public.criar_perfil_do_usuario();

-- Contas que já existem e ainda não têm treino também ganham o plano.
select public.montar_plano_sugerido(u.id)
from auth.users u
where not exists (select 1 from public.treinos t where t.user_id = u.id);

-- Planos montados antes do vínculo com a wger: liga pelo nome os
-- exercícios do plano que ainda não têm vínculo (só dentro dos treinos
-- do plano, para não mexer em exercício que o usuário digitou).
update public.exercicios_do_treino e
set wger_exercicio_id = v.wger
from public.treinos t, (values
  ('Supino reto', 73), ('Supino inclinado', 538),
  ('Crucifixo com halteres', 238), ('Tríceps corda', 1900),
  ('Tríceps francês', 1519), ('Puxada frontal', 723),
  ('Remada curvada', 83), ('Remada unilateral', 81),
  ('Rosca direta', 91), ('Rosca martelo', 272),
  ('Agachamento livre', 1801), ('Leg press', 371),
  ('Cadeira extensora', 369), ('Stiff', 627),
  ('Panturrilha em pé', 622), ('Desenvolvimento', 567),
  ('Elevação lateral', 348), ('Elevação frontal', 256),
  ('Abdominal supra', 167), ('Prancha (segundos)', 458),
  ('Levantamento terra', 184), ('Barra fixa', 152),
  ('Flexão de braço', 1551), ('Afundo com halteres', 206),
  ('Elevação pélvica', 294)
) as v(nome, wger)
where t.id = e.treino_id
  and t.nome in ('Peito e tríceps', 'Costas e bíceps', 'Pernas completo',
                 'Ombros e abdômen', 'Corpo inteiro')
  and e.nome = v.nome
  and e.wger_exercicio_id is null;

-- ---------------------------------------------------------------------
-- 6. Conferência (rode separadamente e tire print para a apresentação)
-- ---------------------------------------------------------------------
-- RLS ligado? (relrowsecurity deve ser true nas três tabelas)
--   select relname, relrowsecurity
--   from pg_class
--   where relname in ('perfis', 'treinos', 'exercicios_do_treino');
--
-- Políticas criadas (roles deve ser {authenticated}):
--   select tablename, policyname, cmd, roles, qual
--   from pg_policies
--   where schemaname = 'public'
--   order by tablename, cmd;
