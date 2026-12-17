create table if not exists public.leaderboard_scores (
  id bigint generated always as identity primary key,
  player_name text not null
    check (char_length(btrim(player_name)) between 1 and 18),
  score integer not null
    check (score between 0 and 1000000000),
  hardcore boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.leaderboard_scores enable row level security;

drop policy if exists "Anyone can read leaderboard scores"
  on public.leaderboard_scores;
create policy "Anyone can read leaderboard scores"
  on public.leaderboard_scores
  for select
  to anon
  using (true);

drop policy if exists "Anyone can submit a leaderboard score"
  on public.leaderboard_scores;
create policy "Anyone can submit a leaderboard score"
  on public.leaderboard_scores
  for insert
  to anon
  with check (
    char_length(btrim(player_name)) between 1 and 18
    and score between 0 and 1000000000
  );

grant select, insert on public.leaderboard_scores to anon;
grant usage, select on sequence public.leaderboard_scores_id_seq to anon;

create index if not exists leaderboard_scores_score_created_idx
  on public.leaderboard_scores (score desc, created_at asc);
