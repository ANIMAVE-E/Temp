import java.util.concurrent.*;

// BUG: checks the available stock, then decrements it, as two separate
// steps with a real round-trip to storage in between (the
// CyclicBarrier stands in for that round-trip delay, forcing every
// concurrent caller to finish its stock check before any of them
// proceeds to decrement). With FIVE simultaneous orders competing for
// only a couple of units, every single one of them can see the same
// not-yet-decremented stock and pass validation.
class OrderService {
  InventoryRepository inventoryRepository;
  CyclicBarrier barrier;

  OrderService(InventoryRepository inventoryRepository, CyclicBarrier barrier) {
    this.inventoryRepository = inventoryRepository;
    this.barrier = barrier;
  }

  String placeOrder(int quantity) {
    int stock = inventoryRepository.getStock();
    try {
      barrier.await();
    } catch (Exception e) {
      throw new RuntimeException(e);
    }
    if (stock < quantity) return "INSUFFICIENT_STOCK";
    inventoryRepository.decrementStock(quantity);
    return "RESERVED";
  }
}
