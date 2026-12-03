def create_order(order_id, product_id, qty):
    return {'id': order_id, 'productId': product_id, 'qty': qty, 'status': 'CREATED'}
