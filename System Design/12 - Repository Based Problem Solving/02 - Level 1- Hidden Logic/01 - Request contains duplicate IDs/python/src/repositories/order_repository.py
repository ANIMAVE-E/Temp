class OrderRepository:
    def __init__(self):
        self.orders = {}

    def add_order(self, order):
        self.orders[order['id']] = order

    def find_by_id(self, order_id):
        return self.orders.get(order_id)
