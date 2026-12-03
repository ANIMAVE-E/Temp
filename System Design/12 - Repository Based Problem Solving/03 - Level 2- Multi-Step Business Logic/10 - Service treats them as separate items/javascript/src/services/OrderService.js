// BUG: doesn't merge line items for the same product at all, it just
// hands back the raw line items as if every line item were a wholly
// separate product, even when two of them share the same productId.
class OrderService {
  getOrderSummary(items) {
    return items.map((item) => ({ productId: item.productId, totalQuantity: item.quantity }));
  }
}
module.exports = { OrderService };
