from exceptions.not_found_exception import NotFoundException
from models import shipment_status


class ShippingService:
    def __init__(self, order_repository):
        self.order_repository = order_repository

    def mark_shipped(self, order_ids):
        shipped = []
        for order_id in order_ids:
            order = self.order_repository.find_by_id(order_id)
            if order is None:
                raise NotFoundException(f'Order {order_id} not found')
            order['shipmentCount'] += 1
            order['status'] = shipment_status.SHIPPED
            shipped.append(order_id)
        return shipped
