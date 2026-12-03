class DocumentService:
    def __init__(self, document_repository):
        self.document_repository = document_repository

    def update_document(self, doc_id, requesting_user_id, new_content):
        doc = self.document_repository.find_by_id(doc_id)
        if not doc:
            return 'NOT_FOUND'
        doc['content'] = new_content
        self.document_repository.save(doc)
        return 'UPDATED'
