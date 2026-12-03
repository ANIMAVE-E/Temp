const { ProjectRepository } = require('./repositories/ProjectRepository');
const { TaskRepository } = require('./repositories/TaskRepository');
const { TaskService } = require('./services/TaskService');

const projectRepository = new ProjectRepository();
const taskRepository = new TaskRepository();
const taskService = new TaskService(taskRepository, projectRepository);
module.exports = { projectRepository, taskRepository, taskService };
