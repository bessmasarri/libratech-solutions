-- 1. TABLES & TYPES (SCHEMA)
-- Run this first to create the database structure.

-- Enable extensions
create extension if not exists "uuid-ossp";

-- Clean up
drop table if exists public.reservations cascade;
drop table if exists public.loans cascade;
drop table if exists public.books cascade;
drop table if exists public.profiles cascade;
drop type if exists public.user_role cascade;
drop type if exists public.loan_status cascade;
drop type if exists public.reservation_status cascade;
drop type if exists public.book_status cascade;

-- Create Types
create type user_role as enum ('reader', 'admin', 'supervisor');
create type loan_status as enum ('active', 'returned', 'overdue');
create type reservation_status as enum ('pending', 'fulfilled', 'cancelled');
create type book_status as enum ('available', 'borrowed', 'reserved', 'maintenance');

-- Create Tables
create table public.profiles (
  id uuid references auth.users on delete cascade not null primary key,
  email text not null,
  full_name text,
  role user_role default 'reader'::user_role,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

create table public.books (
  id uuid default uuid_generate_v4() primary key,
  title text not null,
  author text not null,
  isbn text,
  description text,
  cover_url text,
  quantity integer default 1 check (quantity >= 0),
  available_quantity integer default 1 check (available_quantity >= 0),
  category text,
  status book_status default 'available'::book_status,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

create table public.loans (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  book_id uuid references public.books(id) on delete cascade not null,
  loan_date timestamp with time zone default timezone('utc'::text, now()) not null,
  due_date timestamp with time zone not null,
  return_date timestamp with time zone,
  status loan_status default 'active'::loan_status,
  renewals_count integer default 0
);

create table public.reservations (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  book_id uuid references public.books(id) on delete cascade not null,
  reservation_date timestamp with time zone default timezone('utc'::text, now()) not null,
  status reservation_status default 'pending'::reservation_status
);

-- Security Policies (RLS)
alter table public.profiles enable row level security;
alter table public.books enable row level security;
alter table public.loans enable row level security;
alter table public.reservations enable row level security;

create policy "Public profiles are viewable by everyone." on public.profiles for select using (true);
create policy "Users can update own profile." on public.profiles for update using (auth.uid() = id);

create policy "Books are viewable by everyone." on public.books for select using (true);
create policy "Admins can manage books." on public.books for all using (
  auth.uid() in (select id from public.profiles where role in ('admin', 'supervisor'))
);

create policy "Users can see own loans." on public.loans for select using (auth.uid() = user_id);
create policy "Admins can see all loans." on public.loans for all using (
  auth.uid() in (select id from public.profiles where role in ('admin', 'supervisor'))
);
