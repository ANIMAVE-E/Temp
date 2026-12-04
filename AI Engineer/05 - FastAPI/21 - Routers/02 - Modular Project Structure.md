# Modular Project Structure

*AI Engineer › FastAPI › Routers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/modular-project-structure

The previous topic split routes across files. This topic goes further and gives a whole FastAPI application a conventional folder structure that can keep growing.

A consistent structure that separates routers models dependencies and business logic makes a codebase easy for any developer to navigate and not only the person who wrote it.

![An app package with routers models and dependencies each concern in its own place](../images/modular-project-structure/1786058476313-482806865.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine a new engineer joining a small edtech team in Hyderabad. Pydantic models sit in one router file. Database helpers sit in another. Token checks are copied into three places. Their first week goes in simply finding where things live. After the team agrees on one layout with routers models dependencies and services each in a named folder the next hire can trace any endpoint from main.py to its logic on day one.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without an agreed project structure every developer organises code a little differently. Over time the same kind of code ends up in different places. Imports start pointing in every direction and circular imports appear. Onboarding slows down and changes become risky.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A conventional modular structure gives each kind of code one obvious home. Routers handle HTTP. Models describe data shapes. Dependencies hold shared checks. Services hold business logic. Anyone can predict where a piece of code lives before opening a file.

---

## 2. Core Concepts

### 2.1 A routers folder

Each domain router from the previous topic lives in its own file inside a routers folder. users.py holds user endpoints and orders.py holds order endpoints.

### 2.2 A models folder

Pydantic models and later database models live in a models folder. Several routers can import the same UserOut model so the response shape is defined once.

### 2.3 A dependencies module

Shared dependencies from the Dependency Injection module such as a token check live in dependencies.py. Any router can import them without copying the code.

### 2.4 A clear main entry point

main.py stays small. It creates the app includes every router and perhaps adds middleware. It should contain no endpoint logic of its own.

| Folder or file | Contains | Imports from |
|---|---|---|
| routers/ | One file per domain defining endpoints | models dependencies services |
| models/ | Pydantic and later database models | Nothing inside app except other models |
| dependencies.py | Shared reusable dependency functions | models if needed |
| services/ | Business logic as plain Python functions | models |
| main.py | App creation and include_router calls | routers |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow adopting a modular structure**
> 
> - Create an app package with an __init__.py file and folders for routers models and services.
> - Move existing endpoint code into the matching router file.
> - Move Pydantic models and shared dependencies into their own modules.
> - Use absolute imports such as from app.models.user import UserOut everywhere.
> - Keep main.py small and run the app from the project root with uvicorn app.main:app.

![Routers models and dependencies each in their own place a clear separation](../images/modular-project-structure/1786058478354-170774113.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A small application can start as one or two files. Move to this modular structure once real size or a growing team justifies it. You do not need every folder on day one.

![A small application with few files growing large needing a modular structure at that point](../images/modular-project-structure/1786058480040-757846424.png)

---

## 5. Examples

### 5.1 A simple example

A minimal layout with a routers folder and one shared models.py file. main.py only imports the routers and includes them. Each folder has an __init__.py file so Python treats it as a regular package.

```bash
myapi/
  app/
    __init__.py
    main.py
    models.py
    routers/
      __init__.py
      users.py
      orders.py
```

```python
# app/main.py
from fastapi import FastAPI

from app.routers import orders, users

app = FastAPI()
app.include_router(users.router)
app.include_router(orders.router)

# run from the myapi folder
# fastapi dev app/main.py
# or: uvicorn app.main:app --reload
```

### 5.2 A slightly bigger example

A fuller layout that adds dependencies.py and a services folder. Services hold plain Python business logic so the same function can be reused by a router a background task or a test. A later Best Practices module covers layered architecture and the service layer in depth.

```bash
myapi/
  app/
    __init__.py
    main.py              # creates the app and includes routers
    dependencies.py      # shared Depends functions
    models/
      __init__.py
      user.py            # Pydantic request and response models
    services/
      __init__.py
      user_service.py    # business logic with no FastAPI imports
    routers/
      __init__.py
      users.py
      orders.py
  tests/
  .env.example
  requirements.txt
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> The full stack FastAPI template published under the fastapi GitHub organisation is a public example of this idea. Its backend keeps API routes in an app/api/routes folder with one file per area. Settings live in app/core/config.py. Data models and CRUD helpers have their own modules and main.py mostly wires them together. Reading its folder tree is a quick way to see a structure used by many real projects.

---

## 6. Code Implementation

A minimal modular structure with a model a shared dependency and a router in separate files. The comments mark each file path.

```python
# app/models/user.py
from pydantic import BaseModel

class UserOut(BaseModel):
    id: int
    username: str

# app/dependencies.py
from fastapi import Header, HTTPException

def verify_token(x_token: str = Header()):
    if x_token != "valid-token":
        raise HTTPException(status_code=401, detail="Invalid token")

# app/routers/users.py
from fastapi import APIRouter, Depends
from app.models.user import UserOut
from app.dependencies import verify_token

router = APIRouter(prefix="/users", dependencies=[Depends(verify_token)])

@router.get("/{user_id}", response_model=UserOut)
def get_user(user_id: int):
    return UserOut(id=user_id, username="priya")

# app/main.py
from fastapi import FastAPI
from app.routers import users

app = FastAPI()
app.include_router(users.router)
```

---

## 7. Libraries & Ecosystem

- Python packages which are folders with an __init__.py file and the mechanism behind this whole structure.
- APIRouter from FastAPI which every router file is built around.
- Pydantic which provides the models shared across routers.
- Uvicorn and the fastapi dev command which load the app using a dotted path such as app.main:app.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives a growing codebase a predictable and consistent shape.
- New developers find code faster because every project follows the same convention.
- Keeps main.py small so the whole app can be understood at a glance.
- Plain Python services can be tested without starting a server.

### 8.2 Limitations

- Adds folders and files that feel like overhead for a very small application.
- Needs team wide agreement because one developer ignoring it weakens the benefit.
- A very rigid layout can fight a project that has unusual needs.

### 8.3 Alternatives to consider

For a tiny application or a prototype one flat main.py is simpler. Another common option for larger apps is grouping by feature where each feature folder holds its own router models and service. Both work. Pick one and apply it consistently.

---

## 9. Best Practices

- Adopt a modular structure once an application grows past a handful of endpoints.
- Keep main.py focused on creating the app and including routers.
- Let imports flow one way: main imports routers and routers import models dependencies and services. Never import main from anywhere else.
- Document the chosen layout in the README for new team members.

---

## 10. Real Company Usage

The official FastAPI documentation chapter Bigger Applications uses an app package with a routers folder an internal folder and a dependencies.py file which is very close to this lesson.

The full stack FastAPI template keeps routes config models and database setup in separate modules and is used as a starting point by many teams.

Many teams copy one of these public layouts and write it down in their README or engineering handbook so every new service follows the same shape.

---

## 11. Hands-on Project

This working project adds a small service layer on top of section 6. Create the files below inside a myapi folder and add an empty __init__.py in app models services and routers.

```python
# app/models/user.py
from pydantic import BaseModel

class UserOut(BaseModel):
    id: int
    username: str
    city: str

# app/services/user_service.py
from app.models.user import UserOut

FAKE_USERS = {
    1: UserOut(id=1, username="priya", city="Pune"),
    2: UserOut(id=2, username="arjun", city="Indore"),
}

def find_user(user_id: int) -> UserOut | None:
    return FAKE_USERS.get(user_id)

# app/dependencies.py
from fastapi import Header, HTTPException

def verify_token(x_token: str = Header()):
    if x_token != "valid-token":
        raise HTTPException(status_code=401, detail="Invalid token")

# app/routers/users.py
from fastapi import APIRouter, Depends, HTTPException

from app.dependencies import verify_token
from app.models.user import UserOut
from app.services.user_service import find_user

router = APIRouter(prefix="/users", dependencies=[Depends(verify_token)])

@router.get("/{user_id}", response_model=UserOut)
def get_user(user_id: int):
    user = find_user(user_id)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")
    return user

# app/main.py
from fastapi import FastAPI

from app.routers import users

app = FastAPI(title="Modular API")
app.include_router(users.router)

@app.get("/health")
def health():
    return {"status": "ok"}
```

From the myapi folder run uvicorn app.main:app --reload. GET /health returns {"status": "ok"}. GET /users/1 without a header returns 422 because X-Token is required. With X-Token set to valid-token it returns {"id": 1, "username": "priya", "city": "Pune"}. GET /users/7 with the same header returns 404 User not found. A wrong token returns 401 Invalid token. Five files now cooperate and each has one job.

---

## 12. Production Tips & Debugging

- If you see a circular import error check that models and services never import from routers or main.
- If you see ModuleNotFoundError: No module named app run the server from the project root and not from inside the app folder.
- Keep main.py small and resist adding endpoint logic there.
- Review the structure as the app grows and adjust boundaries when they stop fitting.

> **Common mistake**
> 
> Letting main.py grow large again over time as quick endpoints and model classes creep back into it instead of going into their proper router and models files.

---

## 13. Summary

A modular project structure gives routers models dependencies and services their own place so a growing codebase has a predictable shape.

- This structure pays off as an application and its team grow.
- Keep main.py small and keep imports flowing in one direction.
- Run the app from the project root with a dotted path such as app.main:app.
- The next topic covers Route Prefixes which control the URL path structure a router applies.

