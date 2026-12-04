# Service Layer

*AI Engineer › FastAPI › Best Practices* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/service-layer

The Layered Architecture topic introduced the service layer in one paragraph. The previous topic gave it a repository to talk to. This topic looks at the service layer itself. It covers what belongs there and what does not and how one service function can serve an API endpoint and a background job and a test in exactly the same way.

The service layer is where the business rules live. Is this order allowed? What does it cost after the coupon? Is there enough stock? These rules matter most to the business and they change most often. Keeping them in one clean place is what makes a large app safe to change.

![A service function holding real business rules the router and data access staying thin](../images/service-layer/1786062252343-528507403.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A cloud kitchen in Chennai took orders through its app and also imported bulk office orders from a CSV every morning. The app endpoint checked stock and applied coupons. The import script had its own copy of the same checks written months earlier. When the coupon rule changed only the endpoint was updated. For two weeks office orders got a discount they should not have. After the team moved the rules into one place_order service function both paths called it and the bug could not come back.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Business rules copied into several entry points drift apart. One copy gets a fix and another does not. Customers then see different prices or limits depending on how the order arrived. Finding every copy before each change is slow and easy to get wrong.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A clean service layer gives every rule one home. Every entry point calls the same function so the rules are applied the same way everywhere. Because the function has no HTTP in it you can test every rule with plain Python calls.

---

## 2. Core Concepts

### 2.1 What belongs in the service layer

Business rules such as stock limits and coupon conditions and order caps belong here. So does validation that needs data or context beyond the shape of the input. Orchestration belongs here too. That means calling several repositories in the right order and deciding what happens when a step fails. The service also defines domain exceptions such as OutOfStock that describe what went wrong in business terms.

### 2.2 What does not belong

HTTP details stay in the router. That includes status codes and headers and cookies and the Request object and HTTPException. Shape validation stays in Pydantic models at the edge. Raw SQL stays in the repository. A good test is this question. Could this function be called from a command line script without FastAPI installed? If not something does not belong.

### 2.3 Reuse across multiple entry points

The same service function should work from an HTTP endpoint and a BackgroundTasks job from the Background Tasks module and a CSV import script and a unit test. This is the same idea as in the Custom Exceptions topic. Raise domain exceptions and let each caller decide how to report them. The router turns them into status codes. A script might just log them and move on.

### 2.4 Keeping the router thin

A router function that calls a service should be a few lines long. It reads validated input and converts it to the types the service expects. It calls the service and maps domain exceptions to HTTP errors. If a router function grows past that some business logic has probably crept back in.

### 2.5 Money and transactions

Two details trip up many service layers. Store money as integer paise or as Decimal and never as float because 0.1 plus 0.2 is not exactly 0.3 in floating point. And when one business action writes several rows the service decides the transaction boundary so that either all writes happen or none do.

| Layer | Belongs there | Does not belong there |
|---|---|---|
| Router | HTTP parsing and status codes and response shaping | Business rules and SQL |
| Service | Business rules and orchestration and domain exceptions | HTTPException and Request and raw SQL |
| Repository | Queries and writes | Business decisions |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow designing a clean service layer**
> 
> - Find business rules inside router functions and scripts and jobs.
> - Move them into one service function that takes plain values or domain objects.
> - Replace HTTPException inside the rules with domain exceptions.
> - Make the router call the service and map each domain exception to a status code.
> - Point every other entry point at the same service function.
> - Write direct unit tests for every rule in the service.

![Checking stock then payment then saving the order all real business rules living in the service layer](../images/service-layer/1786062254366-63423469.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Several entry points sit at the top. The HTTP router and a background job and a batch import script all call the same place_order function. Below the service sit the repositories or the inventory store. The service is the only place that knows the rules.

![A place_order function called from the HTTP router and from a background job too](../images/service-layer/1786062256010-522767076.png)

Because the service raises domain exceptions each entry point handles failure in its own way. The router returns 409 for OutOfStock and 400 for other order errors. The background job logs a warning and skips the order. A test simply checks that the exception was raised.

---

## 5. Examples

### 5.1 A simple example

This service function computes an order total. It keeps money in paise as integers and applies a coupon rule. It has no HTTP and no database.

```python
from dataclasses import dataclass


class OrderError(Exception):
    pass


@dataclass
class LineItem:
    name: str
    price_paise: int
    quantity: int


def order_total(items: list[LineItem], coupon: str | None = None) -> int:
    if not items:
        raise OrderError("Order must contain at least one item")
    total = sum(i.price_paise * i.quantity for i in items)
    if coupon == "FIRST50" and total >= 30000:
        total -= 5000
    return total


items = [LineItem("Veg Biryani", 18000, 2)]
print(order_total(items), order_total(items, "FIRST50"))
try:
    order_total([])
except OrderError as e:
    print("Rejected:", e)
```

Output:

```text
36000 31000
Rejected: Order must contain at least one item
```

### 5.2 A slightly bigger example

A morning batch import can reuse the full place_order service from section 6. Save that file as orders_service.py first. Here CSV rows go through the same stock and coupon rules as API orders. A row that breaks a rule is reported and the import carries on.

```python
import csv
import io

from orders_service import Inventory, LineItem, OrderError, place_order

inventory = Inventory(stock={"Veg Biryani": 3, "Lassi": 10})
rows = io.StringIO("""user_id,name,price_paise,quantity,coupon
1,Veg Biryani,18000,2,FIRST50
2,Lassi,6000,1,FIRST50
3,Veg Biryani,18000,2,
""")
for row in csv.DictReader(rows):
    item = LineItem(row["name"], int(row["price_paise"]), int(row["quantity"]))
    try:
        result = place_order(inventory, int(row["user_id"]), [item], row["coupon"] or None)
        print(row["name"], result["total_paise"])
    except OrderError as e:
        print(row["name"], "skipped:", e)
```

Output:

```text
Veg Biryani 31000
Lassi 6000
Veg Biryani skipped: Not enough Veg Biryani in stock
```

The Lassi order is below 300 rupees so the coupon does not apply. The third row needs 2 biryanis but only 1 is left. The import never needed its own copy of any rule.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Payment and billing systems are the classic case for a strict service layer. A subscription is created from the API and renewed by a scheduled job and sometimes adjusted by a support tool. Rules like proration and GST and discounts must give the same answer on every path. Putting them in one service that all three call is the usual way to guarantee that.

---

## 6. Code Implementation

The service lives in orders_service.py. It checks stock and applies the coupon and only then reduces stock. That order matters because a failed check must leave stock untouched.

```python
from dataclasses import dataclass, field


class OrderError(Exception):
    pass


class OutOfStock(OrderError):
    pass


@dataclass
class LineItem:
    name: str
    price_paise: int
    quantity: int


@dataclass
class Inventory:
    stock: dict[str, int] = field(default_factory=dict)


def place_order(inventory: Inventory, user_id: int, items: list[LineItem], coupon: str | None = None) -> dict:
    if not items:
        raise OrderError("Order must contain at least one item")
    for item in items:
        if inventory.stock.get(item.name, 0) < item.quantity:
            raise OutOfStock(f"Not enough {item.name} in stock")
    total = sum(i.price_paise * i.quantity for i in items)
    if coupon == "FIRST50" and total >= 30000:
        total -= 5000
    for item in items:
        inventory.stock[item.name] -= item.quantity
    return {"user_id": user_id, "total_paise": total}
```

The router in router.py stays thin. Both the normal endpoint and the background import call the same place_order function.

```python
from fastapi import BackgroundTasks, FastAPI, HTTPException
from pydantic import BaseModel

from orders_service import Inventory, LineItem, OrderError, OutOfStock, place_order

inventory = Inventory(stock={"Veg Biryani": 5, "Lassi": 10})
app = FastAPI()


class LineItemIn(BaseModel):
    name: str
    price_paise: int
    quantity: int


class OrderIn(BaseModel):
    user_id: int
    items: list[LineItemIn]
    coupon: str | None = None


def to_items(payload: OrderIn) -> list[LineItem]:
    return [LineItem(**i.model_dump()) for i in payload.items]


@app.post("/orders", status_code=201)
def create_order(payload: OrderIn):
    try:
        return place_order(inventory, payload.user_id, to_items(payload), payload.coupon)
    except OutOfStock as e:
        raise HTTPException(status_code=409, detail=str(e))
    except OrderError as e:
        raise HTTPException(status_code=400, detail=str(e))


def import_order(payload: OrderIn):
    try:
        place_order(inventory, payload.user_id, to_items(payload), payload.coupon)
    except OrderError as e:
        print("Import skipped:", e)


@app.post("/orders/import", status_code=202)
def queue_import(payload: OrderIn, background_tasks: BackgroundTasks):
    background_tasks.add_task(import_order, payload)
    return {"queued": True}
```

The in memory Inventory keeps the example short. In a real app the service would read and update stock through a repository inside one database transaction with a row lock so two orders cannot take the last plate at the same time.

---

## 7. Libraries & Ecosystem

- Plain Python functions and dataclasses. A service needs no framework.
- Pydantic models at the router edge to validate input before it reaches the service.
- FastAPI APIRouter and BackgroundTasks as two of the callers.
- The repositories from the previous topic for data access.
- Pytest for direct service tests that need no HTTP.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Every entry point applies the same rules so behaviour stays consistent.
- Rules are tested with fast direct calls.
- Routers stay short and readable.
- Changing a rule means editing one function.

### 8.2 Limitations

- A tiny app with simple CRUD gains little and gets extra files.
- Services can grow into huge god classes if every rule for a domain lands in one file. Split them by use case when that happens.
- Without discipline HTTP details leak back in. HTTPException in a service is the usual sign.

### 8.3 Alternatives to consider

For a tiny app with a few CRUD endpoints logic in the router is fine. Some teams write one small class per use case such as PlaceOrder and CancelOrder instead of one large service module. Both follow the same rule that business logic sits apart from HTTP.

---

## 9. Best Practices

- Put every business rule in the service layer and nowhere else.
- Raise domain exceptions and map them to HTTP in the router or in a global exception handler.
- Do all checks before any write so a failure leaves data unchanged.
- Keep money in integer paise or Decimal and never in float.
- Test every rule with direct calls to the service.

---

## 10. Real Company Usage

The service layer is a standard idea in backend design. Martin Fowler describes it as the Service Layer pattern in Patterns of Enterprise Application Architecture. Spring apps in Java mark these classes with the Service annotation.

In FastAPI projects the service layer is a convention you choose. Public codebases such as Netflix Dispatch keep a service.py in each domain folder next to the API views which is the same layout this module has been building.

---

## 11. Hands-on Project

Save the two files from section 6 as orders_service.py and router.py. Then run this script next to them. It calls the endpoint and the background import and the service directly.

```python
from fastapi.testclient import TestClient

from orders_service import Inventory, LineItem, OutOfStock, place_order
from router import app, inventory

client = TestClient(app)
order = {
    "user_id": 1,
    "items": [{"name": "Veg Biryani", "price_paise": 18000, "quantity": 2}],
    "coupon": "FIRST50",
}
print(client.post("/orders", json=order).json())
print(client.post("/orders/import", json=order).json())
response = client.post("/orders", json=order)
print(response.status_code, response.json()["detail"], inventory.stock["Veg Biryani"])

local = Inventory(stock={"Lassi": 1})
try:
    place_order(local, 2, [LineItem("Lassi", 6000, 3)])
except OutOfStock as e:
    print("Direct call rejected:", e)
```

Output:

```text
{'user_id': 1, 'total_paise': 31000}
{'queued': True}
409 Not enough Veg Biryani in stock 1
Direct call rejected: Not enough Lassi in stock
```

The first order takes 2 of the 5 biryanis. The background import takes 2 more. The third order needs 2 but only 1 is left so the same rule rejects it. Now change the coupon rule in orders_service.py and watch both the endpoint and the import follow it with no other edits.

---

## 12. Production Tips & Debugging

- If the API and a job give different results check whether both really call the same service function.
- If a service needs the Request object pass the specific value it needs such as the user id instead.
- If an error leaves stock or balance half updated move all checks before the first write or wrap the writes in one transaction.
- If a router function is longer than about ten lines look for logic to move down.

> **Common mistake**
> 
> Copying validation rules into a background job or import script instead of calling the service. The copies look identical on day one. A few months later one of them has changed and customers get different results depending on how their order arrived.

---

## 13. Summary

The service layer holds business rules in one place with no HTTP inside. Every entry point calls the same functions so rules are applied the same way everywhere.

- Keep routers thin and map domain exceptions to status codes there.
- Check everything before writing and keep money out of float.
- Reuse one service function from endpoints and jobs and scripts and tests.
- The next topic covers Error Handling and brings exceptions and handlers and logging together into one consistent strategy.

