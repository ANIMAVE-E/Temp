class ProjectRepository {
  constructor() { this.projects = {}; }
  save(project) { this.projects[project.id] = project; }
  findById(id) { return this.projects[id] || null; }
}
module.exports = { ProjectRepository };
