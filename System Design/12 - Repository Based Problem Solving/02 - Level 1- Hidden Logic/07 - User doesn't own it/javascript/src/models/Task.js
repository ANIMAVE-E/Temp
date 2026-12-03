function createTask(id, projectId, createdByUserId, title) {
  return { id, projectId, createdByUserId, title };
}
module.exports = { createTask };
