class TaskRepository {
  constructor() { this.tasks = {}; }
  save(task) { this.tasks[task.id] = task; }
  findById(id) { return this.tasks[id] || null; }
  delete(id) { delete this.tasks[id]; }
}
module.exports = { TaskRepository };
