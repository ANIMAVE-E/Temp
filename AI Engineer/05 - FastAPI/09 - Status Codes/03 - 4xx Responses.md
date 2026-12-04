# 4xx Responses

*AI Engineer › FastAPI › Status Codes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/4xx-responses

4xx status codes tell the client that the problem is on its side. The request may be malformed or missing authentication or it may ask for something that does not exist.

Picking the right 4xx code tells the client exactly what to fix instead of leaving it to guess from a generic error.

![A client sending a bad request a 4xx status telling them something needs fixing on their end](../images/4xx-responses/1786055105975-694708814.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team returned 401 both when a request had no login and when a logged in user lacked permission. Those are two different problems with two different fixes. They split them into 401 for missing authentication and 403 for missing permission. The app could then show the right message. Log in for a 401 and ask an admin for access for a 403.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A vague or wrong 4xx code leaves the client unsure what went wrong and what would fix it. Support tickets go up and client developers start parsing error text instead of status codes.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Precise 4xx codes tell a client what kind of problem occurred so it can respond correctly.

---

## 2. Core Concepts

### 2.1 400 Bad Request

400 Bad Request means the server will not process the request because something in it is wrong. In FastAPI wrong types missing fields and even broken JSON in the body are caught for you and return 422. You raise 400 yourself for rules Pydantic cannot check such as a username that breaks a business rule.

### 2.2 401 versus 403

401 Unauthorized actually means not authenticated. The client sent no credentials or invalid ones. HTTP says a 401 must carry a WWW-Authenticate header naming the scheme such as Bearer. 403 Forbidden means the server knows who you are but you are not allowed to do this.

### 2.3 404 Not Found

404 Not Found means the resource does not exist. It is also used on purpose when the server does not want to reveal whether a resource exists.

### 2.4 409 Conflict

409 Conflict means the request clashes with the current state of the resource. Creating a username that is already taken or booking a slot that was just booked are common cases.

| Code | Meaning | Who raises it in FastAPI |
|---|---|---|
| 400 | Bad request that breaks a rule | Your code |
| 401 | Not authenticated | Your code or a security dependency |
| 403 | Authenticated but not permitted | Your code |
| 404 | Resource not found | Your code and FastAPI for unknown paths |
| 405 | Method not allowed on this path | FastAPI automatically |
| 409 | Conflict with current state | Your code |
| 422 | Request failed validation | FastAPI automatically |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow choosing a 4xx code**
> 
> - Did the request fail type or field validation? FastAPI already returns 422.
> - Is the client authenticated at all? If not that is 401.
> - Does the resource exist? If not that is 404.
> - Is the user allowed to act on it? If not that is 403 or 404 when existence is secret.
> - Does the action clash with current state? That is 409.

![Not logged in leading to 401 Unauthorized logged in but lacking permission leading to 403 Forbidden](../images/4xx-responses/1786055110239-977835110.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

400 401 and 404 are three of the most common 4xx codes. Each covers a different client side problem.

![4xx codes 400 for bad requests 401 for missing authentication 404 for not found](../images/4xx-responses/1786055108564-148964287.png)

---

## 5. Examples

### 5.1 A simple example

A product lookup returning 404 for an unknown id. A non numeric id never reaches the function because FastAPI rejects it with 422 first.

```python
from fastapi import FastAPI, HTTPException
from fastapi.testclient import TestClient

app = FastAPI()

products = {101: {"name": "Steel Bottle", "price": 499}}


@app.get("/products/{product_id}")
def get_product(product_id: int):
    if product_id not in products:
        raise HTTPException(status_code=404, detail="Product not found")
    return products[product_id]


client = TestClient(app)
found = client.get("/products/101")
print(found.status_code, found.json())
missing = client.get("/products/999")
print(missing.status_code, missing.json())
bad_type = client.get("/products/abc")
print(bad_type.status_code, bad_type.json()["detail"][0]["type"])
```

Output:

```text
200 {'name': 'Steel Bottle', 'price': 499}
404 {'detail': 'Product not found'}
422 int_parsing
```

### 5.2 A slightly bigger example

A sign up endpoint that uses 400 for a business rule and 409 for a username that already exists. The last request sends the wrong field name so FastAPI answers 422 on its own.

```python
from fastapi import FastAPI, HTTPException, status
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

usernames = {"arjun"}


class SignUp(BaseModel):
    username: str


@app.post("/signup", status_code=status.HTTP_201_CREATED)
def sign_up(body: SignUp):
    name = body.username.lower()
    if len(name) < 3:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Username must have at least 3 characters")
    if name in usernames:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="Username already taken")
    usernames.add(name)
    return {"username": name}


client = TestClient(app)
for payload in ({"username": "Kavya"}, {"username": "Arjun"}, {"username": "ab"}, {"name": "x"}):
    response = client.post("/signup", json=payload)
    print(response.status_code, response.json() if response.status_code != 422 else "validation error")
```

Output:

```text
201 {'username': 'kavya'}
409 {'detail': 'Username already taken'}
400 {'detail': 'Username must have at least 3 characters'}
422 validation error
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Multi tenant platforms often return 404 instead of 403 when a user asks for a resource that belongs to another tenant. A 403 would confirm the resource exists. GitHub's REST API documents this exact behaviour. It returns 404 rather than 403 for private repositories you cannot access so their existence is not revealed.

---

## 6. Code Implementation

A document endpoint that returns 401 403 or 404 depending on the situation. The token arrives in the standard Authorization header as Bearer token. Header(default=None) tells FastAPI to read that header and the Authentication module later replaces this hand written check with proper dependencies. This version uses 403 because document ids here are not secret. Swap the 403 for a 404 when existence must stay hidden.

```python
from fastapi import FastAPI, Header, HTTPException, status

app = FastAPI()

documents = {1: {"owner": "priya", "content": "Quarterly plan"}}
tokens = {"token-priya": "priya", "token-rahul": "rahul"}


def get_current_user(authorization: str | None):
    if authorization is None or not authorization.startswith("Bearer "):
        return None
    return tokens.get(authorization.removeprefix("Bearer "))


@app.get("/documents/{doc_id}")
def get_document(doc_id: int, authorization: str | None = Header(default=None)):
    user = get_current_user(authorization)
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Authentication required",
            headers={"WWW-Authenticate": "Bearer"},
        )
    doc = documents.get(doc_id)
    if doc is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Document not found")
    if doc["owner"] != user:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Not permitted to view this document")
    return doc
```

---

## 7. Libraries & Ecosystem

- FastAPI HTTPException the main way to raise a specific 4xx error with a message.
- The fastapi status module with readable constants such as status.HTTP_404_NOT_FOUND.
- FastAPI security utilities such as HTTPBearer and OAuth2PasswordBearer which raise 401 or 403 for you.
- RFC 9110 which defines the meaning of each 4xx code and the WWW-Authenticate rule for 401.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives clients precise and actionable information about what went wrong.
- Follows widely understood conventions so integration is easier.
- Enables deliberate security choices like 404 instead of 403 for cross tenant resources.

### 8.2 Limitations

- Choosing between close codes like 400 and 422 or 403 and 404 can be a judgement call.
- Precise error codes without clear documentation can still confuse clients.
- Security driven choices like 404 instead of 403 must be deliberate and documented or teammates will "fix" them.

### 8.3 Alternatives to consider

For type and field validation failures FastAPI already returns 422 with a detailed list of errors. The Validation Errors topic in the next module shows how to customise that response.

---

## 9. Best Practices

- Distinguish 401 and 403 carefully. They mean different things and need different client behaviour.
- Always send a WWW-Authenticate header with a 401.
- Consider 404 instead of 403 when the existence of a resource is itself sensitive.
- Include a clear specific detail message with every 4xx response.

---

## 10. Real Company Usage

GitHub's REST API documents 401 for bad credentials and 403 for a valid user who lacks permission.

GitHub also returns 404 for private repositories you cannot see so outsiders cannot confirm a repository exists. Many multi tenant SaaS products follow the same rule.

Booking and e-commerce systems commonly use 409 to signal conflicts such as an already taken time slot or a double submitted order.

---

## 11. Hands-on Project

This project runs the document endpoint from section 6 through TestClient. TestClient calls the app inside the same Python file without starting a server and the Testing module covers it fully. One file shows all four outcomes from a single endpoint.

```python
from fastapi import FastAPI, Header, HTTPException, status
from fastapi.testclient import TestClient

app = FastAPI()

documents = {1: {"owner": "priya", "content": "Quarterly plan"}}
tokens = {"token-priya": "priya", "token-rahul": "rahul"}


def get_current_user(authorization: str | None):
    if authorization is None or not authorization.startswith("Bearer "):
        return None
    return tokens.get(authorization.removeprefix("Bearer "))


@app.get("/documents/{doc_id}")
def get_document(doc_id: int, authorization: str | None = Header(default=None)):
    user = get_current_user(authorization)
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Authentication required",
            headers={"WWW-Authenticate": "Bearer"},
        )
    doc = documents.get(doc_id)
    if doc is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Document not found")
    if doc["owner"] != user:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Not permitted to view this document")
    return doc


client = TestClient(app)

no_token = client.get("/documents/1")
print(no_token.status_code, no_token.json(), no_token.headers.get("www-authenticate"))

wrong_user = client.get("/documents/1", headers={"Authorization": "Bearer token-rahul"})
print(wrong_user.status_code, wrong_user.json())

missing = client.get("/documents/42", headers={"Authorization": "Bearer token-priya"})
print(missing.status_code, missing.json())

owner = client.get("/documents/1", headers={"Authorization": "Bearer token-priya"})
print(owner.status_code, owner.json())
```

Expected output. Note the WWW-Authenticate header on the 401:

```text
401 {'detail': 'Authentication required'} Bearer
403 {'detail': 'Not permitted to view this document'}
404 {'detail': 'Document not found'}
200 {'owner': 'priya', 'content': 'Quarterly plan'}
```

---

## 12. Production Tips & Debugging

- If a client reports confusing errors check that 401 and 403 are used correctly and distinctly.
- Review whether any endpoint leaks resource existence through 403 where 404 would be safer.
- Keep detail messages specific enough to help without exposing internal information such as SQL errors.
- Never put tokens in query strings. They end up in server logs and browser history. Use the Authorization header.

> **Common mistake**
> 
> Returning 403 for a resource that belongs to another tenant. That confirms the resource exists when a 404 would have kept it hidden.

---

## 13. Summary

4xx status codes tell a client the problem is on its side. Precise codes tell it exactly what to fix.

- 401 means not authenticated and 403 means authenticated but not allowed.
- 404 can be a deliberate security choice that hides whether a resource exists.
- FastAPI returns 422 for validation failures automatically so you raise 400 only for your own rules.
- The next topic covers 5xx Responses the family of codes for server side errors.

