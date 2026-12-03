const { DomainException } = require('./DomainException');

class DuplicateEmailException extends DomainException {
  constructor(email) {
    super(`Email ${email} is already registered`);
    this.email = email;
  }
}
module.exports = { DuplicateEmailException };
