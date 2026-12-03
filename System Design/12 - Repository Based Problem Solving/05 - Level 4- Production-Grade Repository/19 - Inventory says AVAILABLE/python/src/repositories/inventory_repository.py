class InventoryRepository:
    def __init__(self):
        self.stock = {}

    def set_stock(self, sku, qty):
        self.stock[sku] = qty

    def get_stock(self, sku):
        return self.stock.get(sku, 0)

    def decrement_stock(self, sku, qty):
        current = self.get_stock(sku)
        if current < qty:
            return False
        self.stock[sku] = current - qty
        return True
