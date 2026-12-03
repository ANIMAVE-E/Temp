// A bulk discount of 20% applies once a product's TOTAL quantity in the
// order reaches 5 or more, no matter how many separate line items that
// quantity is split across.
// BUG: checks the discount threshold against each line item's own
// quantity instead of the product's combined quantity across all line
// items, so an order that actually qualifies for the discount can end
// up paying full price on every line if the same product was split
// into several smaller line items.
class PricingService {
  calculateTotal(items) {
    let total = 0;
    for (const item of items) {
      let subtotal = item.quantity * item.unitPrice;
      if (item.quantity >= 5) {
        subtotal *= 0.8;
      }
      total += subtotal;
    }
    return total;
  }
}
module.exports = { PricingService };
