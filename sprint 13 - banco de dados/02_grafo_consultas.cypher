// Parte 2 - Recomendação: "amigos de amigos que compraram o Produto X"
// Usuário alvo: Ana (id 1). Produto X: Fone Bluetooth (id 101).

// Amigos de amigos (2 saltos) que compraram o produto X,
// excluindo a própria Ana e quem já é amigo direto dela.
MATCH (eu:Usuario {id: 1})-[:AMIGO_DE]-(amigo:Usuario)-[:AMIGO_DE]-(fdf:Usuario)-[:COMPROU]->(x:Produto {id: 101})
WHERE fdf <> eu
  AND NOT (eu)-[:AMIGO_DE]-(fdf)
RETURN DISTINCT fdf.nome AS amigo_de_amigo,
       collect(DISTINCT amigo.nome) AS via_amigos,
       x.nome AS produto;

// Resultado esperado: Diego (via Bruno) e Elisa (via Carla).
// Felipe não aparece: está a 3 saltos de Ana.

// Variação: contar quantos amigos de amigos compraram o produto
MATCH (eu:Usuario {id: 1})-[:AMIGO_DE]-(:Usuario)-[:AMIGO_DE]-(fdf:Usuario)-[:COMPROU]->(x:Produto {id: 101})
WHERE fdf <> eu AND NOT (eu)-[:AMIGO_DE]-(fdf)
RETURN x.nome AS produto, count(DISTINCT fdf) AS total_amigos_de_amigos;
