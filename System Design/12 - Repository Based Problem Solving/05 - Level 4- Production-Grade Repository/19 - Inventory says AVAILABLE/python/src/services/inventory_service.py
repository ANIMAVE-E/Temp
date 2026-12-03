class InventoryService:
    def __init__(self, inventory_repository):
        self.inventory_repository = inventory_repository

    # BUG: reserve_stock() checks whether there's enough stock and reports
    # RESERVED, but never actually decrements the stock count. The
    # repository still shows the full quantity as available afterward, so
    # the same units can be "reserved" again and again for different
    # orders even though they were never actually set aside.
    def reserve_stock(self, order_id, sku, qty):
        available = self.inventory_repository.get_stock(sku) >= qty
        return 'RESERVED' if available else 'INSUFFICIENT_STOCK'
