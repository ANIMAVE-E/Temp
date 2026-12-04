# Folder Structure

*AI Engineer › FastAPI › Best Practices* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/folder-structure

This is the first topic of the Best Practices module. The Modular Project Structure topic in the Routers module split one main.py into routers. This topic goes further. It shows how to lay out a FastAPI project that has many features and many developers and still stays easy to find your way around.

There is no single correct layout. The right one depends on size. A weekend prototype needs one or two files. A product with ten features and three teams needs folders that follow the business. This topic gives you a layout for each stage and the rules that keep imports clean as the project grows.

![An app package with routers models crud and dependencies a scalable foundation](../images/folder-structure/1786062085195-984640647.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A food delivery start up in Hyderabad grouped its FastAPI code by file type. All models sat in one models folder and all routers in another. A new engineer asked to change how refunds work had to open files in four different folders just to follow one request. After the team moved to one folder per business area everything about refunds lived in app/refunds. New hires started shipping changes in their first week instead of their third.

### 1.2 The business problem

> 💡 **The business problem**
> 
> In a badly organised codebase every change starts with a search. Developers spend time finding code instead of changing it. Two teams edit the same big file and fight merge conflicts. Bugs slip in because related logic sits far apart and someone updates one copy and forgets the other.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A good folder structure answers one question fast. Where does the code for this feature live? When the answer is one folder the project scales with the team. It also makes the next topics easier because layers like the service layer and the repository pattern each get a clear file inside that folder.

---

## 2. Core Concepts

### 2.1 Organise by domain not by file type

A domain is a business area such as orders or users or payments. Grouping by domain means app/orders holds the orders models and schemas and router and service together. Grouping by file type means app/models holds every model for every feature. File type grouping feels neat in a small app. It spreads each feature across the whole tree once the app grows.

### 2.2 Match the structure to the size of the app

Think of three stages. Stage one is a single main.py for a prototype or a demo. Stage two is a small app package with routers and schemas and models folders which is what the Modular Project Structure topic showed. Stage three is one package per domain plus a shared core package. Move to the next stage when the current one starts to hurt and not before.

### 2.3 A shared core module

Some code is used by every domain. Settings from the Configuration module and the database engine and get_db from the Database module and security helpers belong in app/core. Domains import from core. Core never imports from a domain. That one way rule stops core from turning into a dumping ground that depends on everything.

### 2.4 Consistency across the team

Agree on the layout and write it down in the README. Every domain folder should have the same file names so a developer who knows orders can find their way in payments too. Consistency is worth more than the perfect layout because people learn one pattern and reuse it everywhere.

### 2.5 Import rules and circular imports

Python raises an ImportError when two modules import each other at load time. This happens often when orders imports from users and users imports from orders. Keep domains independent where you can. When one domain needs another let its service call the other domain's service rather than reaching into its models or router. Use absolute imports such as from app.core.config import settings so every file reads the same way.

| Organisation style | Effect as the app grows |
|---|---|
| By file type with all models together | One feature is spread across many folders |
| By domain with all orders files together | One feature lives in one folder |
| Shared core package | Settings and database code are written once and imported everywhere |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow structuring a growing application**
> 
> - List the business areas of the app such as users and orders and payments.
> - Create one package per area with the same file names in each.
> - Move settings and the database session and security helpers into app/core.
> - Keep main.py small. It creates the app and includes each domain router.
> - Mirror the domains in the tests folder so tests are as easy to find as code.
> - Write the convention in the README and check it in code review.

![Organizing by file type spreading one feature across many folders organizing by domain keeping one feature together](../images/folder-structure/1786062087204-99764389.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A small app does fine with a few flat files. A large app earns the full domain layout. The arrows of dependency should point one way. main.py depends on the domain routers. Each domain depends on core. Core depends on nothing inside the app.

![A small app being fine with a few flat files a large app earning a full modular structure](../images/folder-structure/1786062088876-339456523.png)

This shape also maps well to team ownership. If the payments team owns app/payments then a CODEOWNERS file in GitHub can ask that team to review every change in that folder. The folder structure becomes part of how the organisation works.

---

## 5. Examples

### 5.1 A simple example

Stage two is a good fit for a small app with two or three features. It is the layout from the Modular Project Structure topic.

```text
app/
├── __init__.py
├── main.py
├── config.py
├── database.py
├── models.py
├── schemas.py
└── routers/
    ├── __init__.py
    ├── orders.py
    └── users.py
```

### 5.2 A slightly bigger example

Stage three gives each domain its own package. Each package has the same files. The tests folder mirrors the domains.

```text
project/
├── app/
│   ├── __init__.py
│   ├── main.py
│   ├── core/
│   │   ├── __init__.py
│   │   ├── config.py
│   │   ├── database.py
│   │   └── security.py
│   ├── orders/
│   │   ├── __init__.py
│   │   ├── models.py
│   │   ├── schemas.py
│   │   ├── repository.py
│   │   ├── service.py
│   │   └── router.py
│   └── users/
│       ├── __init__.py
│       ├── models.py
│       ├── schemas.py
│       ├── repository.py
│       ├── service.py
│       └── router.py
├── tests/
│   ├── orders/
│   │   └── test_orders.py
│   └── users/
│       └── test_users.py
├── alembic/
├── Dockerfile
├── pyproject.toml
└── .env.example
```

The repository and service files are covered in the next three topics. For now read them as the place for database queries and the place for business rules.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> The open source Netflix Dispatch project is a large FastAPI application. Its code is split into one package per domain such as incident and case and individual and project. Each package keeps its own models and service and views together. It is a useful real codebase to study when you plan the layout of a big FastAPI app.

---

## 6. Code Implementation

main.py stays short. It builds the app and includes one router per domain. Adding a new domain means one new package and one new include_router line.

```python
from fastapi import FastAPI

from app.core.config import settings
from app.orders.router import router as orders_router
from app.users.router import router as users_router

app = FastAPI(title=settings.app_name)
app.include_router(orders_router)
app.include_router(users_router)
```

Run it from the project folder with uvicorn app.main:app so that the app package is on the import path. Running python app/main.py from inside the folder breaks the absolute imports.

---

## 7. Libraries & Ecosystem

- APIRouter from the Routers module. Each domain exposes one router.
- Python packages with __init__.py files. They are what makes absolute imports like app.orders.router work.
- pydantic-settings for app/core/config.py as shown in the Configuration module.
- Project templates such as the official FastAPI full stack template. They show one agreed layout you can copy or adapt.
- Tools like import-linter that fail the build if a domain imports something it should not.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Everything about one feature sits in one folder so it is quick to find and change.
- New domains are added without moving existing code.
- Teams can own folders which cuts merge conflicts and clarifies code review.
- Tests mirror the code so missing tests are easy to spot.

### 8.2 Limitations

- Too much structure in a tiny app adds empty files and slows you down.
- A badly chosen domain boundary still scatters logic. For example splitting carts and orders when they always change together.
- Cross domain features such as reports need care to avoid circular imports.
- The benefit disappears if one developer ignores the convention.

### 8.3 Alternatives to consider

For a small app keep the stage two layout from the Modular Project Structure topic. Some teams use a hybrid. They keep shared models in one place and split only routers and services by domain. Pick what fits your size and write it down.

---

## 9. Best Practices

- Move to domain packages once the app has more than a handful of features.
- Use the same file names in every domain package.
- Keep shared code in app/core and never import a domain from core.
- Use absolute imports from the app package.
- Keep main.py limited to building the app and including routers.

---

## 10. Real Company Usage

Netflix Dispatch is a public example of a large FastAPI codebase organised by domain. The official FastAPI full stack template shows a smaller and more traditional layout. Reading both shows that real projects pick a layout to fit their size.

Many teams also write their folder conventions in a contributing guide in the repository. That guide is often the first thing a new hire reads.

---

## 11. Hands-on Project

Build a tiny domain based app with an orders package. Create these files under a project folder. Each app folder also needs an empty __init__.py file.

```python
# app/orders/schemas.py
from pydantic import BaseModel


class OrderOut(BaseModel):
    id: int
    item: str
    quantity: int
```

```python
# app/orders/router.py
from fastapi import APIRouter

from app.orders.schemas import OrderOut

router = APIRouter(prefix="/orders", tags=["Orders"])


@router.get("/", response_model=list[OrderOut])
def list_orders():
    return [OrderOut(id=1, item="Masala Dosa", quantity=2)]
```

```python
# app/main.py
from fastapi import FastAPI

from app.orders.router import router as orders_router

app = FastAPI()
app.include_router(orders_router)
```

Start it with uvicorn app.main:app from the project folder and open /orders/. You should see one order for Masala Dosa. Then add a users package with the same file names and include its router in main.py. Notice that you did not touch a single orders file.

---

## 12. Production Tips & Debugging

- An ImportError saying a name cannot be imported from a partially initialised module means a circular import. Move the shared piece to core or call the other domain through its service.
- A ModuleNotFoundError for app usually means you started Uvicorn from the wrong folder or a package is missing its __init__.py file.
- If new engineers keep asking where code lives the structure needs work.
- Review the layout every few months as the app grows rather than treating it as fixed.

> **Common mistake**
> 
> Organising a growing app purely by file type. Every change to one feature then touches models and schemas and routers and services in four distant folders. The code works but every change takes longer and is easier to get wrong.

---

## 13. Summary

A good folder structure matches the size of the app and keeps each feature in one place. Domain packages plus a shared core package scale well for large FastAPI projects.

- Organise by domain once the app has more than a handful of features.
- Keep shared code in app/core and let imports flow one way.
- Use the same file names in every domain and mirror them in tests.
- The next topic covers Layered Architecture which decides what goes inside each domain folder.

