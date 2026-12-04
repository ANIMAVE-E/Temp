# List Parameters

*AI Engineer › FastAPI › Query Parameters* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/list-parameters

The last four topics covered required optional default and boolean query parameters. Each of them held one single value. This topic covers list parameters which accept several values under the same query parameter name.

A common example is filtering by more than one tag or category at once. FastAPI lets you declare a query parameter as a list and collects every matching value into it automatically.

![A request with tag equals a and tag equals b both values captured together as a list](../images/list-parameters/1786052640161-59821645.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a product filter needed users to select more than one category at once like electronics and books and see items matching either one. A single string query parameter could only hold one value. Declaring category as a list let the frontend send `?category=electronics&category=books` and FastAPI collected both into one Python list ready to filter against.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A single query parameter holds one value. Many real filters need to accept several options at once like several tags or categories.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A list query parameter lets a client send the same parameter name several times in one URL. FastAPI collects every value into a real Python list automatically.

---

## 2. Core Concepts

### 2.1 Declaring a list query parameter

You declare a list query parameter with a list type and `Query()` like `category: Annotated[list[str], Query()] = []`. The Query part is required. Without it FastAPI treats a list type as part of the request body instead of the query string. The code below shows the trap. The repeated values in the URL are ignored and the parameter does not even appear in the OpenAPI parameters list. The built in `list[str]` works on Python 3.9 and later. `List[str]` from the typing module is the older equivalent.

```python
from typing import List

from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()

@app.get("/broken")
def broken(category: List[str] = []):
    return {"category": category}

client = TestClient(app)
print(client.get("/broken?category=books&category=electronics").json())
print(app.openapi()["paths"]["/broken"]["get"].get("parameters"))

# Output
# {'category': []}
# None
```

### 2.2 Sending multiple values

A client sends several values by repeating the same key like `/items?tag=a&tag=b`. FastAPI does not split a comma separated value. `?tag=a,b` arrives as one item with the text a,b.

### 2.3 A default of an empty list

If no value is sent and the default is an empty list your function receives an empty list rather than None. You can also use `list[str] | None = None` if you need to tell apart no filter from an empty filter.

### 2.4 Order is preserved

The values arrive in your list in the same order the client sent them. That matters if your logic depends on order like a list of fields to sort by.

### 2.5 Each value still validated individually

If you declare `Annotated[list[int], Query()]` every value is converted and validated on its own exactly like a single int parameter. When one value is invalid the error location includes its position like `['query', 'exclude_id', 1]` for the second value.

| URL | Captured Value |
|---|---|
| /items?tag=a&tag=b | ['a', 'b'] |
| /items?tag=a | ['a'] |
| /items | [] when the default is an empty list |
| /items?tag=a,b | ['a,b'] one item because commas are not split |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using a list query parameter**
> 
> - Import `Annotated` from typing and `Query` from fastapi.
> - Declare the parameter as `Annotated[list[str], Query()]` with a default like an empty list.
> - A client repeats the same parameter name once per value in the URL.
> - FastAPI collects every value into one Python list in the order they were sent and validates each one.

![The same query key sent more than once with each value collected into one list](../images/list-parameters/1786052643424-350371690.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

When no value is sent a list parameter with an empty list default arrives as an empty list and not as an error or None.

![No tag parameter sent at all with the list defaulting to an empty list not an error](../images/list-parameters/1786052647167-598485805.png)

Filtering logic usually keeps an item if it matches any value in the list and leaves it out otherwise.

![Every item checked against the list kept if it matches any tag left out if it matches none](../images/list-parameters/1786052650003-970457819.png)

---

## 5. Examples

### 5.1 A simple example

A product listing endpoint accepting several category values at once and returning items in any of them. The last call shows that a comma separated value is treated as a single category that matches nothing.

```python
from typing import Annotated

from fastapi import FastAPI, Query
from fastapi.testclient import TestClient

app = FastAPI()

products = [
    {"name": "Notebook", "category": "stationery"},
    {"name": "Laptop", "category": "electronics"},
    {"name": "Novel", "category": "books"},
]

@app.get("/products")
def list_products(category: Annotated[list[str], Query()] = []):
    if not category:
        return [p["name"] for p in products]
    return [p["name"] for p in products if p["category"] in category]

client = TestClient(app)
print(client.get("/products").json())
print(client.get("/products?category=books").json())
print(client.get("/products?category=books&category=electronics").json())
print(client.get("/products?category=books,electronics").json())

# Output
# ['Notebook', 'Laptop', 'Novel']
# ['Novel']
# ['Laptop', 'Novel']
# []
```

### 5.2 A slightly bigger example

A blog search endpoint accepting several tag values together with a separate single author filter. A post matches when it has any of the requested tags.

```python
from typing import Annotated

from fastapi import FastAPI, Query
from fastapi.testclient import TestClient

app = FastAPI()

posts = [
    {"title": "Hello FastAPI", "author": "meera", "tags": ["python", "api"]},
    {"title": "Docker for beginners", "author": "arjun", "tags": ["devops"]},
    {"title": "Async views", "author": "meera", "tags": ["python", "async"]},
]

@app.get("/posts")
def search_posts(
    tag: Annotated[list[str], Query()] = [],
    author: str | None = None,
):
    result = posts
    if tag:
        result = [p for p in result if any(t in p["tags"] for t in tag)]
    if author is not None:
        result = [p for p in result if p["author"] == author]
    return {"tags": tag, "titles": [p["title"] for p in result]}

client = TestClient(app)
print(client.get("/posts?tag=api&tag=devops").json())
print(client.get("/posts?tag=python&author=meera").json())

# Output
# {'tags': ['api', 'devops'], 'titles': ['Hello FastAPI', 'Docker for beginners']}
# {'tags': ['python'], 'titles': ['Hello FastAPI', 'Async views']}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A job search platform lets a candidate select several skills like Python SQL and Docker and sends them as repeated skill query parameters. The backend collects them into one list and returns any job matching at least one of them. The hands-on project below builds this with an extra list of job ids to exclude.

---

## 6. Code Implementation

A products endpoint filtering by a list of categories with the required Query marker.

```python
from typing import Annotated

from fastapi import FastAPI, Query

app = FastAPI()

products = [
    {"name": "Notebook", "category": "stationery"},
    {"name": "Laptop", "category": "electronics"},
    {"name": "Novel", "category": "books"},
]

@app.get("/products")
def list_products(category: Annotated[list[str], Query()] = []):
    if not category:
        return products
    return [p for p in products if p["category"] in category]

# GET /products                                     -> all three products
# GET /products?category=stationery&category=books   -> Notebook and Novel
```

---

## 7. Libraries & Ecosystem

- Query from fastapi which marks a list typed parameter as a query parameter.
- Pydantic which validates every value inside the list against its declared type.
- The docs at /docs which show a list parameter with a button to add more values.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A list parameter lets a client filter by several options in one request no extra endpoint needed.
- Each value is still validated individually catching a bad entry anywhere in the list.
- It matches how most real multi select filters actually work on a frontend.

### 8.2 Limitations

- Very long URLs with many repeated values are hard to read and debug by hand.
- Some frontend libraries send arrays as tag[]=a or as one comma separated value which FastAPI does not read as a list.
- Browsers servers and proxies limit URL length so a very large set of values belongs in a request body.

### 8.3 Alternatives to consider

For a large or complex filter a POST endpoint accepting a structured JSON request body is often a cleaner choice than a URL with many repeated parameters. Request bodies are covered in the next module.

---

## 9. Best Practices

- Always wrap a list query parameter in Query() or FastAPI will look for it in the body.
- Give it a default like an empty list so a request without any values still works.
- Move to a request body if the list could grow very large.

---

## 10. Real Company Usage

E-commerce filters commonly use repeated query keys for selecting several brands or sizes at once. You can see this in the URL bar when you tick several brand boxes on many shopping sites.

The Elasticsearch terms query and SQL IN clauses are the usual backend tools that receive such a list and match any of its values.

The OpenAPI specification describes this repeated key style as form style with explode set to true and that is the default style FastAPI documents for list query parameters.

---

## 11. Hands-on Project

This hands-on project builds the job search from 5.3 with a list of skills and a list of integer job ids to exclude.

```python
from typing import Annotated

from fastapi import FastAPI, Query
from fastapi.testclient import TestClient

app = FastAPI()

jobs = {
    101: {"role": "Backend Engineer", "skills": ["python", "sql"]},
    102: {"role": "DevOps Engineer", "skills": ["docker", "linux"]},
    103: {"role": "Data Analyst", "skills": ["sql", "excel"]},
}

@app.get("/jobs")
def find_jobs(
    skill: Annotated[list[str], Query()] = [],
    exclude_id: Annotated[list[int], Query()] = [],
):
    matches = []
    for job_id, job in jobs.items():
        if job_id in exclude_id:
            continue
        if not skill or any(s in job["skills"] for s in skill):
            matches.append(job["role"])
    return {"skills": skill, "matches": matches}

client = TestClient(app)
print(client.get("/jobs?skill=sql&skill=docker").json())
print(client.get("/jobs?skill=sql&exclude_id=103").json())
r = client.get("/jobs?exclude_id=101&exclude_id=abc")
print(r.status_code, r.json()["detail"][0]["loc"])

# Output
# {'skills': ['sql', 'docker'], 'matches': ['Backend Engineer', 'DevOps Engineer', 'Data Analyst']}
# {'skills': ['sql'], 'matches': ['Backend Engineer']}
# 422 ['query', 'exclude_id', 1]
```

The first call returns three roles because each one has sql or docker. The second excludes job 103 so only one role is left. In the third call the second exclude_id value abc is not an integer so FastAPI rejects the request and the error location points at index 1 of the list.

---

## 12. Production Tips & Debugging

- If repeated values never arrive check that the parameter uses Query(). Without it the list is read from the body.
- If only the last value arrives check that the type is a list and not a plain str.
- Test with zero one and several values and check what your frontend library actually sends for arrays.

> **Common mistake**
> 
> Writing `category: List[str] = []` without Query(). FastAPI then expects the list in the request body so a GET request always sees an empty list and the filter silently does nothing. A related mistake is declaring a plain str when clients send several values. The parameter then receives only the last value.

---

## 13. Summary

A list query parameter accepts several values under the same parameter name collecting them into one real Python list in the order they were sent.

- Use Annotated[list[str], Query()] because a bare list type is read from the body.
- Each value is validated individually against its declared type.
- It fits multi select filters like several tags or categories at once.
- The next and final topic in this module covers using multiple different query parameters together on one endpoint.

