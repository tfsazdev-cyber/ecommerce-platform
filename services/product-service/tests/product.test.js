const request = require("supertest");
const app = require("../src/server");

describe("Product Service API", () => {

  test("Health endpoint should return UP", async () => {
    const response = await request(app).get("/health");

    expect(response.statusCode).toBe(200);
    expect(response.body.status).toBe("UP");
  });

  test("Readiness endpoint should return READY", async () => {
    const response = await request(app).get("/ready");

    expect(response.statusCode).toBe(200);
    expect(response.body.status).toBe("READY");
  });

  test("Should return all products", async () => {
    const response = await request(app).get("/api/products");

    expect(response.statusCode).toBe(200);
    expect(response.body.count).toBe(3);
  });

  test("Should return product by ID", async () => {
    const response = await request(app).get("/api/products/1");

    expect(response.statusCode).toBe(200);
    expect(response.body.name).toBe("Laptop");
  });

  test("Should return 404 for invalid product", async () => {
    const response = await request(app).get("/api/products/999");

    expect(response.statusCode).toBe(404);
    expect(response.body.error).toBe("Product not found");
  });

});
