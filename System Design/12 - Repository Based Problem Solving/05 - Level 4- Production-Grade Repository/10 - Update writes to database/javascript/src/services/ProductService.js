// BUG: updatePrice() writes the new price to the database but never
// touches the cache. The database is correct, but any reader going
// through the cache keeps seeing the old price indefinitely.
class ProductService {
  constructor(productRepository) {
    this.productRepository = productRepository;
  }

  updatePrice(productId, newPrice) {
    this.productRepository.writeToDatabase(productId, newPrice);
    return 'UPDATED';
  }

  getPrice(productId) {
    const cached = this.productRepository.readFromCache(productId);
    if (cached !== null) return cached;
    const fromDb = this.productRepository.readFromDatabase(productId);
    this.productRepository.writeToCache(productId, fromDb);
    return fromDb;
  }
}
module.exports = { ProductService };
