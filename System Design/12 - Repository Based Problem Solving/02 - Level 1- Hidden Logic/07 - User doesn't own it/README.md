# User Doesn't Own It

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/user-doesnt-own-it

**The Resource That Belongs to Someone Else**

### intro

A small layered task-management backend: models/ define plain data shapes, repositories/ hold in-memory state, services/ implement the business logic. A task belongs to a project, and a project has an owner.

### contract

- deleteTask(taskId, requestingUserId) deletes a task.
- Authorization for deleting a task is a project-management action, it must check whether the requesting user owns the PROJECT the task belongs to.
- Who originally created the task is irrelevant to whether they can delete it, tasks are routinely created by one team member and deleted by whoever owns the project.
- It must return NOT_FOUND if the task doesn't exist, FORBIDDEN if the requester doesn't own the task's project, and DELETED otherwise.

### symptom

A project owner tries to delete a task someone else on their own team created, and gets rejected. Meanwhile, the person who created that task, who does NOT own the project, can delete it just fine.

### task

Fix the task service to authorize against the task's PROJECT ownership, not against who created the task.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 8 files · tests: `test/taskService.test.js` · locked files (do not edit): `test/taskService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/models/Task.js`, `src/repositories/ProjectRepository.js`, `src/repositories/TaskRepository.js`, `src/services/TaskService.js`, `test/taskService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 8 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/models/TaskModel.java`, `src/models/ProjectModel.java`, `src/repositories/ProjectRepository.java`, `src/repositories/TaskRepository.java`, `src/services/TaskService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 10 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/models/__init__.py`, `src/models/task.py`, `src/repositories/__init__.py`, `src/repositories/project_repository.py`, `src/repositories/task_repository.py`, `src/services/__init__.py`, `src/services/task_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/projectTaskRepository.cpp`, `src/services/taskService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
