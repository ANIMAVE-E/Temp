# Response Object

*AI Engineer › FastAPI › Request & Response* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/response-object

The Custom Responses topic and the Status Codes module already used Response as a parameter in passing. This topic looks at it directly. It is an object FastAPI hands you so you can adjust the outgoing response while your endpoint still returns its data normally.

Unlike returning a Response subclass directly using it as a parameter lets you tweak headers cookies or the status code while your endpoint still returns its normal model or dict.

![A Response parameter modified in place the normal return value still used for the actual body](../images/response-object/1786055934393-295971673.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team needed to set a session cookie on a login endpoint while still returning a validated UserOut model as the body. Their first attempt returned a JSONResponse directly. The cookie code worked but response_model was skipped and the raw dict with the password field went straight to the client. Adding Response as a parameter fixed both problems. The cookie was set in place and the return statement went through response_model filtering as before.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some endpoints need to add a header or cookie without giving up the normal validated return value pattern that response_model relies on.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Response as a parameter lets you adjust headers cookies and status while the endpoint still returns its data normally keeping response_model validation intact.

---

## 2. Core Concepts

### 2.1 Declaring Response as a parameter

Add a parameter typed as Response to the endpoint function. FastAPI recognises the type and does not treat it as a query parameter or body. It creates a temporary response object and passes it in. You modify it and then return your data as usual. When the function finishes FastAPI builds the real JSON response from your return value and copies the headers cookies and status code from that temporary object onto it.

### 2.2 Setting headers

response.headers behaves like a dictionary. response.headers["X-Request-ID"] = "abc" adds a header and assigning to an existing name replaces it. Header names are case insensitive so Cache-Control and cache-control refer to the same header. Values must be strings so convert numbers with str() first.

### 2.3 Setting cookies

response.set_cookie(key value) adds a Set-Cookie header to the outgoing response. It also takes options such as httponly max_age secure and samesite. The Cookies topic two lessons ahead covers these options and reading cookies back in detail.

### 2.4 Overriding the status code

The decorator sets the default status code for the endpoint. Inside the function you can assign response.status_code to override it for one specific case. A common example is an upsert endpoint that returns 201 when it creates a new item and 200 when it updates an existing one.

### 2.5 What happens after the function returns

FastAPI first checks what you returned. If it is a Response object it is sent exactly as it is and the Response parameter is ignored. Otherwise the value is validated against response_model and turned into JSON. Then the status code headers and cookies from the Response parameter are copied onto that JSON response. This order explains every surprise in the common mistakes below.

| Approach | Effect on Return Value |
|---|---|
| Return a Response subclass directly | Replaces the entire response and response_model is skipped |
| Response as a parameter | Normal return value still used and response_model still applies |
| Raise HTTPException | Error response is built fresh so headers set on the Response parameter are dropped |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using Response as a parameter**
> 
> - Add a parameter typed as Response to the endpoint.
> - Modify it in place headers cookies or status_code as needed.
> - Return your data normally exactly as any other endpoint would.
> - FastAPI combines your modifications with the normal response body.

![Returning a Response directly replacing the whole response Response as a parameter tweaking it while keeping the normal return](../images/response-object/1786055937143-204313451.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Setting a cookie and adding a header are two of the most common uses for Response as a parameter.

![Response as a parameter commonly used to set a cookie or add a header](../images/response-object/1786055938843-993534983.png)

---

## 5. Examples

### 5.1 A simple example

A product endpoint adds a Cache-Control header through Response and returns a dict. Notice that the internal_cost key never reaches the client because response_model still filters the return value. TestClient sends requests to the app inside the same Python process so you can run this file with plain python and see the result without starting a server. The Testing module covers it in depth.

```python
from fastapi import FastAPI, Response
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Product(BaseModel):
    id: int
    name: str
    price: int

@app.get("/products/{product_id}", response_model=Product)
def get_product(product_id: int, response: Response):
    response.headers["Cache-Control"] = "public, max-age=60"
    return {"id": product_id, "name": "Masala Chai", "price": 40, "internal_cost": 18}

client = TestClient(app)
r = client.get("/products/7")
print(r.status_code)
print(r.headers["cache-control"])
print(r.json())

# 200
# public, max-age=60
# {'id': 7, 'name': 'Masala Chai', 'price': 40}
```

### 5.2 A slightly bigger example

A login endpoint sets a session cookie through Response while returning a dict that includes the password. response_model=UserOut strips the password before the body is sent and the Set-Cookie header still arrives.

```python
from fastapi import FastAPI, Response
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class LoginIn(BaseModel):
    username: str
    password: str

class UserOut(BaseModel):
    id: int
    username: str

@app.post("/login", response_model=UserOut)
def login(data: LoginIn, response: Response):
    response.set_cookie(key="session_id", value="abc123", httponly=True)
    return {"id": 1, "username": data.username, "password": data.password}

client = TestClient(app)
r = client.post("/login", json={"username": "priya", "password": "s3cret"})
print(r.status_code)
print(r.headers["set-cookie"])
print(r.json())

# 200
# session_id=abc123; HttpOnly; Path=/; SameSite=lax
# {'id': 1, 'username': 'priya'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Shopping carts for visitors who have not logged in are a common use of this pattern. The cart endpoint creates a random cart id the first time a visitor adds an item and sets it as a cookie through the Response parameter. Every later request reads that cookie to find the cart. The endpoint keeps returning a normal cart model so the API docs and response validation stay accurate even though a cookie is also being managed.

---

## 6. Code Implementation

An upsert endpoint whose decorator default is 201 Created. When the item already exists it overrides the status code to 200 for that request. It also adds a header with the current item count. Both changes go through the same Response parameter.

```python
from fastapi import FastAPI, Response, status
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    qty: int

items: dict[int, Item] = {}

@app.put("/items/{item_id}", response_model=Item, status_code=status.HTTP_201_CREATED)
def upsert_item(item_id: int, item: Item, response: Response):
    if item_id in items:
        response.status_code = status.HTTP_200_OK
    items[item_id] = item
    response.headers["X-Item-Count"] = str(len(items))
    return item

client = TestClient(app)
first = client.put("/items/1", json={"name": "Pen", "qty": 10})
print(first.status_code, first.headers["x-item-count"], first.json())
second = client.put("/items/1", json={"name": "Pen", "qty": 25})
print(second.status_code, second.headers["x-item-count"], second.json())

# 201 1 {'name': 'Pen', 'qty': 10}
# 200 1 {'name': 'Pen', 'qty': 25}
```

---

## 7. Libraries & Ecosystem

- Starlette provides the Response class. FastAPI re-exports it so from fastapi import Response is the usual import.
- FastAPI detects a parameter typed as Response and merges its headers cookies and status code into the final response after your function returns.
- fastapi.status gives readable constants such as status.HTTP_201_CREATED instead of bare numbers.
- The automatically generated docs still show the response_model shape with this pattern because the return value is unchanged.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps response_model validation working unlike returning a Response subclass directly.
- Lets you adjust headers cookies or status without restructuring the whole endpoint.
- Reads clearly the normal return statement stays the actual response body.

### 8.2 Limitations

- Slightly less obvious than a direct Response return for developers new to this pattern.
- It cannot replace the response body. Only headers cookies and the status code can be changed this way.
- Changes are lost if the endpoint raises HTTPException or returns its own Response object. Pass headers to HTTPException(headers=...) for error responses.

### 8.3 Alternatives to consider

If the entire response needs replacing such as an HTML page a file or a body in a different format returning a Response subclass directly from the earlier Custom Responses topic is the right tool. For headers that every endpoint needs such as a request id a middleware from the Middleware module is better than repeating the same Response code in every function.

---

## 9. Best Practices

- Prefer Response as a parameter whenever response_model validation still needs to apply.
- Reserve a direct Response return for cases that replace the entire response.
- Use status constants from fastapi.status when overriding status_code so the intent is clear.
- Keep cookie and header logic grouped near the end of the function just before the return so it is easy to find.

---

## 10. Real Company Usage

FastAPI documents this pattern in its official guides under Response Cookies Response Headers and Response Change Status Code. All three use a Response parameter so the endpoint keeps returning normal data.

Login endpoints in cookie based web apps commonly use it to set a session cookie while returning a validated user model.

Endpoints that add caching headers such as Cache-Control or ETag rely on it to keep response_model filtering intact.

---

## 11. Hands-on Project

This project builds a small login API. A correct login sets a cookie and a header and returns a filtered user. A wrong password raises HTTPException. A third endpoint shows the mistake of returning JSONResponse directly from an endpoint that also uses the Response parameter.

```python
from fastapi import FastAPI, HTTPException, Response
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class UserOut(BaseModel):
    id: int
    username: str

USERS = {"priya": {"id": 1, "password": "s3cret"}}

@app.post("/login", response_model=UserOut)
def login(username: str, password: str, response: Response):
    user = USERS.get(username)
    if user is None or user["password"] != password:
        raise HTTPException(status_code=401, detail="Wrong username or password")
    response.set_cookie(key="session_id", value=f"sess-{user['id']}", httponly=True, samesite="lax")
    response.headers["X-Login-Method"] = "password"
    return {"id": user["id"], "username": username, "password": password}

@app.post("/login-wrong", response_model=UserOut)
def login_wrong(response: Response):
    response.set_cookie(key="session_id", value="sess-1")
    return JSONResponse({"id": 1, "username": "priya", "password": "s3cret"})

client = TestClient(app)

ok = client.post("/login", params={"username": "priya", "password": "s3cret"})
print("ok:", ok.status_code, ok.json())
print("cookie:", ok.headers["set-cookie"])
print("header:", ok.headers["x-login-method"])

bad = client.post("/login", params={"username": "priya", "password": "wrong"})
print("bad:", bad.status_code, bad.json(), "set-cookie" in bad.headers)

wrong = client.post("/login-wrong")
print("wrong:", wrong.json(), "set-cookie" in wrong.headers)

# ok: 200 {'id': 1, 'username': 'priya'}
# cookie: session_id=sess-1; HttpOnly; Path=/; SameSite=lax
# header: password
# bad: 401 {'detail': 'Wrong username or password'} False
# wrong: {'id': 1, 'username': 'priya', 'password': 's3cret'} False
```

Read the output line by line. The successful login sends the cookie and the header and the body has no password. The failed login has no Set-Cookie header because HTTPException builds a fresh error response. The last line shows both problems of returning JSONResponse directly. The password leaks because response_model was skipped and the cookie set on the Response parameter is silently lost.

---

## 12. Production Tips & Debugging

- If a cookie or header seems to be missing confirm the injected Response object was actually modified not just declared.
- If the endpoint returns a JSONResponse or any other Response object the changes on the Response parameter are ignored. Set them on the returned object instead.
- Keep response_model in place whenever using Response as a parameter since keeping validation is the whole point of this pattern.
- Test cookie and header behavior by inspecting the raw response headers not just the parsed body.

> **Common mistake**
> 
> Setting a cookie on the Response parameter and then returning a JSONResponse from the same function. FastAPI uses the returned object as it is so the cookie never reaches the client and response_model is skipped.

---

## 13. Summary

Response as a parameter lets you adjust headers cookies or status code while keeping the normal validated return value pattern intact.

- This differs from returning a Response subclass directly which replaces the entire response.
- It is the standard way to set cookies alongside response_model validated data.
- The next topic covers Headers in depth including reading incoming ones and setting outgoing ones.

