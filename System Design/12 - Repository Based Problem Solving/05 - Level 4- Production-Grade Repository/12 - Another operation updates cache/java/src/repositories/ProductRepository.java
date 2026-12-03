import java.util.*;

class ProductRepository {
  Map<String, Integer> database = new HashMap<>();
  Map<String, Integer> cache = new HashMap<>();

  void writeToDatabase(String productId, int price) { database.put(productId, price); }
  Integer readFromDatabase(String productId) { return database.get(productId); }

  void writeToCache(String productId, int price) { cache.put(productId, price); }
  Integer readFromCache(String productId) { return cache.get(productId); }
  void evictFromCache(String productId) { cache.remove(productId); }
}
