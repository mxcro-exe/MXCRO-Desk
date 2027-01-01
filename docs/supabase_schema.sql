-- MXCRO Desk — Supabase Free Tier Delta Sync Schema + Row-Level Security (RLS)
-- Paste into Supabase Dashboard -> SQL Editor -> Run

create table if not exists public.sync_deltas (
  id text primary key,
  user_id uuid references auth.users(id) on delete cascade default auth.uid(),
  entity_type text not null check (entity_type in ('note', 'task', 'alarm')),
  entity_id text not null,
  op text not null check (op in ('upsert', 'delete')),
  payload jsonb not null default '{}'::jsonb,
  created_at_ms bigint not null,
  inserted_at timestamptz not null default now()
);

create index if not exists idx_sync_deltas_user_created
  on public.sync_deltas (user_id, created_at_ms desc);

alter table public.sync_deltas enable row level security;

create policy "Users can read their own MXCRO Desk deltas"
  on public.sync_deltas
  for select
  using (auth.uid() = user_id);

create policy "Users can insert/upsert their own MXCRO Desk deltas"
  on public.sync_deltas
  for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own MXCRO Desk deltas"
  on public.sync_deltas
  for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
