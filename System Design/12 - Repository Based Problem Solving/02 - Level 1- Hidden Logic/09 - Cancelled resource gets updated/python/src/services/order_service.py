class OrderService:
    def __init__(self, order_repository):
        self.order_repository = order_repository

    def update_order(self, order_id, new_amount):
        order = self.order_repository.find_by_id(order_id)
        if not order:
            return 'NOT_FOUND'
        order['amount'] = new_amount
        self.order_repository.save(order)
        return 'UPDATED'
