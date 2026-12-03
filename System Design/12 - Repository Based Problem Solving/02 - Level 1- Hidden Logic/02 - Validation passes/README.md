# Validation Passes

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/validation-passes

**The Duplicate That Looks Valid**

> Email format validation succeeds, that was never the check that was supposed to catch a duplicate signup.

### intro

RegistrationService.register(email, name) is a layered service: exceptions/ has a DomainException hierarchy, models/ define the User entity, repositories/ hold in-memory state, validators/ checks the shape of a request, services/ implement the business logic. No network calls, no database, fully deterministic.

### contract

- register(email, name) creates a new user and returns it, if and only if email is a validly formatted address.
- register(email, name) must reject the call if email is already registered to an existing user, even though that email is perfectly well-formed.
- Two different, well-formed emails must always both be able to register independently.

### symptom

Someone double-clicks the signup button, or a form auto-submits twice, and ends up with two separate accounts under the exact same email address. Every field they typed passed validation both times, the email was always well-formed, the request was never actually malformed.

### task

Fix register() in src/services/RegistrationService.js so a second registration with an email that already exists is rejected, without breaking registration for genuinely new emails.

### Test ids

`P1`, `F1`, `F2`

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 12 files · tests: `test/registrationService.test.js` · locked files (do not edit): `test/registrationService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/exceptions/DomainException.js`, `src/exceptions/DuplicateEmailException.js`, `src/exceptions/ValidationException.js`, `src/models/User.js`, `src/repositories/UserRepository.js`, `src/services/RegistrationService.js`, `src/utils/idGenerator.js`, `src/validators/EmailValidator.js`, `test/registrationService.test.js`, `README.md`, `package.json`
- **python**: [`python/`](python) · 15 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/exceptions/__init__.py`, `src/exceptions/domain_exception.py`, `src/exceptions/duplicate_email_exception.py`, `src/exceptions/validation_exception.py`, `src/models/__init__.py`, `src/models/user.py`, `src/repositories/__init__.py`, `src/repositories/user_repository.py`, `src/services/__init__.py`, `src/services/registration_service.py`, `src/validators/__init__.py`, `src/validators/email_validator.py`, `test/main.py`, `README.md`, `requirements.txt`
- **java**: [`java/`](java) · 10 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/exceptions/DomainException.java`, `src/exceptions/DuplicateEmailException.java`, `src/exceptions/ValidationException.java`, `src/models/User.java`, `src/repositories/UserRepository.java`, `src/services/RegistrationService.java`, `src/validators/EmailValidator.java`, `test/Main.java`, `README.md`, `pom.xml`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/userRepository.cpp`, `src/services/registrationService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
