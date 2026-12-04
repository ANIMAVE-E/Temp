# 2xx Responses

*AI Engineer › FastAPI › Status Codes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/2xx-responses

Every response carries a status code that tells the client what happened. This topic covers the 2xx range. These are the codes that mean the request succeeded.

FastAPI returns 200 by default. 201 and 204 describe creation and empty responses more precisely and 202 tells the client that work was accepted but has not finished yet.

![A request that succeeds a 2xx status code telling the client it worked](../images/2xx-responses/1786055004748-435411954.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team built an endpoint that created a new record on every call but it still returned the default 200. Their mobile client could not tell a create apart from a plain read without parsing the body. Adding status_code=201 to the decorator fixed that and matched what REST clients and generated SDKs expect from a creation endpoint.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Returning 200 for every kind of success loses information. A client cannot tell a simple fetch apart from an action that created something new without inspecting the response body.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Each 2xx code describes a different kind of success. Clients and tools can react correctly from the status line alone.

---

## 2. Core Concepts

### 2.1 200 OK the general case

200 is the default success code. It fits GET requests and most successful operations that return a body.

### 2.2 201 Created

201 tells the client a new resource was created. It is the usual code for a POST that adds something new. A good 201 response also sends a Location header with the URL of the new resource.

### 2.3 204 No Content

204 means the request succeeded and there is no body to return. It is common for DELETE. FastAPI sends an empty body for a 204 endpoint even if the function returns None.

### 2.4 Setting the status code

status_code on the path operation decorator sets the default success code for that endpoint and replaces the automatic 200. It also appears in the generated docs. When the code depends on what happened at runtime add a Response parameter and set response.status_code inside the function.

| Code | Constant | Meaning |
|---|---|---|
| 200 | HTTP_200_OK | General success with a response body |
| 201 | HTTP_201_CREATED | A new resource was created |
| 202 | HTTP_202_ACCEPTED | Work was accepted and will finish later |
| 204 | HTTP_204_NO_CONTENT | Success with no body to return |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow choosing a 2xx code**
> 
> - Decide what kind of success this endpoint represents.
> - Pick 200 for a general case 201 for creation 202 for queued work and 204 for no body.
> - Set status_code on the decorator or set response.status_code at runtime when it depends on the outcome.
> - The client receives a status code that matches what actually happened.

![No status_code set defaulting to 200 status_code=201 set returning 201 instead](../images/2xx-responses/1786055008558-489465267.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

200 201 and 204 cover most successful API responses. Each one tells the client a different outcome.

![2xx codes 200 for general success 201 for creation 204 for success with no body](../images/2xx-responses/1786055006842-322358539.png)

---

## 5. Examples

### 5.1 A simple example

A GET endpoint with no status_code set. FastAPI returns the default 200.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()


@app.get("/health")
def health():
    return {"status": "ok"}


client = TestClient(app)
response = client.get("/health")
print(response.status_code, response.json())
```

Output:

```text
200 {'status': 'ok'}
```

### 5.2 A slightly bigger example

A PUT endpoint that creates a profile the first time and updates it after that. It returns 201 with a Location header on create and 200 on update by setting response.status_code at runtime.

```python
from fastapi import FastAPI, Response, status
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

profiles = {}


class Profile(BaseModel):
    city: str


@app.put("/profiles/{username}", status_code=status.HTTP_200_OK)
def upsert_profile(username: str, profile: Profile, response: Response):
    if username not in profiles:
        response.status_code = status.HTTP_201_CREATED
        response.headers["Location"] = f"/profiles/{username}"
    profiles[username] = profile.city
    return {"username": username, "city": profile.city}


client = TestClient(app)
first = client.put("/profiles/meera", json={"city": "Pune"})
print(first.status_code, first.headers.get("location"), first.json())
second = client.put("/profiles/meera", json={"city": "Indore"})
print(second.status_code, second.headers.get("location"), second.json())
```

Output:

```text
201 /profiles/meera {'username': 'meera', 'city': 'Pune'}
200 None {'username': 'meera', 'city': 'Indore'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Take an e-commerce API. Order creation cart item addition and review submission all return 201. Delete endpoints return 204 with no body. Report generation returns 202 because the report is built later. A client built against this API can rely on the status code alone to know what happened. Public APIs such as GitHub's REST API follow this same pattern and document 201 for creates and 204 for deletes.

---

## 6. Code Implementation

Three endpoints that return 200 201 and 204. The POST endpoint takes a Pydantic body model as in the Request Body module. The GET endpoint raises a 404 for a missing id instead of returning an empty dict with 200. The 4xx topic covers that in detail.

```python
from fastapi import FastAPI, HTTPException, status
from pydantic import BaseModel

app = FastAPI()

items = {}


class ItemIn(BaseModel):
    name: str


@app.get("/items/{item_id}")
def get_item(item_id: int):
    if item_id not in items:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Item not found")
    return items[item_id]


@app.post("/items", status_code=status.HTTP_201_CREATED)
def create_item(item: ItemIn):
    item_id = len(items) + 1
    items[item_id] = {"id": item_id, "name": item.name}
    return items[item_id]


@app.delete("/items/{item_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_item(item_id: int):
    items.pop(item_id, None)
```

---

## 7. Libraries & Ecosystem

- The fastapi status module with readable constants like status.HTTP_201_CREATED instead of raw numbers.
- The generated docs at /docs which show the success status code you set for each endpoint.
- RFC 9110 the HTTP Semantics standard that defines the meaning of every 2xx code.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Communicates the exact kind of success to a client without needing to inspect the response body.
- Follows widely understood REST conventions making the API easier to integrate with.
- Using the status module constants keeps code more readable than raw numbers.

### 8.2 Limitations

- Choosing between close codes such as 200 and 204 for an update can be a judgement call in edge cases.
- Some older clients treat every 2xx code the same which reduces the practical benefit.
- A 204 cannot carry a body. If the client needs the updated data back use 200 instead.

### 8.3 Alternatives to consider

When no consumer cares about the exact 2xx code the default 200 keeps things simple.

---

## 9. Best Practices

- Use 201 for endpoints that create a new resource and add a Location header pointing to it.
- Use 204 for actions with no response body such as deletes.
- Use 202 when work is queued for later and give the client a way to check progress.
- Use the status module constants instead of raw numbers for readability.

---

## 10. Real Company Usage

Most REST APIs follow the 200 201 204 convention for their core create read update and delete operations. GitHub's REST API documents 201 Created for creating a repository and 204 No Content for deleting one.

Published API style guides such as the Microsoft REST API Guidelines and the Zalando RESTful API Guidelines describe which success codes to use for each kind of operation.

Client SDKs generated from OpenAPI specs read the documented 2xx codes to build their success handling. This is one reason to set status_code on the decorator so it appears in the spec.

---

## 11. Hands-on Project

This project builds a small items API with 201 200 204 and 202 and calls it with TestClient so you can run the file directly and read the real results. BackgroundTasks runs a function after the response is sent. A later module covers it fully. Here it only shows why 202 fits queued work.

```python
from fastapi import BackgroundTasks, FastAPI, HTTPException, Response, status
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

items = {}
reports = []


class ItemIn(BaseModel):
    name: str


@app.get("/items/{item_id}")
def get_item(item_id: int):
    if item_id not in items:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Item not found")
    return items[item_id]


@app.post("/items", status_code=status.HTTP_201_CREATED)
def create_item(item: ItemIn, response: Response):
    item_id = len(items) + 1
    items[item_id] = {"id": item_id, "name": item.name}
    response.headers["Location"] = f"/items/{item_id}"
    return items[item_id]


@app.delete("/items/{item_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_item(item_id: int):
    items.pop(item_id, None)


def build_report():
    reports.append("stock report ready")


@app.post("/reports", status_code=status.HTTP_202_ACCEPTED)
def request_report(background_tasks: BackgroundTasks):
    background_tasks.add_task(build_report)
    return {"message": "Report queued"}


client = TestClient(app)

created = client.post("/items", json={"name": "Notebook"})
print("POST", created.status_code, created.headers["location"], created.json())

fetched = client.get("/items/1")
print("GET", fetched.status_code, fetched.json())

deleted = client.delete("/items/1")
print("DELETE", deleted.status_code, repr(deleted.content))

queued = client.post("/reports")
print("REPORT", queued.status_code, queued.json(), reports)
```

Expected output. Note the Location header on the 201 and the empty body on the 204:

```text
POST 201 /items/1 {'id': 1, 'name': 'Notebook'}
GET 200 {'id': 1, 'name': 'Notebook'}
DELETE 204 b''
REPORT 202 {'message': 'Report queued'} ['stock report ready']
```

---

## 12. Production Tips & Debugging

- If a client cannot tell whether an action created something check that the endpoint sets 201.
- Do not return data from a 204 endpoint. The client will never see it so return 200 with the body instead.
- Document the 2xx code for every endpoint. Clients often build logic around it.
- When a status code looks wrong check whether a runtime response.status_code assignment is overriding the decorator value.

> **Common mistake**
> 
> Returning 200 for every endpoint no matter what happened. A more precise 2xx code would have told the client what kind of success it was.

---

## 13. Summary

2xx status codes describe the kind of success. 200 is the general case 201 means created 202 means accepted for later and 204 means no content.

- Setting status_code on the decorator overrides the automatic 200 and documents it.
- Setting response.status_code inside the function picks the code at runtime.
- The next topic covers 3xx Responses the family of codes for redirects and caching.

