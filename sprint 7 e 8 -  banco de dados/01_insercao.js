// Parte 1 - Criação do banco, coleção e inserção de dados
use("ecommerce_db");

db.produtos.drop();

db.produtos.insertMany([
  {
    sku: "CAM-001",
    titulo: "Camiseta Algodão Premium",
    descricao: "Camiseta de algodão macio, ideal para o dia a dia e para o calor.",
    preco: 79.9,
    estoque: 120,
    tags: ["roupas", "algodão", "promoção"],
    fabricante: { nome: "TextilNorte", pais: "Brasil" },
    variacoes: [
      { tamanho: "P", cor: "Azul",  estoque: 10 },
      { tamanho: "M", cor: "Azul",  estoque: 25 },
      { tamanho: "M", cor: "Preto", estoque: 0 },
      { tamanho: "G", cor: "Preto", estoque: 15 }
    ]
  },
  {
    sku: "FON-002",
    titulo: "Fone de Ouvido Bluetooth",
    descricao: "Fone sem fio com cancelamento de ruído e bateria de longa duração.",
    preco: 299.0,
    estoque: 45,
    tags: ["eletrônicos", "áudio", "lançamento"],
    fabricante: { nome: "SoundTech", pais: "China" },
    variacoes: [
      { tamanho: "Único", cor: "Preto",  estoque: 30 },
      { tamanho: "Único", cor: "Branco", estoque: 15 }
    ]
  },
  {
    sku: "TEN-003",
    titulo: "Tênis de Corrida Leve",
    descricao: "Tênis esportivo leve com amortecimento para corrida e treino de vôlei.",
    preco: 459.9,
    estoque: 60,
    tags: ["esportes", "calçados", "promoção"],
    fabricante: { nome: "RunFast", pais: "Vietnã" },
    variacoes: [
      { tamanho: "40", cor: "Azul",  estoque: 8 },
      { tamanho: "42", cor: "Preto", estoque: 12 }
    ]
  },
  {
    sku: "NOT-004",
    titulo: "Notebook 15 polegadas",
    descricao: "Notebook para estudo e programação, 16GB de RAM e SSD de 512GB.",
    preco: 3499.0,
    estoque: 10,
    tags: ["eletrônicos", "informática"],
    fabricante: { nome: "CompuMax", pais: "Taiwan" },
    variacoes: [
      { tamanho: "15", cor: "Prata", estoque: 6 },
      { tamanho: "15", cor: "Cinza", estoque: 4 }
    ]
  }
]);

print("Total de produtos: " + db.produtos.countDocuments());
