class OrderRepository:
    def __init__(self):
        self.statuses = {}

    def set_order_status(self, order_id, status):
        self.statuses[order_id] = status

    def get_order_status(self, order_id):
        return self.statuses.get(order_id)
