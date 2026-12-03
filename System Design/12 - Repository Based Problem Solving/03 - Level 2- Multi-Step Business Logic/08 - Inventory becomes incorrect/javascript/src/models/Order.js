function createOrder(id, productId, qty) {
  return { id, productId, qty, status: 'CREATED' };
}
module.exports = { createOrder };
