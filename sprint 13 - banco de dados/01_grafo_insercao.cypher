// Parte 1 - Modelo de grafo: nós e relacionamentos
// Nós: Usuario, Produto, Categoria
// Relacionamentos: AMIGO_DE, COMPROU, PERTENCE_A

// Limpa o banco para permitir reexecução
MATCH (n) DETACH DELETE n;

// Restrições de unicidade (também criam índices por id)
CREATE CONSTRAINT usuario_id IF NOT EXISTS FOR (u:Usuario) REQUIRE u.id IS UNIQUE;
CREATE CONSTRAINT produto_id IF NOT EXISTS FOR (p:Produto) REQUIRE p.id IS UNIQUE;
CREATE CONSTRAINT categoria_nome IF NOT EXISTS FOR (c:Categoria) REQUIRE c.nome IS UNIQUE;

CREATE
  // Usuários
  (ana:Usuario    {id: 1, nome: "Ana",    cidade: "São Luís"}),
  (bruno:Usuario  {id: 2, nome: "Bruno",  cidade: "São Luís"}),
  (carla:Usuario  {id: 3, nome: "Carla",  cidade: "Imperatriz"}),
  (diego:Usuario  {id: 4, nome: "Diego",  cidade: "São Luís"}),
  (elisa:Usuario  {id: 5, nome: "Elisa",  cidade: "Caxias"}),
  (felipe:Usuario {id: 6, nome: "Felipe", cidade: "São Luís"}),

  // Categorias
  (eletronicos:Categoria {nome: "Eletrônicos"}),
  (esportes:Categoria    {nome: "Esportes"}),

  // Produtos
  (fone:Produto     {id: 101, nome: "Fone Bluetooth",   preco: 299.00}),
  (notebook:Produto {id: 102, nome: "Notebook 15",      preco: 3499.00}),
  (tenis:Produto    {id: 103, nome: "Tênis de Corrida", preco: 459.90}),
  (mouse:Produto    {id: 104, nome: "Mouse Gamer",      preco: 129.90}),
  (mochila:Produto  {id: 105, nome: "Mochila Esportiva", preco: 189.90}),

  // Produto -> Categoria
  (fone)-[:PERTENCE_A]->(eletronicos),
  (notebook)-[:PERTENCE_A]->(eletronicos),
  (mouse)-[:PERTENCE_A]->(eletronicos),
  (tenis)-[:PERTENCE_A]->(esportes),
  (mochila)-[:PERTENCE_A]->(esportes),

  // Amizades (gravadas em uma direção; consultadas sem direção)
  (ana)-[:AMIGO_DE {desde: 2022}]->(bruno),
  (ana)-[:AMIGO_DE {desde: 2023}]->(carla),
  (bruno)-[:AMIGO_DE {desde: 2021}]->(diego),
  (carla)-[:AMIGO_DE {desde: 2020}]->(elisa),
  (diego)-[:AMIGO_DE {desde: 2024}]->(felipe),

  // Compras
  (ana)-[:COMPROU {data: date("2026-11-01"), quantidade: 1}]->(tenis),
  (bruno)-[:COMPROU {data: date("2026-11-05"), quantidade: 1}]->(tenis),
  (bruno)-[:COMPROU {data: date("2026-11-20"), quantidade: 1}]->(mochila),
  (carla)-[:COMPROU {data: date("2026-11-10"), quantidade: 1}]->(notebook),
  (diego)-[:COMPROU {data: date("2026-11-12"), quantidade: 1}]->(fone),
  (diego)-[:COMPROU {data: date("2026-11-15"), quantidade: 1}]->(tenis),
  (diego)-[:COMPROU {data: date("2026-11-18"), quantidade: 1}]->(mouse),
  (elisa)-[:COMPROU {data: date("2026-11-22"), quantidade: 2}]->(fone),
  (felipe)-[:COMPROU {data: date("2026-11-25"), quantidade: 1}]->(fone);

// Conferência
MATCH (n) RETURN labels(n)[0] AS tipo, count(*) AS total ORDER BY tipo;
