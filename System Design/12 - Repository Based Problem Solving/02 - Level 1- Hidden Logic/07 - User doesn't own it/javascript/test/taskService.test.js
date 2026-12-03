const { ProjectRepository } = require('./repositories/ProjectRepository');
const { TaskRepository } = require('./repositories/TaskRepository');
const { TaskService } = require('./services/TaskService');
const { createTask } = require('./models/Task');

function runCase(id, projects, tasks, taskId, requestingUserId, expected) {
  const projectRepo = new ProjectRepository();
  for (const p of projects) projectRepo.save(p);
  const taskRepo = new TaskRepository();
  for (const t of tasks) taskRepo.save(createTask(t.id, t.projectId, t.createdByUserId, t.title));
  const svc = new TaskService(taskRepo, projectRepo);
  const result = svc.deleteTask(taskId, requestingUserId);
  return result === expected;
}

const cases = [
  // p1: task created by u2, project owned by u1. u1 (project owner) deletes it -> must be allowed.
  { id: 'P1', projects: [{id:'proj1', ownerId:'u1'}], tasks: [{id:'t1', projectId:'proj1', createdByUserId:'u2', title:'x'}], taskId:'t1', requestingUserId:'u1', expected: 'DELETED' },
  // f1: task created by u2 (not project owner), u2 tries to delete it -> must be forbidden, u2 doesn't own the project.
  { id: 'F1', projects: [{id:'proj1', ownerId:'u1'}], tasks: [{id:'t1', projectId:'proj1', createdByUserId:'u2', title:'x'}], taskId:'t1', requestingUserId:'u2', expected: 'FORBIDDEN' },
  { id: 'F2', projects: [{id:'proj1', ownerId:'u1'}], tasks: [], taskId:'t1', requestingUserId:'u1', expected: 'NOT_FOUND' },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.projects, c.tasks, c.taskId, c.requestingUserId, c.expected);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
