# Foreign Keys

*AI Engineer › FastAPI › Relationships* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/foreign-keys

Every relationship in this module relied on a foreign key working underneath. This final topic looks at the foreign key itself. It is the database rule that keeps references between tables valid.

A foreign key does more than connect two tables. It stops the database from storing a reference to a row that does not exist. It also decides what happens to the children when a parent row is deleted.

![Order.user_id referencing User.id a real foreign key constraint](../images/foreign-keys/1786059426338-563070448.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Picture a grocery delivery startup in Pune. Their orders table had a user_id column but no foreign key constraint. A cleanup job deleted some test users. Real orders that pointed at those ids stayed behind. Weeks later the monthly sales report crashed while looking up a user that no longer existed. A foreign key constraint would have blocked that delete on day one and the bug would have shown up immediately.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Application code has bugs and scripts sometimes bypass the ORM. Without a constraint in the database those mistakes create orphan rows that silently corrupt reports and joins over time.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A foreign key constraint enforces referential integrity in the database itself. Every insert and update and delete is checked no matter which code path made it.

---

## 2. Core Concepts

### 2.1 What a foreign key enforces

A foreign key column must hold a value that exists in the referenced column of the parent table. That is usually the parent primary key. The only other allowed value is NULL and only if the column is nullable. Anything else is rejected with an integrity error.

### 2.2 Database-level not just application-level

SQLAlchemy relationship() is only Python. The real rule comes from ForeignKey() which becomes a REFERENCES clause in the CREATE TABLE statement. A raw SQL script or a second service writing to the same database is still checked.

### 2.3 ON DELETE behavior

The ondelete argument sets what the database does when a parent row is deleted. CASCADE deletes the children too. SET NULL keeps the children and clears their reference. RESTRICT refuses the delete while children exist. If you set nothing the default is NO ACTION. It also blocks the delete but checks at the end of the statement.

### 2.4 Indexing foreign key columns

PostgreSQL does not create an index on a foreign key column automatically. MySQL with InnoDB does. Add index=True yourself so joins and parent deletes do not scan the whole child table.

| ON DELETE Option | Behavior |
|---|---|
| CASCADE | Deletes the child rows too |
| SET NULL | Keeps the child rows and sets the reference to NULL |
| RESTRICT | Blocks the delete while child rows still exist |
| NO ACTION (default) | Blocks the delete like RESTRICT but checks at the end of the statement |

### 2.5 SQLite needs foreign keys switched on

SQLite parses foreign key constraints but does not enforce them unless each connection runs PRAGMA foreign_keys=ON. Many FastAPI tutorials use SQLite so this catches a lot of people. The examples below switch it on with a SQLAlchemy connect event. PostgreSQL and MySQL with InnoDB always enforce foreign keys.

### 2.6 ORM cascade versus database ON DELETE

cascade="all, delete-orphan" on relationship() makes SQLAlchemy delete loaded children itself before it deletes the parent. ondelete="CASCADE" on ForeignKey() makes the database do it. The database version also works for raw SQL deletes. Adding passive_deletes=True on the relationship tells SQLAlchemy to leave the work to the database instead of loading every child first.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow defining a foreign key correctly**
> 
> - Add a ForeignKey column that references the parent primary key.
> - Choose the ondelete behaviour from a real business rule.
> - Set nullable=False unless a child may exist without a parent.
> - Add an index on the foreign key column.
> - On SQLite switch on PRAGMA foreign_keys for every connection.
> - The database now rejects every invalid reference by itself.

![Inserting an order with an unknown user_id the database rejecting it](../images/foreign-keys/1786059428420-438723724.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram compares the three main choices for a deleted parent. CASCADE removes the children. SET NULL keeps them without a parent. RESTRICT stops the delete until the children are handled.

![ON DELETE choices CASCADE deleting related rows SET NULL clearing the reference RESTRICT blocking the delete](../images/foreign-keys/1786059430202-639763387.png)

---

## 5. Examples

### 5.1 A simple example

A plain foreign key with the default ON DELETE behaviour. The second insert points at a user that does not exist and the database rejects it.

```python
from sqlalchemy import create_engine, event, Column, Integer, String, ForeignKey
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import declarative_base, Session

engine = create_engine("sqlite://")

@event.listens_for(engine, "connect")
def enable_sqlite_foreign_keys(dbapi_connection, connection_record):
    cursor = dbapi_connection.cursor()
    cursor.execute("PRAGMA foreign_keys=ON")
    cursor.close()

Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String(50), nullable=False)

class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)

Base.metadata.create_all(engine)

with Session(engine) as db:
    db.add(User(id=1, username="priya"))
    db.commit()

    db.add(Order(user_id=1))
    db.commit()
    print("order for user 1 saved")

    db.add(Order(user_id=42))
    try:
        db.commit()
    except IntegrityError as e:
        db.rollback()
        print("rejected:", e.orig)

# Output:
# order for user 1 saved
# rejected: FOREIGN KEY constraint failed

```

Remove the PRAGMA line and run it again. The bad order is saved silently. That is the SQLite trap from section 2.5.

### 5.2 A slightly bigger example

A foreign key with ondelete set to CASCADE. Deleting a post makes the database remove its comments. passive_deletes=True stops SQLAlchemy from loading the comments just to delete them.

```python
from sqlalchemy import create_engine, event, Column, Integer, String, ForeignKey, select, func
from sqlalchemy.orm import declarative_base, relationship, Session

engine = create_engine("sqlite://")

@event.listens_for(engine, "connect")
def enable_sqlite_foreign_keys(dbapi_connection, connection_record):
    cursor = dbapi_connection.cursor()
    cursor.execute("PRAGMA foreign_keys=ON")
    cursor.close()

Base = declarative_base()

class Post(Base):
    __tablename__ = "posts"
    id = Column(Integer, primary_key=True)
    title = Column(String(200), nullable=False)
    comments = relationship("Comment", back_populates="post", passive_deletes=True)

class Comment(Base):
    __tablename__ = "comments"
    id = Column(Integer, primary_key=True)
    text = Column(String(500), nullable=False)
    post_id = Column(Integer, ForeignKey("posts.id", ondelete="CASCADE"), nullable=False, index=True)
    post = relationship("Post", back_populates="comments")

Base.metadata.create_all(engine)

with Session(engine) as db:
    db.add(Post(title="Intro to FastAPI", comments=[Comment(text="Very clear"), Comment(text="Thanks")]))
    db.commit()

with Session(engine) as db:
    post = db.scalars(select(Post)).one()
    db.delete(post)
    db.commit()
    print("comments left:", db.scalar(select(func.count(Comment.id))))

# Output:
# comments left: 0

```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Order and invoice tables usually reference customers with RESTRICT or NO ACTION. Finance teams must keep invoices for years and India's GST rules require businesses to keep accounts records for several years. So a customer with order history cannot simply vanish. The history is archived or the customer row is marked inactive with a flag. A delete that would orphan invoices is rejected by the database.

---

## 6. Code Implementation

Four models that use each ON DELETE option for a different rule. Comments die with their post. Posts survive when their author is deleted. Orders block the deletion of a user who still has them.

```python
from sqlalchemy import Column, Integer, String, ForeignKey
from sqlalchemy.orm import declarative_base, relationship

Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String(50), nullable=False)

class Post(Base):
    __tablename__ = "posts"
    id = Column(Integer, primary_key=True)
    title = Column(String(200), nullable=False)
    author_id = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True, index=True)
    comments = relationship("Comment", back_populates="post", passive_deletes=True)

class Comment(Base):
    __tablename__ = "comments"
    id = Column(Integer, primary_key=True)
    text = Column(String(500), nullable=False)
    post_id = Column(Integer, ForeignKey("posts.id", ondelete="CASCADE"), nullable=False, index=True)
    post = relationship("Post", back_populates="comments")

class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="RESTRICT"), nullable=False, index=True)

# Deleting a Post makes the database delete its comments through CASCADE.
# Deleting a User sets posts.author_id to NULL through SET NULL.
# Deleting a User who still has orders is blocked through RESTRICT.

```

---

## 7. Libraries & Ecosystem

- SQLAlchemy ForeignKey() with ondelete and onupdate for defining the constraint.
- relationship() options cascade and passive_deletes for matching ORM behaviour to the database rule.
- The database engine which actually enforces the constraint. PostgreSQL and MySQL InnoDB do this by default and SQLite needs a PRAGMA.
- Alembic from the next module for adding or changing foreign keys on tables that already hold data.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Protects against orphan rows even when application code has a bug.
- ondelete gives clear control over what happens to children.
- Indexed foreign keys keep joins and parent deletes fast.

### 8.2 Limitations

- CASCADE used carelessly can delete far more rows than you expected.
- RESTRICT makes some deletes fail so your API needs to catch IntegrityError and return a clear error like 409 Conflict.
- SQLite ignores foreign keys unless switched on and MySQL MyISAM tables ignore them completely.

### 8.3 Alternatives to consider

For data with a very flexible shape a document database like MongoDB from the Database module can fit better. MongoDB has no foreign key constraints so your application code must keep references valid. For most business data a relational database with foreign keys is the safer default.

---

## 9. Best Practices

- Always define foreign keys in the database and never rely only on checks in Python.
- Choose ondelete from a real business rule about data loss.
- Index every foreign key column.
- On SQLite turn on PRAGMA foreign_keys in a connect event so tests behave like production.

---

## 10. Real Company Usage

Almost every relational schema in production uses foreign key constraints. PostgreSQL and MySQL document them as the standard way to keep references valid.

Financial and order tables commonly use RESTRICT or NO ACTION so historical records cannot be lost by accident.

Comment and attachment tables commonly use CASCADE because a comment has no meaning without its post.

---

## 11. Hands-on Project

This script shows all three ON DELETE options against a real file database. It switches on foreign keys for SQLite and resets the tables at the start so it can be run many times.

```python
from sqlalchemy import create_engine, event, Column, Integer, String, ForeignKey, select, func
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import declarative_base, relationship, Session

engine = create_engine("sqlite:///./fk_app.db")

@event.listens_for(engine, "connect")
def enable_sqlite_foreign_keys(dbapi_connection, connection_record):
    cursor = dbapi_connection.cursor()
    cursor.execute("PRAGMA foreign_keys=ON")
    cursor.close()

Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String(50), nullable=False)

class Post(Base):
    __tablename__ = "posts"
    id = Column(Integer, primary_key=True)
    title = Column(String(200), nullable=False)
    author_id = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True, index=True)
    comments = relationship("Comment", passive_deletes=True)

class Comment(Base):
    __tablename__ = "comments"
    id = Column(Integer, primary_key=True)
    text = Column(String(500), nullable=False)
    post_id = Column(Integer, ForeignKey("posts.id", ondelete="CASCADE"), nullable=False, index=True)

class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="RESTRICT"), nullable=False, index=True)

Base.metadata.drop_all(engine)
Base.metadata.create_all(engine)

with Session(engine) as db:
    db.add_all([User(id=1, username="priya"), User(id=2, username="rahul")])
    db.commit()
    db.add(Post(id=1, title="Hello World", author_id=1))
    db.commit()
    db.add_all([Comment(text="Nice post", post_id=1), Comment(text="Thanks", post_id=1)])
    db.add(Order(user_id=2))
    db.commit()

    db.delete(db.get(Post, 1))
    db.commit()
    print("CASCADE comments left:", db.scalar(select(func.count(Comment.id))))

    db.add(Post(id=2, title="Second post", author_id=1))
    db.commit()
    db.delete(db.get(User, 1))
    db.commit()
    print("SET NULL author_id now:", db.get(Post, 2).author_id)

    db.delete(db.get(User, 2))
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        print("RESTRICT blocked deleting rahul who still has an order")

# Output:
# CASCADE comments left: 0
# SET NULL author_id now: None
# RESTRICT blocked deleting rahul who still has an order

```

Run the script and compare it with the output above. Then comment out the PRAGMA line and run it again. You will see 2 comments left and author_id still 1 and no error for rahul. None of the rules ran because SQLite was not enforcing foreign keys.

---

## 12. Production Tips & Debugging

- If orphan rows appear check that the constraint exists in the real table with \d table_name in psql or SHOW CREATE TABLE in MySQL.
- On SQLite confirm PRAGMA foreign_keys returns 1 on the connection your app uses.
- Review every CASCADE before shipping because a wrong mass delete is hard to undo.
- Catch IntegrityError around deletes that may hit RESTRICT and return a helpful error.

> **Common mistake**
> 
> Defining a relationship() in SQLAlchemy and assuming that is enough. Without ForeignKey() in the column and enforcement switched on in the database any code path that bypasses the ORM can still corrupt the data.

---

## 13. Summary

A foreign key constraint keeps references between tables valid in the database itself. It rejects any reference to a row that does not exist.

- Choose CASCADE or SET NULL or RESTRICT on purpose for every foreign key.
- Index foreign key columns and switch on enforcement in SQLite.
- This completes the Relationships module. The next module covers Database Migration for changing a live schema safely.

