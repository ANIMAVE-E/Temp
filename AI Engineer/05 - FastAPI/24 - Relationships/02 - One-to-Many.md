# One-to-Many

*AI Engineer › FastAPI › Relationships* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/one-to-many

The previous topic paired each row with at most one row on the other side. One-to-many is the far more common pattern. One record on one side connects to many records on the other side. One user places many orders.

The mechanics are almost the same as one-to-one. The foreign key still lives on the dependent table. It is simply not unique so many rows can point at the same parent.

![One User connected to many Orders a one-to-many relationship](../images/one-to-many/1786059318278-302935135.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Think of a food delivery app in Hyderabad. The team needed an order history screen that lists every order a customer has placed. Some customers had placed hundreds. A foreign key user_id on the orders table pointing back to users made this natural. One query filtered by user_id returned the whole history. The ORM relationship let the code read it as user.orders.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Most real data has this shape. One customer has many orders. One blog post has many comments. One author writes many articles. Copying the parent details into every child row wastes space and goes out of date the moment the parent changes.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A one-to-many relationship stores the parent once and lets every child point at it. The database checks that every pointer is valid. SQLAlchemy gives you a list on the parent side and a single object on the child side.

---

## 2. Core Concepts

### 2.1 A non-unique foreign key

The foreign key column on the many side has no unique constraint. Several orders can carry the same user_id value. Adding index=True to that column is a good habit because almost every query on it filters or joins by user_id.

### 2.2 relationship on the one side returns a list

Without uselist=False relationship() returns a Python list on the parent side. user.orders is a list you can loop over and append to. On the child side order.user is a single User object because the foreign key points at exactly one parent.

### 2.3 Cascade behavior

Cascade settings decide what SQLAlchemy does to the children when you delete the parent. The default cascade is save-update and merge. With that default SQLAlchemy sets user_id to NULL on the loaded orders. If user_id is nullable=False the delete fails with an IntegrityError instead. Adding cascade="all, delete-orphan" deletes the orders along with the user. Pick one on purpose.

### 2.4 Querying from either direction

You can query from either direction. From a user you read user.orders to get the children. From an order you read order.user to get the parent. For filtering or paging it is usually better to query the Order table directly with a where clause on user_id.

| Side | Relationship Returns |
|---|---|
| One (User) | A list of related Orders |
| Many (Order) | A single related User |

### 2.5 The N+1 query problem

Relationships load lazily by default. Loading 50 users and reading user.orders on each one sends 1 query for the users and then 50 more queries for the orders. This is called the N+1 problem. Passing options(selectinload(User.orders)) to the query loads all the orders in one extra query. The hands-on project counts the queries so you can see the difference.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow modeling a one-to-many relationship**
> 
> - Add a foreign key column on the many side pointing at the one side and give it an index.
> - Define relationship() on the one side. It returns a list.
> - Define the matching relationship() on the many side with back_populates. It returns a single object.
> - Choose the cascade behaviour for deletes on purpose.
> - Read related records through either side and use selectinload when you loop over many parents.

![An Order table with a non-unique user_id foreign key many orders sharing one user](../images/one-to-many/1786059320113-474189620.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The first time you read user.orders SQLAlchemy sends a SELECT for the orders of that user. The result is cached in the session after that. This is cheap for one user and expensive inside a loop over many users.

![Accessing user.orders triggering a query fetching related rows](../images/one-to-many/1786059321752-404557386.png)

---

## 5. Examples

### 5.1 A simple example

A User with two orders. The orders are added through the list on the user and SQLAlchemy fills in user_id for each order. Money is stored as Numeric with Decimal values because Float can introduce rounding errors in rupee amounts.

```python
from decimal import Decimal
from sqlalchemy import create_engine, Column, Integer, String, Numeric, ForeignKey
from sqlalchemy.orm import declarative_base, relationship, Session

engine = create_engine("sqlite://")
Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String(50), unique=True, nullable=False)
    orders = relationship("Order", back_populates="user")

class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)
    total = Column(Numeric(10, 2), nullable=False)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    user = relationship("User", back_populates="orders")

Base.metadata.create_all(engine)

with Session(engine) as db:
    priya = User(username="priya")
    priya.orders.append(Order(total=Decimal("499.00")))
    priya.orders.append(Order(total=Decimal("1299.50")))
    db.add(priya)
    db.commit()

    print(len(priya.orders), [str(o.total) for o in priya.orders])
    first = priya.orders[0]
    print(first.user.username, first.user_id)

# Output:
# 2 ['499.00', '1299.50']
# priya 1

```

### 5.2 A slightly bigger example

A FastAPI endpoint that lists the orders for one user. It returns 404 for an unknown user. It queries the orders table directly with order_by so the result order is stable.

```python
from decimal import Decimal
from fastapi import FastAPI, Depends, HTTPException
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict
from sqlalchemy import create_engine, Column, Integer, String, Numeric, ForeignKey, select
from sqlalchemy.orm import declarative_base, relationship, sessionmaker, Session
from sqlalchemy.pool import StaticPool

engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
SessionLocal = sessionmaker(bind=engine)
Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String(50), unique=True, nullable=False)
    orders = relationship("Order", back_populates="user")

class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)
    total = Column(Numeric(10, 2), nullable=False)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    user = relationship("User", back_populates="orders")

Base.metadata.create_all(engine)

class OrderOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    total: Decimal

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

app = FastAPI()

@app.get("/users/{user_id}/orders", response_model=list[OrderOut])
def list_user_orders(user_id: int, db: Session = Depends(get_db)):
    if db.get(User, user_id) is None:
        raise HTTPException(status_code=404, detail="User not found")
    stmt = select(Order).where(Order.user_id == user_id).order_by(Order.id)
    return db.scalars(stmt).all()

with SessionLocal() as db:
    db.add(User(username="rahul", orders=[Order(total=Decimal("250.00")), Order(total=Decimal("780.00"))]))
    db.commit()

client = TestClient(app)
print(client.get("/users/1/orders").json())
print(client.get("/users/99/orders").status_code)

# Output:
# [{'id': 1, 'total': '250.00'}, {'id': 2, 'total': '780.00'}]
# 404

```

FastAPI returns the Decimal totals as strings in JSON so no precision is lost. Querying Order with a where clause also makes it easy to add pagination later in the Pagination & Filtering module.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Shops usually must keep old orders for tax and accounting even after a customer closes their account. So the Customer to Order relationship does not use delete cascade. Common designs either block the delete with a database rule or mark the customer as deleted with a flag. The order history stays intact and still points at a real customer row. The Foreign Keys topic shows how ON DELETE RESTRICT enforces this in the database.

---

## 6. Code Implementation

The two models with a list on the User side and a single parent on the Order side. The foreign key is indexed and required.

```python
from sqlalchemy import Column, Integer, String, Numeric, ForeignKey
from sqlalchemy.orm import declarative_base, relationship

Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String(50), unique=True, nullable=False)
    orders = relationship("Order", back_populates="user")

class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)
    total = Column(Numeric(10, 2), nullable=False)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    user = relationship("User", back_populates="orders")

# user.orders gives a list of every related Order
# order.user gives the single related User

```

---

## 7. Libraries & Ecosystem

- SQLAlchemy relationship() which handles one-to-many with no extra settings.
- selectinload and joinedload from sqlalchemy.orm for loading children without the N+1 problem.
- Database foreign key constraints that keep every user_id pointing at a real user.
- Pydantic response models that can nest a list of orders inside a user response.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Models the most common real relationship pattern with one simple foreign key.
- You can read the data from either side through the ORM.
- Cascade settings give you clear control over what happens to children on delete.

### 8.2 Limitations

- Reading user.orders loads every order for that user. A user with thousands of orders makes that slow.
- Lazy loading inside a loop causes the N+1 query problem.
- The wrong cascade setting can either fail deletes or wipe out rows you needed to keep.

### 8.3 Alternatives to consider

When a parent can have a very large number of children do not read the whole relationship list. Query the child table directly with a where clause and paginate it. The Pagination topic in a later module shows how.

---

## 9. Best Practices

- Decide the delete behaviour for every one-to-many link based on a real business rule.
- Index the foreign key column on the many side.
- Use selectinload when you need the children of many parents at once.
- Name the list side in the plural like orders and the single side in the singular like user.

---

## 10. Real Company Usage

Order history and comment threads and article authorship are among the most common one-to-many relationships in real applications. The SQLAlchemy documentation uses this exact parent and child pattern as its first relationship example.

Accounting rules in most countries including India require businesses to keep invoice records for years. That is why order tables usually block or avoid cascade delete from the customer side.

Comment systems usually cascade the other way. A comment has no meaning without its post so deleting the post deletes its comments.

---

## 11. Hands-on Project

This script creates three users with two orders each. It then counts SQL queries in two ways. The first loop reads user.orders lazily. The second uses selectinload. drop_all at the top resets the file database so the script can be run many times.

```python
from decimal import Decimal
from sqlalchemy import create_engine, event, Column, Integer, String, Numeric, ForeignKey, select
from sqlalchemy.orm import declarative_base, relationship, Session, selectinload

engine = create_engine("sqlite:///./otm_app.db")
Base = declarative_base()

queries = []
event.listen(engine, "before_cursor_execute", lambda *args: queries.append(1))

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String(50), unique=True, nullable=False)
    orders = relationship("Order", back_populates="user", order_by="Order.id")

class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)
    total = Column(Numeric(10, 2), nullable=False)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    user = relationship("User", back_populates="orders")

Base.metadata.drop_all(engine)
Base.metadata.create_all(engine)

with Session(engine) as db:
    for i, name in enumerate(["priya", "rahul", "ananya"], start=1):
        db.add(User(username=name, orders=[Order(total=Decimal(100 * i)), Order(total=Decimal(150 * i))]))
    db.commit()

with Session(engine) as db:
    queries.clear()
    for user in db.scalars(select(User)).all():
        total = sum(o.total for o in user.orders)
    print("lazy loading queries:", len(queries))

with Session(engine) as db:
    queries.clear()
    users = db.scalars(select(User).options(selectinload(User.orders))).all()
    for user in users:
        print(user.username, [str(o.total) for o in user.orders])
    print("selectinload queries:", len(queries))

# Output:
# lazy loading queries: 4
# priya ['100.00', '150.00']
# rahul ['200.00', '300.00']
# ananya ['300.00', '450.00']
# selectinload queries: 2

```

Run the script and compare it with the output above. Lazy loading needed 1 query for the users plus 1 per user. selectinload needed only 2 queries in total no matter how many users there are. Try adding ten more users and watch only the lazy number grow.

---

## 12. Production Tips & Debugging

- If child rows lose their user_id after a parent delete you are seeing the default cascade. Make the column nullable=False or set the cascade you actually want.
- If a list page is slow turn on echo=True on the engine and look for one query per row.
- Paginate large child lists by querying the child table instead of reading the full relationship.
- Confirm the foreign key constraint exists in the database and not only in the model.

> **Common mistake**
> 
> Leaving cascade behaviour at its default without thinking about it. The default quietly sets the foreign key to NULL on loaded children and leaves orphan rows behind.

---

## 13. Summary

A one-to-many relationship connects one parent to many children through a non-unique foreign key on the child table.

- The parent side returns a list and the child side returns a single object.
- Choose cascade behaviour on purpose and use selectinload to avoid N+1 queries.
- The next topic covers Many-to-Many where records on both sides connect to many records on the other side.

