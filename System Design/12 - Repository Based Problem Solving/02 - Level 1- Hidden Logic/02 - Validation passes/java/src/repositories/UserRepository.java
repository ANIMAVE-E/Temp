import java.util.*;

class UserRepository {
  List<User> users = new ArrayList<>();

  void save(User user) {
    users.add(user);
  }

  User findByEmail(String email) {
    for (User u : users) {
      if (u.email.equals(email)) return u;
    }
    return null;
  }
}
