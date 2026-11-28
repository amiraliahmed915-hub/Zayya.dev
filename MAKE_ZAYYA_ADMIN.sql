-- Run this once in Supabase Dashboard > SQL Editor > New query > Run.
-- This grants SUPER ADMIN access to the owner's Clerk account.
insert into public.admin_permissions (user_id, email, role, suspended)
values (
  'user_3MivOo24TRs3lnGxduDpXyGQTUI',
  'amiraliahmed915@gmail.com',
  'super_admin',
  false
)
on conflict (user_id) do update
set email = excluded.email,
    role = 'super_admin',
    suspended = false;
