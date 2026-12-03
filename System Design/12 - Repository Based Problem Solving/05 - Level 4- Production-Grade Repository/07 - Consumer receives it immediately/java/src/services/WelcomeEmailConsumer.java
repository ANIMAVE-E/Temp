import java.util.*;

class WelcomeEmailConsumer {
  UserRepository userRepository;
  Map<String, String> results = new HashMap<>();

  WelcomeEmailConsumer(UserRepository userRepository) { this.userRepository = userRepository; }

  void handleEvent(String userId) {
    String email = userRepository.getEmail(userId);
    results.put(userId, email);
  }

  String getResult(String userId) { return results.get(userId); }
}
