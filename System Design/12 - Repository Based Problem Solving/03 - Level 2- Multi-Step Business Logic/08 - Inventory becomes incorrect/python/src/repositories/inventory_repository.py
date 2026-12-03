class InventoryRepository:
    def __init__(self):
        self.stock = {}

    def set_stock(self, product_id, qty):
        self.stock[product_id] = qty

    def get_stock(self, product_id):
        return self.stock.get(product_id, 0)

    def reduce_stock(self, product_id, qty):
        self.stock[product_id] = self.stock.get(product_id, 0) - qty

    def restore_stock(self, product_id, qty):
        self.stock[product_id] = self.stock.get(product_id, 0) + qty
