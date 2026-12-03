class ProductRepository {
  constructor() { this.database = new Map(); this.cache = new Map(); }

  writeToDatabase(productId, price) { this.database.set(productId, price); }
  readFromDatabase(productId) { return this.database.get(productId); }

  writeToCache(productId, price) { this.cache.set(productId, price); }
  readFromCache(productId) { return this.cache.has(productId) ? this.cache.get(productId) : null; }
}
module.exports = { ProductRepository };
