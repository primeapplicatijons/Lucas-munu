-- Execute in a dedicated Supabase project; no public table access.
create table if not exists public.member_logins (user_id uuid primary key references auth.users(id) on delete cascade, last_login timestamptz not null default now());
create table if not exists public.verified_supporters (user_id uuid primary key references auth.users(id) on delete cascade, confirmed_at timestamptz not null default now());
alter table public.member_logins enable row level security;
alter table public.verified_supporters enable row level security;
revoke all on public.member_logins, public.verified_supporters from anon, authenticated;
grant select,insert,update on public.member_logins to service_role;
grant select,insert,update on public.verified_supporters to service_role;
-- verified_supporters: only insert after independent provider/bank confirmation. No client write policy.