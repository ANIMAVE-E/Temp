const { UserRepository } = require('./repositories/UserRepository');
const { EventBus } = require('./repositories/EventBus');
const { WelcomeEmailConsumer } = require('./services/WelcomeEmailConsumer');
const { UserService } = require('./services/UserService');

function setup() {
  const userRepository = new UserRepository();
  const eventBus = new EventBus();
  const welcomeEmailConsumer = new WelcomeEmailConsumer(userRepository);
  eventBus.subscribe((userId) => welcomeEmailConsumer.handleEvent(userId));
  const userService = new UserService(userRepository, eventBus);
  return { userRepository, welcomeEmailConsumer, userService };
}

async function caseP1() {
  const { userRepository, userService } = setup();
  await userService.registerUser('user1', 'alice@example.com');
  return userRepository.getEmail('user1') === 'alice@example.com';
}

async function caseF1() {
  const { welcomeEmailConsumer, userService } = setup();
  await userService.registerUser('user1', 'alice@example.com');
  return welcomeEmailConsumer.getResult('user1') === 'alice@example.com';
}

async function caseF2() {
  const { welcomeEmailConsumer, userService } = setup();
  await userService.registerUser('user2', 'bob@example.com');
  return welcomeEmailConsumer.getResult('user2') === 'bob@example.com';
}

async function main() {
  const cases = [
    { id: 'P1', run: caseP1 },
    { id: 'F1', run: caseF1 },
    { id: 'F2', run: caseF2 },
  ];
  let passed = 0;
  for (const c of cases) {
    const ok = await c.run();
    if (ok) passed++;
    console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
  }
  console.log(`RESULT ${passed}/${cases.length}`);
}
main();
