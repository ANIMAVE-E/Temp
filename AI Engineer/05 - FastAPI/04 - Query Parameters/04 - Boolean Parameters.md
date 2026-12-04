# Boolean Parameters

*AI Engineer › FastAPI › Query Parameters* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/boolean-parameters

The previous topic covered default values. This topic focuses on boolean query parameters. They deserve their own look because a URL has no native true or false. Everything in it is text.

Turning a feature on or off with a query parameter like `?include_deleted=true` is an everyday pattern. FastAPI converts the text into a real Python bool for you.

![A GET request with active equals true converted by FastAPI into a real Python True](../images/boolean-parameters/1786052079794-829308088.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building an admin dashboard needed a way to show soft deleted records only when an admin asked for them. Soft deleted means the row is only marked as deleted instead of being removed. They added a boolean query parameter include_deleted with a default of false. The frontend appended `?include_deleted=true` when the admin ticked a checkbox and FastAPI turned that text into a Python True. Earlier the team had compared the raw string with true by hand and a client sending True with a capital T saw no deleted records at all.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A URL is just text. Something has to reliably convert text like true or 1 into a real boolean and reject text that is neither.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> With a bool type hint FastAPI converts the common text forms of true and false into a Python bool and rejects anything else. You never compare strings by hand.

---

## 2. Core Concepts

### 2.1 Declaring a boolean query parameter

You declare a boolean query parameter like any other with a bool type hint. Usually you also give it a default like `include_deleted: bool = False` so clients only send it when they want the non default behaviour.

### 2.2 Accepted text representations

FastAPI uses Pydantic for the conversion. It accepts true 1 yes on t and y as True and false 0 no off f and n as False. The table below lists the common ones.

### 2.3 Case insensitivity

The conversion is case insensitive so True true and TRUE are all treated the same way. ON and Yes work too.

### 2.4 Invalid values are rejected

A value that matches none of the recognised forms like maybe or 2 is rejected with a 422 error of type bool_parsing. An empty value is rejected too. So `?include_deleted` with no value or `?include_deleted=` does not mean true. The client must send a value.

### 2.5 The same rule applies to path parameters too

The same conversion applies to a bool typed path parameter. In practice booleans are almost always query parameters because a flag changes how a request is handled rather than which resource it points to.

| Text in URL | Converted Value |
|---|---|
| true 1 yes on t y | True |
| false 0 no off f n | False |
| TRUE or Yes or On | Same as lowercase because matching ignores case |
| maybe or 2 or empty | Rejected with 422 bool_parsing |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a boolean query parameter**
> 
> - A request arrives with text for a query parameter like `active=true`.
> - FastAPI reads the bool type hint for that parameter.
> - Pydantic compares the text case insensitively with the known true and false forms.
> - A match becomes True or False and anything else is rejected with a 422 error.

![Boolean conversion accepting true 1 yes and on for true and false 0 no and off for false](../images/boolean-parameters/1786052082083-869551213.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A boolean query parameter with a default lets a client switch behaviour on when needed while everyone else gets the default automatically.

![include_deleted defaulting to False a client sending true deleted items included too](../images/boolean-parameters/1786052083663-320022625.png)

The same conversion applies whether the value comes from a path parameter or a query parameter.

![Boolean conversion working the same way for both path parameters and query parameters](../images/boolean-parameters/1786052085236-425347792.png)

---

## 5. Examples

### 5.1 A simple example

A users endpoint with an optional active filter. Using `bool | None = None` gives three states. No value means all users while true and false filter in each direction.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

users = [
    {"name": "Kavya", "active": True},
    {"name": "Rohan", "active": False},
    {"name": "Sana", "active": True},
]

@app.get("/users")
def list_users(active: bool | None = None):
    if active is None:
        return [u["name"] for u in users]
    return [u["name"] for u in users if u["active"] == active]

client = TestClient(app)
print(client.get("/users").json())
print(client.get("/users?active=true").json())
print(client.get("/users?active=no").json())
r = client.get("/users?active=maybe")
print(r.status_code, r.json()["detail"][0]["msg"])

# Output
# ['Kavya', 'Rohan', 'Sana']
# ['Kavya', 'Sana']
# ['Rohan']
# 422 Input should be a valid boolean, unable to interpret input
```

### 5.2 A slightly bigger example

A search endpoint with a verbose flag that defaults to false. When a developer sends `verbose=1` the response also carries debug details while normal requests stay small.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

results = [{"title": "FastAPI tutorial", "score": 0.92}]

@app.get("/search")
def search(q: str, verbose: bool = False):
    response = {"query": q, "results": [r["title"] for r in results]}
    if verbose:
        response["debug"] = {"scores": [r["score"] for r in results], "index": "courses_v2"}
    return response

client = TestClient(app)
print(client.get("/search?q=fastapi").json())
print(client.get("/search?q=fastapi&verbose=1").json())

# Output
# {'query': 'fastapi', 'results': ['FastAPI tutorial']}
# {'query': 'fastapi', 'results': ['FastAPI tutorial'], 'debug': {'scores': [0.92], 'index': 'courses_v2'}}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An admin endpoint takes an include_deleted flag that defaults to false. Regular screens never send it and see only live records. The trash screen sends `include_deleted=true` and sees everything. The hands-on project below builds this endpoint and tries several spellings of true.

---

## 6. Code Implementation

An endpoint using a boolean query parameter with a default to toggle behaviour.

```python
from fastapi import FastAPI

app = FastAPI()

items = [
    {"name": "Notebook", "deleted": False},
    {"name": "Old Pen", "deleted": True},
]

@app.get("/items")
def list_items(include_deleted: bool = False):
    if include_deleted:
        return items
    return [i for i in items if not i["deleted"]]

# GET /items                       -> only items that are not deleted
# GET /items?include_deleted=true  -> every item including deleted ones
# GET /items?include_deleted=maybe -> 422 bool_parsing error
```

---

## 7. Libraries & Ecosystem

- Pydantic which performs the text to bool conversion behind every bool type hint.
- Starlette which parses the raw query string before the value reaches Pydantic.
- The docs at /docs which show a boolean query parameter as a true or false dropdown.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Clients get a simple clear way to switch behaviour on or off.
- FastAPI handles the conversion for many common spellings.
- A default keeps the common case simple for most clients.

### 8.2 Limitations

- Accepting many spellings can surprise a developer who expects only true or false.
- Many boolean flags on one endpoint make its behaviour hard to reason about.
- A plain bool can express only two states. Use bool | None when you need a third state meaning not specified.

### 8.3 Alternatives to consider

For a choice among more than two options use an enum query parameter which works the same way as the enum path parameters from the previous module. That is cleaner than stacking several boolean flags that may contradict each other.

---

## 9. Best Practices

- Choose descriptive names like include_deleted rather than vague ones like flag.
- Set a default that matches the common everyday case.
- Prefer an enum over several related boolean flags.

---

## 10. Real Company Usage

Admin and back office tools commonly use a flag like include_deleted or archived to show records that are hidden by default.

The Kubernetes API takes a boolean watch query parameter on list requests. Setting it to true turns a normal list call into a stream of change events.

The GitHub REST API list repository branches endpoint accepts a boolean protected query parameter to return only protected branches.

---

## 11. Hands-on Project

This hands-on project builds the admin listing with include_deleted and calls it with several spellings of true.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

items = [
    {"name": "Notebook", "deleted": False},
    {"name": "Old Pen", "deleted": True},
]

@app.get("/items")
def list_items(include_deleted: bool = False):
    if include_deleted:
        return [i["name"] for i in items]
    return [i["name"] for i in items if not i["deleted"]]

client = TestClient(app)
for value in ["", "true", "1", "yes", "ON", "false"]:
    url = "/items" if value == "" else f"/items?include_deleted={value}"
    print(url, client.get(url).json())

# Output
# /items ['Notebook']
# /items?include_deleted=true ['Notebook', 'Old Pen']
# /items?include_deleted=1 ['Notebook', 'Old Pen']
# /items?include_deleted=yes ['Notebook', 'Old Pen']
# /items?include_deleted=ON ['Notebook', 'Old Pen']
# /items?include_deleted=false ['Notebook']
```

Without the parameter Old Pen is hidden. With true 1 yes or ON it appears because all of them convert to True. With false it is hidden again. Try `/items?include_deleted=maybe` and `/items?include_deleted` with no value and you will get a 422 bool_parsing error for both.

## 12. Production Tips & Debugging

- If a boolean toggle seems to do nothing confirm the client is sending one of the recognised values.
- A flag with no value like ?verbose is rejected. Ask clients to send ?verbose=true.
- Consider whether a growing set of related flags would be clearer as a single enum.

> **Common mistake**
> 
> Declaring the parameter as str and comparing it with the text true by hand. Then True or 1 from another client silently counts as false. A bool type hint avoids this completely.

---

## 13. Summary

A boolean query parameter declared with a bool type hint lets FastAPI convert common text forms like true 1 yes and on into a Python bool and reject anything else.

- Matching ignores case and an empty value is rejected.
- Use bool with a default for simple flags and bool | None when you need a not specified state.
- The next topic covers list parameters which accept several values for the same query parameter name.

