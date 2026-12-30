create table public.goals_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  revision bigint not null default 1 check (revision > 0),
  payload jsonb not null default '{"goals":[]}'::jsonb check (jsonb_typeof(payload)='object' and jsonb_typeof(payload->'goals')='array' and octet_length(payload::text)<=1000000),
  updated_at timestamptz not null default now()
);
alter table public.goals_state enable row level security;
revoke all on table public.goals_state from anon, authenticated;
grant select, insert, update on table public.goals_state to authenticated;
create policy goals_read_own on public.goals_state for select to authenticated using ((select auth.uid())=user_id);
create policy goals_insert_own on public.goals_state for insert to authenticated with check ((select auth.uid())=user_id);
create policy goals_update_own on public.goals_state for update to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
comment on table public.goals_state is 'ATLANT Goals: per-user goal snapshot and optimistic revision.';