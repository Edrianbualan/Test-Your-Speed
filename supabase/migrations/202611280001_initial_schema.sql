-- Apply only to a dedicated Test Your Speed Supabase project.
create extension if not exists pgcrypto;
create table public.profiles(
 id uuid primary key references auth.users(id) on delete cascade,
 username text not null unique check(username ~ '^[a-zA-Z0-9_]{3,20}$'),
 display_name text not null default '', avatar_key text not null default 'rookie',
 biography text not null default '' check(length(biography)<=180),
 visibility text not null default 'public' check(visibility in('public','friends','private')),
 total_xp bigint not null default 0 check(total_xp>=0), created_at timestamptz not null default now()
);
create table public.passages(id text primary key,language text not null,category text not null,content text not null,enabled boolean not null default true);
insert into public.passages values
 ('en-01','EN','general','Great things are done by a series of small things brought together. Focus on the next keystroke, find your rhythm, and let steady practice turn effort into skill.',true),
 ('en-02','EN','general','The quick brown fox jumps over the lazy dog. Every curious mind can learn a little more with patience, practice, and a willingness to begin again.',true),
 ('fil-01','FIL','general','Sa bawat araw, may bagong pagkakataon upang matuto. Dahan-dahan, tuloy-tuloy, at may tiwala sa sariling kakayahan.',true),
 ('code-01','CODE','programming','const score = correctChars / 5 / (elapsedSeconds / 60); if (accuracy >= 95) return ranked;',true),
 ('num-01','NUM','numbers','2026 314159 271828 987654321 555 101010 42 8675309 1234567890',true);
create table public.test_runs(
 id uuid primary key default gen_random_uuid(),player_id uuid not null references public.profiles(id) on delete cascade,
 passage_id text not null references public.passages(id),mode text not null check(mode in('time','passage','numbers','code')),
 duration_seconds int not null check(duration_seconds between 5 and 3600),started_at timestamptz not null default clock_timestamp(),
 submitted_at timestamptz, consumed boolean not null default false
);
create table public.typing_results(
 id uuid primary key default gen_random_uuid(),run_id uuid not null unique references public.test_runs(id),mode text not null,duration_seconds int not null,
 player_id uuid not null references public.profiles(id) on delete cascade,passage_id text not null references public.passages(id),
 correct_chars int not null,incorrect_chars int not null,typed_chars int not null,net_wpm numeric(7,2) not null,raw_wpm numeric(7,2) not null,
 accuracy numeric(5,2) not null,elapsed_seconds numeric(8,2) not null,qualified boolean not null default false,created_at timestamptz not null default now()
);
create index results_board_idx on public.typing_results(net_wpm desc,created_at desc) where qualified;
create index results_owner_idx on public.typing_results(player_id,created_at desc);
create table public.xp_transactions(id uuid primary key default gen_random_uuid(),player_id uuid not null references public.profiles(id) on delete cascade,event_key text not null,amount int not null check(amount between 0 and 500),created_at timestamptz not null default now(),unique(player_id,event_key));
create table public.achievements(id text primary key,title text not null,description text not null);
insert into public.achievements values ('first-test','First Typing Test','Complete your first test'),('accuracy-expert','Accuracy Expert','Reach 98% accuracy'),('wpm-50','50 WPM Club','Reach 50 WPM'),('wpm-75','75 WPM Club','Reach 75 WPM'),('wpm-100','100 WPM Club','Reach 100 WPM'),('wpm-150','150 WPM Club','Reach 150 WPM'),('personal-best','Personal Best','Set a new personal record');
create table public.player_achievements(player_id uuid references public.profiles(id) on delete cascade,achievement_id text references public.achievements(id),awarded_at timestamptz not null default now(),primary key(player_id,achievement_id));
create table public.player_settings(player_id uuid primary key references public.profiles(id) on delete cascade,settings jsonb not null default '{}');
create table public.player_competitive_ratings(player_id uuid primary key references public.profiles(id) on delete cascade,rating int not null default 1000 check(rating between 0 and 5000),updated_at timestamptz not null default now());
create table public.rooms(id uuid primary key default gen_random_uuid(),invite_code text not null unique,host_id uuid not null references public.profiles(id) on delete cascade,is_private boolean not null default true,state text not null default 'lobby' check(state in('lobby','racing','complete')),settings jsonb not null default '{}',created_at timestamptz not null default now());
create table public.room_members(room_id uuid references public.rooms(id) on delete cascade,player_id uuid references public.profiles(id) on delete cascade,ready boolean not null default false,joined_at timestamptz not null default now(),primary key(room_id,player_id));
create table public.room_join_attempts(player_id uuid not null references public.profiles(id) on delete cascade,attempted_at timestamptz not null default now());
create table public.race_sessions(id uuid primary key default gen_random_uuid(),room_id uuid references public.rooms(id) on delete cascade,passage_id text references public.passages(id),starts_at timestamptz not null,ranked boolean not null default false,created_at timestamptz not null default now());
create table public.race_results(session_id uuid references public.race_sessions(id) on delete cascade,player_id uuid references public.profiles(id) on delete cascade,finish_ms int,net_wpm numeric(7,2),accuracy numeric(5,2),valid boolean not null default false,rating_change int,primary key(session_id,player_id));
create table public.friendships(requester_id uuid references public.profiles(id) on delete cascade,addressee_id uuid references public.profiles(id) on delete cascade,status text not null default 'pending' check(status in('pending','accepted','declined')),created_at timestamptz not null default now(),primary key(requester_id,addressee_id),check(requester_id<>addressee_id));
create table public.blocks(blocker_id uuid references public.profiles(id) on delete cascade,blocked_id uuid references public.profiles(id) on delete cascade,created_at timestamptz not null default now(),primary key(blocker_id,blocked_id),check(blocker_id<>blocked_id));
create table public.player_reports(id uuid primary key default gen_random_uuid(),reporter_id uuid references public.profiles(id) on delete cascade,reported_id uuid references public.profiles(id) on delete cascade,reason text not null,created_at timestamptz not null default now());
create table public.daily_challenges(id text primary key,challenge_date date not null,description text not null,target jsonb not null,reward_xp int not null default 50);
create table public.challenge_completions(player_id uuid references public.profiles(id) on delete cascade,challenge_id text references public.daily_challenges(id),completed_at timestamptz not null default now(),primary key(player_id,challenge_id));

create function public.get_daily_challenge() returns jsonb language plpgsql security definer set search_path=public as $$
declare cid text:='precision-30-'||to_char(current_date,'YYYYMMDD'); ch public.daily_challenges; complete boolean;
begin
 insert into public.daily_challenges(id,challenge_date,description,target,reward_xp) values(cid,current_date,'Finish a 30-second typing test with at least 95% accuracy.',jsonb_build_object('mode','time','duration_seconds',30,'accuracy',95),50) on conflict(id) do nothing;
 select * into ch from public.daily_challenges where id=cid;
 select exists(select 1 from public.challenge_completions where player_id=auth.uid() and challenge_id=cid) into complete;
 return jsonb_build_object('id',ch.id,'description',ch.description,'target',ch.target,'reward_xp',ch.reward_xp,'completed',complete);
end $$;

create function public.on_auth_user_created() returns trigger language plpgsql security definer set search_path=public as $$
declare u text; base_user text; begin base_user=regexp_replace(lower(coalesce(new.raw_user_meta_data->>'username','player')),'[^a-z0-9_]','','g');if length(base_user)<3 then base_user='player';end if;u=left(base_user,20);
insert into public.profiles(id,username,display_name) values(new.id,u,coalesce(new.raw_user_meta_data->>'username',u)) on conflict(username) do nothing;
if not found then u=left(base_user,11)||'_'||substr(new.id::text,1,8);insert into public.profiles(id,username,display_name) values(new.id,u,coalesce(new.raw_user_meta_data->>'username',u));end if;
insert into public.player_competitive_ratings(player_id) values(new.id) on conflict do nothing;
return new;end $$;
create trigger auth_user_profile after insert on auth.users for each row execute function public.on_auth_user_created();

create function public.start_typing_test(p_passage_id text,p_mode text,p_duration int) returns jsonb language plpgsql security definer set search_path=public as $$
declare pid uuid:=auth.uid();rid uuid; p public.passages;begin
 if pid is null then raise exception 'Authentication required';end if;
 if p_duration<5 or p_duration>3600 or p_mode not in('time','passage','numbers','code') then raise exception 'Invalid test settings';end if;
 if (select count(*) from public.test_runs where player_id=pid and started_at>now()-interval '1 hour')>=60 then raise exception 'Test rate limit reached';end if;
 select * into p from public.passages where id=p_passage_id and enabled;if p.id is null then raise exception 'Passage unavailable';end if;
 insert into public.test_runs(player_id,passage_id,mode,duration_seconds) values(pid,p.id,p_mode,p_duration) returning id into rid;
 return jsonb_build_object('run_id',rid,'passage_id',p.id,'text',p.content,'started_at',clock_timestamp());
end $$;
create function public.submit_typing_test(p_run_id uuid,p_typed text) returns jsonb language plpgsql security definer set search_path=public as $$
declare r public.test_runs;p public.passages;elapsed numeric;corr int:=0;lim int;rawscore numeric;net numeric;acc numeric;qualified boolean;res public.typing_results;reward int;challenge_id text;challenge_xp int:=0;
begin
 if length(p_typed)>5000 then raise exception 'Submitted text is too long';end if;
 select * into r from public.test_runs where id=p_run_id and player_id=auth.uid() for update;
 if r.id is null or r.consumed then raise exception 'Invalid or already submitted test';end if;
 select * into p from public.passages where id=r.passage_id;
 elapsed:=greatest(extract(epoch from(clock_timestamp()-r.started_at)),1);lim:=least(length(p_typed),length(p.content));
 for i in 1..lim loop if substr(p_typed,i,1)=substr(p.content,i,1) then corr:=corr+1;end if;end loop;
 rawscore:=length(p_typed)/5.0/(elapsed/60.0);net:=corr/5.0/(elapsed/60.0);acc:=case when length(p_typed)=0 then 0 else corr*100.0/length(p_typed) end;
 qualified:=r.mode='time' and elapsed>=r.duration_seconds-1 and elapsed<=r.duration_seconds+5 and length(p_typed)>=20 and net<=300 and acc>=95;
 update public.test_runs set consumed=true,submitted_at=clock_timestamp() where id=r.id;
 insert into public.typing_results(run_id,mode,duration_seconds,player_id,passage_id,correct_chars,incorrect_chars,typed_chars,net_wpm,raw_wpm,accuracy,elapsed_seconds,qualified)
 values(r.id,r.mode,r.duration_seconds,r.player_id,r.passage_id,corr,greatest(length(p_typed)-corr,0),length(p_typed),round(net,2),round(rawscore,2),round(acc,2),elapsed,qualified) returning * into res;
 reward:=case when qualified then least(100,greatest(5,round(net)::int/2)) else 0 end;
 if reward>0 then insert into public.xp_transactions(player_id,event_key,amount) values(r.player_id,'test:'||r.id,reward) on conflict do nothing;update public.profiles set total_xp=total_xp+reward where id=r.player_id;end if;
 if qualified and not exists(select 1 from public.player_achievements where player_id=r.player_id and achievement_id='first-test') then insert into public.player_achievements values(r.player_id,'first-test',now()) on conflict do nothing;end if;
 if qualified and acc>=98 then insert into public.player_achievements values(r.player_id,'accuracy-expert',now()) on conflict do nothing;end if;
 if qualified then insert into public.player_achievements(player_id,achievement_id) select r.player_id,id from public.achievements where id in(case when net>=50 then 'wpm-50' end,case when net>=75 then 'wpm-75' end,case when net>=100 then 'wpm-100' end,case when net>=150 then 'wpm-150' end) on conflict do nothing;end if;
 if qualified and r.mode='time' and r.duration_seconds=30 and acc>=95 then
  challenge_id:='precision-30-'||to_char(current_date,'YYYYMMDD');
  insert into public.daily_challenges(id,challenge_date,description,target,reward_xp) values(challenge_id,current_date,'Finish a 30-second typing test with at least 95% accuracy.',jsonb_build_object('mode','time','duration_seconds',30,'accuracy',95),50) on conflict(id) do nothing;
  insert into public.challenge_completions(player_id,challenge_id) values(r.player_id,challenge_id) on conflict do nothing;
  if found then challenge_xp:=50;insert into public.xp_transactions(player_id,event_key,amount) values(r.player_id,'challenge:'||challenge_id,challenge_xp) on conflict do nothing;update public.profiles set total_xp=total_xp+challenge_xp where id=r.player_id;end if;
 end if;
 return jsonb_build_object('id',res.id,'net_wpm',res.net_wpm,'raw_wpm',res.raw_wpm,'accuracy',res.accuracy,'qualified',res.qualified,'xp',reward,'challenge_xp',challenge_xp);
end $$;

create function public.create_private_room(p_settings jsonb default '{}') returns jsonb language plpgsql security definer set search_path=public as $$
declare rid uuid;code text;begin if auth.uid() is null then raise exception 'Authentication required';end if;
 if p_settings is null or jsonb_typeof(p_settings)<>'object' or pg_column_size(p_settings)>2048 then raise exception 'Invalid room settings';end if;
 if (select count(*) from public.rooms where host_id=auth.uid() and created_at>now()-interval '1 hour')>=20 then raise exception 'Room creation rate limit reached';end if;
 code:=upper(substr(encode(gen_random_bytes(8),'hex'),1,16));
 insert into public.rooms(invite_code,host_id,settings) values(code,auth.uid(),p_settings) returning id into rid;
 insert into public.room_members(room_id,player_id) values(rid,auth.uid());
 return jsonb_build_object('room_id',rid,'invite_code',code);
end $$;
create function public.join_private_room(p_code text) returns jsonb language plpgsql security definer set search_path=public as $$
declare rid uuid;host uuid;cnt int;begin if auth.uid() is null then raise exception 'Authentication required';end if;
 if (select count(*) from public.room_join_attempts where player_id=auth.uid() and attempted_at>now()-interval '10 minutes')>=10 then return null;end if;
 insert into public.room_join_attempts(player_id) values(auth.uid());
 select id,host_id into rid,host from public.rooms where invite_code=upper(p_code) and state in('lobby','racing') for update;
 if rid is null then return null;end if;
 if exists(select 1 from public.room_members m join public.blocks b on (b.blocker_id=auth.uid() and b.blocked_id=m.player_id) or (b.blocker_id=m.player_id and b.blocked_id=auth.uid()) where m.room_id=rid) then return null;end if;
 if exists(select 1 from public.room_members where room_id=rid and player_id=auth.uid()) then return jsonb_build_object('room_id',rid,'host',host=auth.uid());end if;
 select count(*) into cnt from public.room_members where room_id=rid;
 if cnt>=8 then return null;end if;
 insert into public.room_members(room_id,player_id) values(rid,auth.uid()) on conflict do nothing;
 return jsonb_build_object('room_id',rid,'host',host=auth.uid());
end $$;
create function public.set_room_ready(p_room_id uuid,p_ready boolean) returns void language plpgsql security definer set search_path=public as $$
begin if not exists(select 1 from public.room_members where room_id=p_room_id and player_id=auth.uid()) then raise exception 'Room membership required';end if;
 update public.room_members set ready=p_ready where room_id=p_room_id and player_id=auth.uid();end $$;
create function public.leave_private_room(p_room_id uuid) returns void language plpgsql security definer set search_path=public as $$
declare host uuid;next_host uuid;begin select host_id into host from public.rooms where id=p_room_id for update;
 if not exists(select 1 from public.room_members where room_id=p_room_id and player_id=auth.uid()) then return;end if;
 if host=auth.uid() then select player_id into next_host from public.room_members where room_id=p_room_id and player_id<>auth.uid() order by joined_at limit 1;
  if next_host is null then delete from public.rooms where id=p_room_id;return;else update public.rooms set host_id=next_host where id=p_room_id;end if;end if;
 delete from public.room_members where room_id=p_room_id and player_id=auth.uid();end $$;
create function public.start_private_race(p_room_id uuid) returns jsonb language plpgsql security definer set search_path=public as $$
declare r public.rooms;p public.passages;sid uuid;start_time timestamptz:=clock_timestamp()+interval '5 seconds';
begin select * into r from public.rooms where id=p_room_id for update;
 if r.id is null or r.host_id<>auth.uid() then raise exception 'Only this room host can start';end if;
 if r.state<>'lobby' then raise exception 'Room has already started';end if;
 if (select count(*) from public.room_members where room_id=r.id)<2 then raise exception 'At least two connected members are required';end if;
 if exists(select 1 from public.room_members where room_id=r.id and not ready) then raise exception 'All room members must be ready';end if;
 select * into p from public.passages where language='EN' and category='general' and enabled order by random() limit 1;
 insert into public.race_sessions(room_id,passage_id,starts_at,ranked) values(r.id,p.id,start_time,false) returning id into sid;
 update public.rooms set state='racing' where id=r.id;
 return jsonb_build_object('race_id',sid,'passage_id',p.id,'passage',p.content,'starts_at',start_time);
end $$;
create function public.submit_private_race(p_race_id uuid,p_typed text) returns jsonb language plpgsql security definer set search_path=public as $$
declare s public.race_sessions;p public.passages;elapsed numeric;correct_count int:=0;count_chars int;acc numeric;wpm numeric;finish int;valid_result boolean;
begin if p_typed is null or length(p_typed)>5000 then raise exception 'Invalid submitted text';end if;
 select * into s from public.race_sessions where id=p_race_id for update;
 if s.id is null or not exists(select 1 from public.room_members where room_id=s.room_id and player_id=auth.uid()) then raise exception 'Race membership required';end if;
 if clock_timestamp()<s.starts_at then raise exception 'Race has not started';end if;
 if exists(select 1 from public.race_results where session_id=s.id and player_id=auth.uid()) then raise exception 'Race result already submitted';end if;
 select * into p from public.passages where id=s.passage_id;count_chars:=length(p_typed);
 for i in 1..least(count_chars,length(p.content)) loop if substr(p_typed,i,1)=substr(p.content,i,1) then correct_count:=correct_count+1;end if;end loop;
 elapsed:=greatest(extract(epoch from(clock_timestamp()-s.starts_at)),1);acc:=case when count_chars=0 then 0 else correct_count*100.0/count_chars end;wpm:=correct_count/5.0/(elapsed/60.0);finish:=round(elapsed*1000);
 valid_result:=count_chars=length(p.content) and acc>=95 and elapsed>=3 and wpm<=300;
 insert into public.race_results(session_id,player_id,finish_ms,net_wpm,accuracy,valid) values(s.id,auth.uid(),finish,round(wpm,2),round(acc,2),valid_result);
 return jsonb_build_object('valid',valid_result,'finish_ms',finish,'net_wpm',round(wpm,2),'accuracy',round(acc,2));
end $$;

create function public.search_players(p_query text) returns table(player_id uuid,username text,display_name text) language sql stable security definer set search_path=public as $$
 select p.id,p.username,p.display_name from public.profiles p where auth.uid() is not null and length(regexp_replace(trim(p_query),'[^a-zA-Z0-9_]','','g'))>=2 and p.visibility='public' and p.id<>auth.uid() and p.username ilike regexp_replace(trim(p_query),'[^a-zA-Z0-9_]','','g')||'%' and not exists(select 1 from public.blocks b where (b.blocker_id=auth.uid() and b.blocked_id=p.id) or (b.blocker_id=p.id and b.blocked_id=auth.uid())) order by p.username limit 20 $$;
create function public.send_friend_request(p_username text) returns void language plpgsql security definer set search_path=public as $$
declare target uuid;begin if auth.uid() is null then raise exception 'Authentication required';end if;
 select id into target from public.profiles where username=lower(trim(p_username)) and visibility='public';
 if target is null or target=auth.uid() then raise exception 'Player unavailable';end if;
 if exists(select 1 from public.blocks where (blocker_id=auth.uid() and blocked_id=target) or (blocker_id=target and blocked_id=auth.uid())) then raise exception 'Player unavailable';end if;
 if (select count(*) from public.friendships where requester_id=auth.uid() and created_at>now()-interval '1 hour')>=20 then raise exception 'Friend request rate limit reached';end if;
 insert into public.friendships(requester_id,addressee_id) values(auth.uid(),target) on conflict(requester_id,addressee_id) do nothing;end $$;
create function public.respond_friend_request(p_requester uuid,p_accept boolean) returns void language plpgsql security definer set search_path=public as $$
begin if exists(select 1 from public.blocks where (blocker_id=auth.uid() and blocked_id=p_requester) or (blocker_id=p_requester and blocked_id=auth.uid())) then raise exception 'Request unavailable';end if;update public.friendships set status=case when p_accept then 'accepted' else 'declined' end where requester_id=p_requester and addressee_id=auth.uid() and status='pending';if not found then raise exception 'Request unavailable';end if;end $$;
create function public.remove_friend(p_player uuid) returns void language plpgsql security definer set search_path=public as $$
begin delete from public.friendships where status='accepted' and ((requester_id=auth.uid() and addressee_id=p_player) or (requester_id=p_player and addressee_id=auth.uid()));end $$;
create function public.block_player(p_username text) returns void language plpgsql security definer set search_path=public as $$
declare target uuid;begin select id into target from public.profiles where username=lower(trim(p_username));if target is null or target=auth.uid() then raise exception 'Player unavailable';end if;
 insert into public.blocks(blocker_id,blocked_id) values(auth.uid(),target) on conflict do nothing;
 delete from public.friendships where (requester_id=auth.uid() and addressee_id=target) or (requester_id=target and addressee_id=auth.uid());end $$;
create function public.report_player(p_username text,p_reason text) returns void language plpgsql security definer set search_path=public as $$
declare target uuid;begin if length(trim(p_reason))<5 or length(p_reason)>500 then raise exception 'Report reason must be 5–500 characters';end if;
 select id into target from public.profiles where username=lower(trim(p_username));if target is null or target=auth.uid() then raise exception 'Player unavailable';end if;
 if (select count(*) from public.player_reports where reporter_id=auth.uid() and created_at>now()-interval '1 day')>=5 then raise exception 'Report rate limit reached';end if;
 insert into public.player_reports(reporter_id,reported_id,reason) values(auth.uid(),target,trim(p_reason));end $$;

do $$ declare t text;begin foreach t in array array['profiles','passages','test_runs','typing_results','xp_transactions','achievements','player_achievements','player_settings','player_competitive_ratings','rooms','room_members','room_join_attempts','race_sessions','race_results','friendships','blocks','player_reports','daily_challenges','challenge_completions'] loop execute format('alter table public.%I enable row level security',t);end loop;end $$;
create policy "public profile read" on public.profiles for select using(visibility='public' or id=auth.uid() or (visibility='friends' and exists(select 1 from public.friendships f where f.status='accepted' and ((f.requester_id=auth.uid() and f.addressee_id=id) or (f.addressee_id=auth.uid() and f.requester_id=id)))));
create policy "profile owner update" on public.profiles for update using(id=auth.uid()) with check(id=auth.uid());
revoke update on public.profiles from authenticated;
grant update(display_name,avatar_key,biography,visibility) on public.profiles to authenticated;
create policy "passages readable" on public.passages for select using(enabled);
create policy "results private or public" on public.typing_results for select using(player_id=auth.uid() or (qualified and exists(select 1 from public.profiles p where p.id=player_id and p.visibility='public')));
create policy "xp owner read" on public.xp_transactions for select using(player_id=auth.uid());
create policy "achievement catalog" on public.achievements for select using(true);
create policy "earned achievement owner read" on public.player_achievements for select using(player_id=auth.uid());
create policy "settings owner" on public.player_settings for all using(player_id=auth.uid()) with check(player_id=auth.uid());
create policy "room member room read" on public.rooms for select using(exists(select 1 from public.room_members m where m.room_id=id and m.player_id=auth.uid()));
create policy "member reads own row" on public.room_members for select using(player_id=auth.uid());
create policy "room members can read race sessions" on public.race_sessions for select using(exists(select 1 from public.room_members m where m.room_id=race_sessions.room_id and m.player_id=auth.uid()));
create policy "room members can read race results" on public.race_results for select using(exists(select 1 from public.race_sessions s join public.room_members m on m.room_id=s.room_id where s.id=race_results.session_id and m.player_id=auth.uid()));
create policy "friend participant read" on public.friendships for select using(requester_id=auth.uid() or addressee_id=auth.uid());
create policy "block owner read" on public.blocks for select using(blocker_id=auth.uid());
create policy "reporter can view own reports" on public.player_reports for select using(reporter_id=auth.uid());
create policy "challenge catalog read" on public.daily_challenges for select using(true);
create policy "challenge completion owner" on public.challenge_completions for select using(player_id=auth.uid());
grant execute on function public.start_typing_test(text,text,int) to authenticated;
grant execute on function public.submit_typing_test(uuid,text) to authenticated;
grant execute on function public.get_daily_challenge() to authenticated;
grant execute on function public.create_private_room(jsonb) to authenticated;
grant execute on function public.join_private_room(text) to authenticated;
grant execute on function public.set_room_ready(uuid,boolean) to authenticated;
grant execute on function public.leave_private_room(uuid) to authenticated;
grant execute on function public.start_private_race(uuid) to authenticated;
grant execute on function public.submit_private_race(uuid,text) to authenticated;
grant execute on function public.search_players(text) to authenticated;
grant execute on function public.send_friend_request(text) to authenticated;
grant execute on function public.respond_friend_request(uuid,boolean) to authenticated;
grant execute on function public.remove_friend(uuid) to authenticated;
grant execute on function public.block_player(text) to authenticated;
grant execute on function public.report_player(text,text) to authenticated;
-- Deliberately no client writes for results/XP/ratings/matches/room membership. Realtime channel policies
-- and ranked race finalization must be added before enabling production multiplayer.
create policy "room members receive private channel events" on realtime.messages for select to authenticated
using (exists(select 1 from public.room_members m where m.room_id::text=split_part(realtime.topic(),':',2) and m.player_id=auth.uid()));
create policy "room members send private channel events" on realtime.messages for insert to authenticated
with check (exists(select 1 from public.room_members m where m.room_id::text=split_part(realtime.topic(),':',2) and m.player_id=auth.uid()));
