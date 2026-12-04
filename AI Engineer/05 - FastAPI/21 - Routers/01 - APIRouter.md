# APIRouter

*AI Engineer › FastAPI › Routers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/apirouter

Most examples in this course so far kept every endpoint in one main.py file. That is fine for a small demo but not for an application that keeps growing. APIRouter solves this by letting you group related endpoints into their own module.

A router behaves almost exactly like the main app object. You define routes on it with the same decorators and then attach it to the real application with one line.

![An APIRouter grouping related routes attached to the app through include_router](../images/apirouter/1786058423383-542169144.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Picture a food delivery startup in Bengaluru whose single main.py has grown past two thousand lines. User endpoints order endpoints and restaurant menu endpoints are all mixed together. Every pull request touches the same file so reviews are slow and merge conflicts happen almost daily. Moving each domain into its own APIRouter file means the orders developer works in orders.py and the menu developer works in menus.py without stepping on each other.

### 1.2 The business problem

> 💡 **The business problem**
> 
> One file holding every endpoint becomes hard to navigate and hard to review as the application grows. When several developers edit that same file at once merge conflicts become a daily cost. A small change in one area can also break another area by accident because everything shares the same imports and helpers.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> APIRouter lets you group related endpoints into their own module. Each module can be read and owned on its own while the app still serves all of them from one process on one port.

---

## 2. Core Concepts

### 2.1 Creating a router

You create a router with router = APIRouter(). It supports the same decorators as the main app such as get post put patch and delete. Path parameters query parameters request bodies response_model and status_code all work exactly as they did on app.

### 2.2 Attaching it to the app

app.include_router(router) registers every route defined on the router with the application. Until this line runs the router is just an object in memory and none of its endpoints can be reached. The order of include_router calls matters only when two routes could match the same URL because FastAPI tries routes in the order they were added.

### 2.3 Routers can share dependencies

APIRouter accepts a dependencies argument just like the app did in the earlier Global Dependencies topic. A dependency listed there runs before every route on that router. This is a clean way to protect a whole group of endpoints such as admin routes with one key or token check.

### 2.4 One file one clear responsibility

Each router should hold one related set of endpoints such as everything about users. When someone needs to change how orders work they know to open the orders router and nothing else.

### 2.5 Arguments you will meet next

APIRouter also accepts prefix and tags. prefix adds a shared start such as /users to every path and tags groups the routes on the /docs page. Both get their own topics later in this module. For now the examples write the full path on each route so you can see exactly what is served.

| Without APIRouter | With APIRouter |
|---|---|
| Every endpoint in one growing file | Endpoints grouped by domain across files |
| Hard to navigate at scale | Each domain easy to find and review |
| Frequent merge conflicts in main.py | Each developer edits a different file |
| Shared checks repeated on every route | One dependencies list on the router |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using APIRouter**
> 
> - Create an APIRouter instance in its own module.
> - Define related endpoints on it using the same decorators as the main app.
> - Import that router into the main application file.
> - Attach it with app.include_router registering every route on it.

![Every endpoint crammed into one file hard to navigate as the application grows](../images/apirouter/1786058425268-783063394.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Several routers each covering one distinct domain are combined into one main application. The app object stays the single entry point that Uvicorn runs. Clients never see the routers themselves. They only see the final list of paths.

![Separate users orders and products routers all composed together into the main app](../images/apirouter/1786058427039-611181363.png)

---

## 5. Examples

### 5.1 A simple example

A users router defined on its own and then included in the app. The last two lines print the paths and methods the app now serves so you can check the router was attached.

```python
from fastapi import APIRouter, FastAPI

router = APIRouter()

@router.get("/users")
def list_users():
    return [{"id": 1, "name": "Asha"}]

@router.post("/users", status_code=201)
def create_user(name: str):
    return {"id": 2, "name": name}

app = FastAPI()
app.include_router(router)

for path, operations in app.openapi()["paths"].items():
    print(path, sorted(operations))
# /users ['get', 'post']
```

### 5.2 A slightly bigger example

Three routers for users orders and products included in one application. They are in one file here so you can run it directly. In a real project each router would sit in its own file and main.py would import them.

```python
from fastapi import APIRouter, FastAPI

users = APIRouter()
orders = APIRouter()
products = APIRouter()

@users.get("/users/{user_id}")
def get_user(user_id: int):
    return {"user_id": user_id}

@orders.get("/orders/{order_id}")
def get_order(order_id: int):
    return {"order_id": order_id, "status": "packed"}

@products.get("/products")
def list_products(limit: int = 10):
    return {"limit": limit, "products": []}

app = FastAPI()
for router in (users, orders, products):
    app.include_router(router)

for path, operations in app.openapi()["paths"].items():
    print(path, sorted(operations))
# /users/{user_id} ['get']
# /orders/{order_id} ['get']
# /products ['get']
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Netflix open sourced Dispatch its incident management tool and the backend is built on FastAPI. Each feature area such as incidents tasks and individuals has its own views module with its own APIRouter. One central api module then includes all of them. Browsing that repository on GitHub shows how this simple pattern scales to dozens of routers.

---

## 6. Code Implementation

A users router in its own file and a main.py that imports and attaches it. The comments mark where one file ends and the next begins.

```python
# users.py
from fastapi import APIRouter

router = APIRouter()

@router.get("/users")
def list_users():
    return {"users": []}

@router.get("/users/{user_id}")
def get_user(user_id: int):
    return {"user_id": user_id}

# main.py
from fastapi import FastAPI
from users import router as users_router

app = FastAPI()
app.include_router(users_router)

# run from the folder that holds both files
# fastapi dev main.py
```

---

## 7. Libraries & Ecosystem

- APIRouter from the fastapi package which is the building block for splitting routes into modules.
- Python modules and packages which are how each router lives in its own file.
- The /docs page generated from OpenAPI which lists routes from every included router together.
- The fastapi dev command from the FastAPI CLI which reloads the app whenever any router file changes.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps a growing application organised and easy to navigate.
- Lets several developers work on different domains at the same time with few file conflicts.
- Works almost exactly like the app object so the learning curve is small.

### 8.2 Limitations

- Splitting too early for a tiny application adds files before they are needed.
- Poorly chosen router boundaries can still leave related logic scattered.
- A team needs one agreed naming convention or the structure drifts over time.

### 8.3 Alternatives to consider

For a small application with only a handful of endpoints keeping everything in one file is simpler. Split into routers once the file becomes hard to scroll through or when a second developer joins.

---

## 9. Best Practices

- Split routers by business domain like users or orders and not by arbitrary file size.
- Name the object router in every router module and import it as users.router or users_router in main.py so the pattern looks the same everywhere.
- Keep main.py limited to creating the app and including routers.
- Reach for routers once an application grows past a handful of endpoints.

---

## 10. Real Company Usage

The official FastAPI documentation has a chapter called Bigger Applications that splits an app into a routers folder with users.py and items.py using exactly this pattern.

The full stack FastAPI template maintained under the fastapi GitHub organisation keeps one router file per area such as login users and items and includes them all into one API router.

Netflix Dispatch mentioned earlier defines a router per feature and mounts them under one central router. Teams that move away from one large file usually start the same way by moving existing endpoints into routers before any deeper restructuring.

---

## 11. Hands-on Project

This small project has a public users router and an admin router protected by a router level dependency. Create the three files in one folder.

```python
# users.py
from fastapi import APIRouter, HTTPException

router = APIRouter()

USERS = {1: {"id": 1, "name": "Asha"}, 2: {"id": 2, "name": "Rohan"}}

@router.get("/users")
def list_users():
    return list(USERS.values())

@router.get("/users/{user_id}")
def get_user(user_id: int):
    if user_id not in USERS:
        raise HTTPException(status_code=404, detail="User not found")
    return USERS[user_id]

# admin.py
from fastapi import APIRouter, Depends, Header, HTTPException

def verify_admin_key(x_admin_key: str = Header()):
    if x_admin_key != "letmein":
        raise HTTPException(status_code=403, detail="Admin key required")

router = APIRouter(dependencies=[Depends(verify_admin_key)])

@router.get("/admin/stats")
def stats():
    return {"total_users": 2}

@router.delete("/admin/users/{user_id}")
def remove_user(user_id: int):
    return {"deleted": user_id}

# main.py
from fastapi import FastAPI

import admin
import users

app = FastAPI()
app.include_router(users.router)
app.include_router(admin.router)

@app.get("/")
def home():
    return {"status": "ok"}
```

Start it with fastapi dev main.py and try these requests. GET /users returns both users. GET /users/9 returns 404 with User not found. GET /admin/stats without a header returns 422 because the X-Admin-Key header is required. With the header set to wrong it returns 403. With the header set to letmein it returns {"total_users": 2}. Open /docs and confirm all routes from both files appear on one page.

---

## 12. Production Tips & Debugging

- If a route seems to be missing confirm its router was included with app.include_router.
- If two routes clash such as /users/me and /users/{user_id} define the fixed path first because the first matching route wins.
- Keep router boundaries matched to business domains not arbitrary file size limits.
- Write down which team owns which router once the codebase is shared by several teams.

> **Common mistake**
> 
> Defining a router correctly in its own file but never calling app.include_router on it. The code looks right yet every route on that router returns 404 and none of them show up in /docs.

---

## 13. Summary

APIRouter lets you group related endpoints into their own module and keeps a growing application organised.

- It works almost exactly like the app object so the learning curve is small.
- app.include_router is the step that connects a router to the real application.
- A dependencies list on a router applies one check to every route in that group.
- The next topic covers Modular Project Structure a fuller pattern for organising an entire application.

