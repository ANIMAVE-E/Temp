// BUG: only checks that the document exists, never checks that the
// requesting user actually owns it, so any authenticated user can update
// any other user's document.
class DocumentService {
  constructor(documentRepository) {
    this.documentRepository = documentRepository;
  }

  updateDocument(docId, requestingUserId, newContent) {
    const doc = this.documentRepository.findById(docId);
    if (!doc) return 'NOT_FOUND';
    doc.content = newContent;
    this.documentRepository.save(doc);
    return 'UPDATED';
  }
}
module.exports = { DocumentService };
