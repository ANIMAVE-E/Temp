import java.util.*;

class IdempotencyKeyStore {
  Map<String, Object> keys = new HashMap<>();

  boolean has(String key) {
    return keys.containsKey(key);
  }

  Object get(String key) {
    return keys.get(key);
  }

  void set(String key, Object value) {
    keys.put(key, value);
  }
}
