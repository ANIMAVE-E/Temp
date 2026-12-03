class IdempotencyKeyStore {
  constructor() { this.keys = {}; }
  has(key) { return key in this.keys; }
  get(key) { return this.keys[key]; }
  set(key, value) { this.keys[key] = value; }
}
module.exports = { IdempotencyKeyStore };
