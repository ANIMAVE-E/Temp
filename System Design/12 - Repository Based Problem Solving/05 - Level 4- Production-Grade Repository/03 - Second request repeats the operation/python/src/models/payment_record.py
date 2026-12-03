def create_payment_record(order_id, amount, idempotency_key):
    return {'orderId': order_id, 'amount': amount, 'idempotencyKey': idempotency_key}
