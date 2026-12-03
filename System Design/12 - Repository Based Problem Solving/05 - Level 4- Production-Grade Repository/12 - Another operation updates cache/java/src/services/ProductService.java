class ProductService {
  ProductRepository productRepository;
  ProductService(ProductRepository productRepository) { this.productRepository = productRepository; }

  Integer getPrice(String productId) {
    Integer cached = productRepository.readFromCache(productId);
    if (cached != null) return cached;
    Integer fromDb = productRepository.readFromDatabase(productId);
    productRepository.writeToCache(productId, fromDb);
    return fromDb;
  }

  // BUG: applyDiscount computes a discounted price and writes it straight
  // to the cache so the next read sees it immediately, but never persists
  // the discount to the database. The database silently keeps the old
  // price, and anyone reading it directly (or after a cache eviction)
  // gets a stale, undiscounted price.
  int applyDiscount(String productId, int discountPercent) {
    int currentPrice = getPrice(productId);
    int discountedPrice = Math.round(currentPrice * (1 - discountPercent / 100.0f));
    productRepository.writeToCache(productId, discountedPrice);
    return discountedPrice;
  }
}
