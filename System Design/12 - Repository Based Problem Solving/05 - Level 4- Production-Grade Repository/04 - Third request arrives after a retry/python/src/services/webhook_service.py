class WebhookService:
    def __init__(self, order_repository):
        self.order_repository = order_repository

    def handle_webhook(self, order_id, amount):
        self.order_repository.add_revenue(amount)
        self.order_repository.set_status(order_id, 'PAID')
        return 'UPDATED'
