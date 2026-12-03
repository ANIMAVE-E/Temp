// BUG: publishes the "user registered" event immediately after issuing
// the write, without waiting for the database transaction to actually
// commit first.
class UserService {
  UserRepository userRepository;
  EventBus eventBus;

  UserService(UserRepository userRepository, EventBus eventBus) {
    this.userRepository = userRepository;
    this.eventBus = eventBus;
  }

  String registerUser(String userId, String email) {
    userRepository.startWrite(userId);
    eventBus.publish(userId);
    userRepository.commitWrite(userId, email);
    return "REGISTERED";
  }
}
