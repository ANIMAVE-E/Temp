class WebhookService:
    def __init__(self, order_repository):
        self.order_repository = order_repository

    def handle_webhook(self, order_id, amount):
        if self.order_repository.get_status(order_id) == 'PAID':
            return 'ALREADY_PROCESSED'
        self.order_repository.add_revenue(order_id, amount)
        self.order_repository.set_status(order_id, 'PAID')
        return 'UPDATED'
