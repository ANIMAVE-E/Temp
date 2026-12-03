class ConsumerService:
    def __init__(self, order_repository):
        self.order_repository = order_repository

    def handle_event(self, order_id):
        sku = self.order_repository.get_sku(order_id)
        return sku
