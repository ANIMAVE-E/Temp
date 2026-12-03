# Task Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

deleteTask() must check whether the requesting user owns the PROJECT the task belongs to, not whether they
created the task itself. Fix src/services/TaskService.js.
