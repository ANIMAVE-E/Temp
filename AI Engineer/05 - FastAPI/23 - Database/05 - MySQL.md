# MySQL

*AI Engineer › FastAPI › Database* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/mysql

MySQL is another widely used server based relational database. It is especially common where a company already runs MySQL and has people who know how to operate it.

Connecting FastAPI to MySQL uses the same SQLAlchemy patterns from the earlier topics in this module. Only the driver and the connection URL change plus a few MySQL specific details around string lengths and character sets and idle connections.

![A FastAPI app connecting through pymysql or asyncmy to a real MySQL server](../images/mysql/1786059069423-977549423.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a new FastAPI service at a company that had run MySQL for over a decade chose MySQL for the new service too. Their backups and monitoring and on call runbooks were all built around MySQL. Adding a second database technology would have doubled that operational work for little gain.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Bringing a new database into an organisation that already has deep MySQL experience has a real cost: new backup scripts and new monitoring and new failure modes for the on call team. That cost deserves to be weighed on purpose and not ignored.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> MySQL is a mature and widely deployed database. FastAPI talks to it through SQLAlchemy exactly as it does with SQLite and PostgreSQL so most of what you have learned carries over directly.

---

## 2. Core Concepts

### 2.1 A widely deployed mature database

MySQL runs a large share of existing web applications and is offered as a managed service by every major cloud such as Amazon RDS and Google Cloud SQL and Azure Database for MySQL. MariaDB is a community fork that works with the same drivers.

### 2.2 Sync driver pymysql

pymysql is a pure Python sync driver that installs anywhere without a compiler. It is used with the regular SQLAlchemy Session and the URL starts with mysql+pymysql://. mysqlclient is a faster C based alternative with the URL prefix mysql+mysqldb://.

### 2.3 Async driver asyncmy

For async endpoints use an async driver such as asyncmy or aiomysql with the AsyncSession from the Async SQLAlchemy topic. The URL then starts with mysql+asyncmy:// or mysql+aiomysql://.

### 2.4 MySQL versus PostgreSQL a real choice

Both MySQL and PostgreSQL are mature and capable. PostgreSQL has richer types such as JSONB and arrays and more advanced indexing. MySQL is simple to run and very common in existing systems. The right choice often depends on what your team already runs well.

### 2.5 MySQL details that catch people out

First a VARCHAR column must have a length so String without a length fails when SQLAlchemy creates the table. Second the old utf8 character set in MySQL stores at most three bytes per character and cannot hold emoji. Use utf8mb4 which is the default from MySQL 8.0 and add charset=utf8mb4 to the URL. Third MySQL closes connections that sit idle longer than wait_timeout which is eight hours by default. A pooled connection that was closed by the server gives the error MySQL server has gone away. pool_pre_ping=True and pool_recycle fix this.

| Driver | Style | URL prefix |
|---|---|---|
| pymysql | Sync pure Python | mysql+pymysql:// |
| mysqlclient | Sync C extension and faster | mysql+mysqldb:// |
| asyncmy | Async | mysql+asyncmy:// |
| aiomysql | Async | mysql+aiomysql:// |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow connecting to MySQL**
> 
> - Run or provision a MySQL server such as a local Docker container or a managed cloud instance.
> - Install a driver such as pymysql for sync or asyncmy for async.
> - Put the database URL with charset=utf8mb4 in an environment variable as shown in the Configuration module.
> - Create the engine with pool_pre_ping and pool_recycle and reuse the same models and dependencies as before.

![PostgreSQL being common in analytics and complex data needs MySQL being common in web apps and existing infrastructure](../images/mysql/1786059071435-134817579.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Each request gets a session from get_db. The session borrows a connection from the engine pool and checks it with a ping before use. pymysql or asyncmy carries the queries to the MySQL server. Choosing between the sync and async driver is the same decision covered in the Async Programming module.

![Choosing a driver pymysql for sync asyncmy for async](../images/mysql/1786059073176-445689996.png)

---

## 5. Examples

### 5.1 A simple example

SQLAlchemy can compile a table for the MySQL dialect without any server or driver installed. This shows the VARCHAR length rule in action.

```python
from sqlalchemy import Column, Integer, MetaData, String, Table
from sqlalchemy.dialects import mysql
from sqlalchemy.exc import CompileError
from sqlalchemy.schema import CreateTable

def users_table(username_type):
    return Table(
        "users", MetaData(),
        Column("id", Integer, primary_key=True),
        Column("username", username_type),
    )

try:
    CreateTable(users_table(String)).compile(dialect=mysql.dialect())
except CompileError as exc:
    print("String:", exc)

sql = str(CreateTable(users_table(String(50))).compile(dialect=mysql.dialect()))
print("String(50):", " ".join(sql.split()))
```

Output:

```text
String: (in table 'users', column 'username'): VARCHAR requires a length on dialect mysql
String(50): CREATE TABLE users ( id INTEGER NOT NULL AUTO_INCREMENT, username VARCHAR(50), PRIMARY KEY (id) )
```

### 5.2 A slightly bigger example

Reading a MySQL connection URL with make_url. SQLAlchemy splits out the driver and host and database and query options and hides the password when the URL is printed.

```python
from sqlalchemy import make_url

url = make_url("mysql+pymysql://shop_user:s3cret@localhost:3306/shop?charset=utf8mb4")
print(url.drivername, url.host, url.port, url.database, url.query)
print(url)
```

Output:

```text
mysql+pymysql localhost 3306 shop immutabledict({'charset': 'utf8mb4'})
mysql+pymysql://shop_user:***@localhost:3306/shop?charset=utf8mb4
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company with years of MySQL infrastructure and monitoring chose MySQL for a new FastAPI service. The new service reused the same backup jobs and dashboards and on call procedures the team already knew and went live without any new operational tooling.

---

## 6. Code Implementation

A MySQL connection with the same model style as the PostgreSQL topic. Only the URL and a few engine options differ. The lifespan function creates the table on startup.

```python
import os
from contextlib import asynccontextmanager
from sqlalchemy import create_engine, select, String
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, sessionmaker, Session
from fastapi import FastAPI, Depends
from pydantic import BaseModel, ConfigDict

DATABASE_URL = os.getenv(
    "DATABASE_URL", "mysql+pymysql://shop_user:shop_pass@localhost:3306/shop?charset=utf8mb4"
)
engine = create_engine(
    DATABASE_URL,
    pool_size=10,
    max_overflow=5,
    pool_pre_ping=True,
    pool_recycle=3600,
)
SessionLocal = sessionmaker(bind=engine)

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

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

@asynccontextmanager
async def lifespan(app: FastAPI):
    Base.metadata.create_all(bind=engine)
    yield

app = FastAPI(lifespan=lifespan)

@app.get("/users", response_model=list[UserOut])
def list_users(db: Session = Depends(get_db)):
    return db.scalars(select(User).order_by(User.id)).all()
```

pool_pre_ping checks each connection with a light ping before handing it out and pool_recycle replaces connections older than one hour. Together they prevent the MySQL server has gone away error after a quiet night.

---

## 7. Libraries & Ecosystem

- pymysql and mysqlclient for sync access and asyncmy and aiomysql for async access.
- SQLAlchemy which supports MySQL and MariaDB through the same patterns.
- Managed MySQL services such as Amazon RDS and Aurora MySQL and Google Cloud SQL which handle backups and patching.
- The official mysql Docker image for running a local server during development.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Mature and widely deployed with deep familiarity in many companies.
- The same SQLAlchemy patterns already covered apply directly.
- Well supported by managed cloud services which reduces operational work.

### 8.2 Limitations

- Some advanced types and features such as arrays and rich JSON indexing are stronger in PostgreSQL so check your needs.
- String columns need an explicit length.
- The old utf8 charset cannot store emoji so you must use utf8mb4.
- Idle connections are closed by the server so the pool needs pre ping or recycling.

### 8.3 Alternatives to consider

For a new project with no existing database to fit into PostgreSQL from the previous topic is often the more common default choice today.

---

## 9. Best Practices

- Consider existing infrastructure and team experience and not only features when choosing between MySQL and PostgreSQL.
- Give every String column an explicit length.
- Use utf8mb4 for tables and the connection.
- Turn on pool_pre_ping and set pool_recycle below the server wait_timeout.
- Keep credentials in environment variables as set up in the Configuration module.

---

## 10. Real Company Usage

Many companies with existing MySQL infrastructure keep choosing it for new services to stay consistent.

WordPress and many other popular content platforms run on MySQL or MariaDB which keeps MySQL skills in wide use.

Managed MySQL services such as Amazon RDS for MySQL and Google Cloud SQL for MySQL are widely used in production.

---

## 11. Hands-on Project

Start a local MySQL server with Docker and point the app at it:

```bash
docker run -d --name shop-mysql -p 3306:3306 \
  -e MYSQL_ROOT_PASSWORD=rootpass \
  -e MYSQL_DATABASE=shop \
  -e MYSQL_USER=shop_user \
  -e MYSQL_PASSWORD=shop_pass \
  mysql:8.4

pip install fastapi uvicorn sqlalchemy pymysql
export DATABASE_URL="mysql+pymysql://shop_user:shop_pass@localhost:3306/shop?charset=utf8mb4"
uvicorn main:app --reload
```

Save this as main.py. It is the section 6 app with a create endpoint added that returns 409 for a duplicate username.

```python
import os
from contextlib import asynccontextmanager
from sqlalchemy import create_engine, select, String
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, sessionmaker, Session
from fastapi import FastAPI, Depends, HTTPException
from pydantic import BaseModel, ConfigDict

DATABASE_URL = os.getenv(
    "DATABASE_URL", "mysql+pymysql://shop_user:shop_pass@localhost:3306/shop?charset=utf8mb4"
)
engine = create_engine(
    DATABASE_URL,
    pool_size=10,
    max_overflow=5,
    pool_pre_ping=True,
    pool_recycle=3600,
)
SessionLocal = sessionmaker(bind=engine)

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

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

@asynccontextmanager
async def lifespan(app: FastAPI):
    Base.metadata.create_all(bind=engine)
    yield

app = FastAPI(lifespan=lifespan)

@app.get("/users", response_model=list[UserOut])
def list_users(db: Session = Depends(get_db)):
    return db.scalars(select(User).order_by(User.id)).all()

@app.post("/users", response_model=UserOut, status_code=201)
def create_user(data: UserIn, db: Session = Depends(get_db)):
    user = User(username=data.username)
    db.add(user)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=409, detail="Username already taken")
    db.refresh(user)
    return user
```

Create a user with a Hindi name and one with an English name and list them:

```bash
curl -X POST localhost:8000/users -H "Content-Type: application/json" -d '{"username": "प्रिया"}'
{"id":1,"username":"प्रिया"}

curl -X POST localhost:8000/users -H "Content-Type: application/json" -d '{"username": "rahul"}'
{"id":2,"username":"rahul"}

curl localhost:8000/users
[{"id":1,"username":"प्रिया"},{"id":2,"username":"rahul"}]
```

The Hindi name comes back intact because the connection and table use utf8mb4. Compare main.py with the PostgreSQL version from the previous topic and notice that only the URL and engine options changed.

---

## 12. Production Tips & Debugging

- If table creation fails with VARCHAR requires a length give the String column a length.
- If you see MySQL server has gone away after the app sat idle turn on pool_pre_ping and set pool_recycle.
- If emoji or some characters turn into question marks check that the table and the connection both use utf8mb4.
- Reuse existing MySQL monitoring and backup tooling when your organisation already has it.

> **Common mistake**
> 
> Picking a database only because it is seen as technically better and ignoring the team's existing MySQL tooling and experience. The other choice may be far simpler to run in practice.

---

## 13. Summary

MySQL is a mature and widely deployed database and FastAPI connects to it through the same SQLAlchemy patterns used for other databases.

- Choosing between MySQL and PostgreSQL often comes down to existing infrastructure more than features.
- Give string columns a length and use utf8mb4 and enable pool_pre_ping.
- The next topic covers MongoDB a document database that works very differently.

