-- =============================================================
-- Bridgedays · 0002 · Harden handle_new_user()
-- Stand: 28. Mai 2026
--
-- handle_new_user() ist als SECURITY DEFINER Trigger gedacht
-- (wird beim Insert in auth.users ausgelöst).
-- Standardmäßig kann sie aber auch als RPC-Endpoint
-- (/rest/v1/rpc/handle_new_user) aufgerufen werden.
-- Wir entziehen anon/authenticated/public das EXECUTE-Recht,
-- damit nur der interne Trigger sie noch ausführen kann.
-- =============================================================

revoke execute on function public.handle_new_user() from anon;
revoke execute on function public.handle_new_user() from authenticated;
revoke execute on function public.handle_new_user() from public;
