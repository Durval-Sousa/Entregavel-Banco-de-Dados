// Parte 3 - Desafio: "quem comprou o mesmo produto que você também comprou Y"
// Usuário alvo: Ana (id 1)

MATCH (eu:Usuario {id: 1})-[:COMPROU]->(:Produto)<-[:COMPROU]-(outro:Usuario)-[:COMPROU]->(rec:Produto)
WHERE outro <> eu
  AND NOT (eu)-[:COMPROU]->(rec)
RETURN rec.nome AS produto_sugerido,
       count(DISTINCT outro) AS usuarios_em_comum,
       collect(DISTINCT outro.nome) AS quem_comprou
ORDER BY usuarios_em_comum DESC, produto_sugerido;

// Resultado esperado: Ana comprou o Tênis. Bruno e Diego também compraram o Tênis.
// Eles compraram: Mochila (Bruno), Fone e Mouse (Diego). Ana ainda não tem nenhum desses.
