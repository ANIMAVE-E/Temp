# 5xx Responses

*AI Engineer › FastAPI › Status Codes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/5xx-responses

4xx codes mean the client needs to fix something. 5xx codes mean the opposite. The problem is on the server and the client did nothing wrong.

FastAPI returns 500 automatically for an unhandled exception. Knowing the rest of the 5xx family lets you tell clients more when you know what went wrong. That matters a lot for AI backends because most of them call slow outside services such as model APIs and vector databases.

![A server hitting an unexpected error a 5xx status telling the client the problem is on the server side](../images/5xx-responses/1786055158423-409748274.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team running scheduled maintenance wanted clients to know the outage was planned and short. During the window they returned 503 with a Retry-After header instead of a generic 500. Their app showed a clear message and retried on its own once the service came back instead of reporting a crash.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A generic 500 for every server side issue does not tell a client whether retrying is worth it. It also cannot say whether the fault is a bug in your code or a slow service you depend on.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> 5xx codes say the problem is on the server. The more specific codes hint at the cause and at whether a retry makes sense.

---

## 2. Core Concepts

### 2.1 500 Internal Server Error

500 Internal Server Error is the generic catch all. An unexpected error happened inside the server. When FastAPI hits an unhandled exception it logs the traceback and sends a plain text body that just says Internal Server Error. It never leaks the traceback to the client.

### 2.2 502 Bad Gateway

502 Bad Gateway means a server acting as a gateway got an invalid response from an upstream service. 504 Gateway Timeout is its close cousin. The upstream did not answer in time. Your API becomes a gateway the moment it calls another API such as a payment provider or an LLM endpoint.

### 2.3 503 Service Unavailable

503 Service Unavailable means the service is temporarily unable to handle requests such as during maintenance or overload. Retrying later makes sense. A Retry-After header with a number of seconds tells the client when.

### 2.4 4xx versus 5xx who should act

4xx tells the client to fix its request. 5xx tells the client the request was fine and it should retry later or report the problem. Well behaved clients retry 502 503 and 504 with backoff but should be careful retrying a 500 because the same bug will likely happen again.

| Code | Meaning | Retry? |
|---|---|---|
| 500 | Unexpected server error | Rarely the same bug repeats |
| 502 | Invalid response from an upstream dependency | Yes with backoff |
| 503 | Temporarily unavailable | Yes after Retry-After |
| 504 | Upstream did not respond in time | Yes with backoff |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow understanding 5xx handling**
> 
> - An unhandled exception occurs while handling the request.
> - FastAPI logs the traceback and returns a plain text 500.
> - For known conditions return a specific code yourself such as 503 for maintenance or 502 and 504 for upstream failures.
> - The client and your monitoring can now tell a bug apart from a temporary condition.

![4xx meaning the client should fix the request 5xx meaning the client should retry or wait instead](../images/5xx-responses/1786055161972-59221524.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

500 502 and 503 each describe a different server side situation to the client.

![5xx codes 500 for a generic error 502 for an upstream failure 503 for temporary unavailability](../images/5xx-responses/1786055160314-255495872.png)

---

## 5. Examples

### 5.1 A simple example

An endpoint with a real bug. Dividing by the length of an empty list raises ZeroDivisionError and FastAPI turns it into a 500. TestClient normally re-raises server errors so the test fails loudly. raise_server_exceptions=False makes it return the 500 response a real client would see.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient

app = FastAPI()


@app.get("/average")
def average_rating():
    ratings = []
    return {"average": sum(ratings) / len(ratings)}


client = TestClient(app, raise_server_exceptions=False)
response = client.get("/average")
print(response.status_code, response.headers["content-type"], response.text)
```

Output:

```text
500 text/plain; charset=utf-8 Internal Server Error
```

### 5.2 A slightly bigger example

An endpoint that returns 503 with a Retry-After header while a maintenance flag is on.

```python
from fastapi import FastAPI, HTTPException, status
from fastapi.testclient import TestClient

app = FastAPI()

MAINTENANCE_MODE = True


@app.get("/orders")
def get_orders():
    if MAINTENANCE_MODE:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Scheduled maintenance. Please retry shortly",
            headers={"Retry-After": "120"},
        )
    return {"orders": []}


client = TestClient(app)
response = client.get("/orders")
print(response.status_code, response.headers["retry-after"], response.json())
```

Output:

```text
503 120 {'detail': 'Scheduled maintenance. Please retry shortly'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Picture a payments API that calls a card processor. When the processor returns a malformed reply the API sends 502 and when the processor times out it sends 504. Only real bugs in its own code produce 500. Dashboards can then show at a glance whether an incident is in their code or in a dependency. Cloud load balancers work the same way. AWS documents that its Application Load Balancer returns 502 when a target sends a malformed response and 504 when a target does not respond in time.

---

## 6. Code Implementation

An API with a maintenance flag that returns 503 and a price endpoint that calls an upstream rate service with httpx. A timeout becomes 504 and a bad reply becomes 502. The broken endpoint shows the automatic 500.

```python
import httpx
from fastapi import FastAPI, HTTPException, status

app = FastAPI()

MAINTENANCE_MODE = False
upstream = httpx.Client(base_url="https://rates.example.com", timeout=5.0)


@app.get("/orders")
def get_orders():
    if MAINTENANCE_MODE:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Service temporarily unavailable. Please retry shortly",
            headers={"Retry-After": "120"},
        )
    return {"orders": []}


@app.get("/price/{currency}")
def get_price(currency: str):
    try:
        reply = upstream.get(f"/latest/{currency}")
    except httpx.TimeoutException:
        raise HTTPException(status_code=status.HTTP_504_GATEWAY_TIMEOUT, detail="Rate service did not respond in time")
    try:
        data = reply.json()
    except ValueError:
        data = {}
    if reply.status_code != 200 or "rate" not in data:
        raise HTTPException(status_code=status.HTTP_502_BAD_GATEWAY, detail="Rate service sent an invalid response")
    return {"currency": currency, "rate": data["rate"]}


@app.get("/broken")
def broken_endpoint():
    return 1 / 0
```

---

## 7. Libraries & Ecosystem

- FastAPI HTTPException used to raise a specific 5xx code on purpose such as 503 or 504.
- httpx the HTTP client used to call upstream services. Its timeout setting is what lets you return 504 instead of hanging.
- Error tracking tools like Sentry which catch and alert on unexpected 500 errors.
- Load balancers and reverse proxies such as Nginx and AWS ALB which generate 502 503 and 504 themselves before a request reaches your code.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Separates real bugs from expected temporary conditions like planned maintenance.
- Helps clients and monitoring tools decide whether a retry is worth it.
- Follows conventions that clients and infrastructure tools already expect.

### 8.2 Limitations

- A generic 500 alone gives no hint about whether the problem is temporary or permanent.
- Frequent 5xx responses damage client trust and integration reliability.
- 502 503 and 504 can come from infrastructure in front of your app so check proxy logs too.

### 8.3 Alternatives to consider

For planned maintenance a public status page alongside the 503 gives clients more context than the code alone.

---

## 9. Best Practices

- Reserve 503 for temporary unavailability like planned maintenance or overload and send Retry-After.
- Set a timeout on every upstream call and map timeouts to 504 and bad replies to 502.
- Monitor 500 rates closely. A rising rate usually means a real bug.
- The next module on Exception Handling shows how to turn unhandled errors into intentional and informative responses.

---

## 10. Real Company Usage

Site reliability teams track the share of 5xx responses as a core error rate signal. The Google SRE book lists errors as one of its four golden signals of monitoring.

AWS documents distinct meanings for 502 503 and 504 from its Application Load Balancer so engineers can tell a broken target from a slow one.

Planned maintenance windows commonly return 503 often with Retry-After and a link to a public status page.

---

## 11. Hands-on Project

This project runs the section 6 API with TestClient. httpx.MockTransport stands in for the upstream rate service so no network call is made. USD succeeds. EUR simulates a timeout and XYZ simulates a bad reply.

```python
import httpx
from fastapi import FastAPI, HTTPException, status
from fastapi.testclient import TestClient


def fake_rate_service(request: httpx.Request) -> httpx.Response:
    currency = request.url.path.split("/")[-1]
    if currency == "usd":
        return httpx.Response(200, json={"rate": 83.4})
    if currency == "eur":
        raise httpx.ReadTimeout("upstream too slow", request=request)
    return httpx.Response(200, json={"error": "unknown currency"})


app = FastAPI()

MAINTENANCE_MODE = False
upstream = httpx.Client(base_url="https://rates.example.com", timeout=5.0, transport=httpx.MockTransport(fake_rate_service))


@app.get("/orders")
def get_orders():
    if MAINTENANCE_MODE:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Service temporarily unavailable. Please retry shortly",
            headers={"Retry-After": "120"},
        )
    return {"orders": []}


@app.get("/price/{currency}")
def get_price(currency: str):
    try:
        reply = upstream.get(f"/latest/{currency}")
    except httpx.TimeoutException:
        raise HTTPException(status_code=status.HTTP_504_GATEWAY_TIMEOUT, detail="Rate service did not respond in time")
    try:
        data = reply.json()
    except ValueError:
        data = {}
    if reply.status_code != 200 or "rate" not in data:
        raise HTTPException(status_code=status.HTTP_502_BAD_GATEWAY, detail="Rate service sent an invalid response")
    return {"currency": currency, "rate": data["rate"]}


@app.get("/broken")
def broken_endpoint():
    return 1 / 0


client = TestClient(app, raise_server_exceptions=False)

for path in ("/price/usd", "/price/eur", "/price/xyz", "/broken"):
    response = client.get(path)
    print(path, response.status_code, response.text)

MAINTENANCE_MODE = True
response = client.get("/orders")
print("/orders", response.status_code, response.headers["retry-after"], response.json())
```

Expected output:

```text
/price/usd 200 {"currency":"usd","rate":83.4}
/price/eur 504 {"detail":"Rate service did not respond in time"}
/price/xyz 502 {"detail":"Rate service sent an invalid response"}
/broken 500 Internal Server Error
/orders 503 120 {'detail': 'Service temporarily unavailable. Please retry shortly'}
```

---

## 12. Production Tips & Debugging

- Treat every 500 in logs as a bug worth investigating not background noise.
- Use 503 on purpose for known temporary conditions so clients get a clearer signal than a generic 500.
- Set up alerts on 5xx rate spikes since they point to real production problems.
- When a client reports 502 or 504 but your app logs show nothing check the proxy or load balancer logs first.

> **Common mistake**
> 
> Letting every server side problem fall through to the automatic 500. A planned outage deserves a 503 and a slow upstream deserves a 504.

---

## 13. Summary

5xx status codes tell a client the problem is on the server. The specific codes hint at the cause and at whether a retry makes sense.

- 500 is the automatic response to an unhandled exception and returns a plain text body.
- 502 and 504 describe a failing or slow upstream service and 503 a temporary outage.
- The next topic covers Custom Status Codes the less common standard codes and how to document every response an endpoint can return.

