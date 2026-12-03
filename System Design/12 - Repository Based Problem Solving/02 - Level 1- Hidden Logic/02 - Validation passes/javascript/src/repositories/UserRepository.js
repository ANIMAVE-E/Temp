class UserRepository {
  constructor() {
    this.users = [];
  }
  save(user) {
    this.users.push(user);
  }
  findByEmail(email) {
    return this.users.find(u => u.email === email) || null;
  }
}
module.exports = { UserRepository };
