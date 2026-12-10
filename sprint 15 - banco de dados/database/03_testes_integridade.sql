-- BONUS: testes de integridade referencial.
-- Execute UM comando por vez (selecione e aperte F5): cada um DEVE dar erro.

-- 1) FK inexistente: usuario 999 nao existe
INSERT INTO pedidos (usuario_id, status) VALUES (999, 'PENDENTE');
-- ERRO esperado: violates foreign key constraint "fk_pedidos_usuario"

-- 2) FK inexistente: produto 999 nao existe
INSERT INTO itens_pedido (pedido_id, produto_id, quantidade, preco_unitario) VALUES (1, 999, 1, 10.00);
-- ERRO esperado: violates foreign key constraint "fk_itens_pedido_produto"

-- 3) PK duplicada: o par (pedido 1, produto 1) ja existe
INSERT INTO itens_pedido (pedido_id, produto_id, quantidade, preco_unitario) VALUES (1, 1, 1, 299.90);
-- ERRO esperado: duplicate key value violates unique constraint "pk_itens_pedido"

-- 4) Excluir categoria que possui produtos
DELETE FROM categorias WHERE id = 1;
-- ERRO esperado: violates foreign key constraint "fk_produtos_categoria"

-- 5) Preco negativo (CHECK)
INSERT INTO produtos (categoria_id, nome, preco, estoque) VALUES (1, 'Invalido', -10, 5);
-- ERRO esperado: violates check constraint "produtos_preco_nao_negativo"
