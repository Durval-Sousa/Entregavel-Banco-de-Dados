\set ON_ERROR_STOP on

-- Executar pela conta administrativa do container.
SET ROLE entrega_analista;

SELECT current_user AS usuario_do_teste;

-- Deve funcionar e nao retorna hashes de senha.
SELECT id, nome, perfil, criado_em
FROM public.usuarios
ORDER BY id
    LIMIT 5;

-- O erro seguinte e esperado.
-- WHERE false evita apagar registros mesmo se houver
-- uma permissao indevida que precise ser corrigida.
\set ON_ERROR_STOP off

DELETE FROM public.usuarios WHERE false;

\set ON_ERROR_STOP on

RESET ROLE;

SELECT
    has_table_privilege(
            'entrega_analista',
            'public.usuarios',
            'DELETE'
    ) AS analista_pode_excluir,
    has_table_privilege(
            'entrega_admin',
            'public.usuarios',
            'DELETE'
    ) AS admin_pode_excluir;