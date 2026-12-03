class TaskService {
  TaskRepository taskRepository;
  ProjectRepository projectRepository;
  TaskService(TaskRepository taskRepository, ProjectRepository projectRepository) {
    this.taskRepository = taskRepository;
    this.projectRepository = projectRepository;
  }

  String deleteTask(String taskId, String requestingUserId) {
    TaskModel task = taskRepository.findById(taskId);
    if (task == null) return "NOT_FOUND";
    if (!task.createdByUserId.equals(requestingUserId)) return "FORBIDDEN";
    taskRepository.delete(taskId);
    return "DELETED";
  }
}
