# Route Tags

*AI Engineer › FastAPI › Routers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/route-tags

The /docs page used throughout this course for testing becomes hard to navigate once an application grows past a handful of endpoints. Tags organise those endpoints into clear labelled sections.

Tags only affect the OpenAPI schema and the docs built from it. They do not change URL paths routing or access rules.

![A router tagged Users the generated docs showing it as its own clear grouped section](../images/route-tags/1786058578632-497304733.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine a travel booking API with over fifty endpoints and no tags. The /docs page shows one long list under a single default heading. The frontend team in Chennai keeps asking on chat which endpoint cancels a booking. After each router gets a tag such as Users Bookings and Payments the same page shows three short collapsible sections and people find what they need in seconds.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A long flat list of endpoints in the generated docs is hard to scan. Internal developers waste time searching and external API consumers form a poor first impression of the API.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Tags group endpoints into labelled sections in the docs. Tools that generate client code from the OpenAPI schema also use tags to group methods. They are a documentation concern with no effect on routing.

---

## 2. Core Concepts

### 2.1 Setting tags on a router

APIRouter(tags=["Users"]) applies that label to every route on the router. You can also pass tags to app.include_router(router, tags=["Users"]) which is handy when the same router is mounted in different places.

### 2.2 Setting tags per individual route

A single route can add its own tags in its decorator. FastAPI joins the router tags with the route tags. So a route on a Users router that adds tags=["Admin"] ends up with both Users and Admin. Do not repeat the router tag on the route or it appears twice in the schema.

### 2.3 Tags are purely documentation

Tags have no effect on URL paths routing or security. A route tagged Admin is still public unless a dependency such as a token check protects it.

### 2.4 Consistent tag naming

Use one spelling for each tag across the whole application. Users and users would show up as two separate sections. Some teams keep tag names in a Python Enum so a typo becomes an import error.

| Without tags | With tags |
|---|---|
| One long flat list under default | Grouped collapsible sections |
| Client generators put every method in one class | Methods grouped by tag |
| No section descriptions | Descriptions and order set with openapi_tags |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using route tags**
> 
> - Decide one clear tag name for each router or domain.
> - Set tags on the router or pass them to include_router.
> - Add an extra tag to a single route only when it belongs to a second group.
> - Optionally pass openapi_tags to FastAPI to describe each tag and fix their order.
> - Open /docs and check the sections.

![No tags meaning one long flat endpoint list tags applied organizing it into clear sections](../images/route-tags/1786058580916-503551240.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Tags can be set at the router level where they apply broadly or on one route where they apply narrowly. The route ends up with the router tags first followed by its own tags.

![tags on an APIRouter applying to every route on it tags on one endpoint applying just to that specific route](../images/route-tags/1786058582742-129073962.png)

---

## 5. Examples

### 5.1 A simple example

A users router tagged Users. The health route has no tags so it shows under a default section in /docs and has no tags key in the schema.

```python
from fastapi import APIRouter, FastAPI

users_router = APIRouter(prefix="/users", tags=["Users"])

@users_router.get("")
def list_users():
    return {"users": []}

@users_router.get("/{user_id}")
def get_user(user_id: int):
    return {"user_id": user_id}

app = FastAPI()
app.include_router(users_router)

@app.get("/health")
def health():
    return {"status": "ok"}

for path, operations in app.openapi()["paths"].items():
    for method, operation in operations.items():
        print(method.upper(), path, operation.get("tags"))
# GET /users ['Users']
# GET /users/{user_id} ['Users']
# GET /health None
```

### 5.2 A slightly bigger example

A route on the Users router that also belongs to Admin. The first route adds only Admin and gets both. The second repeats Users and the schema ends up with Users twice which is why you should not repeat the router tag.

```python
from fastapi import APIRouter, FastAPI

users_router = APIRouter(prefix="/users", tags=["Users"])

@users_router.delete("/{user_id}", tags=["Admin"])
def delete_user(user_id: int):
    return {"deleted": user_id}

@users_router.delete("/{user_id}/sessions", tags=["Users", "Admin"])
def logout_everywhere(user_id: int):
    return {"sessions_cleared": user_id}

app = FastAPI()
app.include_router(users_router)

paths = app.openapi()["paths"]
print(paths["/users/{user_id}"]["delete"]["tags"])
print(paths["/users/{user_id}/sessions"]["delete"]["tags"])
# ['Users', 'Admin']
# ['Users', 'Users', 'Admin']
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> The full stack FastAPI template gives every router a tag such as login users items and utils. Its frontend client is generated from the OpenAPI schema and the generator groups methods into one service per tag. A renamed tag therefore changes the generated client code. This is the one place where tags matter beyond the docs page.

---

## 6. Code Implementation

A users router with a router level tag and one endpoint that adds an Admin tag.

```python
from fastapi import FastAPI, APIRouter

app = FastAPI()

users_router = APIRouter(prefix="/users", tags=["Users"])

@users_router.get("")
def list_users():
    return {"users": []}

@users_router.delete("/{user_id}", tags=["Admin"])
def delete_user(user_id: int):
    return {"message": f"User {user_id} deleted"}

app.include_router(users_router)

print(app.openapi()["paths"]["/users/{user_id}"]["delete"]["tags"])
# ['Users', 'Admin']
```

---

## 7. Libraries & Ecosystem

- The tags argument on FastAPI APIRouter include_router and every path operation decorator.
- The openapi_tags argument on FastAPI which adds a description and an order for each tag.
- Swagger UI at /docs and ReDoc at /redoc which render each tag as its own section.
- OpenAPI client generators such as openapi-generator which group generated methods by tag.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Makes the generated docs navigable as an application grows.
- Costs nothing at runtime because routing is unchanged.
- A route can belong to more than one tag when it fits two groups.
- Generated client code becomes better organised.

### 8.2 Limitations

- Inconsistent tag names such as User and Users split one section into two.
- Tags enforce no access control at all.
- Too many tags on every route make the sections cluttered.

### 8.3 Alternatives to consider

There is no real alternative inside FastAPI. If a project needs a fully custom reference site teams sometimes export /openapi.json and render it with another documentation tool. That still relies on the same tags so it is worth getting them right.

---

## 9. Best Practices

- Use one tag per business domain matching your router names.
- Set tags at the router or include_router level and add per route tags only when needed.
- Never repeat the router tag on a route.
- Describe each tag with openapi_tags so the docs explain what each section is for.

---

## 10. Real Company Usage

Swagger UI and ReDoc which FastAPI serves by default group operations by tag and show untagged ones under default.

Teams that generate TypeScript or Python clients from OpenAPI rely on tags to name and group the generated services as the full stack FastAPI template does.

Many API style guides require every operation to have exactly one primary tag so the docs and the generated clients stay tidy.

---

## 11. Hands-on Project

This project adds tags at include time and describes each tag with openapi_tags. It also prints the tag list and the tags of every operation.

```python
from fastapi import APIRouter, FastAPI

tags_metadata = [
    {"name": "Users", "description": "Sign up profiles and account settings."},
    {"name": "Orders", "description": "Place track and cancel orders."},
    {"name": "Admin", "description": "Internal tools for the support team."},
]

app = FastAPI(title="Shop API", openapi_tags=tags_metadata)

users_router = APIRouter(prefix="/users")
orders_router = APIRouter(prefix="/orders")

@users_router.get("/{user_id}")
def get_user(user_id: int):
    return {"user_id": user_id}

@orders_router.get("/{order_id}")
def get_order(order_id: int):
    return {"order_id": order_id, "status": "shipped"}

@orders_router.post("/{order_id}/refund", tags=["Admin"])
def refund_order(order_id: int):
    return {"order_id": order_id, "status": "refunded"}

app.include_router(users_router, tags=["Users"])
app.include_router(orders_router, tags=["Orders"])

schema = app.openapi()
print([tag["name"] for tag in schema["tags"]])
for path, operations in schema["paths"].items():
    for method, operation in operations.items():
        print(method.upper(), path, operation["tags"])
# ['Users', 'Orders', 'Admin']
# GET /users/{user_id} ['Users']
# GET /orders/{order_id} ['Orders']
# POST /orders/{order_id}/refund ['Orders', 'Admin']
```

Run it with fastapi dev hands.py and open /docs. You will see Users Orders and Admin in that order each with its description. The refund endpoint appears under both Orders and Admin. Now change the order of tags_metadata and refresh to see the sections move.

---

## 12. Production Tips & Debugging

- If /docs looks disorganised add or review tags before adding more endpoints.
- If a tag appears twice on an operation remove the repeated router tag from the route decorator.
- Keep tag names consistent and avoid near duplicates such as User and Users.
- Remember tags never protect a route. Use dependencies for that.

> **Common mistake**
> 
> Assuming a route tagged Admin is somehow restricted. Tags only change how the docs display the endpoint. Anyone can still call it unless a dependency checks the caller.

---

## 13. Summary

Tags organise the generated documentation into clear labelled sections and have no effect on routing.

- Router tags and route tags are joined so add only the extra tag on a route.
- openapi_tags adds descriptions and fixes the order of sections.
- Consistent naming keeps a growing /docs page and any generated client tidy.
- This completes Module 21. The next module covers Configuration and managing application settings properly.

