// Parte 2 - Índices e consultas
use("ecommerce_db");

db.produtos.createIndex({ preco: 1 });

db.produtos.createIndex(
  { titulo: "text", descricao: "text" },
  { default_language: "portuguese", name: "idx_texto_produtos" }
);

print("=== CONSULTA 1: preco > 100 e < 500 ===");
printjson(db.produtos.find({ preco: { $gt: 100, $lt: 500 } }, { _id: 0, titulo: 1, preco: 1 }).toArray());

print("=== CONSULTA 2: tags = promoção ===");
printjson(db.produtos.find({ tags: "promoção" }, { _id: 0, titulo: 1, tags: 1 }).toArray());

print("=== CONSULTA 3: busca textual 'corrida' ===");
printjson(db.produtos.find({ $text: { $search: "corrida" } }, { _id: 0, titulo: 1 }).toArray());
