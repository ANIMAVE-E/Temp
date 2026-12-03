class WelcomeEmailConsumer {
  constructor(userRepository) {
    this.userRepository = userRepository;
    this.results = new Map();
  }

  // Reacts to a "user registered" event by immediately looking up the
  // user's email so it can send a welcome message.
  handleEvent(userId) {
    const email = this.userRepository.getEmail(userId);
    this.results.set(userId, email);
  }

  getResult(userId) {
    return this.results.has(userId) ? this.results.get(userId) : undefined;
  }
}
module.exports = { WelcomeEmailConsumer };
