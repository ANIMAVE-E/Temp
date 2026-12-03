# Consumer Receives It Immediately

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/consumer-receives-it-immediately

**The Event That Arrives Before the Data**

### intro

A small layered user backend: repositories/ hold in-memory state, services/ implement the business logic. Registering a user writes a database record and publishes a 'user registered' event. A welcome email consumer is subscribed to that event and reacts to it the moment it fires by looking up the user's email.

### contract

- registerUser(userId, email) writes the user record and publishes the 'user registered' event.
- The event must only be published AFTER the database write has actually committed.
- The welcome email consumer, which reacts to the event immediately, must always be able to find the user's email.

### symptom

A new user signs up. The welcome email consumer receives the registration event right away, exactly as designed, and tries to look up the user's email to send the welcome message. The user record isn't there yet. No welcome email goes out.

### task

Fix the user service so the event is only published once the database write has actually committed, not before.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 8 files · tests: `test/userService.test.js` · locked files (do not edit): `test/userService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/UserRepository.js`, `src/repositories/EventBus.js`, `src/services/WelcomeEmailConsumer.js`, `src/services/UserService.js`, `test/userService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 7 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/UserRepository.java`, `src/repositories/EventBus.java`, `src/services/WelcomeEmailConsumer.java`, `src/services/UserService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 9 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/user_repository.py`, `src/repositories/event_bus.py`, `src/services/__init__.py`, `src/services/welcome_email_consumer.py`, `src/services/user_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/userRepository.cpp`, `src/services/userService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
