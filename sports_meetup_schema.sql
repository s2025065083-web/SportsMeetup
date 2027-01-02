create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  email text not null unique,
  role text not null default 'User',
  created_at timestamptz not null default now()
);

create table if not exists public.login_activity (
  id bigint generated always as identity primary key,
  uid uuid references auth.users(id) on delete set null,
  email text,
  role text,
  action text not null default 'login',
  created_at timestamptz not null default now()
);

create table if not exists public.venues (
  id text primary key,
  name text not null,
  sport text,
  area text,
  rate numeric,
  status text default 'Available'
);

create table if not exists public.reservations (
  id bigint generated always as identity primary key,
  venue text not null,
  venue_id text references public.venues(id) on delete set null,
  user_name text not null,
  book_date date not null,
  time_slot text not null,
  rate numeric,
  status text not null default 'Pending',
  created_at timestamptz not null default now()
);
