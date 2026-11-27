create extension if not exists pgcrypto with schema extensions;
create extension if not exists pg_cron with schema pg_catalog;

create table public.groups (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 1 and 80),
  invite_token text not null unique default encode(gen_random_bytes(24), 'hex'),
  created_by uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table public.group_members (
  group_id uuid not null references public.groups(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  display_name text not null check (length(trim(display_name)) between 1 and 60),
  joined_at timestamptz not null default now(),
  primary key (group_id, user_id)
);

create table public.meetings (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups(id) on delete cascade,
  name text not null check (length(trim(name)) between 1 and 80),
  mode text not null check (mode in ('departure', 'arrival')),
  time timestamptz not null,
  created_by uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table public.participants (
  id uuid primary key default gen_random_uuid(),
  meeting_id uuid not null references public.meetings(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (length(trim(name)) between 1 and 60),
  lat double precision not null check (lat between -90 and 90),
  lon double precision not null check (lon between -180 and 180),
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '24 hours',
  unique (meeting_id, user_id)
);

create index participants_meeting_id_idx on public.participants(meeting_id);
create index participants_expires_at_idx on public.participants(expires_at);

alter table public.groups enable row level security;
alter table public.group_members enable row level security;
alter table public.meetings enable row level security;
alter table public.participants enable row level security;

create or replace function public.is_group_member(target_group_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1
    from public.group_members
    where group_id = target_group_id
      and user_id = auth.uid()
  );
$$;

create policy "Members can read their groups"
  on public.groups for select to authenticated
  using (public.is_group_member(id));

create policy "Members can read group membership"
  on public.group_members for select to authenticated
  using (public.is_group_member(group_id));

create policy "Members can read their meetings"
  on public.meetings for select to authenticated
  using (public.is_group_member(group_id));

create policy "Members can read active meeting participants"
  on public.participants for select to authenticated
  using (
    expires_at > now()
    and exists (
      select 1
      from public.meetings
      where meetings.id = participants.meeting_id
        and public.is_group_member(meetings.group_id)
    )
  );

create or replace function public.create_group(
  p_name text,
  p_display_name text
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions, pg_temp
as $$
declare
  new_group public.groups;
begin
  if auth.uid() is null then
    raise exception 'Authentication is required.';
  end if;
  if length(trim(coalesce(p_name, ''))) not between 1 and 80 then
    raise exception 'Group name must contain 1 to 80 characters.';
  end if;
  if length(trim(coalesce(p_display_name, ''))) not between 1 and 60 then
    raise exception 'Display name must contain 1 to 60 characters.';
  end if;

  insert into public.groups (name, created_by)
  values (trim(p_name), auth.uid())
  returning * into new_group;

  insert into public.group_members (group_id, user_id, display_name)
  values (new_group.id, auth.uid(), trim(p_display_name));

  return jsonb_build_object(
    'id', new_group.id,
    'name', new_group.name,
    'invite_token', new_group.invite_token,
    'created_at', new_group.created_at
  );
end;
$$;

create or replace function public.join_group(
  p_invite_token text,
  p_display_name text
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  target_group public.groups;
begin
  if auth.uid() is null then
    raise exception 'Authentication is required.';
  end if;
  if length(trim(coalesce(p_display_name, ''))) not between 1 and 60 then
    raise exception 'Display name must contain 1 to 60 characters.';
  end if;

  select * into target_group
  from public.groups
  where invite_token = p_invite_token;
  if not found then
    raise exception 'Invitation link is invalid or expired.';
  end if;

  insert into public.group_members (group_id, user_id, display_name)
  values (target_group.id, auth.uid(), trim(p_display_name))
  on conflict (group_id, user_id)
  do update set display_name = excluded.display_name;

  return jsonb_build_object(
    'id', target_group.id,
    'name', target_group.name,
    'invite_token', target_group.invite_token,
    'created_at', target_group.created_at
  );
end;
$$;

create or replace function public.create_meeting(
  p_group_id uuid,
  p_name text,
  p_mode text,
  p_time timestamptz
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  new_meeting public.meetings;
begin
  if auth.uid() is null or not public.is_group_member(p_group_id) then
    raise exception 'You must be a group member to create a meeting.';
  end if;
  if length(trim(coalesce(p_name, ''))) not between 1 and 80 then
    raise exception 'Meeting name must contain 1 to 80 characters.';
  end if;
  if p_mode not in ('departure', 'arrival') then
    raise exception 'Meeting mode must be departure or arrival.';
  end if;
  if p_time is null then
    raise exception 'Meeting time is required.';
  end if;

  insert into public.meetings (group_id, name, mode, time, created_by)
  values (p_group_id, trim(p_name), p_mode, p_time, auth.uid())
  returning * into new_meeting;

  return jsonb_build_object(
    'id', new_meeting.id,
    'group_id', new_meeting.group_id,
    'name', new_meeting.name,
    'mode', new_meeting.mode,
    'time', new_meeting.time
  );
end;
$$;

create or replace function public.join_meeting(
  p_invite_token text,
  p_meeting_id uuid,
  p_display_name text,
  p_lat double precision,
  p_lon double precision
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  target_group public.groups;
  saved_participant public.participants;
begin
  if auth.uid() is null then
    raise exception 'Authentication is required.';
  end if;
  if length(trim(coalesce(p_display_name, ''))) not between 1 and 60 then
    raise exception 'Display name must contain 1 to 60 characters.';
  end if;
  if p_lat is null or p_lat not between -90 and 90
     or p_lon is null or p_lon not between -180 and 180 then
    raise exception 'Starting point coordinates are invalid.';
  end if;

  select groups.* into target_group
  from public.groups
  join public.meetings on meetings.group_id = groups.id
  where groups.invite_token = p_invite_token
    and meetings.id = p_meeting_id;
  if not found then
    raise exception 'Meeting invitation is invalid.';
  end if;

  insert into public.group_members (group_id, user_id, display_name)
  values (target_group.id, auth.uid(), trim(p_display_name))
  on conflict (group_id, user_id)
  do update set display_name = excluded.display_name;

  insert into public.participants (
    meeting_id, user_id, name, lat, lon, created_at, expires_at
  )
  values (
    p_meeting_id, auth.uid(), trim(p_display_name), p_lat, p_lon,
    now(), now() + interval '24 hours'
  )
  on conflict (meeting_id, user_id)
  do update set
    name = excluded.name,
    lat = excluded.lat,
    lon = excluded.lon,
    created_at = now(),
    expires_at = now() + interval '24 hours'
  returning * into saved_participant;

  return jsonb_build_object(
    'id', saved_participant.id,
    'meeting_id', saved_participant.meeting_id,
    'name', saved_participant.name,
    'lat', saved_participant.lat,
    'lon', saved_participant.lon,
    'created_at', saved_participant.created_at
  );
end;
$$;

grant usage on schema public to authenticated;
grant select on public.groups, public.group_members, public.meetings,
  public.participants to authenticated;
revoke all on function public.is_group_member(uuid) from public, anon;
revoke all on function public.create_group(text, text) from public, anon;
revoke all on function public.join_group(text, text) from public, anon;
revoke all on function public.create_meeting(uuid, text, text, timestamptz)
  from public, anon;
revoke all on function public.join_meeting(text, uuid, text, double precision, double precision)
  from public, anon;
grant execute on function public.is_group_member(uuid) to authenticated;
grant execute on function public.create_group(text, text) to authenticated;
grant execute on function public.join_group(text, text) to authenticated;
grant execute on function public.create_meeting(uuid, text, text, timestamptz)
  to authenticated;
grant execute on function public.join_meeting(text, uuid, text, double precision, double precision)
  to authenticated;

do $$
declare
  existing_job_id bigint;
begin
  select jobid into existing_job_id
  from cron.job
  where jobname = 'gathertogether-expire-participants';
  if existing_job_id is not null then
    perform cron.unschedule(existing_job_id);
  end if;
  perform cron.schedule(
    'gathertogether-expire-participants',
    '*/15 * * * *',
    'delete from public.participants where expires_at <= now()'
  );
end;
$$;

do $$
begin
  alter publication supabase_realtime add table public.participants;
exception
  when duplicate_object then null;
end;
$$;
