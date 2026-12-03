class DocumentRepository {
  constructor() { this.documents = {}; }
  save(doc) { this.documents[doc.id] = doc; }
  findById(id) { return this.documents[id] || null; }
}
module.exports = { DocumentRepository };
