class DocumentRepository:
    def __init__(self):
        self.documents = {}

    def save(self, doc):
        self.documents[doc['id']] = doc

    def find_by_id(self, doc_id):
        return self.documents.get(doc_id)
