import java.util.*;

class DocumentRepository {
  Map<String, DocumentModel> documents = new HashMap<>();

  void save(DocumentModel doc) { documents.put(doc.id, doc); }
  DocumentModel findById(String id) { return documents.get(id); }
}
