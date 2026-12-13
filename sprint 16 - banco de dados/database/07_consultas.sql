\set ON_ERROR_STOP on
\pset pager off

\echo '=== 1. QUANTIDADE TOTAL ==='

SELECT
    COUNT(*) AS total_usuarios,
    COUNT(*) >= 5 AS minimo_cinco_atingido
FROM public.usuarios;

\echo '=== 2. CADASTROS FICTICIOS ==='

SELECT id, nome, email, perfil, criado_em
FROM public.usuarios
WHERE email IN (
                'ana.teste@example.com',
                'bruno.teste@example.com',
                'carla.teste@example.com',
                'diego.teste@example.com'
    )
ORDER BY id;

\echo '=== 3. FILTRO POR NOME ==='

SELECT id, nome, perfil
FROM public.usuarios
WHERE nome ILIKE '%Teste%'
ORDER BY id;

\echo '=== 4. FILTRO POR PERFIL ==='

SELECT id, nome, perfil
FROM public.usuarios
WHERE perfil = 'comum'
ORDER BY id;

\echo '=== 5. PAGINA 1 - DOIS REGISTROS ==='

SELECT id, nome, perfil
FROM public.usuarios
ORDER BY id
    LIMIT 2 OFFSET 0;

\echo '=== 6. PAGINA 2 - DOIS REGISTROS ==='

SELECT id, nome, perfil
FROM public.usuarios
ORDER BY id
    LIMIT 2 OFFSET 2;

\echo '=== 7. QUANTIDADE POR PERFIL ==='

SELECT perfil, COUNT(*) AS quantidade
FROM public.usuarios
GROUP BY perfil
ORDER BY perfil;

\echo '=== 8. INDICES EXISTENTES ==='

SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND tablename = 'usuarios'
ORDER BY indexname;