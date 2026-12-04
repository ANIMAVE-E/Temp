# Custom Status Codes

*AI Engineer › FastAPI › Status Codes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/custom-status-codes

HTTP defines many more codes than the handful covered so far. Each has a precise standard meaning. This topic covers choosing less common codes such as 410 and 429 and returning more than one status code from one endpoint. It also covers documenting every one of those responses.

A less common but correct code says more than forcing everything into 200 400 or 500. Here custom means the code you choose for a situation. It does not mean inventing new numbers.

![A less common but valid status code set explicitly for a precise specific meaning](../images/custom-status-codes/1786055209531-673831717.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a rate limited public API returned a generic 400 whenever a client sent too many requests. Client developers could not tell what to fix. Switching to 429 Too Many Requests the standard code for this case made the problem obvious. Adding a Retry-After header told clients exactly when to try again.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Forcing every situation into a few familiar codes throws away precision that HTTP already provides. Client libraries know how to retry a 429 but they cannot guess that a particular 400 meant slow down.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> HTTP defines many status codes beyond the common ones. Using the correct one tells clients and tools exactly what happened.

---

## 2. Core Concepts

### 2.1 206 Partial Content

206 Partial Content means the response holds only part of a resource. It answers a Range request and powers resumable downloads and video seeking. 410 Gone means a resource was removed on purpose and will not return. That is stronger than 404 and lets clients and search engines drop it.

### 2.2 429 Too Many Requests

429 Too Many Requests tells a client it has hit a rate limit. Send it with a Retry-After header giving the number of seconds to wait.

### 2.3 Documenting multiple response codes

An endpoint can return several status codes depending on the outcome. Raising HTTPException covers error codes. For a second success code return a JSONResponse with its own status_code. FastAPI does not add those extra codes to the docs by itself. The responses parameter of the decorator documents them and can attach a Pydantic model for each one.

### 2.4 Choosing the correct code

Check the IANA status code registry or RFC 9110 for a precise match before settling on a familiar code. Avoid inventing non standard numbers such as 299 or 499. Clients do not know them and treat them only by their first digit.

| Code | Meaning | Typical use |
|---|---|---|
| 206 | Partial content a range of a resource | Resumable downloads and video seeking |
| 410 | Gone removed for good | Retired coupons or deleted public pages |
| 429 | Too many requests | Rate limits with Retry-After |
| 451 | Unavailable for legal reasons | Content blocked by a court order |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using a less common status code**
> 
> - Notice that a situation does not fit a common code well.
> - Look up the standard HTTP code that matches it.
> - Raise it with HTTPException or return a JSONResponse with that status_code and a clear message.
> - List it in responses so the generated docs describe every real outcome.

![Less common but standard codes 206 for partial content 429 for too many requests](../images/custom-status-codes/1786055212242-254482504.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A single endpoint often has more than one possible outcome. Documenting each one with responses keeps the generated docs and any generated client accurate.

![One endpoint with three possible outcomes 200 success 404 not found 429 rate limited](../images/custom-status-codes/1786055213870-767552157.png)

---

## 5. Examples

### 5.1 A simple example

An endpoint returning 410 Gone for a retired coupon so clients know it will never work again.

```python
from fastapi import FastAPI, HTTPException, status
from fastapi.testclient import TestClient

app = FastAPI()

retired_coupons = {"DIWALI2025"}


@app.get("/coupons/{code}")
def get_coupon(code: str):
    if code in retired_coupons:
        raise HTTPException(status_code=status.HTTP_410_GONE, detail="This coupon was retired and will not come back")
    return {"code": code, "discount": 10}


client = TestClient(app)
print(client.get("/coupons/NEWYEAR").status_code)
gone = client.get("/coupons/DIWALI2025")
print(gone.status_code, gone.json())
```

Output:

```text
200
410 {'detail': 'This coupon was retired and will not come back'}
```

### 5.2 A slightly bigger example

A stock endpoint that returns 200 for an update 201 for a new item and 404 for an item the shop does not sell. JSONResponse sets the extra codes and responses documents them. FastAPI adds 422 to the docs automatically because the endpoint takes a request body.

```python
from fastapi import FastAPI, status
from fastapi.responses import JSONResponse
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

stock = {"pen": 10}


class Message(BaseModel):
    detail: str


class StockUpdate(BaseModel):
    quantity: int


@app.put(
    "/stock/{item}",
    responses={
        201: {"description": "A new item was created"},
        404: {"model": Message, "description": "Item is not sold here"},
    },
)
def set_stock(item: str, body: StockUpdate):
    if item == "fireworks":
        return JSONResponse(status_code=status.HTTP_404_NOT_FOUND, content={"detail": "Item is not sold here"})
    if item in stock:
        stock[item] = body.quantity
        return {"item": item, "quantity": body.quantity}
    stock[item] = body.quantity
    return JSONResponse(status_code=status.HTTP_201_CREATED, content={"item": item, "quantity": body.quantity})


client = TestClient(app)
for item in ("pen", "pencil", "fireworks"):
    response = client.put(f"/stock/{item}", json={"quantity": 5})
    print(item, response.status_code, response.json())

documented = app.openapi()["paths"]["/stock/{item}"]["put"]["responses"]
print(sorted(documented))
```

Output:

```text
pen 200 {'item': 'pen', 'quantity': 5}
pencil 201 {'item': 'pencil', 'quantity': 5}
fireworks 404 {'detail': 'Item is not sold here'}
['200', '201', '404', '422']
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Stripe and GitHub both publish their status codes. Stripe's API reference lists 429 for too many requests and GitHub documents its rate limit headers along with 429 and 403 responses when a limit is hit. Clients built against these APIs can add retry logic without guessing. When such codes are listed in an OpenAPI spec generated SDKs can handle them too.

---

## 6. Code Implementation

A rate limited endpoint with a fixed one minute window per client. It returns 429 with Retry-After once the limit is passed and documents both outcomes. The counter lives in memory so it suits a single process demo. A real deployment keeps the counts in a shared store such as Redis.

```python
import time

from fastapi import FastAPI, HTTPException, status

app = FastAPI()

LIMIT = 100
WINDOW_SECONDS = 60
windows = {}


@app.get(
    "/data",
    responses={
        200: {"description": "Data returned successfully"},
        429: {"description": "Rate limit exceeded. Wait for the Retry-After seconds"},
    },
)
def get_data(client_id: str):
    now = time.monotonic()
    started, count = windows.get(client_id, (now, 0))
    if now - started >= WINDOW_SECONDS:
        started, count = now, 0
    count += 1
    windows[client_id] = (started, count)
    if count > LIMIT:
        wait = int(WINDOW_SECONDS - (now - started)) + 1
        raise HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail="Rate limit exceeded. Try again later",
            headers={"Retry-After": str(wait)},
        )
    return {"data": "some value", "used": count, "limit": LIMIT}
```

---

## 7. Libraries & Ecosystem

- FastAPI HTTPException which raises any HTTP status code with a detail message and optional headers.
- fastapi.responses.JSONResponse which returns any status code including a second success code.
- The responses parameter which documents every possible outcome in the generated docs.
- The IANA HTTP Status Code Registry the authoritative list of every standard code.
- slowapi a rate limiting library for Starlette and FastAPI that returns 429 for you.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Describes a precise situation instead of forcing it into a familiar but less accurate code.
- Documenting every response keeps the generated docs and any generated client SDK accurate.
- Codes like 429 work with standard client behaviour such as automatic retry with backoff.

### 8.2 Limitations

- Less common codes are less familiar so some client developers will need to look them up.
- Using obscure codes where a common one says the same thing adds needless complexity.
- Codes returned through JSONResponse are not documented automatically so responses must be kept in sync by hand.

### 8.3 Alternatives to consider

When a situation fits a common code well enough use it. A rare code chosen only for precision can confuse more than it helps.

---

## 9. Best Practices

- Check RFC 9110 or the IANA registry when a common code does not fit a situation well.
- Use responses to document every real outcome for an endpoint not just the success case.
- Send Retry-After with every 429 and 503 so clients know how long to wait.
- Never invent new status numbers. Pick the closest standard code and put details in the body.

---

## 10. Real Company Usage

Public rate limited APIs such as GitHub and Stripe document 429 responses and rate limit headers so clients can back off correctly.

Video and file servers answer Range requests with 206. This is what lets a video player jump to the middle of a file and lets download managers resume.

Well documented public APIs list every status code per operation in their OpenAPI specs. Tools such as OpenAPI Generator read that list to build typed client SDKs.

---

## 11. Hands-on Project

This project runs the rate limited endpoint with the limit lowered to 3 so you can see it trigger. It then checks that a different client has its own count and prints which codes the OpenAPI docs list.

```python
import time

from fastapi import FastAPI, HTTPException, status
from fastapi.testclient import TestClient

app = FastAPI()

LIMIT = 3
WINDOW_SECONDS = 60
windows = {}


@app.get(
    "/data",
    responses={
        200: {"description": "Data returned successfully"},
        429: {"description": "Rate limit exceeded. Wait for the Retry-After seconds"},
    },
)
def get_data(client_id: str):
    now = time.monotonic()
    started, count = windows.get(client_id, (now, 0))
    if now - started >= WINDOW_SECONDS:
        started, count = now, 0
    count += 1
    windows[client_id] = (started, count)
    if count > LIMIT:
        wait = int(WINDOW_SECONDS - (now - started)) + 1
        raise HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail="Rate limit exceeded. Try again later",
            headers={"Retry-After": str(wait)},
        )
    return {"data": "some value", "used": count, "limit": LIMIT}


client = TestClient(app)

for attempt in range(1, 5):
    response = client.get("/data", params={"client_id": "team-a"})
    print(attempt, response.status_code, response.json(), response.headers.get("retry-after"))

other = client.get("/data", params={"client_id": "team-b"})
print("team-b", other.status_code, other.json())

documented = app.openapi()["paths"]["/data"]["get"]["responses"]
print(sorted(documented))
```

Expected output. The fourth call gets 429 with Retry-After 60 and team-b is unaffected:

```text
1 200 {'data': 'some value', 'used': 1, 'limit': 3} None
2 200 {'data': 'some value', 'used': 2, 'limit': 3} None
3 200 {'data': 'some value', 'used': 3, 'limit': 3} None
4 429 {'detail': 'Rate limit exceeded. Try again later'} 60
team-b 200 {'data': 'some value', 'used': 1, 'limit': 3}
['200', '422', '429']
```

---

## 12. Production Tips & Debugging

- If a client seems confused by a generic error check whether a more precise standard code fits better.
- Keep the responses documentation up to date as real outcomes change.
- If a status code shows in responses but never in logs check whether the code path that returns it still exists.
- Remember that in memory counters reset when the server restarts and are not shared between workers.

> **Common mistake**
> 
> Forcing a rate limited situation into a generic 400. The standard 429 is the code client libraries already know how to retry.

---

## 13. Summary

HTTP defines many status codes beyond the common handful. Choosing the correct one tells clients and tools exactly what happened.

- 410 429 and 206 are useful codes that are often overlooked.
- JSONResponse returns extra codes and the responses parameter documents every outcome for an endpoint.
- This completes Module 9. The next module covers Exception Handling and how to turn errors into clean structured responses.

