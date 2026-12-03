class OrderRepository:
    def __init__(self):
        self.records = {}

    def create_order(self, order_id, sku, misses_before_visible):
        self.records[order_id] = {'sku': sku, 'remainingMisses': misses_before_visible}

    def get_sku(self, order_id):
        record = self.records.get(order_id)
        if not record:
            return None
        if record['remainingMisses'] > 0:
            record['remainingMisses'] -= 1
            return None
        return record['sku']
