-- init.sql - Script inicial do banco de dados do projeto final
-- Tema: E-commerce (escopo inicial: Vendas e Estoque)
-- SGBD: PostgreSQL
-- Execute com: psql -U postgres -f database/init.sql

DROP DATABASE IF EXISTS ecommerce_db;
CREATE DATABASE ecommerce_db;
\connect ecommerce_db

-- Entidade 1: usuarios (tabela principal)
CREATE TABLE usuarios (
    id          SERIAL PRIMARY KEY,
    nome        VARCHAR(100) NOT NULL,
    email       VARCHAR(150) NOT NULL UNIQUE,
    senha_hash  VARCHAR(255) NOT NULL,
    cpf         CHAR(11)     UNIQUE,
    tipo        VARCHAR(10)  NOT NULL DEFAULT 'CLIENTE'
                CHECK (tipo IN ('CLIENTE', 'ADMIN')),
    criado_em   TIMESTAMP    NOT NULL DEFAULT NOW()
);

-- Entidade 2: categorias
CREATE TABLE categorias (
    id    SERIAL PRIMARY KEY,
    nome  VARCHAR(80) NOT NULL UNIQUE
);

-- Entidade 3: produtos
CREATE TABLE produtos (
    id           SERIAL PRIMARY KEY,
    categoria_id INTEGER       NOT NULL REFERENCES categorias(id),
    nome         VARCHAR(150)  NOT NULL,
    descricao    TEXT,
    preco        NUMERIC(10,2) NOT NULL,
    estoque      INTEGER       NOT NULL DEFAULT 0,
    ativo        BOOLEAN       NOT NULL DEFAULT TRUE,
    -- Regras de negócio (bônus): preço e estoque nunca negativos
    CONSTRAINT produtos_preco_nao_negativo   CHECK (preco >= 0),
    CONSTRAINT produtos_estoque_nao_negativo CHECK (estoque >= 0)
);

-- Entidade 4: pedidos
CREATE TABLE pedidos (
    id          SERIAL PRIMARY KEY,
    usuario_id  INTEGER       NOT NULL REFERENCES usuarios(id),
    status      VARCHAR(12)   NOT NULL DEFAULT 'PENDENTE'
                CHECK (status IN ('PENDENTE', 'PAGO', 'ENVIADO', 'CANCELADO')),
    total       NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total >= 0),
    criado_em   TIMESTAMP     NOT NULL DEFAULT NOW()
);

-- Entidade 5: itens_pedido (relação N:N entre pedidos e produtos)
CREATE TABLE itens_pedido (
    pedido_id       INTEGER       NOT NULL REFERENCES pedidos(id) ON DELETE CASCADE,
    produto_id      INTEGER       NOT NULL REFERENCES produtos(id),
    quantidade      INTEGER       NOT NULL CHECK (quantidade > 0),
    preco_unitario  NUMERIC(10,2) NOT NULL CHECK (preco_unitario >= 0),
    PRIMARY KEY (pedido_id, produto_id)
);

CREATE INDEX idx_pedidos_usuario ON pedidos(usuario_id);
CREATE INDEX idx_produtos_categoria ON produtos(categoria_id);

-- Dados de teste
INSERT INTO usuarios (nome, email, senha_hash, cpf) VALUES
    ('Ana Souza', 'ana@email.com', 'hash_exemplo_1', '12345678901');

INSERT INTO categorias (nome) VALUES ('Eletrônicos'), ('Esportes');

INSERT INTO produtos (categoria_id, nome, descricao, preco, estoque) VALUES
    (1, 'Fone Bluetooth', 'Fone sem fio com cancelamento de ruído', 299.00, 45),
    (2, 'Tênis de Corrida', 'Tênis leve para corrida e treino', 459.90, 60);

-- Teste da regra de negócio (deve falhar com violação de CHECK):
-- INSERT INTO produtos (categoria_id, nome, preco, estoque) VALUES (1, 'Produto inválido', -10, 5);

SELECT p.nome, c.nome AS categoria, p.preco, p.estoque
FROM produtos p JOIN categorias c ON c.id = p.categoria_id;
