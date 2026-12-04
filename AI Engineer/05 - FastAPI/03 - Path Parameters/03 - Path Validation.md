# Path Validation

*AI Engineer › FastAPI › Path Parameters* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/path-validation

The previous topic covered type conversion where FastAPI turns URL text into an int or a float. This topic covers path validation. It adds extra rules to a path parameter beyond its basic type such as requiring a number to be positive or a username to have at least three characters.

A type hint alone tells FastAPI what kind of value to expect. Path validation lets you also say what a valid value looks like within that type. An int accepts minus five just as happily as five but your page numbers and product ids should never be negative.

![A path parameter requiring a positive number valid values accepted zero or negative rejected with a clear error](../images/path-validation/1786050434650-2337922.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a blog API accepted a page number in the URL like `/articles/page/1` and declared it only as an int. That accepted values like minus one. The pagination code then computed a negative offset and returned a confusing empty page instead of an error. Adding a rule that the page must be at least 1 rejected the bad value right at the API boundary with a clear 422 response that told the client exactly what was wrong.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A basic type hint like int accepts any integer including values that make no sense for your use case like a negative page number or an id of zero. Without validation every endpoint has to repeat its own if checks and some endpoints will forget.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Path validation lets you attach rules like greater than zero or at most 1000 to a path parameter. FastAPI checks them before your function runs so invalid input never reaches your business logic.

---

## 2. Core Concepts

### 2.1 The Path function

FastAPI provides a `Path` function imported from fastapi. You attach it to a path parameter to add validation rules and extra metadata like a title or description. The recommended modern style puts it inside `Annotated` like `item_id: Annotated[int, Path(gt=0)]`. The older style `item_id: int = Path(gt=0)` still works and you will see it in many existing projects. A path parameter is always required because it is part of the URL so you never give it a real default value.

### 2.2 Numeric constraints

For a numeric path parameter you can require it to be greater than a value with `gt` greater than or equal with `ge` less than with `lt` or less than or equal with `le`. You can combine them. `Path(ge=1, le=5)` accepts only 1 to 5 inclusive. These rules work for float parameters too.

### 2.3 String length constraints

For a text path parameter you can require a minimum length with `min_length` and a maximum length with `max_length`. You can also pass `pattern` with a regular expression when the text must follow a fixed format like an order code.

### 2.4 Validation happens automatically

Just like type conversion these extra rules are checked before your function runs. FastAPI first converts the text to the declared type and then applies your rules. If either step fails the client gets a 422 Unprocessable Entity response. The error body names the parameter in `loc` and explains the failed rule in `msg` such as Input should be greater than 0.

### 2.5 These rules also appear in the docs

The rules you declare are also written into the OpenAPI schema. So the interactive docs at `/docs` show the minimum and maximum values next to the parameter and anyone calling your API can see the constraints without reading your code.

| Rule | Meaning | Example |
|---|---|---|
| gt | Greater than a value | Path(gt=0) |
| ge | Greater than or equal to a value | Path(ge=1) |
| lt | Less than a value | Path(lt=100) |
| le | Less than or equal to a value | Path(le=1000) |
| min_length | Minimum text length | Path(min_length=3) |
| max_length | Maximum text length | Path(max_length=20) |
| pattern | Text must match a regular expression | Path(pattern="^ORD[0-9]+$") |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow adding path validation**
> 
> - Import `Annotated` from typing and `Path` from fastapi.
> - Declare the parameter as `Annotated[int, Path(gt=0)]` with the rules you need inside Path.
> - FastAPI converts the URL text to the declared type and then checks every rule.
> - A value that fails either check is rejected with a 422 error that names the parameter and the failed rule.

![The Path function adding extra rules to a path parameter beyond just its basic type](../images/path-validation/1786050436809-730123084.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

FastAPI supports a small set of rules for path parameters. Numbers get gt ge lt and le. Text gets min_length max_length and pattern. Together they cover most everyday constraints like positive ids and bounded page numbers.

![Common path validation rules gt ge lt and max_length](../images/path-validation/1786050438413-529180913.png)

Every rule you declare is also shown in the interactive docs so clients can see the allowed range before they make a request.

![Validation rules declared on a path parameter automatically shown in the interactive docs too](../images/path-validation/1786050440197-897776228.png)

---

## 5. Examples

### 5.1 A simple example

An item id that must be greater than zero. The test client from `fastapi.testclient` calls the app directly without starting a server so you can see the exact response. A request for item 7 works while item 0 is rejected with a 422 error that names the failed rule.

```python
from typing import Annotated

from fastapi import FastAPI, Path
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/items/{item_id}")
def read_item(item_id: Annotated[int, Path(gt=0)]):
    return {"item_id": item_id}

client = TestClient(app)
print(client.get("/items/7").json())
r = client.get("/items/0")
print(r.status_code, r.json())

# Output
# {'item_id': 7}
# 422 {'detail': [{'type': 'greater_than', 'loc': ['path', 'item_id'], 'msg': 'Input should be greater than 0', 'input': '0', 'ctx': {'gt': 0}}]}
```

### 5.2 A slightly bigger example

A page number that must be between 1 and 1000 together with a username in the path that must be 3 to 20 characters long. The upper bound on the page stops a client from asking for absurd pages that would only produce slow empty queries.

```python
from typing import Annotated

from fastapi import FastAPI, Path
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/articles/page/{page}")
def read_page(page: Annotated[int, Path(ge=1, le=1000)]):
    return {"page": page}

@app.get("/profiles/{username}")
def read_profile(username: Annotated[str, Path(min_length=3, max_length=20)]):
    return {"username": username}

client = TestClient(app)
print(client.get("/articles/page/1000").json())
print(client.get("/articles/page/1001").json()["detail"][0]["msg"])
print(client.get("/profiles/ravi").json())
print(client.get("/profiles/ab").json()["detail"][0]["msg"])

# Output
# {'page': 1000}
# Input should be less than or equal to 1000
# {'username': 'ravi'}
# String should have at least 3 characters
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A ratings API accepts a star rating in the URL like `/ratings/5`. It uses `Path(ge=1, le=5)` so a value like 6 or 0 is rejected at the API boundary and can never be stored as invalid data. A discount endpoint in the same service uses `Path(ge=0, lt=100)` on a float so a 100 percent or negative discount can never reach the pricing code.

---

## 6. Code Implementation

Path parameters with extra validation rules using the Path function in the recommended Annotated style. The last route shows the older default value style which behaves the same.

```python
from typing import Annotated

from fastapi import FastAPI, Path

app = FastAPI()

@app.get("/items/{item_id}")
def read_item(item_id: Annotated[int, Path(gt=0, title="Item ID")]):
    return {"item_id": item_id}

@app.get("/ratings/{stars}")
def get_rating(stars: Annotated[int, Path(ge=1, le=5)]):
    return {"stars": stars}

@app.get("/discount/{percent}")
def get_discount(percent: Annotated[float, Path(ge=0, lt=100)]):
    return {"final_price": round(500 * (1 - percent / 100), 2)}

@app.get("/legacy/items/{item_id}")
def read_item_old_style(item_id: int = Path(gt=0)):
    return {"item_id": item_id}

# GET /ratings/5        -> 200 {"stars": 5}
# GET /ratings/6        -> 422 less_than_equal error
# GET /discount/20      -> 200 {"final_price": 400.0}
# GET /discount/100     -> 422 less_than error
# GET /legacy/items/0   -> 422 greater_than error (old style works the same)
```

---

## 7. Libraries & Ecosystem

- Pydantic which performs the actual checks that Path rules describe.
- The Path function from fastapi which holds the rules and metadata like title and description for one path parameter.
- The generated OpenAPI schema and the docs at /docs which show every declared rule to API users.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Invalid values are caught at the API boundary before they reach your logic.
- Rules are documented automatically so API users know the allowed range.
- It removes repetitive manual if checks from every endpoint.

### 8.2 Limitations

- Rules that depend on other data such as whether an id exists in the database cannot be expressed through Path.
- Overly strict rules can reject valid but unusual values like a very long but real name.
- It adds a little extra syntax compared to a plain type hint.

### 8.3 Alternatives to consider

When validation depends on more than one field together or on external data use a custom validator inside a Pydantic model covered in a later module. Checks like whether an id exists still belong inside your function where you can return a 404.

---

## 9. Best Practices

- Add rules to any path parameter with a known constraint like a positive id or a bounded page number.
- Keep rules reasonable so they do not reject valid edge cases.
- Open /docs after adding rules and confirm they appear as you expect.

---

## 10. Real Company Usage

Public APIs that paginate results usually reject a page number below 1. The GitHub REST API for example uses page and per_page values with a documented maximum page size.

Rating and review features commonly limit a star rating to the range 1 to 5 at the API layer.

The OWASP API Security guidance lists missing input validation as a common source of bugs. Constraints like gt and max_length are a cheap first line of defence.

---

## 11. Hands-on Project

Take the users endpoint from the path parameters topic and add one rule on top of the type hint. The test client calls it with a valid id then zero then a negative number.

```python
from typing import Annotated

from fastapi import FastAPI, Path
from fastapi.testclient import TestClient

app = FastAPI()

users = {1: "Priya", 2: "Rahul", 3: "Aditi"}

@app.get("/users/{user_id}")
def get_user(user_id: Annotated[int, Path(gt=0)]):
    return {"user_id": user_id, "name": users.get(user_id, "Unknown")}

client = TestClient(app)
print(client.get("/users/1").json())
print(client.get("/users/0").status_code, client.get("/users/0").json())
print(client.get("/users/-1").json()["detail"][0]["msg"])

# Output
# {'user_id': 1, 'name': 'Priya'}
# 422 {'detail': [{'type': 'greater_than', 'loc': ['path', 'user_id'], 'msg': 'Input should be greater than 0', 'input': '0', 'ctx': {'gt': 0}}]}
# Input should be greater than 0
```

The calls for `/users/0` and `/users/-1` are rejected even though 0 and minus one are valid integers because they fail the `gt=0` rule. Your function never runs for them. Run the app with `fastapi dev main.py` and try the same URLs in the browser to see the same JSON error.

## 12. Production Tips & Debugging

- If invalid data still reaches your business logic check whether a Path rule could have caught it earlier.
- Read the 422 error body. loc tells you which parameter failed and msg tells you which rule.
- Review your rules as business requirements change such as a higher page limit.

> **Common mistake**
> 
> Relying only on a type hint like int for a path parameter that needs an extra constraint like being positive. Invalid values then fail much later deep in the application logic instead of at the API boundary with a clear message.

---

## 13. Summary

Path validation with the Path function adds rules to a path parameter beyond its basic type like requiring a number to be positive or within a range or a string to have a certain length.

- Invalid values are rejected with a 422 error before your function runs.
- Use Annotated[int, Path(gt=0)] in new code. The older default value style works the same.
- The rules are shown in the interactive documentation too.
- The next topic covers enum parameters which restrict a path parameter to one of a fixed set of values.

