# Alembic

*AI Engineer › FastAPI › Database Migration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/alembic

Every database example in this course so far called Base.metadata.create_all. That is fine for a first setup. It only creates tables that are missing. It never changes a table that already exists. Once real data lives in your tables you need a different tool. For SQLAlchemy that tool is Alembic.

This topic explains what Alembic is and sets it up in a project. The next three topics use this setup to create a migration and apply it with upgrade and reverse it with downgrade.

![Model changes tracked through Alembic as versioned schema changes](../images/alembic/1786059515991-384732469.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team in Noida ran a small FastAPI app for coaching classes. They added a phone_number field to the User model and restarted the server. create_all ran on startup and did nothing because the users table already existed. Every request that touched phone_number failed with a no such column error. Dropping and recreating the table would have wiped six months of student data. Alembic let them write a small migration that added just that one column to the live table.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A schema keeps changing as an app grows. New columns and new tables and new indexes arrive every few weeks. Every copy of the database must get those changes in the same order. That includes each developer laptop and staging and production. Doing it by hand with ad hoc SQL is easy to get wrong and hard to repeat.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Alembic stores every schema change as a small versioned Python script. It records in the database which script ran last. Any database can then be brought to the same state with one command.

---

## 2. Core Concepts

### 2.1 Why create_all is not enough

create_all checks whether each table exists and creates the missing ones. It does not compare columns. It will not add a column or change a type or drop anything. That makes it unsafe as a way to evolve a database that already holds data.

### 2.2 Migrations as versioned scripts

Each Alembic migration is a Python file in the versions folder. It has an upgrade() function that moves the schema forward and a downgrade() function that moves it back. Inside them you call operations like op.add_column and op.create_table.

### 2.3 A migration history

Every migration file stores its own revision id and the id of the migration before it in down_revision. That forms a chain from the first migration to the newest one which is called head. Alembic also creates a small table named alembic_version in your database. It holds the id of the migration the database is currently at.

### 2.4 Alembic and SQLAlchemy work together

In env.py you point Alembic at your Base.metadata. Alembic can then compare your models with the real database and write a draft migration for the difference. This is called autogenerate and it is the subject of the next topic.

| Approach | Handles Schema Changes |
|---|---|
| Base.metadata.create_all | Creates missing tables only and never alters existing ones |
| Alembic | Applies every change as a versioned migration and tracks the current version in alembic_version |

### 2.5 The files Alembic creates

alembic init creates an alembic.ini file and an alembic folder. alembic.ini holds settings like the database URL. alembic/env.py runs every time you use an Alembic command. It connects to the database and passes your metadata to Alembic. alembic/versions holds the migration scripts. All of these files belong in Git next to your application code.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow understanding the Alembic flow**
> 
> - Install Alembic and run alembic init once in the project root.
> - Set the database URL in alembic.ini or read it from an environment variable in env.py.
> - Import your Base in env.py and set target_metadata to Base.metadata.
> - Change a model and generate a migration. This is covered in the next topic.
> - Review the script and apply it with alembic upgrade head.

![Base.metadata.create_all only creating tables never altering existing ones](../images/alembic/1786059517956-123337319.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Migrations form an ordered chain. Each one names the migration before it. Alembic walks that chain forward on upgrade and backward on downgrade.

![Migration 001 then 002 then 003 a ordered version history](../images/alembic/1786059519636-556594962.png)

---

## 5. Examples

### 5.1 A simple example

Install Alembic and create its files in the project root. The generic template shown here works with normal synchronous SQLAlchemy engines. Projects built on async SQLAlchemy can use alembic init -t async instead.

```bash
pip install alembic
alembic init alembic

# Files created:
# alembic.ini
# alembic/env.py
# alembic/script.py.mako
# alembic/README
# alembic/versions/

```

Run alembic list_templates to see the other templates. The pyproject template keeps the settings in pyproject.toml instead of alembic.ini.

### 5.2 A slightly bigger example

Real projects should not hard code a database password in alembic.ini. This env.py change reads the URL from the same DATABASE_URL environment variable that the FastAPI app uses. It also imports the models so autogenerate can see them.

```python
# alembic/env.py  (only the lines you change)
import os

from alembic import context

from myapp.models import Base

config = context.config

database_url = os.environ.get("DATABASE_URL")
if database_url:
    config.set_main_option("sqlalchemy.url", database_url)

target_metadata = Base.metadata

```

If your database was first created with create_all it already has tables but no alembic_version table. Generate a first migration that matches the current schema. Then run alembic stamp head once on that database. stamp writes the version into alembic_version without running any SQL so Alembic knows the tables already exist.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Open source projects show what a long migration history looks like. Apache Airflow ships its database schema changes as Alembic migrations and every Airflow upgrade runs them with the airflow db migrate command. Anyone can open its migrations folder on GitHub and trace when each column was added.

---

## 6. Code Implementation

The two settings that connect Alembic to your project. The URL goes in alembic.ini and the metadata goes in env.py.

```python
# alembic.ini
# sqlalchemy.url = postgresql+psycopg://user:pass@localhost/mydb

# alembic/env.py
from myapp.models import Base

target_metadata = Base.metadata

```

---

## 7. Libraries & Ecosystem

- Alembic which is the migration tool written by the author of SQLAlchemy.
- SQLAlchemy whose model metadata Alembic compares with the live database.
- Git which stores the migration scripts next to the application code so every environment runs the same history.
- SQLModel projects use Alembic in the same way because SQLModel models are SQLAlchemy models underneath.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Changes a database that already holds data without losing it.
- Every change is recorded in order so any environment can be brought up to date with one command.
- Works directly with your existing SQLAlchemy models.

### 8.2 Limitations

- Adds setup and a process compared with calling create_all in a prototype.
- Autogenerated migrations need human review because some changes are detected wrongly.
- Two developers creating migrations at the same time can produce two heads that need an alembic merge.

### 8.3 Alternatives to consider

For a throwaway prototype with no real data create_all is simpler. Switch to Alembic as soon as data exists that you cannot lose. Remove the create_all call from app startup at that point so the two do not fight.

---

## 9. Best Practices

- Adopt Alembic as soon as the app has data worth keeping.
- Read the database URL from an environment variable instead of hard coding it.
- Commit the alembic folder and alembic.ini to Git.
- Review every generated migration before applying it.

---

## 10. Real Company Usage

Alembic is the migration tool named in the official SQLAlchemy documentation. The FastAPI full stack template from the FastAPI author uses it for its database.

Large open source projects like Apache Airflow manage their schema with Alembic and their migration folders double as a readable history of the schema.

Teams commonly review migration files in pull requests with the same care as application code.

---

## 11. Hands-on Project

Set up Alembic in a tiny project and prove that it can see your models. You will create the first real migration in the next topic.

```bash
pip install alembic sqlalchemy
mkdir alembic-demo && cd alembic-demo
mkdir myapp && touch myapp/__init__.py

cat > myapp/models.py <<'EOF'
from sqlalchemy import Column, Integer, String
from sqlalchemy.orm import declarative_base

Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String(50), unique=True, nullable=False)
EOF

alembic init alembic

# Edit alembic.ini and set:
#   sqlalchemy.url = sqlite:///./app.db
# Edit alembic/env.py and replace target_metadata = None with:
#   from myapp.models import Base
#   target_metadata = Base.metadata

alembic current
alembic check

```

alembic current prints two INFO lines and no revision id because nothing has been applied yet. alembic check ends with FAILED: New upgrade operations detected and lists an add_table operation for users. That failure is the good news. It proves Alembic is reading your models and comparing them with the empty database.

---

## 12. Production Tips & Debugging

- If autogenerate or check sees no tables confirm target_metadata in env.py points at the Base your models use.
- If env.py fails with ModuleNotFoundError run Alembic from the project root. The default prepend_sys_path = . setting in alembic.ini adds that folder to the import path.
- Keep the URL Alembic uses identical to the one the app uses or you will migrate the wrong database.
- Stop calling create_all on startup once Alembic manages the schema.

> **Common mistake**
> 
> Relying on Base.metadata.create_all after real data exists. It cannot alter an existing table so new columns never appear and the app fails at runtime.

---

## 13. Summary

Alembic stores schema changes as versioned migration scripts and tracks the current version in the alembic_version table. A database can then evolve safely while it holds real data.

- alembic init creates alembic.ini and env.py and a versions folder.
- env.py must point target_metadata at your Base.metadata.
- The next topic covers Create Migration where you generate a real migration script from a model change.

