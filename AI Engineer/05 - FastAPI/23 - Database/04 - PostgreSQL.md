# PostgreSQL

*AI Engineer › FastAPI › Database* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/postgresql-2

PostgreSQL is the most common production database for FastAPI applications. It runs as its own server process and handles many concurrent connections and writers, unlike the single SQLite file from the previous topic.

This topic covers connecting FastAPI to PostgreSQL with sync and async drivers, building the connection URL safely and sizing the connection pool that keeps it efficient under load.

![A FastAPI app connecting through psycopg2 or asyncpg to a real PostgreSQL server](../images/postgresql-2/1786059015979-97742691.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Picture a team that prototyped an event ticketing API on SQLite. On the day bookings opened for a popular college fest hundreds of students tried to book at once and the logs filled with database is locked errors, the single writer limit from the previous topic. They moved to PostgreSQL. Its row level locking let many booking transactions write at the same time and the same SQLAlchemy models worked after changing only the connection URL.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A production application needs a database built for many concurrent readers and writers, strict data types, reliable transactions and network access from several app servers. A file-based database like SQLite cannot provide all of that.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> PostgreSQL is a mature open source server database that provides exactly those properties. SQLAlchemy talks to it through a driver and a connection pool so your models and queries barely change.

---

## 2. Core Concepts

### 2.1 A real server process

PostgreSQL runs as a separate server that listens on port 5432 by default. Each client connection is served by its own backend process on the server. That is why connections are not free. Each one costs memory on the server and the server caps the total with the max_connections setting which defaults to 100.

### 2.2 Sync driver psycopg2

SQLAlchemy needs a Python driver to speak the PostgreSQL protocol. psycopg2 has been the standard sync driver for many years and plain postgresql:// URLs still use it by default. Its successor psycopg version 3 is selected with postgresql+psycopg:// and is the better default for new projects. It is actively developed and supports both sync and async code with one package.

### 2.3 Async driver asyncpg

asyncpg is a fast async-only driver used with postgresql+asyncpg:// and create_async_engine from the Async SQLAlchemy topic. psycopg version 3 can also serve AsyncSession through the same postgresql+psycopg:// URL. Pick one async driver and use it everywhere in the service.

### 2.4 Connection pooling

Opening a PostgreSQL connection costs a TCP handshake, authentication and a new server process. SQLAlchemy keeps a pool of open connections and lends one to each session. The default QueuePool keeps pool_size=5 connections and may open max_overflow=10 extra ones under bursts. A request that cannot get a connection within pool_timeout which is 30 seconds by default fails with a TimeoutError.

### 2.5 Sizing the pool against max_connections

Every process has its own pool. The worst case number of connections is processes multiplied by pool_size plus max_overflow. Four Uvicorn workers with pool_size=10 and max_overflow=5 can open 4 x 15 = 60 connections. Two such app servers would need 120 and exceed the default max_connections of 100. When that happens new connections are refused. Size the pool from this sum or put a connection pooler such as PgBouncer in front of PostgreSQL.

| Component | Role |
|---|---|
| psycopg2 | Older sync driver used by plain postgresql:// URLs |
| psycopg (version 3) | Current driver for sync and async with postgresql+psycopg:// |
| asyncpg | Fast async-only driver with postgresql+asyncpg:// |
| Connection pool | Reuses open connections so requests skip the connect cost |
| pool_pre_ping | Tests a connection before use and replaces dead ones |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow connecting to PostgreSQL**
> 
> - Run PostgreSQL locally with Docker for example docker run --name pg -e POSTGRES_USER=app -e POSTGRES_PASSWORD=secret -e POSTGRES_DB=shop -p 5432:5432 -d postgres:17 or use a managed service.
> - Install a driver: pip install "psycopg[binary]" for sync or async, or asyncpg for async only.
> - Read the host, user, password and database name from environment variables as in the Configuration module.
> - Create the engine once per process with pool_size, max_overflow and pool_pre_ping set deliberately.
> - Create tables with Base.metadata.create_all for learning. Real projects use migrations with Alembic.

![SQLite being file-based with a single writer PostgreSQL being a real server supporting many concurrent connections](../images/postgresql-2/1786059017990-82247864.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A connection pool keeps a few connections open and lends them to requests. A request borrows a connection, runs its queries and returns it when the session closes so the next request skips the connect cost.

![A connection pool reusing connections avoiding reconnecting per request](../images/postgresql-2/1786059019689-254340446.png)

---

## 5. Examples

### 5.1 A simple example

Building the URL from separate environment variables with URL.create. This matters when a password contains characters such as @ : or / which would break a hand-written URL string. URL.create escapes them for you.

```python
import os
from sqlalchemy import URL

url = URL.create(
    drivername="postgresql+psycopg",
    username=os.getenv("DB_USER", "app"),
    password=os.getenv("DB_PASSWORD", "p@ss:word/123"),
    host=os.getenv("DB_HOST", "localhost"),
    port=int(os.getenv("DB_PORT", "5432")),
    database=os.getenv("DB_NAME", "shop"),
)

print(url.render_as_string(hide_password=True))
print(url.render_as_string(hide_password=False))

```

Output: postgresql+psycopg://app:***@localhost:5432/shop then postgresql+psycopg://app:p%40ss%3Aword%2F123@localhost:5432/shop. Use the hidden version in logs. Nothing connects yet because create_engine and URL.create are lazy.

### 5.2 A slightly bigger example

An async connection using asyncpg with create_async_engine. It runs SELECT version() to prove the connection works. Run it against the Docker container from section 3.1 after pip install asyncpg.

```python
import os
import asyncio
from sqlalchemy import text
from sqlalchemy.ext.asyncio import create_async_engine

DATABASE_URL = os.getenv("DATABASE_URL", "postgresql+asyncpg://app:secret@localhost:5432/shop")
engine = create_async_engine(DATABASE_URL, pool_size=10, max_overflow=5, pool_pre_ping=True)

async def main():
    async with engine.connect() as conn:
        version = await conn.scalar(text("SELECT version()"))
        print(version)
    await engine.dispose()

asyncio.run(main())

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common production setup on managed PostgreSQL such as Amazon RDS, Google Cloud SQL or Azure Database for PostgreSQL looks like this. The URL comes from a secret manager through environment variables. SSL is required by the server. pool_pre_ping is on because the cloud network can drop idle connections. The pool is sized so that all app instances together stay well under max_connections with room left for migrations and admin tools.

---

## 6. Code Implementation

A sync FastAPI app on PostgreSQL through psycopg version 3. It reads the URL from the environment, sets every pool option explicitly and returns users through a Pydantic response model.

```python
import os
from fastapi import FastAPI, Depends
from pydantic import BaseModel, ConfigDict
from sqlalchemy import create_engine, Column, Integer, String, select
from sqlalchemy.orm import sessionmaker, declarative_base, Session

DATABASE_URL = os.getenv("DATABASE_URL", "postgresql+psycopg://app:secret@localhost:5432/shop")
engine = create_engine(
    DATABASE_URL,
    pool_size=10,
    max_overflow=5,
    pool_timeout=30,
    pool_pre_ping=True,
    pool_recycle=1800,
)
SessionLocal = sessionmaker(bind=engine)
Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String(50), unique=True, nullable=False)

class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    username: str

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

app = FastAPI()

@app.get("/users", response_model=list[UserOut])
def list_users(db: Session = Depends(get_db)):
    return db.scalars(select(User).order_by(User.id).limit(100)).all()

```

pool_recycle=1800 replaces connections older than 30 minutes which helps when a firewall or load balancer silently closes long idle connections. pool_pre_ping catches the rest at the cost of one tiny query per checkout.

---

## 7. Libraries & Ecosystem

- psycopg version 3 the current PostgreSQL driver with sync and async support and psycopg2 the older sync driver still found in many projects.
- asyncpg a fast async-only driver often used with AsyncSession.
- SQLAlchemy which manages the pool and offers PostgreSQL extras such as JSONB, ARRAY and INSERT ON CONFLICT in sqlalchemy.dialects.postgresql.
- Alembic for schema migrations and PgBouncer for pooling connections across many app processes.
- Managed services such as Amazon RDS, Google Cloud SQL, Azure Database for PostgreSQL, Supabase and Neon.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Mature and well proven with row level locking so many transactions can write at the same time.
- Rich types including JSONB, arrays, UUID and full text search plus strict type checking.
- Strong transactional guarantees and constraints such as foreign keys, unique and check constraints enforced by default.
- Available as a managed service from every major cloud provider.

### 8.2 Limitations

- Needs a running server even for local development though Docker makes this a one line command.
- Each connection costs server memory so pools must be sized against max_connections.
- An instance exposed to the internet with weak passwords is a common security incident so it must sit in a private network or behind strict firewall rules.

### 8.3 Alternatives to consider

For document-shaped data with a flexible schema MongoDB later in this module is a different option. MySQL in the next topic is the other common server SQL database and the SQLAlchemy code stays almost the same.

---

## 9. Best Practices

- Never hardcode PostgreSQL credentials. Read them from environment variables and build the URL with URL.create when the password has special characters.
- Size pool_size and max_overflow so that all processes together stay under max_connections.
- Turn on pool_pre_ping for cloud deployments and require SSL when the database is reached over a network.
- Use Alembic migrations in real projects instead of create_all.
- Prefer psycopg version 3 for new projects unless you already standardise on psycopg2 or asyncpg.

---

## 10. Real Company Usage

PostgreSQL has been among the most used and most admired databases in the Stack Overflow Developer Survey for several years running.

Every major cloud offers managed PostgreSQL such as Amazon RDS and Aurora PostgreSQL, Google Cloud SQL and AlloyDB and Azure Database for PostgreSQL. Newer platforms such as Supabase and Neon are built entirely around it.

The official FastAPI full stack template uses PostgreSQL as its database, which is a good reference for how a production FastAPI project wires it up.

---

## 11. Hands-on Project

This script uses two PostgreSQL features that SQLite does not offer in the same form. A JSONB column stores product attributes that vary by category and INSERT ON CONFLICT DO UPDATE turns a second insert of the same SKU into an update. Start the Docker container from section 3.1 and set DATABASE_URL if your credentials differ.

```python
import os
from sqlalchemy import create_engine, Column, Integer, String, Numeric, select
from sqlalchemy.dialects.postgresql import JSONB, insert
from sqlalchemy.orm import sessionmaker, declarative_base

DATABASE_URL = os.getenv("DATABASE_URL", "postgresql+psycopg://app:secret@localhost:5432/shop")
engine = create_engine(DATABASE_URL, pool_size=5, max_overflow=5, pool_pre_ping=True)
SessionLocal = sessionmaker(bind=engine)
Base = declarative_base()

class Product(Base):
    __tablename__ = "products"
    id = Column(Integer, primary_key=True)
    sku = Column(String(30), unique=True, nullable=False)
    name = Column(String(100), nullable=False)
    price = Column(Numeric(10, 2), nullable=False)
    attributes = Column(JSONB, nullable=False, default=dict)

def upsert_product(db, sku, name, price, attributes):
    stmt = insert(Product).values(sku=sku, name=name, price=price, attributes=attributes)
    stmt = stmt.on_conflict_do_update(
        index_elements=[Product.sku],
        set_={"name": stmt.excluded.name, "price": stmt.excluded.price, "attributes": stmt.excluded.attributes},
    )
    db.execute(stmt)

Base.metadata.create_all(engine)

with SessionLocal() as db:
    upsert_product(db, "TSHIRT-01", "Cotton T-shirt", 499, {"size": "M", "colour": "blue"})
    upsert_product(db, "PHONE-01", "Budget phone", 8999, {"ram_gb": 6, "colour": "black"})
    upsert_product(db, "TSHIRT-01", "Cotton T-shirt", 449, {"size": "M", "colour": "blue"})
    db.commit()

    blue = db.scalars(select(Product.name).where(Product.attributes["colour"].astext == "blue")).all()
    print("blue items:", blue)
    print("t-shirt price:", db.scalar(select(Product.price).where(Product.sku == "TSHIRT-01")))
    print("rows:", len(db.scalars(select(Product)).all()))

print(engine.pool.status())

```

Expected output: blue items: ['Cotton T-shirt'] then t-shirt price: 449.00 because the third call updated the existing row instead of failing on the unique SKU. Then rows: 2. The last line is a short pool summary showing how many connections are open and checked out. Run the script twice and the counts stay the same because upserts are idempotent.

---

## 12. Production Tips & Debugging

- QueuePool limit of size reached or connection timed out means requests waited pool_timeout seconds for a free connection. Look for slow queries or sessions that are not closed before raising the pool size.
- FATAL: sorry, too many clients already means the sum of all pools exceeded max_connections. Shrink pools or add PgBouncer.
- server closed the connection unexpectedly after idle periods is fixed by pool_pre_ping and pool_recycle.
- Never expose port 5432 to the public internet. Use a private network, security groups and SSL.

> **Common mistake**
> 
> Raising pool_size on every service whenever requests feel slow. Pools are per process so ten workers with pool_size=20 can try to open 200 or more connections and PostgreSQL starts refusing them. Slow requests are usually slow queries or sessions held too long. Measure first and size the pool from the max_connections sum.

---

## 13. Summary

PostgreSQL is a mature server database built for concurrent production traffic and the usual next step after SQLite.

- Use psycopg version 3 or asyncpg as the driver and build URLs from environment variables.
- Pools are per process so size them against max_connections and turn on pool_pre_ping.
- JSONB and INSERT ON CONFLICT are PostgreSQL features SQLAlchemy exposes directly.
- The next topic covers MySQL another common server-based database choice.

