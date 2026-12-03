# Document Service

A small layered backend: repositories/ hold in-memory state, services/ implement the business logic.

updateDocument() must reject a request from a user who doesn't own the document. Fix updateDocument() in
services/documentService.cpp so a non-owner's update attempt is rejected with FORBIDDEN instead of
succeeding.
