# Request Is Otherwise Valid

*Level 1: Hidden Logic* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/request-is-otherwise-valid

**The Resource That Belongs to Someone Else**

### intro

A small layered comment service. models/ define plain data shapes, repositories/ hold in-memory state, services/ implement the business logic.

### contract

- deleteComment(commentId, requestingUserId) deletes a comment.
- isValidDeleteRequest checks that the request payload itself is well-formed (both fields present and non-empty), it says nothing about who is allowed to do this.
- It must return NOT_FOUND if the comment doesn't exist.
- It must return FORBIDDEN if the requesting user is not the comment's author, without deleting anything.
- It must return DELETED only when the comment exists AND the requesting user is its author.

### symptom

A well-formed delete request, valid comment ID, valid user ID, succeeds even when the requesting user did not write the comment being deleted.

### task

Fix the comment service so only a comment's actual author can delete it. Passing payload validation is not the same thing as being authorized.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 7 files · tests: `test/commentService.test.js` · locked files (do not edit): `test/commentService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/models/Comment.js`, `src/repositories/CommentRepository.js`, `src/services/CommentService.js`, `test/commentService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 6 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/models/CommentModel.java`, `src/repositories/CommentRepository.java`, `src/services/CommentService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 9 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/models/__init__.py`, `src/models/comment.py`, `src/repositories/__init__.py`, `src/repositories/comment_repository.py`, `src/services/__init__.py`, `src/services/comment_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/commentRepository.cpp`, `src/services/commentService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
