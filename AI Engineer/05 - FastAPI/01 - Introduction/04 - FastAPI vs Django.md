# FastAPI vs Django

*AI Engineer › FastAPI › Introduction* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/fastapi-vs-django

The previous topic compared FastAPI against Flask a small micro framework. This topic compares it against Django. Django is a much larger batteries included framework.

Flask and FastAPI overlap a lot because both build APIs from small pieces. Django and FastAPI overlap much less. Django is built for complete websites with a database and staff tools while FastAPI is built for APIs. So the choice usually follows the shape of your project.

![A developer choosing between FastAPI for a focused API or Django for a full website with a built in admin panel](../images/fastapi-vs-django/1786048824540-466202009.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A small internal tool needed a simple admin interface where non technical staff could view and edit customer records directly without any custom frontend built at all. The Django admin panel generated automatically from the database models solved this in literally minutes staff could manage records through a ready made interface with zero custom code. That exact same admin panel simply does not exist in FastAPI since FastAPI is deliberately focused on building APIs not full websites with built in admin tooling.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Choosing a framework that does not match your actual project shape a focused API versus a full website means either missing useful built in tools or carrying unnecessary extra weight you never actually use.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing what Django bundles in an ORM an admin panel authentication and templates versus the focused API first approach lets you pick the framework that actually matches your real project.

---

## 2. Core Concepts

### 2.1 Scope focused versus batteries included

FastAPI is deliberately focused on building APIs well. Django is a full batteries included web framework bundling an ORM an admin panel authentication and a templating system all together.

### 2.2 The ORM difference

Django comes with its own ORM built in ready to use immediately. FastAPI has no built in ORM at all. You choose one yourself and the common choice is SQLAlchemy covered in the Database module.

### 2.3 The admin panel a unique Django feature

Django can automatically generate a working admin panel directly from your database models letting staff manage data through a ready made interface. FastAPI has no equivalent built in feature at all.

### 2.4 API first versus website first

FastAPI was built specifically for APIs from day one. Django was originally built for full websites with templates and server rendered pages. For JSON APIs most Django teams add Django REST Framework which is a separate third party package and not part of Django itself.

### 2.5 Learning curve and setup

FastAPI setup is minimal for a simple API. Django setup involves more built in structure and conventions upfront that pays off for a large full featured application but can feel like more than a small API needs.

| Aspect | FastAPI | Django |
|---|---|---|
| Primary focus | Building APIs | Full websites APIs added on top |
| Built in ORM | No you choose one | Yes included |
| Admin panel | Not built in | Generated automatically |
| Migrations | Separate tool like Alembic | Built in makemigrations and migrate |
| Async support | Native from the start | ASGI since 3.0 async views since 3.1 async ORM methods since 4.1 |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deciding between FastAPI and Django**
> 
> - Ask whether you are building a focused API or a full website with pages forms and an admin interface.
> - If it is just an API FastAPI focused approach usually fits better and stays lighter.
> - If you need a full website with an admin panel and built in user management Django batteries included approach saves real time.
> - Consider your team existing familiarity since both have real learning curves in different areas.

![FastAPI having no built in ORM choosing one like SQLAlchemy Django coming with a built in ORM ready to use immediately](../images/fastapi-vs-django/1786049521961-545001616.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The Django ORM is ready to use immediately with no extra setup needed. FastAPI has no ORM of its own you bring your own commonly SQLAlchemy.

![FastAPI having no built in ORM choosing one like SQLAlchemy Django coming with a built in ORM ready to use immediately](../images/fastapi-vs-django/1786048826913-780618895.png)

The Django admin panel connects directly to your database models letting a staff user manage records through a ready made interface without any custom code written for it.

![FastAPI staying focused letting you choose your own pieces Django bundling ORM admin auth and templates all together](../images/fastapi-vs-django/1786049526951-177415522.png)

The overall scope difference is really the core distinction. FastAPI stays focused and lets you choose your own pieces Django bundles everything together from the start.

![FastAPI staying focused letting you choose your own pieces Django bundling ORM admin auth and templates all together](../images/fastapi-vs-django/1786048830669-731897592.png)

---

## 5. Examples

### 5.1 A simple example

A small API serving data to a mobile app with no admin interface needed fits FastAPI well. The whole service can be one file.

```python
from fastapi import FastAPI

app = FastAPI()


@app.get("/offers/today")
def todays_offers():
    return [{"code": "DIWALI20", "discount_percent": 20}]
```

### 5.2 A slightly bigger example

An internal company tool where non technical staff manage records through a web interface fits the Django admin panel well. A few more lines in `admin.py` give staff a table with columns and a search box.

```python
# catalog/admin.py
from django.contrib import admin

from .models import Item


@admin.register(Item)
class ItemAdmin(admin.ModelAdmin):
    list_display = ["id", "name"]
    search_fields = ["name"]
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company building a customer facing mobile app backend with no need for server rendered pages or an admin panel chose FastAPI specifically for its lighter API focused approach and stronger async performance while a separate internal team building an operations dashboard needing exactly the kind of admin interface Django provides automatically chose Django for that different separate need.

---

## 6. Code Implementation

The same simple model defined in FastAPI using SQLAlchemy and in Django using its built in ORM. SQLAlchemy 2.0 uses `DeclarativeBase` and typed `Mapped` columns. Older tutorials still show `declarative_base()` and `Column` which work but are the legacy style. The Django model lives in an app folder and a second small file registers it with the admin panel.

```python
# FastAPI with SQLAlchemy 2.0 chosen separately as the ORM.
from sqlalchemy import String
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column


class Base(DeclarativeBase):
    pass


class Item(Base):
    __tablename__ = "items"
    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(100))
```

```python
# catalog/models.py
# Django using its own built in ORM.
from django.db import models


class Item(models.Model):
    name = models.CharField(max_length=100)

    def __str__(self):
        return self.name
```

```python
# catalog/admin.py
# This is all the admin panel needs.
from django.contrib import admin

from .models import Item

admin.site.register(Item)
```

---

## 7. Libraries & Ecosystem

- SQLAlchemy is the ORM most commonly paired with FastAPI and is covered in the Database module.
- SQLModel is written by the creator of FastAPI and combines SQLAlchemy models with Pydantic models in one class.
- SQLAdmin adds an admin interface for SQLAlchemy models in FastAPI though it is a separate package and not as complete as the Django admin.
- Django REST Framework and Django Ninja are the two common ways to build APIs on Django. Django Ninja uses Pydantic and type hints in a style close to FastAPI.
- Django ships its own admin authentication templating and migrations all bundled into the framework.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- FastAPI stays lighter and more focused specifically for building APIs.
- Django batteries included approach saves real time for a full website with an admin interface.
- FastAPI native async support gives it an edge for APIs that spend most of their time waiting on databases or other services.

### 8.2 Limitations

- FastAPI has no built in admin panel. Third party packages like SQLAdmin help but they are not as complete as the Django admin.
- Django being a larger framework can feel like more than a small focused API actually needs.
- Switching between the two frameworks mid project is real work not a quick change.

### 8.3 Alternatives to consider

If you want Django's admin and ORM but FastAPI style API code look at Django Ninja. It runs inside a Django project and uses Pydantic schemas and type hints for validation and docs. Django REST Framework is the older and more widely used choice for APIs on Django.

---

## 9. Best Practices

- Choose FastAPI when your actual project is just an API with no server rendered pages or admin panel needed.
- Choose Django when you need a full website including an admin interface and want that built in rather than assembled yourself.
- Evaluate based on your project actual shape not purely on which framework you have used before.

---

## 10. Real Company Usage

Instagram is the best known Django user. Its engineers have spoken publicly at PyCon about running one of the largest Django deployments in the world. Mozilla also runs its Firefox add-ons site on Django.

Netflix built Dispatch its open source incident management tool on FastAPI. Many machine learning teams choose FastAPI because a model behind a JSON endpoint needs no templates or admin pages.

Some companies run both. Django serves internal tools that need an admin panel while FastAPI serves customer facing APIs. Since both are Python the teams can share code like data models and utilities.

---

## 11. Hands-on Project

Build the same item store both ways and notice how much each framework gives you. First the FastAPI version. It wires SQLAlchemy to two endpoints and uses an in memory SQLite database so you can run it as one file.

```python
# fastapi_items.py
# pip install "fastapi[standard]" sqlalchemy
from fastapi import Depends, FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import String, create_engine, select
from sqlalchemy.orm import DeclarativeBase, Mapped, Session, mapped_column
from sqlalchemy.pool import StaticPool

engine = create_engine(
    "sqlite://",
    connect_args={"check_same_thread": False},
    poolclass=StaticPool,
)


class Base(DeclarativeBase):
    pass


class Item(Base):
    __tablename__ = "items"
    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(String(100))


Base.metadata.create_all(engine)

app = FastAPI()


def get_db():
    with Session(engine) as db:
        yield db


@app.post("/items")
def create_item(name: str, db: Session = Depends(get_db)):
    item = Item(name=name)
    db.add(item)
    db.commit()
    return {"id": item.id, "name": item.name}


@app.get("/items")
def list_items(db: Session = Depends(get_db)):
    rows = db.scalars(select(Item)).all()
    return [{"id": r.id, "name": r.name} for r in rows]


client = TestClient(app)
print(client.post("/items", params={"name": "Notebook"}).json())
print(client.post("/items", params={"name": "Pen"}).json())
print(client.get("/items").json())
```

```text
{'id': 1, 'name': 'Notebook'}
{'id': 2, 'name': 'Pen'}
[{'id': 1, 'name': 'Notebook'}, {'id': 2, 'name': 'Pen'}]
```

You chose the ORM wired up the session with `Depends` (covered in the Dependency Injection module) and wrote both endpoints. Now the Django version. Use the model and admin files from section 6 and run these commands.

```bash
pip install django
django-admin startproject shop .
python manage.py startapp catalog
# add "catalog" to INSTALLED_APPS in shop/settings.py
# write catalog/models.py and catalog/admin.py from section 6
python manage.py makemigrations catalog
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
# open http://127.0.0.1:8000/admin/ and log in
```

Log in at `/admin/` with the superuser you created. You already have pages to list add edit and delete items with zero frontend code and the migration files were generated for you. The FastAPI version has a working JSON API but building that same staff interface would take real extra work. That trade is the whole lesson in one exercise.

## 12. Production Tips & Debugging

- When debugging a Django ORM issue check the Django documentation first since its ORM behaves differently from SQLAlchemy.
- When debugging a FastAPI database issue remember the ORM itself like SQLAlchemy is a separate independent piece you chose yourself.
- Do not force a project that needs the Django admin panel into FastAPI because that feature has no built in equivalent there.

> **Common mistake**
> 
> Choosing FastAPI for a project that needs an admin interface for non technical staff then having to build that entire admin panel by hand something Django would have given automatically for free.

---

## 13. Summary

FastAPI and Django solve different shaped problems. FastAPI stays focused on building APIs well while Django bundles a full website framework including an ORM and an automatic admin panel.

- Choosing between them should depend on your actual project shape a focused API versus a full website.
- The Django admin panel is a real advantage that FastAPI has no built in equivalent for.
- The next topic covers ASGI the underlying interface that makes FastAPI async performance possible.

