\set ON_ERROR_STOP on
\pset pager off

-- Interrompe antes das alteracoes se o cadastro estiver faltando.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM public.usuarios
        WHERE email = 'ana.teste@example.com'
          AND nome = 'Ana Teste'
    ) THEN
        RAISE EXCEPTION
            'Cadastre Ana Teste com ana.teste@example.com antes do teste.';
END IF;
END
$$;

SELECT 'ANTES DO TESTE' AS etapa, id, nome
FROM public.usuarios
WHERE email = 'ana.teste@example.com';

-- 1. Alteracao confirmada.
BEGIN;

UPDATE public.usuarios
SET nome = 'Ana Commit'
WHERE email = 'ana.teste@example.com';

COMMIT;

SELECT
    'APOS COMMIT' AS etapa,
    id,
    nome,
    nome = 'Ana Commit' AS commit_confirmado
FROM public.usuarios
WHERE email = 'ana.teste@example.com';

-- 2. Alteracao que sera desfeita.
BEGIN;

UPDATE public.usuarios
SET nome = 'Ana Rollback'
WHERE email = 'ana.teste@example.com';

SELECT 'DENTRO DA TRANSACAO' AS etapa, id, nome
FROM public.usuarios
WHERE email = 'ana.teste@example.com';

ROLLBACK;

SELECT
    'APOS ROLLBACK' AS etapa,
    id,
    nome,
    nome = 'Ana Commit' AS rollback_confirmado
FROM public.usuarios
WHERE email = 'ana.teste@example.com';

-- 3. Restaura o dado ficticio inicial.
BEGIN;

UPDATE public.usuarios
SET nome = 'Ana Teste'
WHERE email = 'ana.teste@example.com';

COMMIT;

SELECT 'ESTADO FINAL' AS etapa, id, nome
FROM public.usuarios
WHERE email = 'ana.teste@example.com';

-- Confere a quantidade sem mostrar senhas ou e-mails pessoais.
SELECT COUNT(*) AS total_usuarios
FROM public.usuarios;

SELECT id, nome, perfil
FROM public.usuarios
WHERE email IN (
                'ana.teste@example.com',
                'bruno.teste@example.com',
                'carla.teste@example.com',
                'diego.teste@example.com'
    )
ORDER BY id;