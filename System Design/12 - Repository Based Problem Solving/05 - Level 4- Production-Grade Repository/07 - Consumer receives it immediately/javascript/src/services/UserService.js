// BUG: publishes the "user registered" event immediately, without
// waiting for the database write to actually commit first. The welcome
// email consumer reacts to the event right away, since it fires before
// the write has landed, the consumer can't find the user's email yet.
class UserService {
  constructor(userRepository, eventBus) {
    this.userRepository = userRepository;
    this.eventBus = eventBus;
  }

  async registerUser(userId, email) {
    const writePromise = this.userRepository.createUserRecord(userId, email);
    this.eventBus.publish(userId);
    await writePromise;
    return 'REGISTERED';
  }
}
module.exports = { UserService };
