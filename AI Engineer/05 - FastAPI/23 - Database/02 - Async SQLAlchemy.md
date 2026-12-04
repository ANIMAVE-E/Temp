# Async SQLAlchemy

*AI Engineer › FastAPI › Database* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/async-sqlalchemy

The Async Programming module showed that async helps I/O-bound work. A database query is a textbook example. Your code sends SQL over the network and then sits idle until the server replies. This topic applies that idea to SQLAlchemy.

Async SQLAlchemy lets an async def endpoint await its queries. While one request waits on the database the event loop serves other requests. All of them share one connection pool managed by the async engine.

![An async def endpoint using AsyncSession database queries awaited](../images/async-sqlalchemy/1786058911743-532576065.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Picture a food ordering API during the lunch rush. Each request runs two or three queries and every query waits about 20 ms on the database. With a sync session each waiting query holds a worker thread. Once all threads are busy new requests queue up even though the CPU is mostly idle. Moving the hot endpoints to AsyncSession lets one process keep hundreds of requests in flight because a waiting query no longer holds anything except a pooled connection.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A synchronous query blocks the thread that runs it until the database answers. Under heavy concurrent load the number of threads becomes the limit on throughput long before the CPU or the database is busy.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Async SQLAlchemy lets each query be awaited. The event loop moves on to other requests while the database works so one process can serve far more concurrent I/O-bound requests.

---

## 2. Core Concepts

### 2.1 AsyncSession versus Session

AsyncSession is the async counterpart of the regular Session. Methods that talk to the database are coroutines and must be awaited: execute, scalars, get, commit, rollback, refresh, flush and delete. Methods that only stage work in memory such as add and add_all stay normal calls. Query building with select() is exactly the same as in the sync SQLAlchemy topic.

### 2.2 An async-compatible database driver

create_async_engine needs a driver written for asyncio. The URL names it: postgresql+asyncpg or postgresql+psycopg for PostgreSQL, mysql+aiomysql or mysql+asyncmy for MySQL and sqlite+aiosqlite for SQLite. Passing a sync driver URL such as plain postgresql:// raises an error at engine creation instead of silently blocking. SQLAlchemy also needs the greenlet package for its async layer. Installing sqlalchemy[asyncio] pulls it in.

### 2.3 An async get_db dependency

The yield dependency pattern stays the same. It becomes an async generator that opens an AsyncSession with async with and yields it. The session is closed automatically when the request finishes. Create the factory with async_sessionmaker and expire_on_commit=False. Otherwise every attribute expires after commit and reading user.id later would need another hidden query which async code cannot run implicitly.

### 2.4 When it matters most

Async pays off when many requests spend most of their time waiting on the database at the same moment. A low-traffic internal tool or a CPU-heavy endpoint gains little. The whole request path must also be async. One blocking call such as requests.get or time.sleep inside an async def endpoint freezes the event loop for everyone.

### 2.5 No hidden lazy loading

In sync SQLAlchemy reading user.orders quietly runs a query the first time you touch it. AsyncSession cannot run I/O from a plain attribute access so the same line fails with a MissingGreenlet error. Load related rows up front with an eager loader such as selectinload or use the AsyncAttrs mixin and await user.awaitable_attrs.orders. The Relationships module uses this a lot.

| Session Type | Query Behavior |
|---|---|
| Session (sync) | Blocks the calling thread while waiting |
| AsyncSession | Awaits and frees the event loop while waiting |
| add() and add_all() | Plain calls in both because they only stage objects |
| Lazy loaded relationship | Works in Session but fails in AsyncSession unless eager loaded |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using Async SQLAlchemy**
> 
> - Install SQLAlchemy with the asyncio extra and an async driver such as asyncpg or aiosqlite.
> - Create an async engine with create_async_engine and a session factory with async_sessionmaker.
> - Create tables at startup with await conn.run_sync(Base.metadata.create_all) inside the lifespan handler.
> - Write an async get_db dependency that yields an AsyncSession.
> - Await every execute, get, commit and refresh call inside async endpoints.
> - Dispose of the engine on shutdown with await engine.dispose().

![A sync Session blocking during a query an AsyncSession freeing the event loop while waiting](../images/async-sqlalchemy/1786058913805-127743459.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Async SQLAlchemy helps most when many requests wait on the database at once. A low-traffic application does fine with sync SQLAlchemy because FastAPI already runs sync endpoints in a thread pool.

![High concurrent load with many database calls benefiting from async SQLAlchemy low traffic simple apps being fine with sync too](../images/async-sqlalchemy/1786058915508-363601918.png)

---

## 5. Examples

### 5.1 A simple example

An async engine and AsyncSession factory. The script creates a table through run_sync then inserts and reads one user. It uses in-memory SQLite through aiosqlite so you can run it without a database server.

```python
import asyncio
from sqlalchemy import Integer, String, select
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column

engine = create_async_engine("sqlite+aiosqlite:///:memory:")
SessionLocal = async_sessionmaker(engine, expire_on_commit=False)

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    username: Mapped[str] = mapped_column(String(50), unique=True)

async def main():
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    async with SessionLocal() as session:
        session.add(User(username="ananya"))
        await session.commit()
        result = await session.execute(select(User))
        print([u.username for u in result.scalars()])
    await engine.dispose()

asyncio.run(main())

```

Output: ['ananya']. Note that session.add is not awaited while commit and execute are.

### 5.2 A slightly bigger example

An async endpoint that reads one row by primary key through an injected AsyncSession. await db.get returns the object or None so the endpoint can turn a missing row into a 404.

```python
from fastapi import FastAPI, Depends, HTTPException
from sqlalchemy import String
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker, AsyncSession
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column

engine = create_async_engine("sqlite+aiosqlite:///:memory:")
SessionLocal = async_sessionmaker(engine, expire_on_commit=False)

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True)
    username: Mapped[str] = mapped_column(String(50), unique=True)

async def get_db():
    async with SessionLocal() as session:
        yield session

app = FastAPI()

@app.get("/users/{user_id}")
async def read_user(user_id: int, db: AsyncSession = Depends(get_db)):
    user = await db.get(User, user_id)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")
    return {"id": user.id, "username": user.username}

# GET /users/1  -> {"id": 1, "username": "ananya"}
# GET /users/99 -> 404 {"detail": "User not found"}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common production shape on FastAPI is to keep the async engine as a module level object created once per process. The pool size is tuned so that workers multiplied by pool_size plus max_overflow stays under the database connection limit. Endpoints that return related data use selectinload so that no lazy load is ever attempted. Teams usually migrate the busiest read endpoints first and measure p95 latency under a load test before and after.

---

## 6. Code Implementation

A PostgreSQL setup with asyncpg using the SQLAlchemy 2.0 typed models. The URL comes from an environment variable and a Pydantic response model controls which fields leave the API. This needs a running PostgreSQL server and the asyncpg package.

```python
import os
from fastapi import FastAPI, Depends
from pydantic import BaseModel, ConfigDict
from sqlalchemy import String, select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column

DATABASE_URL = os.getenv("DATABASE_URL", "postgresql+asyncpg://user:pass@localhost/mydb")
engine = create_async_engine(DATABASE_URL, pool_size=10, max_overflow=5, pool_pre_ping=True)
SessionLocal = async_sessionmaker(engine, expire_on_commit=False)

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True)
    username: Mapped[str] = mapped_column(String(50), unique=True)

class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    username: str

async def get_db():
    async with SessionLocal() as session:
        yield session

app = FastAPI()

@app.get("/users", response_model=list[UserOut])
async def list_users(db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(User).order_by(User.id).limit(100))
    return result.scalars().all()

```

---

## 7. Libraries & Ecosystem

- SQLAlchemy asyncio extension providing create_async_engine, AsyncSession, async_sessionmaker and AsyncAttrs. Install it with pip install "sqlalchemy[asyncio]".
- asyncpg the most widely used async driver for PostgreSQL. psycopg version 3 also supports async through the postgresql+psycopg URL.
- aiomysql or asyncmy for MySQL and aiosqlite for SQLite.
- SQLModel by the author of FastAPI which builds on SQLAlchemy and Pydantic and can use the same async engine.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Handles high concurrent database-bound load with fewer threads and less memory than a sync session.
- Composes naturally with async endpoints and other async libraries such as httpx already covered in this course.
- Uses the same select() query syntax as sync SQLAlchemy 2.0 so the learning curve is small.

### 8.2 Limitations

- Needs an async driver and the greenlet package and every database call needs an explicit await.
- Lazy loading of relationships does not work implicitly so related data must be eager loaded.
- Gives little benefit for low-traffic or CPU-bound endpoints and one blocking call can still stall the whole event loop.

### 8.3 Alternatives to consider

For a simple low-traffic application sync SQLAlchemy from the previous topic remains a perfectly valid and simpler choice. FastAPI runs plain def endpoints in a thread pool so sync database code does not block the event loop.

---

## 9. Best Practices

- Adopt Async SQLAlchemy for high-concurrency database-heavy services and keep the whole request path async.
- Create the async engine once per process and dispose of it in the lifespan shutdown.
- Use async_sessionmaker with expire_on_commit=False and eager load relationships with selectinload.
- Never call blocking libraries such as requests or time.sleep inside async def endpoints.

---

## 10. Real Company Usage

SQLAlchemy added the asyncio extension in version 1.4 and made it a stable first class part of 2.0. The official SQLAlchemy documentation has a dedicated asyncio guide that most FastAPI projects follow.

Open source FastAPI libraries such as FastAPI Users ship async SQLAlchemy database adapters so that authentication tables can be read with AsyncSession.

Migrations from sync to async SQLAlchemy are usually driven by measured bottlenecks under concurrent load rather than adopted by default. Many services keep sync SQLAlchemy because their traffic never needs more.

---

## 11. Hands-on Project

Here is a complete async app with a lifespan handler that creates the table, a create endpoint that handles duplicate usernames and a list endpoint with a response model. It defaults to in-memory SQLite through aiosqlite so you can run it with python as a script. Install fastapi, httpx, aiosqlite and sqlalchemy[asyncio] first.

```python
import os
from contextlib import asynccontextmanager
from fastapi import FastAPI, Depends, HTTPException
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict
from sqlalchemy import String, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column

DATABASE_URL = os.getenv("DATABASE_URL", "sqlite+aiosqlite:///:memory:")
engine = create_async_engine(DATABASE_URL)
SessionLocal = async_sessionmaker(engine, expire_on_commit=False)

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True)
    username: Mapped[str] = mapped_column(String(50), unique=True)

class UserIn(BaseModel):
    username: str

class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    username: str

@asynccontextmanager
async def lifespan(app: FastAPI):
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    yield
    await engine.dispose()

app = FastAPI(lifespan=lifespan)

async def get_db():
    async with SessionLocal() as session:
        yield session

@app.post("/users", response_model=UserOut, status_code=201)
async def create_user(data: UserIn, db: AsyncSession = Depends(get_db)):
    user = User(username=data.username)
    db.add(user)
    try:
        await db.commit()
    except IntegrityError:
        await db.rollback()
        raise HTTPException(status_code=409, detail="Username already taken")
    return user

@app.get("/users", response_model=list[UserOut])
async def list_users(db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(User).order_by(User.id))
    return result.scalars().all()

if __name__ == "__main__":
    with TestClient(app) as client:
        print(client.post("/users", json={"username": "ananya"}).json())
        print(client.post("/users", json={"username": "rohit"}).json())
        print(client.post("/users", json={"username": "rohit"}).status_code)
        print(client.get("/users").json())

```

Running the script prints {'id': 1, 'username': 'ananya'} then {'id': 2, 'username': 'rohit'} then 409 for the duplicate and finally the list of both users. To point it at PostgreSQL set DATABASE_URL to postgresql+asyncpg://user:pass@localhost/mydb and run it again. No other line changes.

---

## 12. Production Tips & Debugging

- MissingGreenlet or greenlet_spawn has not been called means a lazy load or a sync call happened inside async code. Eager load the relationship or await awaitable_attrs.
- A coroutine was never awaited warning means a call such as db.execute or db.commit is missing its await.
- If create_async_engine complains about the driver check the URL prefix and that asyncpg or aiosqlite is installed.
- Load test before and after the migration and compare p95 latency rather than assuming async is faster for your traffic.

> **Common mistake**
> 
> Writing async def endpoints and then calling sync code inside them. A sync Session, requests.get or time.sleep inside an async endpoint blocks the event loop for every request on that worker. That is slower than plain def endpoints which FastAPI at least runs in a thread pool.

```python
from sqlalchemy import select
from sqlalchemy.orm import selectinload
from sqlalchemy.ext.asyncio import AsyncSession

async def count_orders(db: AsyncSession, user_id: int) -> int:
    # Fails: user = await db.get(User, user_id) then len(user.orders)
    # raises MissingGreenlet because user.orders needs a hidden lazy load
    result = await db.execute(
        select(User).where(User.id == user_id).options(selectinload(User.orders))
    )
    user = result.scalars().one()
    return len(user.orders)
```

---

## 13. Summary

Async SQLAlchemy lets database queries be awaited instead of blocking. It helps most when many requests wait on the database at the same moment.

- It needs an async driver such as asyncpg or aiosqlite plus the greenlet package.
- Await database calls but not add and eager load relationships instead of relying on lazy loading.
- A low-traffic application does perfectly well with sync SQLAlchemy.
- The next topic covers SQLite a lightweight file-based database well suited to development tests and small applications.

