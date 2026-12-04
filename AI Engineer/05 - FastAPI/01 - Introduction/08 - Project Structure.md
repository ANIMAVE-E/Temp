# Project Structure

*AI Engineer › FastAPI › Introduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/project-structure

The previous topic covered installing FastAPI. This topic covers how to organize a FastAPI project as it grows. A single file works fine for a tiny app but it stops working well once real features start piling up.

Good project structure is not about following one rigid rule. It is about keeping related code together so the project stays easy to navigate as it grows.

![A growing FastAPI project organized into routers models schemas folders tied together by main.py](../images/project-structure/1786049296487-356866874.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team started a FastAPI project with every single endpoint model and validation rule crammed into one main.py file since it felt simpler at the start. A few months later that file had grown to several thousand lines and finding a specific endpoint among dozens of others became painful. Reorganizing the project into separate folders one per feature with routers (covered in the Routers module) split out cleanly made the exact same codebase noticeably easier to navigate and safely change.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A single growing file mixing routes data models and business logic together becomes hard to navigate review and safely change as a real application grows past its very first few endpoints.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Organizing a FastAPI project into clear focused folders and files grouped by feature keeps a growing application easy to navigate review and extend safely over time.

---

## 2. Core Concepts

### 2.1 The single file starting point

A brand new small FastAPI project can reasonably live in one `main.py` file and there is nothing wrong with starting there.

### 2.2 Splitting into routers

As endpoints grow they are split into separate router files each focused on a related group of endpoints like users or orders. A router is created with `APIRouter` which works like a mini app with its own path prefix and tags. The Routers module later in this course covers it in depth.

### 2.3 Organizing by feature not by type

A common effective pattern groups code by feature. A `users` folder holds its own router schemas and models together rather than one giant routes folder next to one giant models folder. The official FastAPI tutorial on bigger applications uses folders by type which is fine for small projects. Larger codebases such as Netflix Dispatch group by feature instead.

### 2.4 Separating schemas from database models

Pydantic schemas used for request and response validation are typically kept separate from database models since they serve different purposes covered further in the Pydantic and database modules.

### 2.5 A central main.py tying everything together

Even in a larger project one central `main.py` still exists. It creates the FastAPI app and includes every router into it. Each folder that you import from also gets an empty `__init__.py` file so Python treats it as a regular package and imports like `from app.users.router import router` work.

| File | Typical Purpose |
|---|---|
| app/main.py | Creates the app and includes every router |
| app/users/router.py | Path operation functions for the users feature |
| app/users/schemas.py | Pydantic models for user requests and responses |
| app/users/models.py | Database models for users (Database module) |
| __init__.py | Marks each folder as a Python package |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow growing a project structure sensibly**
> 
> - Start with a single file for a small project. That is fine.
> - Once endpoints start grouping naturally like everything about users split them into their own router file.
> - Move related schemas and models alongside that same feature in its own folder.
> - Include every router into your central main.py keeping it focused purely on tying things together.

![A single growing main.py with everything mixed together becoming genuinely hard to navigate and maintain](../images/project-structure/1786049298302-684915197.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Organizing by feature keeps every piece related to one part of your application like users or orders together in its own folder rather than scattered across separate type based folders.

![Organizing by feature a users folder and an orders folder each containing its own routes models and schemas](../images/project-structure/1786049299900-685810728.png)

The central `main.py` file stays focused simply including each feature router into the overall application rather than containing the actual endpoint logic itself.

![main.py including the users router and the orders router keeping the central file focused purely on tying things together](../images/project-structure/1786049544700-598055052.png)

---

## 5. Examples

### 5.1 A simple example

A small project with three or four endpoints comfortably lives in a single `main.py` file.

```python
# main.py
from fastapi import FastAPI

app = FastAPI()


@app.get("/users")
def list_users():
    return [{"id": 1, "name": "Priya"}]
```

### 5.2 A slightly bigger example

A project with separate users and orders features. Each feature folder has its own router and schemas and `main.py` only ties them together. This is the layout the hands-on project builds.

```text
shop/
  app/
    __init__.py
    main.py
    users/
      __init__.py
      router.py
      schemas.py
    orders/
      __init__.py
      router.py
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company running a large FastAPI application with dozens of distinct features organizes its codebase by feature folder letting different teams work confidently on their own specific area like payments or notifications without their changes constantly colliding with unrelated code in a single giant shared file.

---

## 6. Code Implementation

A feature based structure with a users router a users schema and the central `main.py` including the router.

```python
# app/users/schemas.py
from pydantic import BaseModel


class UserOut(BaseModel):
    id: int
    name: str
```

```python
# app/users/router.py
from fastapi import APIRouter

from app.users.schemas import UserOut

router = APIRouter(prefix="/users", tags=["users"])

USERS = [UserOut(id=1, name="Priya"), UserOut(id=2, name="Arjun")]


@router.get("/", response_model=list[UserOut])
def list_users():
    return USERS
```

```python
# app/main.py
from fastapi import FastAPI

from app.users.router import router as users_router

app = FastAPI(title="Shop API")
app.include_router(users_router)
```

Run it from the `shop` folder (the one that contains `app`) with `uvicorn app.main:app --reload` or `fastapi dev app/main.py`. Running from inside `app` fails with `ModuleNotFoundError: No module named 'app'` because Python can no longer see the `app` package.

---

## 7. Libraries & Ecosystem

- APIRouter is the FastAPI tool used to split endpoints into separate focused files. The Routers module covers it in depth.
- Pydantic provides the schema classes kept in each feature's `schemas.py`.
- SQLAlchemy provides the database models kept in each feature's `models.py` separate from the request and response schemas.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Organizing by feature keeps related code together easy to find and reason about.
- It scales naturally as an application grows without needing a complete restructure later.
- Different team members or teams can work on separate features with fewer conflicts.

### 8.2 Limitations

- A small project may not need this structure yet and adding it too early can feel like unnecessary overhead.
- There is no single universally correct structure. Different teams organize things a bit differently.
- Restructuring an existing already large project takes real deliberate effort.

### 8.3 Alternatives to consider

Some teams organize by type instead of feature with one routes folder and one models folder. That can work fine for a smaller number of features though it tends to scale less cleanly as a project grows large.

---

## 9. Best Practices

- Start simple and restructure into feature folders once the project grows enough to need it.
- Keep the central main.py focused purely on creating the app and including routers.
- Keep Pydantic schemas and database models in clearly separate files even within the same feature folder.

---

## 10. Real Company Usage

Netflix Dispatch is a public example of a large FastAPI codebase organized by feature. Each domain such as incidents or tasks has its own folder with its models service and views together.

The widely shared fastapi-best-practices guide on GitHub recommends the same by domain layout for growing projects.

The official full stack FastAPI template from the FastAPI team shows a production ready starting layout with separate files for routes models and settings.

---

## 11. Hands-on Project

Grow the layout from section 6 by adding an orders feature. Then check that both routers are wired in and see one detail that surprises many people.

```python
# app/orders/router.py   (also create an empty app/orders/__init__.py)
from fastapi import APIRouter

router = APIRouter(prefix="/orders", tags=["orders"])


@router.get("/")
def list_orders():
    return [{"id": 101, "user_id": 1, "total": 499}]


# app/main.py
from fastapi import FastAPI

from app.orders.router import router as orders_router
from app.users.router import router as users_router

app = FastAPI(title="Shop API")
app.include_router(users_router)
app.include_router(orders_router)
```

```python
# check_routes.py   (save in the shop folder next to app/)
from fastapi.testclient import TestClient

from app.main import app

for path, ops in app.openapi()["paths"].items():
    for method, op in ops.items():
        print(method.upper(), path, op["tags"])

client = TestClient(app)
print(client.get("/users/").json())
print(client.get("/orders/").json())

r = client.get("/users", follow_redirects=False)
print(r.status_code, r.headers["location"])
```

```text
GET /users/ ['users']
GET /orders/ ['orders']
[{'id': 1, 'name': 'Priya'}, {'id': 2, 'name': 'Arjun'}]
[{'id': 101, 'user_id': 1, 'total': 499}]
307 http://testserver/users/
```

Both features show up under their own tags which is also how `/docs` groups them. Notice the last line. The prefix `/users` plus the path `/` makes the real path `/users/` with a trailing slash. A request to `/users` gets a 307 redirect to `/users/`. Browsers follow it silently but some clients do not so pick one style and use it everywhere. The single file version from section 5.1 answers at `/users` directly and returns the same data. Only the organization changed.

## 12. Production Tips & Debugging

- If a specific endpoint is hard to find that is often a real sign the project structure needs revisiting.
- Avoid circular imports. If `users/router.py` imports from `orders` and `orders/router.py` imports from `users` Python fails with a partially initialized module error. Move shared code into a common module such as `app/core` that both can import.
- Review project structure periodically as an application grows rather than only fixing it once it becomes a problem.
- Open `/docs` after adding a router. If its endpoints are missing you probably forgot `app.include_router` in `main.py`.

> **Common mistake**
> 
> Letting a single main.py file keep growing indefinitely past the point where it became hard to navigate simply because restructuring felt like it would take too much time to bother with.

---

## 13. Summary

A FastAPI project can reasonably start as a single file but organizing by feature into routers models and schemas keeps a growing application easy to navigate and maintain.

- The central main.py stays focused on creating the app and including routers.
- There is no single universally correct structure. Choose one that fits your team and project.
- The next and final topic in this module walks through building your actual first complete API endpoint.

