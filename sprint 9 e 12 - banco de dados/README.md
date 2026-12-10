# Grafo de Recomendações (Neo4j) e Cache de Carrinho (Redis)

Projeto com dois modelos: um grafo de recomendações em Neo4j (Cypher) e um cache de carrinho de compras em Redis.

## Estrutura do repositório

| Arquivo | Conteúdo |
|---|---|
| `01_grafo_insercao.cypher` | Nós, relacionamentos e dados de exemplo (Parte 1) |
| `02_grafo_consultas.cypher` | Recomendação de amigos de amigos que compraram o produto X (Parte 2) |
| `03_grafo_desafio.cypher` | Sugestão por compras em comum (Parte 3) |
| `04_cache_carrinho.redis` | Key design, `HSET`, `HGETALL`, `EXPIRE` (Partes 1 e 2) |
| `05_cache_invalidacao.redis` | Invalidação no checkout com `DEL` (Parte 3, bônus) |

## Como executar

**Neo4j** (com `cypher-shell`, ou no Neo4j Browser colando o conteúdo):
```
cypher-shell -u neo4j -p SUA_SENHA -f 01_grafo_insercao.cypher
cypher-shell -u neo4j -p SUA_SENHA -f 02_grafo_consultas.cypher
cypher-shell -u neo4j -p SUA_SENHA -f 03_grafo_desafio.cypher
```

**Redis** (as linhas iniciadas por `#` são comentários, então são filtradas antes de enviar ao `redis-cli`):
```
grep -v "^#" 04_cache_carrinho.redis | redis-cli
grep -v "^#" 05_cache_invalidacao.redis | redis-cli
```

## Parte 1 – Modelagem

### Grafo

**Nós**
- `Usuario` (`id`, `nome`, `cidade`)
- `Produto` (`id`, `nome`, `preco`)
- `Categoria` (`nome`)

**Relacionamentos**
- `(Usuario)-[:AMIGO_DE {desde}]->(Usuario)`
- `(Usuario)-[:COMPROU {data, quantidade}]->(Produto)`
- `(Produto)-[:PERTENCE_A]->(Categoria)`

A amizade é gravada em uma única direção e consultada sem direção (`-[:AMIGO_DE]-`), pois é mútua. A direção importa em `COMPROU`: o usuário compra o produto, nunca o contrário.

```
Ana ─AMIGO_DE─ Bruno ─AMIGO_DE─ Diego ─AMIGO_DE─ Felipe
 └──AMIGO_DE─ Carla ─AMIGO_DE─ Elisa
```

### Cache do carrinho (Key Design)

| Item | Padrão |
|---|---|
| Usuário logado | `cart:user:{id}` (ex.: `cart:user:1001`) |
| Visitante | `cart:session:{uuid}` (ex.: `cart:session:a1b2c3`) |
| Estrutura | Hash: campo `product:{id}`, valor = quantidade |
| TTL | 86400 s (24 h) |

Usei Hash, e não um JSON em String, porque um item pode ser alterado com `HSET` ou `HINCRBY` sem ler e reescrever o carrinho inteiro.

## Parte 2 – Consultas e operações

**Grafo:** amigos de amigos que compraram o produto X (Fone Bluetooth, id 101), para Ana. A consulta usa dois saltos de `AMIGO_DE` e depois `COMPROU`. Exclui a própria Ana e os amigos diretos com `WHERE fdf <> eu AND NOT (eu)-[:AMIGO_DE]-(fdf)`. Retorna Diego (via Bruno) e Elisa (via Carla). Felipe fica de fora porque está a 3 saltos.

**Cache:** adicionar item (`HSET`), somar quantidade (`HINCRBY`), ler o carrinho (`HGETALL`), definir expiração (`EXPIRE cart:user:1001 86400`) e consultar o tempo restante (`TTL`). No fim do script, um `EXPIRE` de 5 segundos simula o abandono do carrinho.

## Parte 3 – Desafio e bônus

**Grafo:** usuários que compraram o mesmo produto que Ana também compraram outros. A consulta sugere os produtos que Ana ainda não comprou, ordenados por quantidade de usuários em comum.

**Invalidação do cache:**
- **Checkout:** o pedido é gravado no banco principal e depois o carrinho é removido com `DEL cart:user:{id}`. Assim o usuário não vê itens já comprados.
- **Alteração do carrinho:** cada `HSET`, `HINCRBY` ou `HDEL` renova o TTL com `EXPIRE`.
- **Abandono:** sem atividade, o TTL apaga a chave sozinho.

## Parte 4 – Reflexão

**Por que grafo é mais eficiente que SQL para "amigos de amigos".** Em um banco relacional, cada salto na rede de amizades é um `JOIN` na tabela de relacionamentos. O custo cresce a cada nível, porque o banco precisa cruzar índices e combinar milhões de linhas. Em um grafo como o Neo4j, cada nó guarda ponteiros diretos para seus vizinhos (*index-free adjacency*). Navegar pelas conexões custa só o número de vizinhos visitados, e não o tamanho total da tabela. Por isso a consulta de amigos de amigos continua rápida mesmo com muitos usuários, e fica curta e legível: o padrão `(a)-[:AMIGO_DE]-(b)-[:AMIGO_DE]-(c)` descreve o caminho de forma direta.

**Por que Redis para o carrinho.** O carrinho é lido e alterado a cada clique, e muitos desses carrinhos nunca viram compra. O Redis guarda tudo em memória, com leituras e escritas em microssegundos, o que melhora a experiência do usuário. Isso também alivia o banco principal, que só recebe o pedido no checkout. O TTL apaga carrinhos abandonados sozinho, sem rotina de limpeza, e a estrutura Hash permite alterar um item sem reescrever o carrinho inteiro.
