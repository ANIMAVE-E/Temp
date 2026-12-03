// BUG: when the same product appears in more than one line item of the
// same order (a common client bug: adding an item to the cart twice
// instead of bumping its quantity), this ASSIGNS the merged quantity
// instead of ACCUMULATING it, so only the last line item for that
// product is counted and earlier ones are silently dropped.
class OrderService {
  getMergedQuantities(items) {
    const merged = {};
    for (const item of items) {
      merged[item.productId] = item.quantity;
    }
    return merged;
  }
}
module.exports = { OrderService };
