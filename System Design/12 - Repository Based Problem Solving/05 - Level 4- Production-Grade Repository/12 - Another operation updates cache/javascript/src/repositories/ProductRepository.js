class ProductRepository {
  constructor() { this.database = new Map(); this.cache = new Map(); }

  writeToDatabase(productId, price) { this.database.set(productId, price); }
  readFromDatabase(productId) { return this.database.has(productId) ? this.database.get(productId) : null; }

  writeToCache(productId, price) { this.cache.set(productId, price); }
  readFromCache(productId) { return this.cache.has(productId) ? this.cache.get(productId) : null; }
  evictFromCache(productId) { this.cache.delete(productId); }
}
module.exports = { ProductRepository };
