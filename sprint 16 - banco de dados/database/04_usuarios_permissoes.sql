\set ON_ERROR_STOP on

BEGIN;

-- Cria contas especificas para a demonstracao.
-- Nenhuma senha fica gravada neste arquivo.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_roles WHERE rolname = 'entrega_admin'
    ) THEN
CREATE ROLE entrega_admin LOGIN
            NOSUPERUSER NOCREATEDB NOCREATEROLE;
END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_roles WHERE rolname = 'entrega_analista'
    ) THEN
CREATE ROLE entrega_analista LOGIN
            NOSUPERUSER NOCREATEDB NOCREATEROLE;
END IF;
END
$$;

GRANT CONNECT ON DATABASE authdb
TO entrega_admin, entrega_analista;

GRANT USAGE ON SCHEMA public
TO entrega_admin, entrega_analista;

-- Admin de dados: pode consultar e modificar a tabela.
-- Nao e superusuario nem administrador de todo o servidor.
GRANT SELECT, INSERT, UPDATE, DELETE
    ON TABLE public.usuarios
    TO entrega_admin;

-- Permite gerar IDs nos INSERTs.
GRANT USAGE, SELECT
             ON ALL SEQUENCES IN SCHEMA public
                 TO entrega_admin;

-- Analista: somente leitura das colunas necessarias.
-- O hash da senha nao e disponibilizado.
REVOKE ALL PRIVILEGES ON TABLE public.usuarios
    FROM entrega_analista;

GRANT SELECT (id, nome, email, perfil, criado_em)
    ON TABLE public.usuarios
    TO entrega_analista;

COMMIT;

SELECT
    rolname,
    rolcanlogin,
    rolsuper,
    rolcreatedb,
    rolcreaterole
FROM pg_roles
WHERE rolname IN ('entrega_admin', 'entrega_analista')
ORDER BY rolname;