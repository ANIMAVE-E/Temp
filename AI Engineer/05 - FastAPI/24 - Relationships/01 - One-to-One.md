# One-to-One

*AI Engineer › FastAPI › Relationships* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/one-to-one

This module is about connecting tables to each other. It starts with one-to-one. In a one-to-one relationship each row on one side matches at most one row on the other side.

A user and their profile is the classic example. Each user has one profile and each profile belongs to exactly one user. You already know how to build single models and run CRUD on them from the Database module. Here you learn how two models point at each other.

![A User connected to exactly one Profile a one-to-one relationship](../images/one-to-one/1786059266826-608954748.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Think of a hiring app in Bengaluru. The team kept adding optional fields like bio and avatar URL and LinkedIn link straight onto the User table. Soon the table had forty columns. Login only needed four of them. Every login query still dragged the rest along. They moved the optional fields into a separate Profile table with a user_id column. Login stayed fast and the profile page loaded its data only when it was opened.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some data belongs to exactly one other record. Putting all of it into one huge table makes that table slow to scan and hard to change. Splitting it carelessly creates the opposite problem. Two profiles could end up pointing at the same user and the app would not know which one is real.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A one-to-one relationship gives you a separate focused table and still guarantees that each user has at most one matching row. The database enforces the rule. SQLAlchemy lets you read the related row as a plain attribute like user.profile.

---

## 2. Core Concepts

### 2.1 A unique foreign key

A one-to-one link is a normal foreign key with one extra rule. The user_id column on profiles is marked unique. A plain foreign key allows many profiles to share the same user_id. The unique constraint makes the database reject a second profile for the same user.

### 2.2 SQLAlchemy relationship with uselist=False

relationship() normally returns a list because it assumes the other side can have many rows. Setting uselist=False tells SQLAlchemy to return a single object or None instead. On the side that holds the foreign key SQLAlchemy already returns a single object so uselist=False is needed only on the parent side.

### 2.3 Where to place the foreign key

The foreign key goes on the dependent table. That is the table whose rows cannot exist without the other one. A profile makes no sense without a user so Profile holds user_id. Marking that column nullable=False as well means every profile must belong to someone.

### 2.4 One-to-one versus just more columns

Ask how often the data is read together. If every query needs it then extra columns on the same table are simpler and avoid a join. A separate table fits when the data is optional or large or needs different access rules.

| Approach | Fits |
|---|---|
| Extra columns on the same table | Small fields that almost every query reads |
| Separate one-to-one table | Optional or large fields or data with stricter access rules |

### 2.5 How the link loads

By default the related object is loaded lazily. Reading user.profile for the first time sends one extra SELECT to the database. That is fine for one user. For a list of users it becomes one query per user. The One-to-Many topic shows how selectinload fixes this.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow modeling a one-to-one relationship**
> 
> - Decide that the data really belongs in its own table.
> - Add a foreign key column on that table and mark it unique and not null.
> - Define relationship() on both models with back_populates so the two sides stay in sync.
> - Add uselist=False on the parent side so it returns one object.
> - Read either side as a normal attribute like user.profile or profile.user.

![A Profile table with a unique user_id foreign key pointing to exactly one User](../images/one-to-one/1786059268769-231546566.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The diagram shows the decision. Optional or large data moves into its own table joined by a unique foreign key. Data that every request needs stays as columns on the main table.

![Data optional or large fitting a separate one-to-one table data always needed together fitting as extra columns instead](../images/one-to-one/1786059270402-350067732.png)

---

## 5. Examples

### 5.1 A simple example

A User and a Profile linked one-to-one. One user gets a profile and one does not. Notice that a user without a profile simply returns None.

```python
from sqlalchemy import create_engine, Column, Integer, String, ForeignKey
from sqlalchemy.orm import declarative_base, relationship, Session

engine = create_engine("sqlite://")
Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String(50), unique=True, nullable=False)
    profile = relationship("Profile", back_populates="user", uselist=False)

class Profile(Base):
    __tablename__ = "profiles"
    id = Column(Integer, primary_key=True)
    bio = Column(String(500), nullable=True)
    user_id = Column(Integer, ForeignKey("users.id"), unique=True, nullable=False)
    user = relationship("User", back_populates="profile")

Base.metadata.create_all(engine)

with Session(engine) as db:
    priya = User(username="priya", profile=Profile(bio="Backend engineer in Pune"))
    rahul = User(username="rahul")
    db.add_all([priya, rahul])
    db.commit()

    print(priya.profile.bio)
    print(priya.profile.user.username)
    print(rahul.profile)

# Output:
# Backend engineer in Pune
# priya
# None

```

The profile is created through the relationship. SQLAlchemy inserts the user first and then copies its new id into profile.user_id for you.

### 5.2 A slightly bigger example

A FastAPI app that creates a user and their profile in one request and returns them nested. The Pydantic models use from_attributes so they can read straight from SQLAlchemy objects.

```python
from fastapi import FastAPI, Depends, HTTPException
from fastapi.testclient import TestClient
from pydantic import BaseModel, ConfigDict
from sqlalchemy import create_engine, Column, Integer, String, ForeignKey
from sqlalchemy.orm import declarative_base, relationship, sessionmaker, Session
from sqlalchemy.pool import StaticPool

engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
SessionLocal = sessionmaker(bind=engine)
Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String(50), unique=True, nullable=False)
    profile = relationship("Profile", back_populates="user", uselist=False)

class Profile(Base):
    __tablename__ = "profiles"
    id = Column(Integer, primary_key=True)
    bio = Column(String(500), nullable=True)
    city = Column(String(50), nullable=True)
    user_id = Column(Integer, ForeignKey("users.id"), unique=True, nullable=False)
    user = relationship("User", back_populates="profile")

Base.metadata.create_all(engine)

class ProfileIn(BaseModel):
    bio: str | None = None
    city: str | None = None

class UserCreate(BaseModel):
    username: str
    profile: ProfileIn

class ProfileOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    bio: str | None
    city: str | None

class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    username: str
    profile: ProfileOut | None

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

app = FastAPI()

@app.post("/users", response_model=UserOut, status_code=201)
def create_user(data: UserCreate, db: Session = Depends(get_db)):
    user = User(username=data.username, profile=Profile(**data.profile.model_dump()))
    db.add(user)
    db.commit()
    db.refresh(user)
    return user

@app.get("/users/{user_id}", response_model=UserOut)
def read_user(user_id: int, db: Session = Depends(get_db)):
    user = db.get(User, user_id)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")
    return user

client = TestClient(app)
created = client.post("/users", json={"username": "ananya", "profile": {"bio": "ML engineer", "city": "Bengaluru"}})
print(created.status_code, created.json())
print(client.get("/users/1").json())

# Output:
# 201 {'id': 1, 'username': 'ananya', 'profile': {'bio': 'ML engineer', 'city': 'Bengaluru'}}
# {'id': 1, 'username': 'ananya', 'profile': {'bio': 'ML engineer', 'city': 'Bengaluru'}}

```

StaticPool keeps one shared connection so the in-memory database survives across requests in this demo. In a real app you would point the engine at a file or a PostgreSQL server instead.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Django ships a well known version of this pattern. Its documentation shows OneToOneField as the standard way to attach extra data to the built-in User model without changing the auth table. Many teams use the same idea for sensitive data. Two-factor secrets live in their own table so that only the security service is allowed to read it.

---

## 6. Code Implementation

The two models with every important setting in place. The unique and nullable=False options enforce the rule in the database. cascade on the parent side deletes the profile when its user is deleted.

```python
from sqlalchemy import Column, Integer, String, ForeignKey
from sqlalchemy.orm import declarative_base, relationship

Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String(50), unique=True, nullable=False)
    profile = relationship(
        "Profile",
        back_populates="user",
        uselist=False,
        cascade="all, delete-orphan",
    )

class Profile(Base):
    __tablename__ = "profiles"
    id = Column(Integer, primary_key=True)
    bio = Column(String(500), nullable=True)
    user_id = Column(Integer, ForeignKey("users.id"), unique=True, nullable=False)
    user = relationship("User", back_populates="profile")

# user.profile returns one Profile object or None
# profile.user returns one User object

```

---

## 7. Libraries & Ecosystem

- SQLAlchemy relationship() with uselist=False for the parent side of a one-to-one link.
- Unique and NOT NULL constraints in the database that enforce the rule even when code bypasses the ORM.
- Pydantic models with from_attributes=True for returning the profile nested inside the user in an API response.
- Django OneToOneField and SQLModel Relationship offer the same pattern in other Python stacks.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps the core table small so frequent queries like login stay fast.
- The unique constraint guarantees the rule in the database and not only in Python code.
- Sensitive data can sit in a table with stricter access rules.

### 8.2 Limitations

- Reading both sides together needs a join or a second query.
- Splitting data that is always read together adds complexity for no gain.
- Replacing an existing profile with a new object in one commit can hit the unique constraint because SQLAlchemy inserts the new row before deleting the old one. Update the existing row instead.

### 8.3 Alternatives to consider

If the data is small and every query reads it then add it as extra columns on the existing table. You avoid the join and the extra model.

---

## 9. Best Practices

- Split into a one-to-one table only when the data is optional or large or has different access rules.
- Mark the foreign key unique and nullable=False so the database enforces the rule.
- Name the foreign key column after the parent like user_id so the link is obvious.
- Add cascade="all, delete-orphan" on the parent side if the child must never outlive its parent.

---

## 10. Real Company Usage

Django recommends a one-to-one profile model for extra user data in its own documentation on extending the User model. This is one of the most copied patterns in Python web apps.

Payment and identity systems often store secrets and KYC data in separate tables so that database permissions can be tighter on those tables than on the main user table.

Large text or JSON fields are sometimes moved into a side table so that common list queries do not read them at all.

---

## 11. Hands-on Project

This script builds both tables and walks through the full lifecycle. It reads the link in both directions and proves the unique constraint works. It also deletes a user and shows that the cascade removed the profile. drop_all at the top resets the file database so you can run it many times.

```python
from sqlalchemy import create_engine, Column, Integer, String, ForeignKey, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import declarative_base, relationship, Session

engine = create_engine("sqlite:///./oto_app.db")
Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String(50), unique=True, nullable=False)
    profile = relationship("Profile", back_populates="user", uselist=False, cascade="all, delete-orphan")

class Profile(Base):
    __tablename__ = "profiles"
    id = Column(Integer, primary_key=True)
    bio = Column(String(500), nullable=True)
    user_id = Column(Integer, ForeignKey("users.id"), unique=True, nullable=False)
    user = relationship("User", back_populates="profile")

Base.metadata.drop_all(engine)
Base.metadata.create_all(engine)

with Session(engine) as db:
    user = User(username="priya", profile=Profile(bio="Backend engineer"))
    db.add(user)
    db.commit()
    print("user to profile:", user.profile.bio)

    profile = db.scalars(select(Profile).where(Profile.bio == "Backend engineer")).one()
    print("profile to user:", profile.user.username)

    db.add(Profile(bio="Second profile", user_id=user.id))
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        print("second profile rejected by the unique constraint")

    profile.bio = "Senior backend engineer"
    db.commit()
    print("updated through user:", user.profile.bio)

    db.delete(user)
    db.commit()
    print("profiles left:", len(db.scalars(select(Profile)).all()))

# Output:
# user to profile: Backend engineer
# profile to user: priya
# second profile rejected by the unique constraint
# updated through user: Senior backend engineer
# profiles left: 0

```

Run the script and compare your output with the comments. Then remove unique=True from user_id and run it again. The second profile is accepted now. That is exactly the silent bug the constraint protects you from.

---

## 12. Production Tips & Debugging

- If two profiles point at one user check that the unique constraint exists in the real database table and not only in the model.
- Use back_populates on both sides so changes on one side show up on the other inside the session.
- If user.profile is unexpectedly a list you forgot uselist=False on the parent side.
- Watch for one query per row when listing users with profiles and load them with selectinload instead.

> **Common mistake**
> 
> Forgetting unique=True on the foreign key. Without it the database happily stores many profiles for one user and you have built a one-to-many relationship by accident.

---

## 13. Summary

A one-to-one relationship pairs each row with at most one row on the other side. It is a foreign key with a unique constraint plus uselist=False on the parent side.

- Use it for data that is optional or large or needs different access rules.
- The database enforces the rule through the unique constraint.
- The next topic covers One-to-Many which is the most common relationship in real schemas.

