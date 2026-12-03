# Resource Exists

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/resource-exists

**The Resource That Belongs to Someone Else**

### intro

A small layered document service. models/ define plain data shapes, repositories/ hold in-memory state, services/ implement the business logic.

### contract

- updateDocument(docId, requestingUserId, newContent) updates a document's content.
- It must return NOT_FOUND if the document doesn't exist.
- It must return FORBIDDEN if the requesting user is not the document's owner, without changing anything.
- It must return UPDATED and apply the change only when the document exists AND the requesting user owns it.

### symptom

A test creates a document owned by one user, then has a DIFFERENT user attempt to update it. The update succeeds when it should be rejected.

### task

Fix the document service so only a document's actual owner can update it.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 7 files · tests: `test/documentService.test.js` · locked files (do not edit): `test/documentService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/models/Document.js`, `src/repositories/DocumentRepository.js`, `src/services/DocumentService.js`, `test/documentService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 6 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/models/DocumentModel.java`, `src/repositories/DocumentRepository.java`, `src/services/DocumentService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 9 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/models/__init__.py`, `src/models/document.py`, `src/repositories/__init__.py`, `src/repositories/document_repository.py`, `src/services/__init__.py`, `src/services/document_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/documentRepository.cpp`, `src/services/documentService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
