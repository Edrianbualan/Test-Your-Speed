-- Dedicated Test Your Speed Supabase project only.
create extension if not exists pgcrypto;
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 username text not null unique check(username ~ '^[a-zA-Z0-9_]{3,20}$'),
 display_name text not null default '', avatar_key text not null default 'rookie',
 bio text not null default '' check(char_length(bio)<=180),
 visibility text not null default 'public' check(visibility in('public','friends','private')),
 total_xp bigint not null default 0 check(total_xp>=0), created_at timestamptz not null default now()
);
create table public.typing_results (
 id uuid primary key default gen_random_uuid(), player_id uuid not null references public.profiles(id) on delete cascade,
 mode text not null check(mode in('time','words','passage')), duration_seconds int not null check(duration_seconds between 5 and 3600),
 passage_id text not null, correct_chars int not null check(correct_chars>=0), incorrect_chars int not null check(incorrect_chars>=0),
 net_wpm numeric(7,2) not null check(net_wpm between 0 and 300), raw_wpm numeric(7,2) not null check(raw_wpm between 0 and 350),
 accuracy numeric(5,2) not null check(accuracy between 0 and 100), qualified boolean not null default false, created_at timestamptz not null default now()
);
create index typing_results_board_idx on public.typing_results(mode,duration_seconds,net_wpm desc) where qualified;
create index typing_results_player_idx on public.typing_results(player_id,created_at desc);
create table public.xp_transactions(id uuid primary key default gen_random_uuid(), player_id uuid not null references public.profiles(id) on delete cascade, event_key text not null, amount int not null check(amount between 0 and 500), created_at timestamptz not null default now(), unique(player_id,event_key));
create table public.achievements(id text primary key,title text not null,description text not null);
create table public.player_achievements(player_id uuid references public.profiles(id) on delete cascade,achievement_id text references public.achievements(id),awarded_at timestamptz not null default now(),primary key(player_id,achievement_id));
create table public.rooms(id uuid primary key default gen_random_uuid(),invite_code text not null unique,host_id uuid not null references public.profiles(id),is_private boolean not null default true,state text not null default 'lobby' check(state in('lobby','countdown','racing','complete')),settings jsonb not null default '{}',created_at timestamptz not null default now());
create table public.room_members(room_id uuid references public.rooms(id) on delete cascade,player_id uuid references public.profiles(id) on delete cascade,ready boolean not null default false,joined_at timestamptz not null default now(),primary key(room_id,player_id));
create table public.matches(id uuid primary key default gen_random_uuid(),room_id uuid references public.rooms(id),passage_id text not null,starts_at timestamptz not null,ranked boolean not null default false,created_at timestamptz not null default now());
create table public.match_results(match_id uuid references public.matches(id) on delete cascade,player_id uuid references public.profiles(id),finish_ms int,net_wpm numeric(7,2),accuracy numeric(5,2),valid boolean not null default false,rating_delta int,primary key(match_id,player_id));
create table public.friendships(requester_id uuid references public.profiles(id) on delete cascade,addressee_id uuid references public.profiles(id) on delete cascade,status text not null default 'pending' check(status in('pending','accepted','declined')),created_at timestamptz not null default now(),primary key(requester_id,addressee_id),check(requester_id<>addressee_id));
create table public.user_blocks(blocker_id uuid references public.profiles(id) on delete cascade,blocked_id uuid references public.profiles(id) on delete cascade,created_at timestamptz not null default now(),primary key(blocker_id,blocked_id),check(blocker_id<>blocked_id));
create table public.reports(id uuid primary key default gen_random_uuid(),reporter_id uuid references public.profiles(id) on delete cascade,reported_id uuid references public.profiles(id) on delete cascade,reason text not null,created_at timestamptz not null default now());
create table public.player_settings(player_id uuid primary key references public.profiles(id) on delete cascade,preferences jsonb not null default '{}');
create table public.daily_challenges(id text primary key,day date not null,description text not null,target jsonb not null,unique(day,id));
create table public.player_competitive_ratings(player_id uuid primary key references public.profiles(id) on delete cascade,rating int not null default 1000 check(rating between 0 and 5000),updated_at timestamptz not null default now());
do $$ declare t text; begin foreach t in array array['profiles','typing_results','xp_transactions','achievements','player_achievements','rooms','room_members','matches','match_results','friendships','user_blocks','reports','player_settings','daily_challenges','player_competitive_ratings'] loop execute format('alter table public.%I enable row level security',t); end loop; end $$;
create policy "profiles public read" on public.profiles for select using(visibility='public' or id=auth.uid());
create policy "profile owner update" on public.profiles for update using(id=auth.uid()) with check(id=auth.uid());
create policy "profile owner create" on public.profiles for insert with check(id=auth.uid());
create policy "results visible read" on public.typing_results for select using(player_id=auth.uid() or (qualified and exists(select 1 from public.profiles p where p.id=player_id and p.visibility='public')));
create policy "settings owner all" on public.player_settings for all using(player_id=auth.uid()) with check(player_id=auth.uid());
create policy "achievements catalog read" on public.achievements for select using(true);
create policy "earned achievements read" on public.player_achievements for select using(player_id=auth.uid());
create policy "friend participant read" on public.friendships for select using(requester_id=auth.uid() or addressee_id=auth.uid());
-- Intentionally no client write policies for score, XP, match results, or rating.
-- Add trusted server-side validation and room authorization before enabling these features.
