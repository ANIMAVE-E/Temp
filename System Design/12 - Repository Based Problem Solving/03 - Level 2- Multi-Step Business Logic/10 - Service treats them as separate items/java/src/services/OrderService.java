import java.util.*;

class OrderService {
  static class Item {
    String productId; int quantity;
    Item(String productId, int quantity) { this.productId = productId; this.quantity = quantity; }
  }
  static class Summary {
    String productId; int totalQuantity;
    Summary(String productId, int totalQuantity) { this.productId = productId; this.totalQuantity = totalQuantity; }
    public boolean equals(Object o) {
      if (!(o instanceof Summary)) return false;
      Summary s = (Summary) o;
      return productId.equals(s.productId) && totalQuantity == s.totalQuantity;
    }
  }

  List<Summary> getOrderSummary(List<Item> items) {
    List<Summary> result = new ArrayList<>();
    for (Item item : items) {
      result.add(new Summary(item.productId, item.quantity));
    }
    return result;
  }
}
