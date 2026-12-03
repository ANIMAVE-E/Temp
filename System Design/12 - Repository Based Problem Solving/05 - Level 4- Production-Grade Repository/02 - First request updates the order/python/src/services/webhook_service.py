class WebhookService:
    def __init__(self, order_repository):
        self.order_repository = order_repository

    def handle_webhook(self, order_id, amount):
        self.order_repository.save_order(order_id, {'status': 'PAID', 'amountPaid': amount})
        return 'UPDATED'
