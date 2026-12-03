const { UserRepository } = require('./repositories/UserRepository');
const { EventBus } = require('./repositories/EventBus');
const { WelcomeEmailConsumer } = require('./services/WelcomeEmailConsumer');
const { UserService } = require('./services/UserService');

const userRepository = new UserRepository();
const eventBus = new EventBus();
const welcomeEmailConsumer = new WelcomeEmailConsumer(userRepository);
eventBus.subscribe((userId) => welcomeEmailConsumer.handleEvent(userId));
const userService = new UserService(userRepository, eventBus);
module.exports = { userRepository, eventBus, welcomeEmailConsumer, userService };
