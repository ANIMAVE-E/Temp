class OrderService:
    def __init__(self, order_repository):
        self.order_repository = order_repository

    # BUG: finalize_order() requires a third "risk engine approval" signal
    # that was stubbed in during development and never actually wired up
    # to a real check. It's permanently false, so no order can ever be
    # confirmed, even when the payment succeeded and the inventory was
    # reserved. Every order that reaches this point ends up CANCELLED.
    def finalize_order(self, order_id, payment_success, inventory_reserved):
        approved_by_risk_engine = False
        status = 'CONFIRMED' if (payment_success and inventory_reserved and approved_by_risk_engine) else 'CANCELLED'
        self.order_repository.set_order_status(order_id, status)
        return status
