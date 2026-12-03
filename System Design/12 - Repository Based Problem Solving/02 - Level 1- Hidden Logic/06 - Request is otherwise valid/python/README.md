# Comment Service

A small layered backend: models/ define plain data shapes, repositories/ hold in-memory state, services/
implement the business logic.

delete_comment() must reject a request from a user who isn't the comment's author. Fix
services/comment_service.py so a non-author's delete attempt is rejected with FORBIDDEN instead of
succeeding, request payload validity is not the same thing as authorization.
