import java.util.*;

class OrderRepository {
  static class Record {
    String sku; int remainingMisses;
    Record(String sku, int remainingMisses) { this.sku = sku; this.remainingMisses = remainingMisses; }
  }

  Map<String, Record> records = new HashMap<>();

  void createOrder(String orderId, String sku, int missesBeforeVisible) {
    records.put(orderId, new Record(sku, missesBeforeVisible));
  }

  String getSku(String orderId) {
    Record record = records.get(orderId);
    if (record == null) return null;
    if (record.remainingMisses > 0) {
      record.remainingMisses -= 1;
      return null;
    }
    return record.sku;
  }
}
