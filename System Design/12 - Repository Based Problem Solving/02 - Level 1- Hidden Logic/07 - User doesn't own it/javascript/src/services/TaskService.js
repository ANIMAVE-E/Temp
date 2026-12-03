// A task belongs to a project, and a project has an owner. Deleting a
// task is a project-management action, only the PROJECT's owner should
// be able to do it, regardless of who originally created the task.
// BUG: checks whether the requesting user created the TASK itself,
// instead of checking whether they own the PROJECT the task belongs to,
// authorizing against the wrong resource in the hierarchy entirely.
class TaskService {
  constructor(taskRepository, projectRepository) {
    this.taskRepository = taskRepository;
    this.projectRepository = projectRepository;
  }

  deleteTask(taskId, requestingUserId) {
    const task = this.taskRepository.findById(taskId);
    if (!task) return 'NOT_FOUND';
    if (task.createdByUserId !== requestingUserId) return 'FORBIDDEN';
    this.taskRepository.delete(taskId);
    return 'DELETED';
  }
}
module.exports = { TaskService };
