// BUG: updatePrice() writes the new price to the database but never
// touches the cache. The database is correct, but any reader going
// through the cache keeps seeing the old price indefinitely.
class ProductService {
  ProductRepository productRepository;
  ProductService(ProductRepository productRepository) { this.productRepository = productRepository; }

  String updatePrice(String productId, int newPrice) {
    productRepository.writeToDatabase(productId, newPrice);
    return "UPDATED";
  }

  Integer getPrice(String productId) {
    Integer cached = productRepository.readFromCache(productId);
    if (cached != null) return cached;
    Integer fromDb = productRepository.readFromDatabase(productId);
    productRepository.writeToCache(productId, fromDb);
    return fromDb;
  }
}
