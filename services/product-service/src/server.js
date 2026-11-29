const express = require("express");

const app = express();

app.use(express.json());

// Temporary product data.
// Later, we will connect this service to PostgreSQL.
const products = [
  { id: 1, name: "Laptop", price: 55000, stock: 10 },
  { id: 2, name: "Mobile", price: 25000, stock: 20 },
  { id: 3, name: "Headphones", price: 3000, stock: 15 }
];

// Health check: is the application process running?
app.get("/health", (req, res) => {
  res.status(200).json({
    status: "UP",
    service: "product-service"
  });
});

// Readiness check: is the application ready to receive traffic?
app.get("/ready", (req, res) => {
  res.status(200).json({
    status: "READY",
    service: "product-service"
  });
});

// Return all products.
app.get("/api/products", (req, res) => {
  res.status(200).json({
    count: products.length,
    products
  });
});

// Return one product using its ID.
app.get("/api/products/:id", (req, res) => {
  const product = products.find(
    (item) => item.id === Number(req.params.id)
  );

  if (!product) {
    return res.status(404).json({
      error: "Product not found"
    });
  }

  res.status(200).json(product);
});

// Start the server when this file is executed directly.
if (require.main === module) {
  const PORT = process.env.PORT || 3000;

  app.listen(PORT, "0.0.0.0", () => {
    console.log(`Product service running on port ${PORT}`);
  });
}

// Export the app so Jest and Supertest can test it.
module.exports = app;
