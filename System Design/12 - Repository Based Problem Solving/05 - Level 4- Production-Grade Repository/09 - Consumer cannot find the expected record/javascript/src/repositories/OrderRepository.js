class OrderRepository {
  constructor() { this.records = new Map(); }

  // Simulates eventual consistency: a record can take a few read
  // attempts before it actually becomes visible, even though the write
  // already happened.
  createOrder(orderId, sku, missesBeforeVisible) {
    this.records.set(orderId, { sku, remainingMisses: missesBeforeVisible });
  }

  getSku(orderId) {
    const record = this.records.get(orderId);
    if (!record) return null;
    if (record.remainingMisses > 0) {
      record.remainingMisses -= 1;
      return null;
    }
    return record.sku;
  }
}
module.exports = { OrderRepository };
