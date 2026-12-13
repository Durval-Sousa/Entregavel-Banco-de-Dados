BEGIN;

CREATE UNIQUE INDEX IF NOT EXISTS ux_usuarios_email_lower
    ON public.usuarios (LOWER(email));

CREATE INDEX IF NOT EXISTS ix_usuarios_perfil_id
    ON public.usuarios (perfil, id);

COMMIT;

SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND tablename = 'usuarios'
ORDER BY indexname;