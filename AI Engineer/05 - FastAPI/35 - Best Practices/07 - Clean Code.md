# Clean Code

*AI Engineer › FastAPI › Best Practices* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/clean-code

Every module in this course quietly followed a few clean code habits. Functions had type hints. Data shapes were Pydantic models instead of raw dicts. Functions stayed small and did one job. This topic makes those habits explicit so you can apply them on purpose in your own FastAPI projects.

FastAPI rewards clean code more than most frameworks. In Flask a type hint is only documentation. In FastAPI the same hint decides how a request is parsed and validated and what appears in the generated OpenAPI docs. Clean code here is not only about looks. It changes how the API behaves.

![Type hints and Pydantic models making code self documenting and easier for anyone to read and trust](../images/clean-code/1786062419127-940996719.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A fresher joins a Bengaluru startup that runs its food ordering API on FastAPI. On day one she opens the orders module. Every function has typed parameters and a typed return value. Every request body is a Pydantic model with clear field names like price and quantity. Function names say exactly what they do such as calculate_order_total. By day three she ships a small fix to the GST calculation with confidence because the code told her what each piece expected and returned.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Unclear code slows down every future change. When a function takes a raw dict called data the next developer has to read every line or run the code to find out which keys it needs. Bugs hide in those guesses. A missing key or a string where a number was expected only shows up in production as a 500 error.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Clean and well typed code is easier to read and safer to change. In FastAPI the same type hints that help humans also drive request validation and the Swagger docs. So one habit gives you readable code and correct validation and accurate documentation together.

---

## 2. Core Concepts

### 2.1 Type hints everywhere

Give every function parameter and return value a type. A signature like def calculate_order_total(item: OrderItem) -> float tells the reader what goes in and what comes out without reading the body. Editors use these hints for autocomplete. Static type checkers like mypy or pyright use them to catch mismatches before the code runs. Modern Python lets you write list[OrderItem] and str | None directly without importing List or Optional from typing.

### 2.2 Pydantic models over raw dicts

A Pydantic model from the earlier Pydantic module states the shape of the data in one place and validates it on creation. A raw dict accepts anything. If a client sends price as the text two fifty a dict happily carries it deep into your code. A model rejects it at the edge with a clear 422 error that names the bad field.

### 2.3 Clear descriptive naming

A name should describe what a value means not its type. validated_order says far more than data or obj. Functions should be named for what they do such as calculate_order_total or send_refund_email. Follow PEP 8 conventions: snake_case for functions and variables and PascalCase for classes like OrderItem. Constants such as GST_RATE go in UPPER_CASE so nobody hardcodes 0.18 in five places.

### 2.4 Small focused functions

A function that does one clear thing is easier to test and reuse and understand. A route handler in particular should stay thin. It receives the validated model and calls a service function and returns the result. The service layer and repository pattern from the previous topics are the same idea applied at the level of whole files.

| Practice | Benefit |
|---|---|
| Type hints everywhere | Catches mismatches early and documents intent |
| Pydantic models over dicts | Validation at the edge and one clear data shape |
| Clear naming | Intent is obvious at a glance |
| Small focused functions | Easy to unit test and reuse |
| Named constants | One place to change a value like GST_RATE |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow for writing clean FastAPI code**
> 
> - Type every function parameter and return value.
> - Use a Pydantic model wherever data has a defined shape.
> - Name functions and variables after their purpose.
> - Keep each function focused on one responsibility and keep route handlers thin.
> - Run a formatter and a type checker so these rules are checked automatically.

![A vague name like data being unclear while a clear name like validated_order is obvious](../images/clean-code/1786062421243-214030098.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

One large function that parses input and applies discounts and adds tax and formats a response is hard to test because every test must go through all of it. Splitting it into small named functions lets you test each rule on its own and reuse it elsewhere such as in a background job or an admin script.

![One large function being hard to test and reuse while several small focused functions are easy to test and reuse](../images/clean-code/1786062422887-502149853.png)

---

## 5. Examples

### 5.1 A simple example

The untyped function below multiplies whatever it receives. When a client sends the price as the string 250 Python repeats the string instead of doing maths. The typed version converts valid input and rejects bad input with a clear error.

```python
from pydantic import BaseModel, ValidationError


def process(data):
    return data["price"] * data["qty"]


print(process({"price": "250", "qty": 2}))


class OrderItem(BaseModel):
    price: float
    quantity: int


def calculate_order_total(item: OrderItem) -> float:
    return item.price * item.quantity


print(calculate_order_total(OrderItem(price="250", quantity=2)))

try:
    OrderItem(price="two fifty", quantity=2)
except ValidationError as error:
    print(error.errors()[0]["loc"], error.errors()[0]["type"])
```

Output: the first print shows 250250 because Python repeated the string. The typed version prints 500.0 since Pydantic converted the valid string 250 into a float. The last line prints ('price',) float_parsing which tells you exactly which field failed and why.

### 5.2 A slightly bigger example

Here one function handle does everything with a raw dict and magic numbers. The refactored version splits the same logic into subtotal and coupon_discount and add_gst and order_total. Both return the same answer but each new piece can now be tested and reused on its own.

```python
def handle(o):
    t = 0
    for i in o["items"]:
        t += i["price"] * i["qty"]
    if o.get("coupon") == "FIRST10":
        t = t - t * 0.1
    return round(t * 1.18, 2)


from pydantic import BaseModel, Field

GST_RATE = 0.18
COUPON_DISCOUNTS = {"FIRST10": 0.10}


class OrderItem(BaseModel):
    price: float = Field(gt=0)
    quantity: int = Field(gt=0)


class Order(BaseModel):
    items: list[OrderItem]
    coupon_code: str | None = None


def subtotal(order: Order) -> float:
    return sum(item.price * item.quantity for item in order.items)


def coupon_discount(coupon_code: str | None, amount: float) -> float:
    rate = COUPON_DISCOUNTS.get(coupon_code or "", 0.0)
    return amount * rate


def add_gst(amount: float) -> float:
    return round(amount * (1 + GST_RATE), 2)


def order_total(order: Order) -> float:
    amount = subtotal(order)
    amount -= coupon_discount(order.coupon_code, amount)
    return add_gst(amount)


raw = {"items": [{"price": 499, "qty": 2}, {"price": 199, "qty": 1}], "coupon": "FIRST10"}
print("Old function:", handle(raw))

order = Order(
    items=[OrderItem(price=499, quantity=2), OrderItem(price=199, quantity=1)],
    coupon_code="FIRST10",
)
print("New function:", order_total(order))
print("Discount alone:", coupon_discount("FIRST10", 1000))
```

Output: both functions print 1271.21 and the last line prints 100.0. The refactored version needs more lines but every rule now has a name. Changing the GST rate or adding a new coupon touches one small place.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Many open source Python projects enforce these habits in CI rather than by memory. FastAPI itself is fully type annotated and its repository runs mypy and the Ruff linter on every pull request. Teams copy this setup so a pull request with missing type hints or unused imports fails automatically before a reviewer even looks at it.

---

## 6. Code Implementation

Comparing hard to read code with its clean well typed equivalent.

```python
# Hard to read
def process(data):
    if data["type"] == "order":
        return data["price"] * data["qty"]

# Clean and typed
from pydantic import BaseModel

class OrderItem(BaseModel):
    price: float
    quantity: int

def calculate_order_total(item: OrderItem) -> float:
    return item.price * item.quantity
```

The first function hides three problems. You cannot tell which keys data needs. It silently returns None when type is not order. And it multiplies whatever it receives. The clean version answers all three in its signature: it takes an OrderItem and always returns a float.

---

## 7. Libraries & Ecosystem

- Python type hints: the foundation this whole practice builds on.
- Pydantic from the earlier Pydantic module for validated data shapes.
- mypy or pyright to catch type mismatches before the code runs.
- Ruff as a fast linter and formatter that also enforces PEP 8 naming and import order.
- pre-commit to run these checks automatically before every commit.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Faster onboarding for new team members reading well typed and clearly named code.
- Bugs are caught earlier through type checking and Pydantic validation.
- FastAPI turns the same types into accurate request validation and OpenAPI docs.

### 8.2 Limitations

- Writing thorough type hints takes a little more time upfront.
- Splitting code into too many tiny functions can scatter logic that reads better together.
- Cleaning up messy legacy code takes steady deliberate effort over many pull requests.

### 8.3 Alternatives to consider

There is no real alternative to readable code. The choice is only how strictly to enforce it. A small team can start with type hints and Ruff. A larger team can add mypy in strict mode and make CI fail on any untyped function.

---

## 9. Best Practices

- Type every function parameter and return value.
- Use a Pydantic model wherever data has a defined shape.
- Name things after their purpose not their type or a vague placeholder.
- Keep route handlers thin and move business rules into service functions.
- Replace magic numbers like 0.18 with named constants like GST_RATE.

---

## 10. Real Company Usage

FastAPI and Pydantic are both fully type annotated codebases. Their public repositories run linting and type checks in CI on every pull request which makes them good references for how a clean Python project is set up.

Static type checkers are widely used in Python teams. Dropbox has written publicly about checking millions of lines of Python with mypy and Meta built and open sourced its own checker Pyre for its Python code.

Formatters and linters such as Black and Ruff are common in modern Python projects so that style debates disappear from code review and reviewers can focus on logic.

---

## 11. Hands-on Project

Refactor a dict based endpoint into clean typed code with a response model and then test it with TestClient.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field


class OrderItem(BaseModel):
    price: float = Field(gt=0)
    quantity: int = Field(gt=0)


class OrderTotal(BaseModel):
    total: float


def calculate_order_total(item: OrderItem) -> float:
    return item.price * item.quantity


app = FastAPI()


@app.post("/order-total", response_model=OrderTotal)
def get_order_total(item: OrderItem) -> OrderTotal:
    return OrderTotal(total=calculate_order_total(item))


client = TestClient(app)
print(client.post("/order-total", json={"price": 250, "quantity": 2}).json())
bad = client.post("/order-total", json={"price": -5, "quantity": 2})
print(bad.status_code, bad.json()["detail"][0]["msg"])
```

Run the file. The first call returns a total of 500.0. The second call sends a negative price and FastAPI returns 422 with a message that names the problem. Then open the /docs page with uvicorn and notice that the request and response shapes there come straight from OrderItem and OrderTotal.

---

## 12. Production Tips & Debugging

- If new engineers struggle to understand a function quickly improve its name or add type hints.
- Run mypy or pyright in CI so type mismatches fail the build automatically.
- Split a growing function into smaller named pieces once it handles more than one concern.
- Use Ruff with a pre-commit hook so formatting never needs a review comment.

> **Common mistake**
> 
> Passing raw untyped dicts through a codebase instead of Pydantic models. You lose validation at the edge and you lose the self documenting shape that a model gives you for free.

---

## 13. Summary

Clean and well typed code is easier to read and safer to change. FastAPI rewards this discipline because its validation and documentation are built on the same type hints.

- Type every function and use Pydantic models for real data shapes and name things clearly.
- Keep functions small and route handlers thin and let tools like Ruff and mypy enforce the rules.
- The next and final topic is the Production Checklist which reviews everything before a real launch.

