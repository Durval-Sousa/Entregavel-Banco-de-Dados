# E-commerce de Esportes e Tecnologia

## 1. Tema e escopo

**Tema:** loja virtual (E-commerce) de produtos esportivos e de tecnologia.

**Dentro do escopo (primeira fase):** cadastro de usuários, catálogo de produtos, controle de estoque e pedidos.

**Fora do escopo (por enquanto):** pagamento real com gateway, cálculo de frete, avaliações, cupons e recomendações. Esses itens ficam para fases futuras, para evitar *scope creep*.

## 2. Requisitos

### Requisitos funcionais
- **RF01.** O sistema deve permitir o cadastro e a autenticação de usuários (cliente e administrador).
- **RF02.** O sistema deve permitir ao administrador cadastrar, editar e desativar produtos, com categoria, preço e quantidade em estoque.
- **RF03.** O sistema deve permitir ao cliente listar e buscar produtos por nome e categoria.
- **RF04.** O sistema deve permitir ao cliente criar um pedido com um ou mais produtos e quantidades.
- **RF05.** O sistema deve reduzir o estoque automaticamente quando um pedido é confirmado, impedindo a venda de produto sem estoque.
- **RF06.** O sistema deve permitir ao cliente consultar o histórico e o status dos seus pedidos (pendente, pago, enviado, cancelado).

### Requisitos não funcionais
- **RNF01.** Os dados de pedidos e estoque devem ser altamente consistentes (transações ACID), sem venda duplicada nem estoque negativo.
- **RNF02.** As consultas de listagem e busca de produtos devem responder em menos de 1 segundo com até 100 mil produtos cadastrados.
- **RNF03.** As senhas devem ser armazenadas apenas como hash, nunca em texto puro.
- **RNF04.** O sistema deve suportar pelo menos 1.000 acessos simultâneos na fase inicial.

## 3. Entidades principais

| Entidade | Descrição | Relacionamentos |
|---|---|---|
| **Usuario** | Pessoa que acessa o sistema (cliente ou administrador). Guarda nome, e-mail, CPF e senha em hash. | Um usuário faz vários pedidos (1:N) |
| **Categoria** | Agrupa produtos (ex.: Eletrônicos, Esportes). | Uma categoria tem vários produtos (1:N) |
| **Produto** | Item à venda, com nome, descrição, preço e quantidade em estoque. | Pertence a uma categoria e aparece em vários pedidos (N:N via ItemPedido) |
| **Pedido** | Compra feita por um usuário, com status e total. | Pertence a um usuário e tem vários itens (1:N) |
| **ItemPedido** | Produto, quantidade e preço unitário dentro de um pedido. | Liga Pedido e Produto (resolve o N:N) |

## 4. Decisão tecnológica

**SGBD escolhido: PostgreSQL (relacional).**

**Justificativa:** escolhemos o PostgreSQL porque o núcleo do sistema são pedidos e estoque, que exigem transações ACID. Quando dois clientes tentam comprar a última unidade de um produto, o banco precisa garantir que só um pedido seja confirmado e que o estoque nunca fique negativo. Nesse caso, a baixa de estoque e a criação do pedido acontecem na mesma transação, e o `ROLLBACK` desfaz tudo se algo falhar. Os dados também são fortemente relacionados (usuário, pedido, item e produto) e com esquema estável, ou seja, todos os produtos têm o mesmo conjunto de campos na fase inicial. Isso se encaixa bem em tabelas com chaves estrangeiras, que impedem pedidos de usuários ou produtos que não existem. Restrições `CHECK` garantem regras como preço não negativo diretamente no banco, e JOINs e agregações facilitam relatórios de vendas. Não adotamos MongoDB nem uma arquitetura híbrida agora porque o catálogo ainda não tem atributos muito variáveis entre produtos e a consistência pesa mais que a flexibilidade. Se o catálogo passar a ter especificações muito diferentes por produto, ou se o volume de leituras exigir cache, podemos adicionar MongoDB ou Redis em uma fase futura.

## 5. Diagrama Entidade-Relacionamento (DER)

```mermaid
erDiagram
    USUARIOS ||--o{ PEDIDOS : realiza
    CATEGORIAS ||--o{ PRODUTOS : classifica
    PEDIDOS ||--|{ ITENS_PEDIDO : contem
    PRODUTOS ||--o{ ITENS_PEDIDO : "aparece em"

    USUARIOS {
        int id PK
        varchar nome
        varchar email UK
        varchar senha_hash
        char cpf UK
        varchar tipo
        timestamp criado_em
    }
    CATEGORIAS {
        int id PK
        varchar nome UK
    }
    PRODUTOS {
        int id PK
        int categoria_id FK
        varchar nome
        text descricao
        numeric preco
        int estoque
        boolean ativo
    }
    PEDIDOS {
        int id PK
        int usuario_id FK
        varchar status
        numeric total
        timestamp criado_em
    }
    ITENS_PEDIDO {
        int pedido_id PK, FK
        int produto_id PK, FK
        int quantidade
        numeric preco_unitario
    }
```

## 6. Script inicial e regras de negócio

O arquivo [`database/init.sql`](database/init.sql) cria o banco `ecommerce_db`, a tabela principal `usuarios` e as demais entidades, com dados de teste.

Para executar:
```
psql -U postgres -f database/init.sql
```

**Regras de negócio garantidas pelo banco (bônus):**
- `produtos.preco >= 0` (preço não pode ser negativo).
- `produtos.estoque >= 0` (estoque não pode ficar negativo).
- `itens_pedido.quantidade > 0`.
- `pedidos.status` só aceita `PENDENTE`, `PAGO`, `ENVIADO` ou `CANCELADO`.
- `usuarios.email` e `usuarios.cpf` são únicos.

Um `INSERT` de produto com preço negativo falha com violação de `CHECK`.


## 7. Reflexão: por que escolher o SGBD pelos requisitos?

A escolha do SGBD deve partir dos requisitos de acesso aos dados, e não da preferência da equipe, porque cada tipo de banco foi desenhado para um padrão de uso. O relacional prioriza consistência, integridade e relacionamentos. Os bancos NoSQL priorizam flexibilidade de esquema, escala horizontal ou velocidade, conforme o tipo. Escolher por afinidade com a ferramenta ignora perguntas que decidem o projeto: o dado é financeiro? Os atributos variam muito? Qual é o volume de leitura e escrita? Qual consistência é aceitável?

Uma escolha errada no início sai cara, porque o banco está na base de todo o sistema. Pode gerar gargalos de desempenho, como JOINs pesados em dados que deveriam ser documentos, ou perda de consistência em dados que exigiam transações. Também dificulta a modelagem, forçando soluções improvisadas, e eleva os custos de infraestrutura. Trocar de SGBD depois exige migrar dados e reescrever consultas e código da aplicação, e quanto mais tarde, maior o custo. Por isso decidimos com base nos requisitos levantados neste documento.
