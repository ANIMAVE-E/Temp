class ProductService {
  constructor(productRepository) {
    this.productRepository = productRepository;
  }

  updatePrice(productId, newPrice) {
    this.productRepository.writeToDatabase(productId, newPrice);
    this.productRepository.writeToCache(productId, newPrice);
    return 'UPDATED';
  }

  getPrice(productId) {
    if (this.productRepository.isCached(productId)) {
      return this.productRepository.readFromCache(productId);
    }
    const fromDb = this.productRepository.readFromDatabase(productId);
    this.productRepository.writeToCache(productId, fromDb);
    return fromDb;
  }

  // A slow reader: the database fetch happens now, but writing the
  // fetched value into the cache is deferred until commitRead() is
  // called, simulating a read whose cache-populate step lands after
  // some delay (e.g. a slow network hop back from a replica).
  startRead(productId) {
    if (this.productRepository.isCached(productId)) {
      return { productId, hit: true, value: this.productRepository.readFromCache(productId) };
    }
    const fromDb = this.productRepository.readFromDatabase(productId);
    return { productId, hit: false, value: fromDb };
  }

  // BUG: commitRead() blindly writes the value it fetched earlier into
  // the cache, even if a concurrent update has since written a fresher
  // value there. A slow reader that finishes after a fast writer silently
  // stomps the fresh value with the stale one it read earlier.
  commitRead(token) {
    if (!token.hit) {
      this.productRepository.writeToCache(token.productId, token.value);
    }
    return token.value;
  }
}
module.exports = { ProductService };
