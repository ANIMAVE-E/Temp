const { DocumentRepository } = require('./repositories/DocumentRepository');
const { DocumentService } = require('./services/DocumentService');

const documentRepository = new DocumentRepository();
const documentService = new DocumentService(documentRepository);
module.exports = { documentRepository, documentService };
