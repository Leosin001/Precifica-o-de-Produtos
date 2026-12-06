-- Precificação Travgoa: tabela única para produtos, fornecedores e configurações.
-- Rode no Supabase em SQL Editor > New query > Run.

create table if not exists public.pricing_docs (
  user_id    uuid        not null default auth.uid() references auth.users (id) on delete cascade,
  kind       text        not null check (kind in ('settings', 'product', 'supplier')),
  id         text        not null,
  data       jsonb       not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, kind, id)
);

alter table public.pricing_docs enable row level security;

-- Cada usuário só vê e altera os próprios dados.
create policy "ler os próprios dados" on public.pricing_docs
  for select to authenticated using (user_id = (select auth.uid()));

create policy "criar os próprios dados" on public.pricing_docs
  for insert to authenticated with check (user_id = (select auth.uid()));

create policy "alterar os próprios dados" on public.pricing_docs
  for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create policy "apagar os próprios dados" on public.pricing_docs
  for delete to authenticated using (user_id = (select auth.uid()));

-- Visitantes sem login não acessam a tabela.
revoke all on public.pricing_docs from anon;
grant select, insert, update, delete on public.pricing_docs to authenticated;
