class InventoryRepository {
  int stock;
  InventoryRepository(int stock) { this.stock = stock; }
  synchronized int getStock() { return stock; }
  synchronized void decrementStock(int quantity) { stock -= quantity; }
}
