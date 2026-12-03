class InventoryRepository:
    def __init__(self, stock):
        self.stock = dict(stock)

    def get_stock(self, product_id):
        return self.stock.get(product_id, 0)

    def deduct(self, product_id, quantity):
        self.stock[product_id] -= quantity
