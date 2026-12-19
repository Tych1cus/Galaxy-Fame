alter table public.gf_kind add column if not exists p int not null default 0;
update public.gf_kind set p = 10 where title like '%played P10%';
alter table public.gf_kind drop constraint if exists gf_kind_pkey;
alter table public.gf_kind add primary key (dev, day, kind, p);
drop function if exists public.gf_submit_kind(text, text, date, text, int, numeric, boolean, text);
create or replace function public.gf_submit_kind(p_dev text, p_name text, p_day date, p_kind text,
  p_goals int, p_fame numeric, p_win boolean, p_title text, p_p int default 0)
returns void language plpgsql security definer set search_path = public as $$
begin
  if p_kind not in ('g','r','b','p','c','h','q','v','i') or p_fame is null or p_fame < 0 then return; end if;
  insert into public.gf_kind (dev, name, day, kind, p, goals, fame, win, title)
  values (left(p_dev, 64), left(coalesce(p_name, 'Anon'), 24), p_day, p_kind, greatest(0, least(coalesce(p_p, 0), 10)), p_goals, p_fame, p_win, left(p_title, 40))
  on conflict (dev, day, kind, p) do update
    set name = excluded.name, goals = excluded.goals, fame = excluded.fame, win = excluded.win, title = excluded.title
    where excluded.fame > public.gf_kind.fame;
end $$;
grant execute on function public.gf_submit_kind(text, text, date, text, int, numeric, boolean, text, int) to anon;
