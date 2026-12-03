from models import shipment_status


def create_order(order_id):
    return {'id': order_id, 'status': shipment_status.PENDING, 'shipmentCount': 0}
