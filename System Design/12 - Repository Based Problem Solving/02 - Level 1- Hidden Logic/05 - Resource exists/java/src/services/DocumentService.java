class DocumentService {
  DocumentRepository documentRepository;
  DocumentService(DocumentRepository documentRepository) { this.documentRepository = documentRepository; }

  String updateDocument(String docId, String requestingUserId, String newContent) {
    DocumentModel doc = documentRepository.findById(docId);
    if (doc == null) return "NOT_FOUND";
    doc.content = newContent;
    documentRepository.save(doc);
    return "UPDATED";
  }
}
