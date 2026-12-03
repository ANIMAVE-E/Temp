class OrderRepository:
    def __init__(self):
        self.orders = {}
        self.total_revenue = 0
        self.credited_order_ids = set()

    def create_order(self, order_id, status):
        self.orders[order_id] = status

    def get_status(self, order_id):
        return self.orders.get(order_id)

    def set_status(self, order_id, status):
        self.orders[order_id] = status

    def add_revenue(self, order_id, amount):
        self.total_revenue += amount
        self.credited_order_ids.add(order_id)

    def has_been_credited(self, order_id):
        return order_id in self.credited_order_ids

    def get_total_revenue(self):
        return self.total_revenue
