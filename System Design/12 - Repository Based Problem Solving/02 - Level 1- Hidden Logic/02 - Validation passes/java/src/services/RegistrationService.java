class RegistrationService {
  UserRepository userRepository;
  int nextId = 1;

  RegistrationService(UserRepository userRepository) {
    this.userRepository = userRepository;
  }

  User register(String email, String name) {
    if (!EmailValidator.isValid(email)) {
      throw new ValidationException("Invalid email format");
    }
    User user = new User(nextId++, email, name);
    userRepository.save(user);
    return user;
  }
}
