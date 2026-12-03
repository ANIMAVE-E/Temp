from models.order import create_order
from utils.id_generator import create_id_generator


class OrderService:
    def __init__(self, inventory_repository):
        self.inventory_repository = inventory_repository
        self.orders = {}
        self.next_id = create_id_generator()

    def create_order(self, product_id, qty):
        self.inventory_repository.reduce_stock(product_id, qty)
        order_id = self.next_id()
        self.orders[order_id] = create_order(order_id, product_id, qty)
        return order_id

    def cancel_order(self, order_id):
        order = self.orders.get(order_id)
        if not order or order['status'] == 'CANCELLED':
            return False
        order['status'] = 'CANCELLED'
        return True
