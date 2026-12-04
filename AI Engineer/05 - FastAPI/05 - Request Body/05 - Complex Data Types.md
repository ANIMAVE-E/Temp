# Complex Data Types

*AI Engineer › FastAPI › Request Body* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/complex-data-types

Request bodies are not limited to strings numbers and booleans. This topic covers using richer Python types like lists dictionaries datetimes and UUIDs directly in a model.

FastAPI and Pydantic convert the raw JSON into these real Python types automatically so your code works with proper objects not raw text.

![A request body with a list of strings and a datetime and UUID parsed into real Python types](../images/complex-data-types/1786053227877-200020354.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an events API needed to accept a scheduled_at timestamp and a unique event_id in every request. By typing these fields as datetime and UUID instead of plain str they got real usable Python objects immediately with FastAPI rejecting any request sending a malformed date or a badly formed UUID before it ever reached their business logic.

### 1.2 The business problem

> 💡 **The business problem**
> 
> JSON only has a handful of primitive types. Real applications need dates unique identifiers and structured lists and manually parsing these from plain strings in every endpoint is repetitive and error-prone.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Pydantic understands many rich Python types beyond JSON primitives. Declaring a field with one of these types gets you automatic parsing and validation for free.

---

## 2. Core Concepts

### 2.1 Lists and sets

A field typed as list[str] or set[str] accepts a JSON array and gives you back a real Python list or set. A list keeps the order and any duplicates. A set removes duplicates and has no fixed order. JSON has no set type so a set goes back out as an array in the response.

### 2.2 Dictionaries

A field typed as dict accepts a JSON object. Writing dict[str, int] also checks every value so a key holding text instead of a number is rejected. A plain dict suits open ended metadata where the keys change from request to request.

### 2.3 Dates and times

Fields typed as datetime date or time accept ISO 8601 strings like 2026-12-05T18:30:00+05:30 and convert them into real Python objects. A datetime field also accepts a Unix timestamp number. If the string carries an offset like +05:30 for IST the datetime keeps it. Without an offset you get a naive datetime with no time zone attached.

### 2.4 UUIDs and other special types

A field typed as UUID checks that a string is a well formed UUID and gives you back a real UUID object. FastAPI turns it back into a plain string when it sends the response.

| Python Type | Accepts |
|---|---|
| list[str] | A JSON array of strings with order and duplicates kept |
| set[str] | A JSON array of strings with duplicates removed |
| dict[str, int] | A JSON object with string keys and int values |
| datetime | An ISO 8601 date time string or a Unix timestamp |
| UUID | A well formed UUID string |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using complex data types**
> 
> - Choose the Python type that matches the real data like datetime for a timestamp.
> - Declare it as the field type on your model.
> - A client sends the value as its JSON representation usually a string.
> - Pydantic parses and validates it into the real Python type before your code runs.

![A JSON string date parsed by Pydantic into a real datetime object](../images/complex-data-types/1786053233113-594303992.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Several of these richer types can sit side by side in the same model each converted independently into its proper Python form.

![A tags list a created_at datetime and an id UUID each converted into its real Python type](../images/complex-data-types/1786053230940-611940951.png)

---

## 5. Examples

### 5.1 A simple example

An article model with a tags field typed as list of str.

```python
from pydantic import BaseModel

class Article(BaseModel):
    title: str
    tags: list[str]
    unique_tags: set[str]

article = Article(
    title="FastAPI basics",
    tags=["python", "api", "python"],
    unique_tags=["python", "api", "python"],
)
print(article.tags)
# ['python', 'api', 'python']
print(sorted(article.unique_tags))
# ['api', 'python']
```

The same JSON array lands two different ways. The list keeps all three entries in order. The set drops the repeated python. The code sorts the set before printing only because a set has no fixed order.

### 5.2 A slightly bigger example

An event model combining a datetime field for scheduled_at and a UUID field for organizer_id.

```python
from datetime import datetime
from uuid import UUID
from pydantic import BaseModel

class Event(BaseModel):
    title: str
    scheduled_at: datetime
    organizer_id: UUID

event = Event(
    title="Meetup",
    scheduled_at="2026-12-05T18:30:00+05:30",
    organizer_id="3f2b8c1e-9a4d-4e7b-8c2a-1d5e6f7a8b9c",
)
print(event.scheduled_at.isoformat())
# 2026-12-05T18:30:00+05:30
print(event.scheduled_at.hour, event.scheduled_at.utcoffset())
# 18 5:30:00
print(type(event.organizer_id).__name__, event.organizer_id.version)
# UUID 4

from_timestamp = Event(title="Meetup", scheduled_at=1796477400, organizer_id=event.organizer_id)
print(from_timestamp.scheduled_at)
# 2026-12-05 13:30:00+00:00
```

The timestamp string becomes a real datetime that still knows it is 18:30 in IST with a +05:30 offset. The id string becomes a UUID object and you can even read its version. The last event passes a Unix timestamp instead and Pydantic converts it to the same moment in UTC.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A logging and analytics service accepts events with a timestamp field typed as datetime and a metadata field typed as a flexible dict. The datetime field is validated and normalized on the way in while the dict field stays open ended letting different event types attach whatever extra context they need without changing the model.

---

## 6. Code Implementation

An event model combining a list a datetime and a UUID.

```python
from datetime import datetime
from uuid import UUID
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class Event(BaseModel):
    title: str
    tags: list[str] = []
    scheduled_at: datetime
    organizer_id: UUID

@app.post("/events")
def create_event(event: Event):
    return {
        "title": event.title,
        "tag_count": len(event.tags),
        "year": event.scheduled_at.year,
        "organizer_id": str(event.organizer_id),
    }
```

---

## 7. Libraries & Ecosystem

- Pydantic providing built in support for datetime UUID and many other rich types.
- Python standard library types like datetime and uuid used directly as field types.
- The automatically generated docs showing the expected string format for each rich type.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes repetitive manual parsing code for dates UUIDs and structured lists in every endpoint.
- Catches a malformed date or UUID automatically before your business logic ever runs.
- Gives you real usable Python objects instead of plain strings needing further conversion.

### 8.2 Limitations

- A dict field with no further shape gives up structured validation for that part of the body.
- Clients need to know the exact expected string format for types like datetime.
- Very complex nested combinations of these types can make error messages harder to read at a glance.

### 8.3 Alternatives to consider

When a dict field needs real structure a proper nested model from the earlier topic gives you validation that a plain dict cannot.

---

## 9. Best Practices

- Use the Python type that matches the real data rather than falling back to str for everything.
- Reserve dict fields for data that truly is open ended not as a shortcut around defining a proper model.
- Check the generated docs to confirm the exact expected format for date and UUID fields.

---

## 10. Real Company Usage

Public APIs commonly send timestamps as ISO 8601 strings. GitHub's REST API for example returns fields like created_at in the form 2026-12-05T13:00:00Z which a datetime field parses directly.

UUIDs are a standard identifier format defined in RFC 9562 and databases such as PostgreSQL have a native uuid column type. That makes UUID fields a natural fit for order or session ids that are created in many places at once.

Payment APIs often accept a small free form metadata object. Razorpay calls it notes and stores whatever key value pairs you attach to an order. A dict field models exactly this kind of open ended data.

---

## 11. Hands-on Project

Here is the event endpoint extended with a typed metadata dict. It is tested with one good body and three bad ones. TestClient from fastapi.testclient calls the app directly so you can run the file without starting a server.

```python
from datetime import datetime
from uuid import UUID
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Event(BaseModel):
    title: str
    tags: list[str] = []
    scheduled_at: datetime
    organizer_id: UUID
    metadata: dict[str, int] = {}

@app.post("/events")
def create_event(event: Event):
    return {
        "title": event.title,
        "tag_count": len(event.tags),
        "year": event.scheduled_at.year,
        "organizer_id": event.organizer_id,
        "metadata": event.metadata,
    }

client = TestClient(app)
good = {
    "title": "Pune Python Meetup",
    "tags": ["python", "community"],
    "scheduled_at": "2026-12-05T18:30:00+05:30",
    "organizer_id": "3f2b8c1e-9a4d-4e7b-8c2a-1d5e6f7a8b9c",
    "metadata": {"expected_attendees": 120},
}
print(client.post("/events", json=good).json())
# {'title': 'Pune Python Meetup', 'tag_count': 2, 'year': 2026, 'organizer_id': '3f2b8c1e-9a4d-4e7b-8c2a-1d5e6f7a8b9c', 'metadata': {'expected_attendees': 120}}

def first_error(field, bad_value):
    r = client.post("/events", json={**good, field: bad_value})
    error = r.json()["detail"][0]
    return r.status_code, error["loc"], error["type"]

print(first_error("scheduled_at", "05/12/2026"))
# (422, ['body', 'scheduled_at'], 'datetime_from_date_parsing')
print(first_error("organizer_id", "1234"))
# (422, ['body', 'organizer_id'], 'uuid_parsing')
print(first_error("metadata", {"hall": "A"}))
# (422, ['body', 'metadata', 'hall'], 'int_parsing')
```

The good body comes back with the parsed year and the UUID turned back into a string. A date written as 05/12/2026 is not ISO 8601 so it fails with datetime_from_date_parsing. A short string like 1234 fails as a UUID. A metadata value that is not a number fails with a loc that names the exact key hall inside the dict.

---

## 12. Production Tips & Debugging

- If a datetime field rejects a value check that it is in ISO 8601 form like 2026-12-05T18:30:00+05:30 and not a local format like 05/12/2026.
- Use UUID fields for identifiers wherever uniqueness matters instead of plain strings.
- Keep dict fields documented separately since the generated docs cannot describe their internal shape.
- Ask clients to send an offset such as +05:30 or Z with every timestamp. Mixing naive and time zone aware datetimes causes errors when you compare them in Python.

> **Common mistake**
> 
> Typing a timestamp field as plain str instead of datetime losing automatic validation and forcing manual parsing later in the code.

---

## 13. Summary

Model fields are not limited to JSON primitives. Types like list dict datetime and UUID get parsed and validated automatically.

- Choose the Python type that matches the real shape of the data.
- Rich types give you real usable objects not plain strings needing further work.
- This completes Module 5. The next module covers Pydantic in much greater depth.

