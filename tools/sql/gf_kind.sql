-- Galaxy Fame: Solar System kind leaderboards (run once in Supabase → SQL Editor)
create table if not exists public.gf_kind (
  dev   text    not null,
  name  text    not null,
  day   date    not null,
  kind  text    not null,
  goals int     not null default 0,
  fame  numeric not null default 0,
  win   boolean not null default false,
  title text,
  primary key (dev, day, kind)
);
alter table public.gf_kind enable row level security;
drop policy if exists "gf_kind read" on public.gf_kind;
create policy "gf_kind read" on public.gf_kind for select using (true);
grant select on public.gf_kind to anon;

-- keeps each player's best run per kind per day
create or replace function public.gf_submit_kind(p_dev text, p_name text, p_day date, p_kind text,
  p_goals int, p_fame numeric, p_win boolean, p_title text)
returns void language plpgsql security definer set search_path = public as $$
begin
  if p_kind not in ('g','r','b','p','c','h','q','v','i') or p_fame is null or p_fame < 0 then return; end if;
  insert into public.gf_kind (dev, name, day, kind, goals, fame, win, title)
  values (left(p_dev, 64), left(coalesce(p_name, 'Anon'), 24), p_day, p_kind, p_goals, p_fame, p_win, left(p_title, 40))
  on conflict (dev, day, kind) do update
    set name = excluded.name, goals = excluded.goals, fame = excluded.fame, win = excluded.win, title = excluded.title
    where excluded.fame > public.gf_kind.fame;
end $$;
grant execute on function public.gf_submit_kind(text, text, date, text, int, numeric, boolean, text) to anon;
