class Order {
  public String id;
  public ShipmentStatus status;
  public int shipmentCount;

  public Order(String id) {
    this.id = id;
    this.status = ShipmentStatus.PENDING;
    this.shipmentCount = 0;
  }
}
