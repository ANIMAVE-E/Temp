const { UserRepository } = require('./repositories/UserRepository');
const { RegistrationService } = require('./services/RegistrationService');

// Example wiring for how this service is actually invoked in production.
const userRepository = new UserRepository();
const registrationService = new RegistrationService(userRepository);
module.exports = { userRepository, registrationService };
