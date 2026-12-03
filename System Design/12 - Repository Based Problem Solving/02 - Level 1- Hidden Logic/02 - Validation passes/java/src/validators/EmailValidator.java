import java.util.regex.*;

class EmailValidator {
  static boolean isValid(String email) {
    if (email == null) return false;
    return Pattern.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$", email);
  }
}
