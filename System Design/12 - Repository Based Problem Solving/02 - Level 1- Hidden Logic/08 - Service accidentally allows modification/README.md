# Service Accidentally Allows Modification

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/service-accidentally-allows-modification

**The Resource That Belongs to Someone Else**

### intro

A small layered settings backend: models/ define plain data shapes, repositories/ hold in-memory state, services/ implement the business logic.

### contract

- updateSetting(key, newValue, requestingUserRole) changes a system setting.
- Only a request with the ADMIN role may succeed, every other role must be rejected with FORBIDDEN.
- It must return NOT_FOUND if the setting key doesn't exist, and UPDATED only when the role is ADMIN and the key exists.

### symptom

An admin tries to change a setting and gets rejected. A viewer with no special privileges tries the exact same change and it goes through without any complaint.

### task

Fix the settings service's role check, it's currently rejecting the role that should be allowed and letting everything else through.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 7 files · tests: `test/settingsService.test.js` · locked files (do not edit): `test/settingsService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/models/Setting.js`, `src/repositories/SettingsRepository.js`, `src/services/SettingsService.js`, `test/settingsService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 6 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/models/SettingModel.java`, `src/repositories/SettingsRepository.java`, `src/services/SettingsService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 9 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/models/__init__.py`, `src/models/setting.py`, `src/repositories/__init__.py`, `src/repositories/settings_repository.py`, `src/services/__init__.py`, `src/services/settings_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/settingsRepository.cpp`, `src/services/settingsService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
