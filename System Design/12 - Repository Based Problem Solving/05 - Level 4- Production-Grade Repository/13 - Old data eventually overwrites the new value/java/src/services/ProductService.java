class ProductService {
  static class ReadToken {
    String productId; boolean hit; Integer value;
    ReadToken(String productId, boolean hit, Integer value) { this.productId = productId; this.hit = hit; this.value = value; }
  }

  ProductRepository productRepository;
  ProductService(ProductRepository productRepository) { this.productRepository = productRepository; }

  String updatePrice(String productId, int newPrice) {
    productRepository.writeToDatabase(productId, newPrice);
    productRepository.writeToCache(productId, newPrice);
    return "UPDATED";
  }

  Integer getPrice(String productId) {
    if (productRepository.isCached(productId)) {
      return productRepository.readFromCache(productId);
    }
    Integer fromDb = productRepository.readFromDatabase(productId);
    productRepository.writeToCache(productId, fromDb);
    return fromDb;
  }

  // A slow reader: the database fetch happens now, but writing the
  // fetched value into the cache is deferred until commitRead() is
  // called, simulating a read whose cache-populate step lands after
  // some delay (e.g. a slow network hop back from a replica).
  ReadToken startRead(String productId) {
    if (productRepository.isCached(productId)) {
      return new ReadToken(productId, true, productRepository.readFromCache(productId));
    }
    Integer fromDb = productRepository.readFromDatabase(productId);
    return new ReadToken(productId, false, fromDb);
  }

  // BUG: commitRead() blindly writes the value it fetched earlier into
  // the cache, even if a concurrent update has since written a fresher
  // value there. A slow reader that finishes after a fast writer silently
  // stomps the fresh value with the stale one it read earlier.
  Integer commitRead(ReadToken token) {
    if (!token.hit) {
      productRepository.writeToCache(token.productId, token.value);
    }
    return token.value;
  }
}
