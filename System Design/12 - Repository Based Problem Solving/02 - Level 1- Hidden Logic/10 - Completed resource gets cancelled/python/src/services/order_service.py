class OrderService:
    def __init__(self, order_repository):
        self.order_repository = order_repository

    def cancel_order(self, order_id):
        order = self.order_repository.find_by_id(order_id)
        if not order:
            return 'NOT_FOUND'
        order['status'] = 'CANCELLED'
        self.order_repository.save(order)
        return 'CANCELLED'
