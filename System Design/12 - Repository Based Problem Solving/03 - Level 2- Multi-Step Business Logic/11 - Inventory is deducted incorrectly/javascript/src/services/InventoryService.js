// BUG: checks and deducts stock per LINE ITEM independently, instead of
// first merging quantities for the same product across all line items
// and checking the combined total against stock. Two separate line
// items for the same product can each individually pass a stock check
// even though their combined quantity oversells the product, and if a
// later line item fails, the earlier ones are left deducted instead of
// the whole order being rejected atomically.
class InventoryService {
  constructor(inventoryRepository) {
    this.inventoryRepository = inventoryRepository;
  }

  deductForOrder(items) {
    for (const item of items) {
      if (this.inventoryRepository.getStock(item.productId) < item.quantity) {
        return 'INSUFFICIENT_STOCK';
      }
      this.inventoryRepository.deduct(item.productId, item.quantity);
    }
    return 'DEDUCTED';
  }
}
module.exports = { InventoryService };
