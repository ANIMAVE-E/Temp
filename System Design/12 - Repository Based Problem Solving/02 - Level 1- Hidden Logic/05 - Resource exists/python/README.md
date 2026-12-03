# Document Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

update_document() must reject a request from a user who doesn't own the document. Fix
services/document_service.py so a non-owner's update attempt is rejected with FORBIDDEN instead of
succeeding.
