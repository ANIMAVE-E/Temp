class ProductService {
  constructor(productRepository) {
    this.productRepository = productRepository;
  }

  getPrice(productId) {
    const cached = this.productRepository.readFromCache(productId);
    if (cached !== null) return cached;
    const fromDb = this.productRepository.readFromDatabase(productId);
    this.productRepository.writeToCache(productId, fromDb);
    return fromDb;
  }

  // BUG: applyDiscount computes a discounted price and writes it straight
  // to the cache so the next read sees it immediately, but never persists
  // the discount to the database. The database silently keeps the old
  // price, and anyone reading it directly (or after a cache eviction)
  // gets a stale, undiscounted price.
  applyDiscount(productId, discountPercent) {
    const currentPrice = this.getPrice(productId);
    const discountedPrice = Math.round(currentPrice * (1 - discountPercent / 100));
    this.productRepository.writeToCache(productId, discountedPrice);
    return discountedPrice;
  }
}
module.exports = { ProductService };
