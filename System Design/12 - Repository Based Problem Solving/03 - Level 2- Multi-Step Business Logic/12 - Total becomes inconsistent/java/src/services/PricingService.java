import java.util.*;

class PricingService {
  static class Item {
    String productId; int quantity; double unitPrice;
    Item(String productId, int quantity, double unitPrice) {
      this.productId = productId; this.quantity = quantity; this.unitPrice = unitPrice;
    }
  }

  double calculateTotal(List<Item> items) {
    double total = 0;
    for (Item item : items) {
      double subtotal = item.quantity * item.unitPrice;
      if (item.quantity >= 5) {
        subtotal *= 0.8;
      }
      total += subtotal;
    }
    return total;
  }
}
