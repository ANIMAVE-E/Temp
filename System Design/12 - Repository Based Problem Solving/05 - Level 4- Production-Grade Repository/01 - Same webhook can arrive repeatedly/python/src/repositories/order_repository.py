class OrderRepository:
    def __init__(self):
        self.orders = {}
        self.total_revenue = 0

    def create_order(self, order_id, status):
        self.orders[order_id] = status

    def get_status(self, order_id):
        return self.orders.get(order_id)

    def set_status(self, order_id, status):
        self.orders[order_id] = status

    def add_revenue(self, amount):
        self.total_revenue += amount

    def get_total_revenue(self):
        return self.total_revenue
