\set ON_ERROR_STOP on
\pset pager off

BEGIN;

CREATE EXTENSION IF NOT EXISTS pgcrypto;

INSERT INTO public.usuarios (
    nome,
    email,
    senha,
    perfil,
    criado_em
)
SELECT
    dados.nome,
    dados.email,
    crypt(gen_random_uuid()::text, gen_salt('bf', 10)),
    'comum',
    CURRENT_TIMESTAMP
FROM (
         VALUES
             ('Ana Teste', 'ana.teste@example.com'),
             ('Bruno Teste', 'bruno.teste@example.com'),
             ('Carla Teste', 'carla.teste@example.com'),
             ('Diego Teste', 'diego.teste@example.com'),
             ('Elisa Teste', 'elisa.teste@example.com')
     ) AS dados(nome, email)
    ON CONFLICT DO NOTHING;

COMMIT;

-- Nao exibe senhas nem dados pessoais do administrador.
SELECT id, nome, email, perfil
FROM public.usuarios
WHERE email IN (
                'ana.teste@example.com',
                'bruno.teste@example.com',
                'carla.teste@example.com',
                'diego.teste@example.com',
                'elisa.teste@example.com'
    )
ORDER BY id;

SELECT COUNT(*) AS total_usuarios
FROM public.usuarios;