class InventoryService:
    def __init__(self, inventory_repository):
        self.inventory_repository = inventory_repository

    def deduct_for_order(self, items):
        for item in items:
            if self.inventory_repository.get_stock(item['productId']) < item['quantity']:
                return 'INSUFFICIENT_STOCK'
            self.inventory_repository.deduct(item['productId'], item['quantity'])
        return 'DEDUCTED'
