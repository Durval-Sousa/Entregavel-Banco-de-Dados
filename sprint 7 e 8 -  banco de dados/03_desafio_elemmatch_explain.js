// Parte 3 - Desafio: $elemMatch e bônus explain
use("ecommerce_db");

print("=== DESAFIO: $elemMatch (tamanho M, cor Azul) ===");
printjson(
  db.produtos.find(
    { variacoes: { $elemMatch: { tamanho: "M", cor: "Azul", estoque: { $gt: 0 } } } },
    { _id: 0, titulo: 1, variacoes: 1 }
  ).toArray()
);

const e = db.produtos.find({ preco: { $gt: 100, $lt: 500 } }).explain("executionStats");
print("=== BÔNUS: EXPLAIN ===");
printjson({
  stage: e.queryPlanner.winningPlan.inputStage.stage,
  indice: e.queryPlanner.winningPlan.inputStage.indexName,
  totalKeysExamined: e.executionStats.totalKeysExamined,
  totalDocsExamined: e.executionStats.totalDocsExamined,
  nReturned: e.executionStats.nReturned
});
