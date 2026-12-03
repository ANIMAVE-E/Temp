import java.util.*;

class TaskRepository {
  Map<String, TaskModel> tasks = new HashMap<>();
  void save(TaskModel t) { tasks.put(t.id, t); }
  TaskModel findById(String id) { return tasks.get(id); }
  void delete(String id) { tasks.remove(id); }
}
