-- Dados de teste (rode depois do 01_ddl.sql)
INSERT INTO usuarios (nome, email, senha_hash, cpf, tipo) VALUES
 ('Durval Sousa', 'durval@email.com', 'hash_abc123', '12345678901', 'CLIENTE'),
 ('Maria Silva',  'maria@email.com',  'hash_def456', '98765432100', 'CLIENTE'),
 ('Admin Loja',   'admin@loja.com',   'hash_adm789', NULL,          'ADMIN');

INSERT INTO categorias (nome) VALUES ('Esportes'), ('Tecnologia');

INSERT INTO produtos (categoria_id, nome, descricao, preco, estoque) VALUES
 (1, 'Tenis de Corrida', 'Tenis leve para corrida', 299.90, 20),
 (1, 'Bola de Futebol',  'Bola oficial tamanho 5',   129.90, 35),
 (2, 'Fone Bluetooth',   'Fone sem fio com microfone', 199.90, 50),
 (2, 'Smartwatch',       'Relogio com monitor cardiaco', 549.00, 15);

INSERT INTO pedidos (usuario_id, status) VALUES (1, 'PAGO'), (2, 'PENDENTE');

INSERT INTO itens_pedido (pedido_id, produto_id, quantidade, preco_unitario) VALUES
 (1, 1, 1, 299.90),
 (1, 3, 2, 199.90),
 (2, 4, 1, 549.00);

-- Prova de que as FKs funcionam: JOIN entre as tabelas relacionadas
SELECT p.id AS pedido, u.nome AS cliente, pr.nome AS produto,
       i.quantidade, i.preco_unitario,
       (i.quantidade * i.preco_unitario) AS subtotal
FROM pedidos p
JOIN usuarios u       ON u.id = p.usuario_id
JOIN itens_pedido i   ON i.pedido_id = p.id
JOIN produtos pr      ON pr.id = i.produto_id
ORDER BY p.id, pr.nome;

-- Valor total calculado na consulta (nao armazenado -> respeita a 3FN)
SELECT pedido_id, SUM(quantidade * preco_unitario) AS valor_total
FROM itens_pedido GROUP BY pedido_id ORDER BY pedido_id;
