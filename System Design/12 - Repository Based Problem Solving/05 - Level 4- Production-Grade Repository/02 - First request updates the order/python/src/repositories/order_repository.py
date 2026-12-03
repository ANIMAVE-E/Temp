class OrderRepository:
    def __init__(self):
        self.orders = {}

    def create_order(self, order_id, customer_name):
        self.orders[order_id] = {'status': 'PENDING', 'customerName': customer_name, 'amountPaid': 0}

    def get_order(self, order_id):
        return self.orders.get(order_id)

    def save_order(self, order_id, order):
        self.orders[order_id] = order
