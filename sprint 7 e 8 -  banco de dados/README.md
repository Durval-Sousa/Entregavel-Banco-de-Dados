# Catálogo de E-commerce com MongoDB

Projeto de modelagem de um catálogo de e-commerce usando MongoDB, aplicando os conceitos de bancos NoSQL orientados a documentos: arrays, subdocumentos, índices e consultas.

## Estrutura do repositório

- `01_insercao.js`: cria o banco `ecommerce_db`, a coleção `produtos` e insere 4 documentos com `insertMany()`.
- `02_indices_consultas.js`: cria o índice simples, o índice de texto e executa as 3 consultas.
- `03_desafio_elemmatch_explain.js`: consulta com `$elemMatch` e `explain("executionStats")`.
- `prints/`: evidências da execução no MongoDB.

## Como executar

Com o `mongosh` instalado e o MongoDB em execução, rode na ordem:

```
mongosh --file 01_insercao.js
mongosh --file 02_indices_consultas.js
mongosh --file 03_desafio_elemmatch_explain.js
```

## Modelagem dos documentos

Cada documento da coleção `produtos` contém:

- Campos simples: `sku`, `titulo`, `descricao`, `preco`, `estoque`.
- Array: `tags` (ex.: `["roupas", "algodão", "promoção"]`).
- Subdocumento: `fabricante` (`nome` e `pais`).
- Array de subdocumentos: `variacoes` (`tamanho`, `cor` e `estoque`).

As variações ficam embutidas porque são poucas e sempre lidas junto com o produto. Assim o array não cresce sem limite e não se aproxima do limite de 16 MB por documento.

## Parte 1 – Inserção de dados

Criação do banco `ecommerce_db` e da coleção `produtos`, com a inserção de 4 documentos por meio de `insertMany()`. Todos têm array e subdocumento.

## Parte 2 – Índices e consultas

**Índices**

- Índice simples em campo de alta consulta: `db.produtos.createIndex({ preco: 1 })`.
- Índice de texto, em português: `db.produtos.createIndex({ titulo: "text", descricao: "text" })`. O MongoDB permite só um índice de texto por coleção, por isso título e descrição ficam juntos.

**Consultas**

1. Operadores de comparação: `{ preco: { $gt: 100, $lt: 500 } }`.
2. Valor dentro de array: `{ tags: "promoção" }`.
3. Busca textual com o índice de texto: `{ $text: { $search: "corrida" } }`.

## Parte 3 – Desafio e bônus

- **`$elemMatch`:** busca produtos que tenham, no mesmo elemento do array `variacoes`, tamanho "M" e cor "Azul": `{ variacoes: { $elemMatch: { tamanho: "M", cor: "Azul", estoque: { $gt: 0 } } } }`. O `$elemMatch` garante que as duas condições valem para a mesma variação, e não para variações diferentes.
- **`explain("executionStats")`:** aplicado à consulta de preço. O plano vencedor usa `IXSCAN` no índice `preco_1`, com `totalKeysExamined: 2`. Isso comprova que o índice foi usado em vez de uma varredura completa da coleção (`COLLSCAN`).

## Parte 4 – Reflexão: Embedding vs Referencing

**Diferença de arquitetura.** No *embedding* (incorporar), os dados relacionados ficam dentro do próprio documento, como subdocumentos ou arrays. Uma única leitura traz tudo, sem JOIN, e a escrita no documento é atômica. No *referencing* (referenciar), o documento guarda apenas o `_id` de um documento de outra coleção. Isso evita duplicação de dados, mas exige uma segunda consulta ou um `$lookup` para juntar as informações.

**Quando usar embedding.** É ideal para dados lidos juntos e que mudam pouco, em relações de um para poucos.

- E-commerce: o fabricante dentro do produto, as variações de tamanho e cor e o endereço de entrega salvo no pedido.
- Blog: o autor resumido (nome e e-mail) dentro do post e as tags.

**Quando usar referencing.** É ideal para dados que mudam com frequência, que são compartilhados em relações muitos-para-muitos ou que podem crescer sem limite.

- E-commerce: as avaliações de um produto popular, que podem chegar a milhares, e o cliente de um pedido, cujo cadastro pode mudar.
- Blog: os comentários de um post famoso, que poderiam ultrapassar os 16 MB por documento, e as categorias compartilhadas entre muitos posts.

**Trade-off.** O embedding oferece leitura mais rápida, mas duplica dados e dificulta atualizações. O referencing mantém cada dado em um só lugar, mas custa consultas extras na leitura.