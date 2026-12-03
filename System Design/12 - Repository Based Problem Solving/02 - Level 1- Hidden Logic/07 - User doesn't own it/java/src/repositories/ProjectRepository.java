import java.util.*;

class ProjectRepository {
  Map<String, ProjectModel> projects = new HashMap<>();
  void save(ProjectModel p) { projects.put(p.id, p); }
  ProjectModel findById(String id) { return projects.get(id); }
}
