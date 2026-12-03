class UserRepository {
  constructor() { this.users = new Map(); }

  // Simulates a real database transaction commit: the write only
  // becomes visible on a later tick, not immediately.
  createUserRecord(userId, email) {
    return new Promise((resolve) => {
      setTimeout(() => {
        this.users.set(userId, email);
        resolve();
      }, 0);
    });
  }

  getEmail(userId) {
    return this.users.get(userId) || null;
  }
}
module.exports = { UserRepository };
