# Comment Service

A small layered backend: repositories/ hold in-memory state, services/ implement the business logic.

deleteComment() must reject a request from a user who isn't the comment's author. Fix deleteComment() in
services/commentService.cpp so a non-author's delete attempt is rejected with FORBIDDEN instead of
succeeding, request payload validity is not the same thing as authorization.
