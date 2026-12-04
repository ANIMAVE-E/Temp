# Unit Testing

*AI Engineer › FastAPI › Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/unit-testing-2

TestClient from the previous topic tests a whole endpoint. Unit testing goes narrower. It tests one piece of logic such as a single function on its own with no HTTP request and usually no real database.

This links back to the CRUD Operations topic in the Database module. Those functions took a session and plain values and returned plain results with nothing about HTTP inside them. That design is what makes them easy to unit test now.

![One isolated function tested alone no database no HTTP fast](../images/unit-testing-2/1786061150623-570456705.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A Chennai team had a pricing function with discount tiers and GST rules. They only tested it through the checkout endpoint so every failure meant digging through routing and validation and database code to find the cause. They then wrote unit tests that called the pricing function directly with twenty input rows. One row exposed a rounding bug at the tier boundary in under a second and the failure pointed straight at the function.

### 1.2 The business problem

> 💡 **The business problem**
> 
> When business logic is only tested through full endpoint calls a failure could come from any layer. Finding the real cause is slow and every test pays the cost of HTTP and database setup even when it only checks arithmetic.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A unit test calls one function with controlled inputs and checks its output. When it fails you know exactly which function broke. When it passes it took milliseconds.

---

## 2. Core Concepts

### 2.1 Testing a function in isolation

The test calls the function directly. Inputs are values you choose and the output is compared with an assert. No server or network or shared state is involved so the test gives the same answer every run.

### 2.2 Why this connects to earlier separation of concerns

In the Database module the CRUD functions such as create_user(db, email) took a session as an argument instead of reading the request. Because the session is passed in a test can pass a session for a throwaway in memory SQLite database. Endpoint code then stays a thin layer that calls these functions.

### 2.3 The testing pyramid

The testing pyramid says a suite should have many fast unit tests at the bottom and fewer integration tests in the middle and only a few slow end to end tests at the top. Each layer catches a different kind of bug. Unit tests catch logic bugs cheaply.

### 2.4 Mocking dependencies

When a function talks to something slow or external such as an SMS gateway or a payment API you pass in a stand in. unittest.mock.Mock records every call made on it so the test can check what would have been sent. return_value makes a mocked method return whatever the test needs.

| Test Type | What It Covers |
|---|---|
| Unit test | One function with its inputs and outputs and no external systems |
| Integration test | Several real pieces working together such as an endpoint and a database. Covered next |
| End to end test | The deployed system through its real network entry point |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing a unit test**
> 
> - Pick a function that holds real logic such as pricing or validation or a state change.
> - List normal inputs and boundary inputs and invalid inputs.
> - Call the function with each and assert on the exact output or the exception raised.
> - Replace any external dependency with a Mock or an in memory database.
> - Check the calls made on the mock when the side effect itself is the behaviour.

![A CRUD function from the Database module tested directly no FastAPI or database needed at all](../images/unit-testing-2/1786061152536-837199005.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Unit tests form the wide base of the pyramid. Integration tests sit above them and a few end to end tests sit at the top. Moving up each test covers more of the system but runs slower and points less precisely at the cause of a failure.

![The testing pyramid many fast unit tests fewer integration tests even fewer end-to-end tests](../images/unit-testing-2/1786061154174-367334259.png)

---

## 5. Examples

### 5.1 A simple example

A shipping charge rule tested with parametrize. The rows include the exact 1 kg boundary and a value just above it.

```python
import math
import pytest

def shipping_charge(weight_kg: float, express: bool = False) -> int:
    if weight_kg <= 0:
        raise ValueError("weight must be positive")
    base = 50 if weight_kg <= 1 else 50 + 20 * math.ceil(weight_kg - 1)
    return base * 2 if express else base

@pytest.mark.parametrize("weight, express, expected", [
    (0.5, False, 50),
    (1, False, 50),
    (1.2, False, 70),
    (3, False, 90),
    (3, True, 180),
])
def test_shipping_charge(weight, express, expected):
    assert shipping_charge(weight, express) == expected

def test_zero_weight_is_rejected():
    with pytest.raises(ValueError):
        shipping_charge(0)
```

pytest -q reports 6 passed. The rows for 1 kg and 1.2 kg are the most valuable because off by one mistakes hide at boundaries.

### 5.2 A slightly bigger example

CRUD functions tested against an in memory SQLite database. The URL sqlite:// with nothing after it creates a fresh database in memory for each fixture call.

```python
import pytest
from sqlalchemy import String, create_engine
from sqlalchemy.orm import DeclarativeBase, Mapped, Session, mapped_column

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True)
    email: Mapped[str] = mapped_column(String(100), unique=True)

def create_user(db: Session, email: str) -> User:
    user = User(email=email.lower())
    db.add(user)
    db.commit()
    db.refresh(user)
    return user

def get_user_by_email(db: Session, email: str) -> User | None:
    return db.query(User).filter(User.email == email.lower()).first()

@pytest.fixture
def db():
    engine = create_engine("sqlite://")
    Base.metadata.create_all(engine)
    with Session(engine) as session:
        yield session

def test_create_user_lowercases_email(db):
    user = create_user(db, "Asha@Example.com")
    assert user.id == 1
    assert user.email == "asha@example.com"

def test_lookup_is_case_insensitive(db):
    create_user(db, "ravi@example.com")
    assert get_user_by_email(db, "RAVI@example.com") is not None
    assert get_user_by_email(db, "nobody@example.com") is None
```

Both tests pass and each gets an empty database so the first user always has id 1. Strictly this touches a real database engine so some teams call it a narrow integration test. The point is that it tests one function quickly and in isolation from HTTP.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Libraries that handle money and time such as python-dateutil and the decimal module tests in CPython are made mostly of small unit tests with many edge cases. Payment teams follow the same idea for interest and fee logic where one rounding mistake repeats across lakhs of transactions.

---

## 6. Code Implementation

The pricing function now rejects a negative quantity. A second function uses an SMS client which the tests replace with a Mock and then check exactly what would have been sent.

```python
from unittest.mock import Mock

def calculate_total(price: float, quantity: int, discount_percent: float = 0) -> float:
    if quantity < 0:
        raise ValueError("quantity cannot be negative")
    subtotal = price * quantity
    return subtotal * (1 - discount_percent / 100)

def notify_if_large(order_total: float, sms_client) -> bool:
    if order_total >= 10000:
        sms_client.send(to="+919800000000", text=f"Large order of Rs {order_total:.0f}")
        return True
    return False

def test_calculate_total_no_discount():
    assert calculate_total(10, 3) == 30

def test_calculate_total_with_discount():
    assert calculate_total(10, 3, discount_percent=10) == 27.0

def test_calculate_total_zero_quantity():
    assert calculate_total(10, 0) == 0

def test_large_order_sends_sms():
    sms = Mock()
    assert notify_if_large(12000, sms) is True
    sms.send.assert_called_once_with(to="+919800000000", text="Large order of Rs 12000")

def test_small_order_sends_nothing():
    sms = Mock()
    assert notify_if_large(500, sms) is False
    sms.send.assert_not_called()
```

pytest -q reports 5 passed. assert_called_once_with fails if the message text or phone number changes and assert_not_called proves small orders send nothing.

---

## 7. Libraries & Ecosystem

- pytest from the earlier topics which runs these tests.
- unittest.mock from the standard library with Mock and MagicMock and patch.
- pytest-mock which offers the same tools through a mocker fixture.
- In memory SQLite through SQLAlchemy for testing CRUD functions quickly.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Runs in milliseconds with no server or network.
- A failure points at one function so the bug is easy to find.
- Pushes you towards small functions that take their dependencies as arguments which is the same CRUD style from the Database module.

### 8.2 Limitations

- It cannot catch wiring mistakes between pieces. That needs integration tests covered next.
- Heavy mocking can make tests pass while the real system is broken. A mock only knows what you told it.
- Testing trivial getters or framework code adds maintenance without catching bugs.

### 8.3 Alternatives to consider

Integration testing in the next topic checks that the pieces work together. The two are complements and a healthy suite needs both.

---

## 9. Best Practices

- Unit test business rules thoroughly including boundary and invalid inputs.
- Keep logic out of endpoint functions so it can be tested without HTTP.
- Pass dependencies in as arguments instead of creating them inside the function so tests can swap them.
- Mock only things that are slow or external or costly. Do not mock the code you are testing.

---

## 10. Real Company Usage

Martin Fowler's article on the practical test pyramid is a widely read reference for the many unit tests and few end to end tests idea.

The pytest documentation and the unittest.mock section of the Python documentation show the Mock and assert_called_once_with patterns used here.

Many teams ask in code review that new business logic comes with unit tests that cover its edge cases.

---

## 11. Hands-on Project

An order service that depends on a repository object. The tests use a Mock repository so no database is needed. Save the first block as orders_service.py and the second as test_orders_service.py.

```python
from dataclasses import dataclass

@dataclass
class Product:
    id: int
    price: float
    stock: int

class OutOfStock(Exception):
    pass

def place_order(repo, product_id: int, quantity: int, coupon_percent: float = 0) -> dict:
    if quantity <= 0:
        raise ValueError("quantity must be at least 1")
    product = repo.get_product(product_id)
    if product is None:
        raise LookupError(f"product {product_id} not found")
    if product.stock < quantity:
        raise OutOfStock(f"only {product.stock} left")
    total = round(product.price * quantity * (1 - coupon_percent / 100), 2)
    repo.reduce_stock(product_id, quantity)
    return {"product_id": product_id, "quantity": quantity, "total": total}
```

```python
from unittest.mock import Mock
import pytest
from orders_service import OutOfStock, Product, place_order

@pytest.fixture
def repo():
    fake = Mock()
    fake.get_product.return_value = Product(id=7, price=250.0, stock=5)
    return fake

def test_order_total_and_stock_update(repo):
    result = place_order(repo, 7, 2, coupon_percent=10)
    assert result == {"product_id": 7, "quantity": 2, "total": 450.0}
    repo.reduce_stock.assert_called_once_with(7, 2)

def test_out_of_stock_does_not_touch_stock(repo):
    with pytest.raises(OutOfStock, match="only 5 left"):
        place_order(repo, 7, 6)
    repo.reduce_stock.assert_not_called()

def test_unknown_product(repo):
    repo.get_product.return_value = None
    with pytest.raises(LookupError):
        place_order(repo, 99, 1)

@pytest.mark.parametrize("quantity", [0, -3])
def test_bad_quantity_is_rejected_before_any_lookup(repo, quantity):
    with pytest.raises(ValueError):
        place_order(repo, 7, quantity)
    repo.get_product.assert_not_called()
```

Run pytest -q and confirm 5 passed. The tests check that out of stock orders never reduce stock and that bad quantities are rejected before any lookup. Try moving the quantity check below get_product and rerun. The two parametrized tests fail on assert_not_called which shows the order of checks is now tested too.

---

## 12. Production Tips & Debugging

- If a bug is hard to locate through an endpoint test write a unit test for the function you suspect.
- If a mocked test passes but production fails check the mock returns the same shape as the real dependency.
- Use pytest -k with part of a test name to rerun just the failing unit tests while you fix them.

> **Common mistake**
> 
> Testing complex business logic only through full endpoint tests. Each failure then needs digging through routing and validation and database layers to find a bug that a focused unit test would have pointed at directly.

---

## 13. Summary

Unit testing checks one piece of logic directly with controlled inputs and stand ins for external systems so tests are fast and failures are precise.

- Functions that take their dependencies as arguments such as the CRUD pattern are easy to unit test.
- Use parametrize for many inputs and Mock for external calls.
- The next topic covers Integration Testing which checks that the pieces work correctly together.

