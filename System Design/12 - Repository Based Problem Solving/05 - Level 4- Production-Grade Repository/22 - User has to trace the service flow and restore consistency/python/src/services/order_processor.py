class OrderProcessor:
    def __init__(self, payment_service, inventory_service, order_service, event_service):
        self.payment_service = payment_service
        self.inventory_service = inventory_service
        self.order_service = order_service
        self.event_service = event_service

    # Runs the full flow for one order: charge the card, reserve the
    # stock, finalize the order based on both results, then publish the
    # completion event for whatever the order's real final status is.
    def process_order(self, order_id, sku, qty, amount, card_is_valid):
        payment_status = self.payment_service.process_payment(order_id, amount, card_is_valid)
        inventory_status = self.inventory_service.reserve_stock(order_id, sku, qty)
        order_status = self.order_service.finalize_order(
            order_id,
            payment_status == 'SUCCESS',
            inventory_status == 'RESERVED',
        )
        event_type = self.event_service.notify_order_completion(order_id, order_status)
        return {
            'payment_status': payment_status,
            'inventory_status': inventory_status,
            'order_status': order_status,
            'event_type': event_type,
        }
