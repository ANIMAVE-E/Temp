// BUG: deleteProduct() removes the row from the database but never
// clears the cache entry. Anyone reading through the cache keeps
// seeing the deleted product's old price as if it still existed.
class ProductService {
  ProductRepository productRepository;
  ProductService(ProductRepository productRepository) { this.productRepository = productRepository; }

  String deleteProduct(String productId) {
    productRepository.deleteFromDatabase(productId);
    return "DELETED";
  }

  Integer getPrice(String productId) {
    if (productRepository.isCached(productId)) {
      return productRepository.readFromCache(productId);
    }
    Integer fromDb = productRepository.readFromDatabase(productId);
    if (fromDb != null) {
      productRepository.writeToCache(productId, fromDb);
    }
    return fromDb;
  }
}
