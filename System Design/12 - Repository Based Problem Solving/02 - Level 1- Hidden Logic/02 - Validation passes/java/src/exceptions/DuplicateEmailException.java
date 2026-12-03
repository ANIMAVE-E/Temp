class DuplicateEmailException extends DomainException {
  public DuplicateEmailException(String email) {
    super("Email " + email + " is already registered");
  }
}
