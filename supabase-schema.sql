-- Jornada CRM Hub - sincronizacao opcional com Supabase
-- Como usar: Supabase Dashboard > SQL Editor > New query > colar tudo > Run.
-- Pode ser executado mais de uma vez sem duplicar a tabela nem as politicas.
--
-- Modelo: um unico registro por usuario autenticado (user_id = auth.users.id).
-- A senha do Hub NAO fica nesta tabela. O Hub guarda apenas os dados do CRM/rotina
-- e a revisao usada para detectar edicao simultanea entre aparelhos.

create table if not exists public.hub_states (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null check (jsonb_typeof(data) = 'object'),
  revision integer not null default 1 check (revision >= 1),
  updated_at timestamptz not null default now()
);

comment on table public.hub_states is 'Estado completo do Jornada CRM Hub por usuario (sincronizacao opcional).';

-- Row Level Security: cada usuario autenticado so acessa o proprio registro.
alter table public.hub_states enable row level security;

-- Remove acesso do publico anonimo e concede apenas o necessario ao usuario logado.
revoke all on table public.hub_states from anon;
revoke all on table public.hub_states from authenticated;
grant select, insert, update on table public.hub_states to authenticated;

drop policy if exists "hub_states_select_own" on public.hub_states;
create policy "hub_states_select_own"
  on public.hub_states
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "hub_states_insert_own" on public.hub_states;
create policy "hub_states_insert_own"
  on public.hub_states
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "hub_states_update_own" on public.hub_states;
create policy "hub_states_update_own"
  on public.hub_states
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Nao e necessario conceder delete: o Hub nunca apaga o registro na nuvem.
-- A chave service_role/secret NAO deve ser usada no Hub.html. Use apenas a
-- chave publicavel (sb_publishable_...) ou, em projetos antigos, a chave anon.
