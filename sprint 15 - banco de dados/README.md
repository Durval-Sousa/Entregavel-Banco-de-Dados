# Entregável 15 - MER, Normalização (3FN) e Chaves — E-commerce de Esportes e Tecnologia

## Parte 1 — Modelagem conceitual (MER)

### Entidades e atributos

| Entidade | Atributos |
|---|---|
| Usuário | id, nome, email, senha_hash, cpf, tipo, criado_em |
| Categoria | id, nome |
| Produto | id, nome, descrição, preço, estoque |
| Pedido | id, data_pedido, status |

### Relacionamentos e cardinalidades

| Relacionamento | Cardinalidade | Explicação |
|---|---|---|
| Usuário **realiza** Pedido | 1:N | Um usuário faz vários pedidos; cada pedido é de um único usuário |
| Categoria **agrupa** Produto | 1:N | Uma categoria tem vários produtos; cada produto pertence a uma categoria |
| Pedido **contém** Produto | N:N | Um pedido tem vários produtos e um produto aparece em vários pedidos. Tem atributos próprios: `quantidade` e `preco_unitario` |

> Não há relacionamento 1:1 neste escopo.

## Parte 2 — Modelo lógico e normalização

O N:N virou a tabela associativa `itens_pedido`, cuja PK é composta por `(pedido_id, produto_id)`.

### Tabelas, PKs e FKs

| Tabela | PK | FK |
|---|---|---|
| usuarios | id | — |
| categorias | id | — |
| produtos | id | categoria_id → categorias(id) |
| pedidos | id | usuario_id → usuarios(id) |
| itens_pedido | (pedido_id, produto_id) | pedido_id → pedidos(id); produto_id → produtos(id) |

```mermaid
erDiagram
    USUARIOS ||--o{ PEDIDOS : realiza
    CATEGORIAS ||--o{ PRODUTOS : agrupa
    PEDIDOS ||--|{ ITENS_PEDIDO : contem
    PRODUTOS ||--o{ ITENS_PEDIDO : "aparece em"

    USUARIOS { int id PK
        string nome
        string email UK
        string senha_hash
        string cpf UK
        string tipo
        timestamp criado_em }
    CATEGORIAS { int id PK
        string nome UK }
    PRODUTOS { int id PK
        int categoria_id FK
        string nome
        text descricao
        numeric preco
        int estoque }
    PEDIDOS { int id PK
        int usuario_id FK
        timestamp data_pedido
        string status }
    ITENS_PEDIDO { int pedido_id PK, FK
        int produto_id PK, FK
        int quantidade
        numeric preco_unitario }
```

### Aplicação da normalização

**1FN — atributos atômicos.** Todos os campos guardam um único valor. Não há arrays nem grupos repetitivos: os vários produtos de um pedido ficam em linhas separadas de `itens_pedido`, e não numa lista dentro de `pedidos`.

**2FN — sem dependência parcial.** A única tabela com PK composta é `itens_pedido`. Seus atributos `quantidade` e `preco_unitario` dependem do par `(pedido_id, produto_id)` completo. O nome do produto não está lá, porque dependeria só de `produto_id`.

**3FN — sem dependência transitiva.** Nenhum atributo comum depende de outro atributo comum:
- O nome da categoria fica em `categorias`, e `produtos` guarda só `categoria_id`.
- O nome e o email do cliente ficam em `usuarios`, e `pedidos` guarda só `usuario_id`.
- O **valor total do pedido não é armazenado**. Ele depende de `quantidade` e `preco_unitario`, então é calculado com `SUM(quantidade * preco_unitario)`.
- `preco_unitario` em `itens_pedido` não quebra a 3FN. Ele é o preço *no momento da venda* e depende da chave `(pedido_id, produto_id)`. Se o preço do produto mudar depois, o pedido antigo mantém o valor histórico.

## Parte 3 — Execução e testes

Ordem de execução no pgAdmin (Query Tool conectado ao `ecommerce_db`):

1. `database/01_ddl.sql` — cria as 5 tabelas.
2. `database/02_dados_teste.sql` — insere dados em tabelas relacionadas e roda os JOINs.
3. `database/03_testes_integridade.sql` — **um comando por vez**; cada um deve falhar.

### Bônus: erros de integridade

| Teste | Erro esperado |
|---|---|
| Pedido com `usuario_id = 999` | violates foreign key constraint "fk_pedidos_usuario" |
| Item com `produto_id = 999` | violates foreign key constraint "fk_itens_pedido_produto" |
| Repetir o par (pedido 1, produto 1) | duplicate key value violates unique constraint "pk_itens_pedido" |
| Apagar categoria que tem produtos | violates foreign key constraint "fk_produtos_categoria" |
| Produto com preço negativo | violates check constraint "produtos_preco_nao_negativo" |

*(Cole aqui os prints dos erros, se quiser: `docs/erro_fk.png`, `docs/erro_pk.png`.)*

### Desafio de normalização: antes e depois

**Tabela desnormalizada** `pedidos_geral`:

| pedido_id | cliente_nome | cliente_email | produto_nome | categoria_nome | preco | qtd | total |
|---|---|---|---|---|---|---|---|
| 1 | Durval Sousa | durval@email.com | Tênis de Corrida | Esportes | 299,90 | 1 | 299,90 |
| 1 | Durval Sousa | durval@email.com | Fone Bluetooth | Tecnologia | 199,90 | 2 | 399,80 |
| 2 | Maria Silva | maria@email.com | Smartwatch | Tecnologia | 549,00 | 1 | 549,00 |

**Anomalias:**
- **Inserção:** não dá para cadastrar um produto novo sem ele estar em um pedido, nem um cliente que ainda não comprou.
- **Atualização:** se Durval mudar de email, é preciso alterar todas as linhas dele. Esquecer uma deixa dados inconsistentes. O mesmo vale para a categoria "Tecnologia", repetida várias vezes.
- **Exclusão:** ao apagar o pedido 2, o produto Smartwatch e a cliente Maria somem do banco.
- **Dependências problemáticas:** `total` depende de `preco` e `qtd` (transitiva), e `cliente_nome` depende só do pedido, não do item (parcial).

**Solução com 3FN:** os dados foram separados em `usuarios`, `categorias`, `produtos`, `pedidos` e `itens_pedido`. Cada informação aparece **uma única vez**, em uma tabela, e as FKs ligam tudo. Mudar o email é um único `UPDATE`, e produtos e clientes existem sem depender de pedidos. O total passou a ser calculado em consulta.

## Parte 4 — Reflexão

**Por que a normalização (até a 3FN) é crucial para evitar anomalias de inserção, atualização e exclusão?**
A normalização elimina redundância: cada fato é guardado em um só lugar. Sem ela, o mesmo dado se repete em várias linhas, e uma atualização esquecida cria inconsistência (anomalia de atualização). Um dado também fica preso a outro, de modo que não dá para inserir um produto sem um pedido (inserção) ou perder o cliente ao apagar o único pedido dele (exclusão). Com a 3FN, cada atributo depende só da chave, e essas anomalias deixam de existir.

**Qual o papel da PK e da FK na integridade dos dados?**
A **chave primária** garante que cada registro seja único e identificável, e o banco recusa duplicatas (como o teste do par repetido em `itens_pedido`). A **chave estrangeira** garante a integridade referencial: um pedido só pode apontar para um usuário que existe, e um item só pode apontar para um produto que existe. Assim, nenhum registro fica "órfão", e o banco bloqueia a exclusão de dados que ainda são referenciados.

## Como executar

```bash
psql -U postgres -d ecommerce_db -f database/01_ddl.sql
psql -U postgres -d ecommerce_db -f database/02_dados_teste.sql
```
Crie o banco antes, se necessário: `CREATE DATABASE ecommerce_db;`

