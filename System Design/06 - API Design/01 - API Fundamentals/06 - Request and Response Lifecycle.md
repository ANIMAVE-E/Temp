# Request and Response Lifecycle

*API Design › API Fundamentals*

Source: https://algorithmxlr8.io/api-design/request-and-response-lifecycle

You tap a button in an app and half a second later the answer is on the screen. In that half second the request passed through more places than most developers realise. It looked up an address and opened a secure connection. It passed a load balancer and a chain of checks. It reached your code and the database and then made the whole trip back. When an API feels slow or fails in a strange way the cause hides in one of these steps. Knowing the full path tells you where to look.

![The app builds the request. DNS finds the IP address. Two handshakes open a secure connection. A load balancer picks a server. Middleware checks the token and input. The handler runs the business logic. The database returns rows. The response is built as JSON and the app shows the result](../images/request-and-response-lifecycle/overview.png)

*One request passes through nine stops before the answer appears.*

This lesson walks through every stop on the way out and on the way back. You will see what middleware does and which stage sends which error. You will learn how a request id lets you follow one call through many services. A real story from a lab report app in Rourkela shows how the team found where 2.8 seconds went. Then you will run a small pipeline that times each stage.

---

## 1. Understanding the Words

These terms name the stops along the way.

- **DNS lookup:** Turning a name like api.lab.in into an IP address.
- **TCP handshake:** A quick back and forth that opens a reliable connection between two machines.
- **TLS handshake:** The exchange that sets up encryption for HTTPS.
- **Keep alive:** Reusing an open connection for many requests so the handshakes happen only once.
- **Load balancer:** A machine that spreads incoming requests across many servers.
- **Middleware:** Code that runs before or after your handler on every request. Logging and auth are common examples.
- **Handler:** The function written for one endpoint. It holds the business logic.
- **Serialization:** Turning objects in memory into JSON text for the response.
- **Request id:** A unique tag given to each request so all its log lines can be found later.

> 💡 **Think of It Like This**
> 
> Think about asking a university to recheck your exam marks. First you find which building handles it. At the counter a clerk gives you an application number. A second clerk checks that you paid the fee. A third checks that the form has your roll number and subject.
> 
> Only then does an examiner get involved. A peon fetches your answer sheet from the strong room. The examiner rechecks it and a typist prepares the result letter. The letter comes back to you with your application number on top.
> 
> **Finding the building is DNS. The application number is the request id. The fee check is auth and the form check is validation. The examiner is your handler and the strong room is the database. The typed letter is the serialized response.**

---

## 2. Before the Request Leaves the Phone

A lot happens before a single byte reaches your server. These steps cost time on every new connection.

1. The app builds the request with a method and URL and headers and a body.
2. It checks its own cache. A fresh cached answer means no network call at all.
3. DNS turns the host name into an IP address. The phone usually caches this answer for some minutes.
4. A TCP handshake opens a connection to that IP address.
5. A TLS handshake sets up encryption so nobody on the way can read the request.
6. The request bytes finally travel to the server.

| Step | Rough Time on Indian 4G | Skipped When |
|---|---|---|
| DNS lookup | 20 to 100 ms | The name is already cached |
| TCP handshake | One round trip of about 50 ms | An open connection is reused |
| TLS handshake | One more round trip with TLS 1.3 | An open connection is reused |
| Sending the request | A few ms for small bodies | Never skipped |

> **Golden Rule**
> 
> Reuse connections with keep alive. The handshakes are often slower than the work your server does.

---

## 3. The Edge of Your System

Most production APIs do not let requests hit an app server directly. They pass through a load balancer and often an API gateway first.

- **TLS termination:** The edge decrypts HTTPS so app servers can talk plain HTTP inside a private network.
- **Routing:** It sends /reports to the report service and /payments to the payment service.
- **Spreading load:** It picks a healthy server from the pool for each request.
- **Rate limits:** It blocks clients that send too many requests.
- **Request ids:** It stamps each request with an id if the client did not send one.

Module 11 covers gateways in depth. For now remember that a 502 or 504 often comes from this layer and not from your code.

---

## 4. Inside the Server

Once the request reaches your app it passes through a chain of middleware. Each link can let it through or send an answer early.

![The request arrives and gets a request id and a log line. If the token is not valid the server answers 401 Unauthorized. If the input is not valid it answers 400 Bad Request. Otherwise the handler and database run and the server answers 200 OK with JSON](../images/request-and-response-lifecycle/middleware.png)

*Cheap checks run first so bad requests never reach the database.*

The order matters. Cheap checks such as auth and input rules run before anything touches the database. A bad request is turned away in a few milliseconds and costs almost nothing.

| Stage | What It Checks or Does | Error It Sends |
|---|---|---|
| Edge or gateway | Routing and rate limits and upstream health | 429 or 502 or 504 |
| Parsing | Reads the URL and headers and body | 400 for broken JSON |
| Auth | Who is calling and are they allowed | 401 or 403 |
| Validation | Is the input the right shape and range | 400 or 422 |
| Handler and database | The real work | 404 or 409 or 500 |

Reading the status code tells you which stage stopped the request. That alone saves a lot of guessing.

---

## 5. The Way Back

The response makes the same trip in reverse with a few extra steps.

1. The handler returns an object and the server serializes it to JSON.
2. Middleware adds headers such as Content-Type and Cache-Control and the request id.
3. The body may be compressed with gzip or brotli to save bandwidth.
4. The bytes travel back through the edge to the phone.
5. The app reads the status code first and then parses the body.
6. It updates the screen and may store the answer in its cache.

Large responses hurt twice. They take longer to serialize on the server and longer to download on a weak network.

---

## 6. Following One Request Everywhere

A single tap can touch several services. Without a shared tag their logs cannot be joined together.

![The patient app calls the gateway. The gateway adds an X Request Id of req_7f2. The report service logs req_7f2. The auth service and the database query are also tagged with req_7f2](../images/request-and-response-lifecycle/trace.png)

*One id ties together every log line about one tap.*

The gateway gives each request an id and passes it in a header to every service it calls. Each service prints the id in every log line. When a patient complains you search for one id and see the whole journey with timings.

---

## 7. A Real Story: Where Did 2.8 Seconds Go?

Rourkela is a steel city with a growing number of diagnostic labs.

A lab chain there built an app so patients could download their test reports. Founder Dr Ananya Mohanty kept hearing the same complaint. Opening a report took nearly three seconds and sometimes failed on mobile data.

Everyone blamed the database. Developer Subhash Pradhan added indexes and nothing changed. So he stopped guessing and added a request id plus a timing for every stage of the lifecycle.

The numbers surprised the whole team. The database took only 40 ms. The auth middleware called a separate login service over HTTPS. It opened a brand new TLS connection on every request and that cost 600 ms. The response also carried the full report PDF inside the JSON as base64 text. Building that 1.8 MB body took 300 ms and downloading it on 4G took 1.4 seconds.

> 💡 **Step by Step**
> 
> - He switched the auth call to a keep alive agent so the TLS handshake happened once.
> - He cached each verified token for five minutes to skip most auth calls entirely.
> - The report endpoint now returned only the details and a separate link to download the PDF.
> - He turned on gzip for JSON responses.
> - He added a Server-Timing header so the mobile team could see stage timings too.

![Before the auth check took 600 ms with a new TLS connection each time. The database took 40 ms. Building JSON took 300 ms with the PDF inside. The download on 4G took 1400 ms for 1.8 MB. The total was about 2.8 seconds. After the auth check took 20 ms on a reused connection. The database still took 40 ms. Building JSON took 5 ms with details only. The download took 60 ms for 4 KB gzipped. The total was about 350 ms](../images/request-and-response-lifecycle/before-after.png)

*The database was never the problem.*

Reports now opened in about 350 ms. The fix needed no change to the database at all. It came from looking at the whole lifecycle instead of one stage.

---

## 8. Time Every Stage in Node.js

This demo builds a small middleware pipeline for the lab report API. Each stage has a fixed cost in milliseconds so the output stays the same on every run. In a real server you would measure each stage with a clock.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const reports = new Map([["R1042", { id: "R1042", test: "Complete Blood Count", status: "ready" }]]);
let nextId = 1;

const pipeline = [
  ["parse", 2, (ctx) => {
    ctx.path = new URL(ctx.req.url, "http://local").pathname;
  }],
  ["auth", 15, (ctx) => (ctx.req.headers.authorization === "Bearer t_ok" ? null : { status: 401, body: { error: "Login required" } })],
  ["validate", 1, (ctx) => {
    const match = ctx.path.match(/^\/reports\/(R\d{4})$/);
    if (!match) return { status: 400, body: { error: "Report id must look like R1234" } };
    ctx.reportId = match[1];
  }],
  ["database", 40, (ctx) => {
    ctx.report = reports.get(ctx.reportId);
    if (!ctx.report) return { status: 404, body: { error: "Report not found" } };
  }],
  ["serialize", 3, (ctx) => ({ status: 200, body: ctx.report })],
];

const server = http.createServer((req, res) => {
  const ctx = { req, id: `req_${nextId++}` };
  const timings = [];
  let result = null;
  for (const [name, ms, step] of pipeline) {
    timings.push([name, ms]);
    result = step(ctx) ?? null;
    if (result) break;
  }
  const total = timings.reduce((sum, [, ms]) => sum + ms, 0);
  console.log(`  server [${ctx.id}] ${timings.map(([name]) => name).join(" > ")} = ${result.status} in ${total} ms`);
  res.writeHead(result.status, {
    "Content-Type": "application/json",
    "X-Request-Id": ctx.id,
    "Server-Timing": timings.map(([name, ms]) => `${name};dur=${ms}`).join(", "),
  });
  res.end(JSON.stringify(result.body));
});

const calls = [
  ["/reports/R1042", "Bearer t_ok"],
  ["/reports/R1042", null],
  ["/reports/abc", "Bearer t_ok"],
  ["/reports/R9999", "Bearer t_ok"],
];

server.listen(0, async () => {
  const base = `http://localhost:${server.address().port}`;
  for (const [path, token] of calls) {
    console.log(`GET ${path} ${token ? "with token" : "without token"}`);
    const res = await fetch(base + path, { headers: token ? { Authorization: token } : {} });
    console.log(`  client got ${res.status} id=${res.headers.get("x-request-id")}`);
    console.log(`  timing ${res.headers.get("server-timing")}`);
    console.log(`  body ${JSON.stringify(await res.json())}`);
    console.log("");
  }
  server.close();
});
```

Save the file as lifecycle.mjs and run `node lifecycle.mjs` in a terminal.

```plaintext
GET /reports/R1042 with token
  server [req_1] parse > auth > validate > database > serialize = 200 in 61 ms
  client got 200 id=req_1
  timing parse;dur=2, auth;dur=15, validate;dur=1, database;dur=40, serialize;dur=3
  body {"id":"R1042","test":"Complete Blood Count","status":"ready"}

GET /reports/R1042 without token
  server [req_2] parse > auth = 401 in 17 ms
  client got 401 id=req_2
  timing parse;dur=2, auth;dur=15
  body {"error":"Login required"}

GET /reports/abc with token
  server [req_3] parse > auth > validate = 400 in 18 ms
  client got 400 id=req_3
  timing parse;dur=2, auth;dur=15, validate;dur=1
  body {"error":"Report id must look like R1234"}

GET /reports/R9999 with token
  server [req_4] parse > auth > validate > database = 404 in 58 ms
  client got 404 id=req_4
  timing parse;dur=2, auth;dur=15, validate;dur=1, database;dur=40
  body {"error":"Report not found"}
```

Here is what each part of the code does.

1. **pipeline.** Lists each stage with its cost and a function. A stage returns an answer to stop early or nothing to let the request go on.
2. **The server loop.** Runs the stages in order and records each one it passes.
3. **X-Request-Id.** A fresh id for every request that the client can quote in a complaint.
4. **Server-Timing.** A standard header that lists stage durations. Browser dev tools show it on the timing tab.
5. **calls.** One good request and three that fail at different stages.

Compare the four server lines. The request without a token stops after auth in 17 ms. The bad id stops after validation. Only the good request and the missing report reach the database. The status code and the timing header together tell you exactly where each request ended.

Try these changes yourself.

1. Add a rate limit stage before auth that returns 429 after three calls.
2. Move the database stage before auth and see how the cost of bad requests grows.
3. Accept a request id from the client header and reuse it instead of making a new one.

---

## 9. Common Mistakes

These mistakes make APIs slow or hard to debug.

- Blaming the database before measuring each stage.
- Opening a new HTTPS connection for every call to another service.
- Running expensive work before cheap auth and input checks.
- Sending large files inside JSON bodies.
- Logging without a request id so one user's journey cannot be traced.
- Treating every 5xx as a bug in your code when the gateway sent it.

---

## 10. Interview Questions

This topic often comes up as the classic question about what happens when you call an API.

| Question | Short Answer |
|---|---|
| What happens when a client calls an API? | DNS lookup and TCP and TLS handshakes. Then the edge and middleware and handler and database. Then the response travels back. |
| Why does keep alive matter? | It reuses an open connection so the handshakes are not paid again on each request. |
| What is middleware? | Code that runs on every request before or after the handler such as logging and auth and validation. |
| Why should auth run before the database? | Bad requests are rejected cheaply and never load the database. |
| What is a request id used for? | To tag every log line about one request so it can be traced across services. |
| Where might a 504 come from? | Usually the gateway or load balancer when an upstream server is too slow. |
| How would you find why one endpoint is slow? | Time each stage of the lifecycle with a request id and look at the biggest number. |

---

## 11. Quick Revision

Here is the whole lesson in a few lines.

- A request goes through DNS and TCP and TLS before reaching your server.
- The edge handles TLS and routing and load spreading and rate limits.
- Middleware runs cheap checks before the handler and database.
- Each stage has its own typical error status.
- The response is serialized and compressed and sent back the same way.
- Request ids and stage timings show exactly where time goes.

This completes Module 1. The next lesson **HTTP Methods** starts Module 2 with a close look at GET and POST and the rest.
