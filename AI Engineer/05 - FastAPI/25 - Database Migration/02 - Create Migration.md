# Create Migration

*AI Engineer › FastAPI › Database Migration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/create-migration

The previous topic set up Alembic and pointed it at your models. This topic covers the command that writes a migration script whenever a model changes.

Every migration contains two functions called upgrade and downgrade. One applies the change and the other reverses it. The next two topics run them against a real database.

![A model change detected alembic revision autogenerate creating a new migration script](../images/create-migration/1786059568127-146033303.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team in Chennai added a nullable phone_number column to their User model. They ran alembic revision --autogenerate with a short message. Alembic compared the model with the database and wrote a script containing one op.add_column call and a matching op.drop_column call. They read it in two minutes and committed it with the model change in the same pull request.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Writing ALTER TABLE statements by hand for every change is slow and easy to get wrong. A missed column or a wrong type only shows up when production breaks. Most changes can be detected automatically by comparing the models with the real database.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> alembic revision --autogenerate compares your models with the current database and writes a draft migration for the difference. You review it and fix anything it got wrong before it is applied.

---

## 2. Core Concepts

### 2.1 The autogenerate flag

--autogenerate connects to the database that alembic.ini or env.py points at. It reads the real tables and compares them with target_metadata. Added and removed tables and columns are detected along with nullable changes and most type changes and indexes. The database must already be at the latest revision. Otherwise Alembic stops with Target database is not up to date.

### 2.2 A migration script has two functions

Every generated file has an upgrade() function that applies the change and a downgrade() function that reverses it. The header stores revision which is this file id and down_revision which is the id of the migration before it. That link is what builds the chain.

### 2.3 Reviewing before trusting

Autogenerate is a draft. It cannot see renames. A renamed column shows up as one column dropped and a new one added which would delete the data. It also does not compare server defaults by default and it cannot detect changes to data or to CHECK constraints. Read every generated file before you commit it.

### 2.4 Descriptive migration messages

The -m message becomes part of the file name and the first line of the file. A clear message like add phone_number to users makes alembic history readable months later.

| Function | Purpose |
|---|---|
| upgrade() | Applies the schema change and moves the database forward |
| downgrade() | Reverses that exact change and moves the database back |

### 2.5 Adding a NOT NULL column to a table with data

Existing rows have no value for a new column. If the column is NOT NULL the ALTER TABLE fails on most databases. Either add it as nullable first and fill it in a later migration. Or give it a server_default so the database fills existing rows for you. For example sa.Column("is_active", sa.Boolean(), nullable=False, server_default=sa.true()).

### 2.6 Writing a migration by hand

alembic revision -m "message" without --autogenerate creates an empty file with blank upgrade and downgrade functions. Use it for data changes and renames and anything else autogenerate cannot detect.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow creating a migration**
> 
> - Make sure the database is at head with alembic current.
> - Change a SQLAlchemy model such as adding a column.
> - Run alembic revision --autogenerate -m with a clear message.
> - Open the new file in alembic/versions and review both functions.
> - Fix anything autogenerate got wrong and commit the file with the model change.

![An auto-generated migration reviewed by a developer corrected if needed](../images/create-migration/1786059570149-351180595.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Each migration file pairs an upgrade function with a downgrade function that undoes it. If the two do not mirror each other the rollback path is broken.

![A migration script containing an upgrade function and a downgrade function](../images/create-migration/1786059571850-781616176.png)

---

## 5. Examples

### 5.1 A simple example

Add a column to the model and generate a migration for it. The INFO lines tell you exactly what Alembic detected.

```bash
# myapp/models.py
#   phone_number = Column(String(15), nullable=True)

alembic revision --autogenerate -m "add phone_number to users"

# Output:
# INFO  [alembic.autogenerate.compare.tables] Detected added column 'users.phone_number'
# Generating .../alembic/versions/dd85f64f350a_add_phone_number_to_users.py ...  done

```

Your revision id will be different because Alembic generates a random one. Older Alembic versions print the detection line from alembic.autogenerate.compare instead. The message is the same.

### 5.2 A slightly bigger example

Rename phone_number to mobile in the model and autogenerate again. Alembic writes the first version below which would drop the column and every phone number in it. The corrected version renames the column in place and keeps the data.

```python
# What autogenerate writes for a rename
def upgrade() -> None:
    op.add_column("users", sa.Column("mobile", sa.String(length=15), nullable=True))
    op.drop_column("users", "phone_number")


def downgrade() -> None:
    op.add_column("users", sa.Column("phone_number", sa.String(length=15), nullable=True))
    op.drop_column("users", "mobile")


# The corrected version you should commit
def upgrade() -> None:
    op.alter_column("users", "phone_number", new_column_name="mobile")


def downgrade() -> None:
    op.alter_column("users", "mobile", new_column_name="phone_number")

```

Keep only the corrected pair in the real file. op.alter_column with new_column_name issues ALTER TABLE RENAME COLUMN. It works on PostgreSQL and MySQL and on SQLite 3.25 or newer. For more complex changes on SQLite Alembic offers batch mode through op.batch_alter_table which copies the table behind the scenes.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Renames are the best known autogenerate gap and the Alembic documentation lists them under what autogenerate does not detect. Teams usually add a rule to their pull request checklist. Any migration that drops a column must be read by a second person. That one rule catches most accidental drop and add renames before they reach production.

---

## 6. Code Implementation

A real file generated by Alembic for the new column. Recent Alembic templates add type hints to the header. The auto generated marker comments are removed here for clarity.

```python
"""add phone_number to users

Revision ID: dd85f64f350a
Revises: e7eba83885d0
Create Date: 2026-11-30 12:41:22.177954

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = "dd85f64f350a"
down_revision: Union[str, Sequence[str], None] = "e7eba83885d0"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema."""
    op.add_column("users", sa.Column("phone_number", sa.String(length=15), nullable=True))


def downgrade() -> None:
    """Downgrade schema."""
    op.drop_column("users", "phone_number")

```

---

## 7. Libraries & Ecosystem

- alembic revision with --autogenerate which writes the draft migration.
- alembic.op which provides add_column and drop_column and alter_column and create_table and create_index and execute.
- SQLAlchemy model metadata which is the source Alembic compares with the live database.
- alembic check which fails when the models have changes that no migration covers. It is useful in CI.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Saves you from writing ALTER TABLE statements by hand for routine changes.
- Always gives you a matching upgrade and downgrade pair to start from.
- Clear messages turn alembic history into a readable log of the schema.

### 8.2 Limitations

- Cannot detect renames and treats them as a drop plus an add.
- Data changes such as filling a new column or splitting a name field need code you write yourself.
- Needs a database at head to compare against.

### 8.3 Alternatives to consider

For changes that move or transform data write the migration by hand with alembic revision -m and op.execute or SQLAlchemy core statements. Autogenerate only sees structure and never data.

---

## 9. Best Practices

- Read every generated migration before committing it.
- Use a short clear -m message for every migration.
- Check every drop_column and drop_table line for a hidden rename.
- Add new NOT NULL columns with a server_default or in two steps.
- Run alembic check in CI so a model change without a migration fails the build.

---

## 10. Real Company Usage

The Alembic documentation has a section on what autogenerate detects and what it does not. It is worth reading once in full.

Many teams treat migration files as code and review them in the same pull request as the model change.

Renames and NOT NULL columns on large tables are the two most common reasons to edit a generated migration.

---

## 11. Hands-on Project

Continue in the alembic-demo project from the previous topic. First create the migration for the users table. Then add a column and generate a second migration on top of it.

```bash
alembic revision --autogenerate -m "create users table"

# autogenerate compares with the database so it must be at head first.
# The upgrade command is explained fully in the next topic.
alembic upgrade head

# Now add this line to the User model in myapp/models.py:
#   phone_number = Column(String(15), nullable=True)

alembic revision --autogenerate -m "add phone_number to users"
alembic history

# Output of alembic history (your ids will differ):
# a44ce3e234cd -> ff78b9271e61 (head), add phone_number to users
# <base> -> a44ce3e234cd, create users table

```

Open the new file in alembic/versions. Confirm that upgrade calls op.add_column for phone_number and downgrade calls op.drop_column for it. Then try running the autogenerate command again before upgrading. Alembic refuses with Target database is not up to date because your database is still one migration behind.

---

## 12. Production Tips & Debugging

- If autogenerate detects nothing check that the model module is imported in env.py through target_metadata.
- If it says Target database is not up to date run alembic upgrade head first.
- If a migration drops a column you meant to rename replace the drop and add with op.alter_column.
- If two developers created migrations at the same time alembic heads shows two heads. Join them with alembic merge heads.

> **Common mistake**
> 
> Committing an autogenerated rename without reading it. Alembic drops the old column and adds an empty new one and all existing data in that column is lost when the migration runs.

---

## 13. Summary

alembic revision --autogenerate compares your models with the live database and writes a migration with matching upgrade and downgrade functions.

- Always review the generated script and look hard at renames and NOT NULL columns.
- Write migrations by hand for data changes.
- The next topic covers Upgrade which applies a migration to the real database.

