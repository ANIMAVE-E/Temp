const { createUser } = require('../models/User');
const { validateEmail } = require('../validators/EmailValidator');
const { ValidationException } = require('../exceptions/ValidationException');
const { createIdGenerator } = require('../utils/idGenerator');

class RegistrationService {
  constructor(userRepository) {
    this.userRepository = userRepository;
    this.nextId = createIdGenerator();
  }

  register(email, name) {
    const validation = validateEmail(email);
    if (!validation.valid) {
      throw new ValidationException(validation.errors.join(', '));
    }
    const user = createUser(this.nextId(), email, name);
    this.userRepository.save(user);
    return user;
  }
}
module.exports = { RegistrationService };
