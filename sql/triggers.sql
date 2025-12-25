-- 2. AUTOMATION & TRIGGERS
-- Run this second to enable auto-profile creation.

-- Trigger for New Users (Simplified & Robust)
create or replace function public.handle_new_user()
returns trigger as $$
declare
  v_role user_role;
begin
  -- Get role from metadata if it exists, otherwise default to 'reader'
  v_role := coalesce(
    (new.raw_user_meta_data->>'role')::user_role,
    'reader'::user_role
  );

  insert into public.profiles (id, email, full_name, role)
  values (
    new.id, 
    new.email, 
    coalesce(new.raw_user_meta_data->>'full_name', 'Utilisateur LibraTech'), 
    v_role
  );
  return new;
end;
$$ language plpgsql security definer;

-- Attach trigger
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Timestamp updater
create or replace function update_updated_at_column()
returns trigger as $$
begin
    new.updated_at = now();
    return new;
end;
$$ language plpgsql;

create trigger update_profiles_updated_at before update on public.profiles for each row execute procedure update_updated_at_column();
