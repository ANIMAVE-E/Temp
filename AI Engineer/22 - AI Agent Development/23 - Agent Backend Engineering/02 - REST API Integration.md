# REST API Integration

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-rest-api-integration

Most agent tools are thin wrappers around REST APIs. A freight rate service or a tax lookup or a payment gateway all speak HTTP and JSON. Calling one with a single line of code is easy. Calling it so that the agent behaves well on a bad day takes care. Servers slow down and return 429 when they are busy. Gateways return HTML error pages instead of JSON. Large results come one page at a time. **REST API integration** for agents means wrapping each outside API in a small client. That client sets a timeout and checks the status code and content type. It respects Retry-After and follows every page. It hands the model a short clear result or a clear error and never a crash or a raw HTML page.

![An agent tool call goes through a client with a timeout. The client checks the status and content type. It follows every page and then gives the model a short summary](../images/aad-rest-api-integration/overview.png)

*Wrap every outside API in a careful client.*

This lesson covers what a careful API client does and how to handle status codes and pages. It also covers what to give back to the model. A Python example then calls a freight rate service that limits requests and pages its results.

---

## 1. Understanding REST Integration

These words describe how agents talk to web services.

- **REST API:** A web service reached with HTTP methods on paths that return JSON.
- **Status code:** A number that says how the request went such as 200 or 404 or 503.
- **Content type:** A header that says what the body holds such as JSON or HTML.
- **Pagination:** Splitting a long result into pages fetched one by one.
- **Rate limit:** A cap on requests per time that the server enforces with 429.
- **Retry-After:** A header telling the client how long to wait before trying again.

> 💡 **Think of It Like This**
> 
> Think of a tile exporter in Morbi who phones a freight broker for rates. A careless clerk takes the first two rates read out and hangs up. If the line is busy he gives up for the day.
> 
> A careful clerk asks for the full list and waits when the broker says call back in two minutes. If the broker says the system is down she writes that down instead of guessing a price.
> 
> **The full list is pagination. Call back in two minutes is Retry-After. Writing down the outage is returning a clear error.**

---

## 2. A Real Story: The Missing Port

Morbi is a town in Saurashtra in Gujarat. It is one of the largest centres of ceramic tile making in the world and ships tiles through the ports of Kutch.

### 2.1 The Setup

A tile exporter in Morbi used an agent to quote buyers abroad with freight included. Its tool called a freight rate API for container prices from nearby ports. Owner Bhavesh Patel wanted quotes in minutes instead of a day. Developer Komal Kotadiya wrote the tool as one plain request.

### 2.2 What Went Wrong

On busy mornings the rate API returned 429 and the tool crashed so the agent said it could not quote. On quiet days the tool read only the first page of rates. Cheaper ports on later pages were never seen. When the tax lookup service failed its gateway sent an HTML page that the tool could not read.

Quotes went out too high and several buyers chose a Chinese supplier instead.

![The rate API sent 429 when busy. The agent crashed or read only page 1. The cheapest port was never seen. Quotes were too high and orders were lost](../images/aad-rest-api-integration/quote.png)

*One plain request is not an integration.*

### 2.3 A Careful Client

Komal wrapped each API in a small client.

> 💡 **Step by Step**
> 
> - Every request had a timeout.
> - 429 and 503 replies waited for the time given in Retry-After.
> - Replies that were not JSON became clear errors.
> - The client followed next_page until the list ended.
> - The tool gave the model a short summary with the cheapest rate.
> - Errors went back to the model as plain sentences it could explain.

---

## 3. Handling Status Codes

Each family of status codes needs its own response.

![A 2xx response means use the data. 429 or 503 means wait and retry. Other 4xx codes mean fix the request. 5xx codes mean report an error](../images/aad-rest-api-integration/codes.png)

*Branch on the code before reading the body.*

| Code | Meaning | What the Client Does |
|---|---|---|
| 200 or 201 | Worked | Read the JSON body |
| 400 | Bad request | Report the problem and do not retry |
| 401 or 403 | Not allowed | Check keys and stop |
| 404 | Not found | Tell the model nothing matched |
| 429 | Too many requests | Wait for Retry-After and try again |
| 500 502 503 504 | Server trouble | Retry a few times with growing waits and then report |

> **Golden Rule**
> 
> Check the status code and content type before reading the body. An HTML error page parsed as JSON turns a simple outage into a confusing crash.

Retrying is not free. These rules decide whether a retry is safe and polite.

- **Back off and add jitter:** Without Retry-After wait longer after each failure such as 1 then 2 then 4 seconds. Add a small random amount so a hundred agents do not all retry at the same instant.
- **Retry only safe requests:** A GET can be repeated freely. A POST that books a container or takes a payment may run twice. Retry it only when the API accepts an idempotency key as the previous lesson showed.
- **Read Retry-After both ways:** It can hold a number of seconds or a date. The example handles seconds and falls back to backoff for anything else.
- **Use a library in real code:** Most Python teams use httpx or requests with a retry helper such as tenacity. The rules in this lesson stay the same.

---

## 4. Following Pages

Many APIs return long lists in pages.

- **Next page field:** Keep asking while the reply holds a next page or cursor.
- **Set a page cap:** Stop after a sensible number of pages to protect cost.
- **Filter on the server:** Ask only for the port or date range you need.
- **Prefer cursors:** They stay correct when items are added during paging.

---

## 5. What to Give the Model

The model needs a result it can use and not the raw reply.

- **Summarise:** Six rates and the cheapest one instead of the whole JSON.
- **Keep ids:** Include ids the agent may need for a later call.
- **Clear errors:** A short sentence like the tax service returned 502.
- **No secrets:** Strip keys and tokens from anything the model sees.

---

## 6. A Careful API Client in Python

This example runs a local freight rate API with six rates on three pages. It returns 429 twice before it answers. It also has a tax endpoint that returns an HTML 502 page and a slow endpoint. A naive client crashes on 429 and reads only page 1 once the limit clears. A careful client waits as Retry-After says and reads all three pages. It retries the 502 with growing waits and then turns the HTML page and the slow reply into clear errors for the model.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Waits are scaled down by SCALE so the example finishes quickly.

```python
import json
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

SCALE = 0.01
RATES = [
    {"port": "Mundra", "container": "20ft", "usd": 640},
    {"port": "Kandla", "container": "20ft", "usd": 610},
    {"port": "Pipavav", "container": "20ft", "usd": 655},
    {"port": "Mundra", "container": "40ft", "usd": 1120},
    {"port": "Kandla", "container": "40ft", "usd": 1080},
    {"port": "Hazira", "container": "20ft", "usd": 590},
]
PAGE_SIZE = 2
STATE = {"hits": 0}


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def reply(self, code, body, kind="application/json", headers=None):
        data = body.encode() if isinstance(body, str) else json.dumps(body).encode()
        self.send_response(code)
        self.send_header("Content-Type", kind)
        for k, v in (headers or {}).items():
            self.send_header(k, v)
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        url = urllib.parse.urlparse(self.path)
        query = urllib.parse.parse_qs(url.query)
        if url.path == "/v2/rates":
            STATE["hits"] += 1
            if STATE["hits"] in (1, 2):
                self.reply(429, {"error": "slow down"}, headers={"Retry-After": "2"})
                return
            page = int(query.get("page", ["1"])[0])
            start = (page - 1) * PAGE_SIZE
            items = RATES[start:start + PAGE_SIZE]
            nxt = page + 1 if start + PAGE_SIZE < len(RATES) else None
            self.reply(200, {"items": items, "next_page": nxt})
            return
        if url.path == "/v2/gst":
            self.reply(502, "<html><body>Bad Gateway</body></html>", "text/html")
            return
        if url.path == "/v2/slow":
            time.sleep(50 * SCALE)
            self.reply(200, {"ok": True})
            return
        self.reply(404, {"error": "not found"})


class ApiError(Exception):
    pass


RETRYABLE = (429, 500, 502, 503, 504)


def wait_seconds(err, attempt):
    value = err.headers.get("Retry-After", "")
    if value.isdigit():
        return int(value), "as Retry-After says"
    return 2 ** attempt, "by backoff"


def naive_get(base, path):
    with urllib.request.urlopen(base + path) as resp:
        return json.loads(resp.read())


def careful_get(base, path, params=None, timeout=10 * SCALE, tries=4):
    url = base + path + ("?" + urllib.parse.urlencode(params) if params else "")
    for attempt in range(1, tries + 1):
        try:
            with urllib.request.urlopen(url, timeout=timeout) as resp:
                if "json" not in resp.headers.get("Content-Type", ""):
                    raise ApiError(f"expected JSON got {resp.headers.get('Content-Type')}")
                return json.loads(resp.read())
        except urllib.error.HTTPError as err:
            if err.code in RETRYABLE and attempt < tries:
                wait, why = wait_seconds(err, attempt)
                print(f"    {path} got {err.code} so wait {wait} s {why}")
                time.sleep(wait * SCALE)
                continue
            kind = err.headers.get("Content-Type", "")
            raise ApiError(f"{path} returned {err.code} with {kind.split(';')[0]}")
        except TimeoutError:
            raise ApiError(f"{path} took longer than the timeout")
        except urllib.error.URLError as err:
            raise ApiError(f"{path} could not be reached: {err.reason}")
    raise ApiError(f"{path} still failing after {tries} tries")


def all_pages(base, path):
    items, page = [], 1
    while page:
        data = careful_get(base, path, {"page": page})
        items += data["items"]
        page = data["next_page"]
    return items


def summary_for_model(items):
    best = min(items, key=lambda r: r["usd"])
    return f"{len(items)} rates. Cheapest {best['container']} from {best['port']} at USD {best['usd']}"


def main():
    server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    base = f"http://127.0.0.1:{server.server_port}"

    print("Naive client")
    for path in ("/v2/rates", "/v2/gst"):
        try:
            print(f"  {path}: {naive_get(base, path)}")
        except Exception as exc:
            print(f"  {path}: crashed with {type(exc).__name__}: {exc}")
    STATE["hits"] = 2
    first = naive_get(base, "/v2/rates")
    print(f"  rates after the limit clears: {len(first['items'])} items from page 1 only")
    print(f"  tool says: {summary_for_model(first['items'])}")
    print()

    STATE["hits"] = 0
    print("Careful client")
    items = all_pages(base, "/v2/rates")
    print(f"  rates: {len(items)} items from all pages")
    print(f"  tool says: {summary_for_model(items)}")
    for path in ("/v2/gst", "/v2/slow"):
        try:
            careful_get(base, path)
        except ApiError as exc:
            print(f"  tool error for the model: {exc}")
    server.shutdown()


main()
```

### 6.2 What You Will See

Save the file as rest_client.py and run `python rest_client.py`.

```text
Naive client
  /v2/rates: crashed with HTTPError: HTTP Error 429: Too Many Requests
  /v2/gst: crashed with HTTPError: HTTP Error 502: Bad Gateway
  rates after the limit clears: 2 items from page 1 only
  tool says: 2 rates. Cheapest 20ft from Kandla at USD 610

Careful client
    /v2/rates got 429 so wait 2 s as Retry-After says
    /v2/rates got 429 so wait 2 s as Retry-After says
  rates: 6 items from all pages
  tool says: 6 rates. Cheapest 20ft from Hazira at USD 590
    /v2/gst got 502 so wait 2 s by backoff
    /v2/gst got 502 so wait 4 s by backoff
    /v2/gst got 502 so wait 8 s by backoff
  tool error for the model: /v2/gst returned 502 with text/html
  tool error for the model: /v2/slow took longer than the timeout
```

### 6.3 How the Code Works

1. **Handler.** Serves paged rates with two 429 replies and an HTML 502 and a slow path.
2. **naive_get.** Calls the URL and parses JSON with no checks.
3. **wait_seconds.** Uses Retry-After when it holds seconds and otherwise doubles the wait after each attempt.
4. **careful_get.** Adds a timeout and checks the content type. It retries 429 and 5xx replies and turns timeouts and connection failures into ApiError.
5. **all_pages.** Follows next_page until it is empty.
6. **summary_for_model.** Turns the rates into one short line.

Look at the naive client. It crashed on 429 and on the 502 page and later saw only two rates. Its cheapest answer was Kandla at USD 610. The careful client waited twice and read all six rates. It found Hazira at USD 590. The tax endpoint had no Retry-After so the client waited 2 then 4 then 8 seconds before giving up. Both the tax and slow endpoints became short errors the agent can explain.

### 6.4 Try These Changes Yourself

1. Add a cap of two pages and see what the summary misses.
2. Make the 429 reply have no Retry-After and use a default wait.
3. Filter rates on the server by container size.
4. Turn off backoff for 502 and count how many calls the agent saves and loses.

---

## 7. Common Mistakes

These mistakes make agent tools fail in confusing ways.

### 7.1 Mistakes Teams Make

- No timeout on outside calls.
- Parsing the body before checking the status code.
- Ignoring Retry-After and hammering a busy server.
- Reading only the first page of results.
- Passing raw JSON or HTML straight to the model.
- Retrying 400 errors that will never succeed.

> **Golden Rule**
> 
> Retry only errors that can pass on their own such as 429 and 503. A 400 or 401 will fail the same way every time.

---

## 8. Interview Questions

These questions check whether you can integrate REST APIs into agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does 429 mean? | Too many requests so wait and retry. |
| What is Retry-After? | A header saying how long to wait. |
| Why check the content type? | Error pages may be HTML and not JSON. |
| How do you get every page? | Follow the next page field or cursor until it ends. |
| Which errors should not be retried? | Client errors like 400 and 401. |
| What should the model receive? | A short summary or a clear error. |
| Why add jitter to backoff? | So many clients do not retry at the same moment and overload the server again. |
| When is retrying a POST safe? | When the API accepts an idempotency key or the action cannot repeat. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Wrap each API in a client.
- Set timeouts and check codes.
- Respect Retry-After.
- Follow every page.
- Give the model summaries and clear errors.

### 9.2 What Comes Next

Users hate waiting for a long answer. The next lesson **Streaming Responses** covers sending the answer piece by piece as it is written.

