class IdempotencyKeyStore {
  constructor() { this.keys = {}; }

  // Simulates an async lookup (e.g. a DB read) for whether this key exists.
  async has(key) {
    return new Promise((resolve) => setTimeout(() => resolve(key in this.keys), 10));
  }
  get(key) { return this.keys[key]; }
  set(key, value) { this.keys[key] = value; }
}
module.exports = { IdempotencyKeyStore };
