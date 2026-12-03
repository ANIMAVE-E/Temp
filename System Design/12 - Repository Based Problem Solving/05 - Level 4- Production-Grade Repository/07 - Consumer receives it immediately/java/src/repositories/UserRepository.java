import java.util.*;

class UserRepository {
  Map<String, String> users = new HashMap<>();

  void startWrite(String userId) {
    // Represents the transaction beginning; nothing is visible yet.
  }

  void commitWrite(String userId, String email) {
    users.put(userId, email);
  }

  String getEmail(String userId) {
    return users.get(userId);
  }
}
