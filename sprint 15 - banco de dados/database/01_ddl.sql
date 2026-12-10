-- Entregavel 15 - DDL do modelo logico (PostgreSQL) - 3FN
-- Rode conectado ao banco ecommerce_db (no pgAdmin: Query Tool em ecommerce_db).

DROP TABLE IF EXISTS itens_pedido, pedidos, produtos, categorias, usuarios CASCADE;

CREATE TABLE usuarios (
    id          SERIAL        PRIMARY KEY,
    nome        VARCHAR(100)  NOT NULL,
    email       VARCHAR(150)  NOT NULL UNIQUE,
    senha_hash  VARCHAR(255)  NOT NULL,
    cpf         CHAR(11)      UNIQUE,
    tipo        VARCHAR(10)   NOT NULL DEFAULT 'CLIENTE'
                CHECK (tipo IN ('CLIENTE','ADMIN')),
    criado_em   TIMESTAMP     NOT NULL DEFAULT NOW()
);

CREATE TABLE categorias (
    id    SERIAL       PRIMARY KEY,
    nome  VARCHAR(80)  NOT NULL UNIQUE
);

CREATE TABLE produtos (
    id            SERIAL         PRIMARY KEY,
    categoria_id  INTEGER        NOT NULL,
    nome          VARCHAR(150)   NOT NULL,
    descricao     TEXT,
    preco         NUMERIC(10,2)  NOT NULL CONSTRAINT produtos_preco_nao_negativo CHECK (preco >= 0),
    estoque       INTEGER        NOT NULL DEFAULT 0 CONSTRAINT produtos_estoque_nao_negativo CHECK (estoque >= 0),
    CONSTRAINT fk_produtos_categoria
        FOREIGN KEY (categoria_id) REFERENCES categorias (id)
);

CREATE TABLE pedidos (
    id           SERIAL       PRIMARY KEY,
    usuario_id   INTEGER      NOT NULL,
    data_pedido  TIMESTAMP    NOT NULL DEFAULT NOW(),
    status       VARCHAR(15)  NOT NULL DEFAULT 'PENDENTE'
                 CHECK (status IN ('PENDENTE','PAGO','ENVIADO','ENTREGUE','CANCELADO')),
    CONSTRAINT fk_pedidos_usuario
        FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
);

-- Tabela associativa do N:N Pedido x Produto (PK composta)
CREATE TABLE itens_pedido (
    pedido_id       INTEGER        NOT NULL,
    produto_id      INTEGER        NOT NULL,
    quantidade      INTEGER        NOT NULL CHECK (quantidade > 0),
    preco_unitario  NUMERIC(10,2)  NOT NULL CHECK (preco_unitario >= 0),
    CONSTRAINT pk_itens_pedido PRIMARY KEY (pedido_id, produto_id),
    CONSTRAINT fk_itens_pedido_pedido
        FOREIGN KEY (pedido_id) REFERENCES pedidos (id) ON DELETE CASCADE,
    CONSTRAINT fk_itens_pedido_produto
        FOREIGN KEY (produto_id) REFERENCES produtos (id)
);
