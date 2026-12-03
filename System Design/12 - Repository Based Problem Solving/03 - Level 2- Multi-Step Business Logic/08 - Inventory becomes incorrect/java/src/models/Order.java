class Order {
  int id;
  String productId;
  int qty;
  String status;
  Order(int id, String productId, int qty) {
    this.id = id;
    this.productId = productId;
    this.qty = qty;
    this.status = "CREATED";
  }
}
