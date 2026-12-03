import java.util.*;

class CommentRepository {
  Map<String, CommentModel> comments = new HashMap<>();

  void save(CommentModel c) { comments.put(c.id, c); }
  CommentModel findById(String id) { return comments.get(id); }
  void delete(String id) { comments.remove(id); }
}
