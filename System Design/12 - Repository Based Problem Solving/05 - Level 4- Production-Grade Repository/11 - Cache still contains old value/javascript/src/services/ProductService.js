// BUG: deleteProduct() removes the row from the database but never
// clears the cache entry. Anyone reading through the cache keeps
// seeing the deleted product's old price as if it still existed.
class ProductService {
  constructor(productRepository) {
    this.productRepository = productRepository;
  }

  deleteProduct(productId) {
    this.productRepository.deleteFromDatabase(productId);
    return 'DELETED';
  }

  getPrice(productId) {
    if (this.productRepository.isCached(productId)) {
      return this.productRepository.readFromCache(productId);
    }
    const fromDb = this.productRepository.readFromDatabase(productId);
    if (fromDb !== null) {
      this.productRepository.writeToCache(productId, fromDb);
    }
    return fromDb;
  }
}
module.exports = { ProductService };
