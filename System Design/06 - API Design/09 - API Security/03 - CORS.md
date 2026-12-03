# CORS

*API Design › API Security*

Source: https://algorithmxlr8.io/api-design/cors

Every frontend developer knows the moment. The console turns red with a request blocked by CORS policy while the same call works in Postman. CORS stands for Cross Origin Resource Sharing. It is a set of HTTP headers that tells a browser which other websites may read your API's responses. Once you know who enforces it most CORS errors take minutes to fix.

![The browser adds an Origin header and lets the script read the JSON only if the reply names that origin](../images/cors/overview.png)

*The server states the rule and the browser enforces it.*

This lesson covers origins and why CORS guards users and not servers. It shows what triggers a preflight and what each header does. Then come credentials and the danger of echoing any Origin. A story from Chandausi shows a quick fix that exposed bank details. Then you will simulate the browser in Node.js.

---

## 1. Understanding the Words

These terms come up in every CORS conversation.

- **Origin:** The scheme and host and port of a URL together such as `https://mintdesk.in`.
- **Same origin policy:** The browser rule that lets a script read responses only from its own origin.
- **CORS:** Response headers that relax that rule for origins the server chooses.
- **Simple request:** A cross origin call the browser sends at once because a plain HTML form could send it too.
- **Preflight:** An automatic OPTIONS request that asks whether the real call is allowed.
- **Credentials:** Cookies and HTTP authentication that the browser attaches by itself.

> 💡 **Think of It Like This**
> 
> Think about a primary school at home time. The class teacher hands a child only to adults named on the pickup card the parents filled in. Anyone can walk up and ask but the card decides.
> 
> Before a trip to a science fair the school phones the parents first. The card only works at the school gate. A stranger who goes straight to the family's house never meets the teacher. So the house still needs its own lock.
> 
> **The child is your API's response and the parents are your server. The teacher is the browser and the card is `Access-Control-Allow-Origin`. Phoning before the trip is the preflight. The stranger at the house is curl or a server script. Your authentication is the lock.**

---

## 2. What Counts as an Origin

An origin is three parts together. Change any one and the browser treats the URL as a stranger.

![A path or query changes nothing. A different scheme or host or port makes a new origin while port 443 still matches https](../images/cors/origins.png)

*Scheme and host and port count while path and query never matter.*

So `mintdesk.in` and `api.mintdesk.in` are different origins even with one owner. A React app on `localhost:5173` calling `localhost:8080` is cross origin too.

The same origin policy does not stop a page from sending requests elsewhere. Forms and images and scripts from other origins have always worked. It stops a script from **reading** the response. Without it any page you opened could fetch your bank statement with your cookies and read it.

---

## 3. CORS Protects Users and Not Your Server

CORS is a rule the browser follows for the person using it. It only loosens that policy and never tightens it.

- **What CORS Does**: Lets your server name the origins whose scripts may read its replies. The browser hides the reply from every other page.
- **What CORS Does Not Do**: Stop curl or Postman or code on a server. They skip preflights and ignore the headers. It also never stops a simple request from reaching you.

That is why a CORS error can appear while your log shows a 200. The request arrived and ran and only the reading was blocked.

> **Golden Rule**
> 
> CORS is not a wall around your API. Every endpoint needs authentication and authorization as if CORS did not exist.

---

## 4. Simple Requests and Preflighted Requests

The browser sorts every cross origin call into one of two kinds before sending it.

| Check | Stays Simple | Triggers a Preflight |
|---|---|---|
| Method | GET or HEAD or POST | PUT or PATCH or DELETE or others |
| Headers your code sets | Safelisted ones like Accept | `Authorization` or any custom header |
| Body type | Form data or `text/plain` or none | `application/json` and the rest |

![An unusual method or header or body type sends a preflight first. Otherwise the call goes out at once](../images/cors/preflight-decision.png)

*Three checks decide whether an extra round trip happens.*

Two surprises catch most teams. A JSON POST is not simple and neither is a call with a bearer token. So nearly every call from a single page app gets a preflight. Cookies do not count because the browser adds them itself.

Simple requests exist because HTML forms could always send them anywhere. The preflight protects older servers that never expected a cross site PATCH.

---

## 5. The Preflight Conversation

A preflight is an OPTIONS request the browser builds by itself. Your JavaScript never sees it but the Network tab does.

```plaintext
OPTIONS /bids/D88 HTTP/1.1
Host: api.mintdesk.in
Origin: https://mintdesk.in
Access-Control-Request-Method: PATCH
Access-Control-Request-Headers: authorization,content-type
```

It names the method and extra headers the page wants and carries no cookies or token. The server replies with what it permits.

```plaintext
HTTP/1.1 204 No Content
Access-Control-Allow-Origin: https://mintdesk.in
Access-Control-Allow-Methods: GET, POST, PATCH, DELETE
Access-Control-Allow-Headers: Authorization, Content-Type
Access-Control-Allow-Credentials: true
Access-Control-Max-Age: 600
Vary: Origin
```

![OPTIONS goes first and the API answers 204 with what it allows. The real PATCH runs only if everything asked for is allowed](../images/cors/preflight-flow.png)

*Permission first and the real call second.*

The preflight status must be in the 200 range. A classic bug is auth middleware that rejects it with 401 because no token came along. Let OPTIONS pass before auth runs.

---

## 6. Every CORS Response Header

Six response headers do all the work.

| Header | Sent On | What It Does |
|---|---|---|
| `Access-Control-Allow-Origin` | Preflight and reply | The one origin allowed to read or `*` for any |
| `Access-Control-Allow-Methods` | Preflight | Methods allowed beyond GET and HEAD and POST |
| `Access-Control-Allow-Headers` | Preflight | Request headers the page may set such as Authorization |
| `Access-Control-Allow-Credentials` | Preflight and reply | Must be `true` for calls that carry cookies |
| `Access-Control-Expose-Headers` | Real reply | Extra response headers the script may read |
| `Access-Control-Max-Age` | Preflight | Seconds the browser may reuse the preflight answer |

Without the expose header a script sees only safe ones such as Content-Type and never your request id. Without Max-Age the browser keeps a preflight for 5 seconds. Chrome caps it at 2 hours and Firefox at 24 hours.

---

## 7. Credentials and the Wildcard

Cookies are where CORS gets dangerous. A call with credentials carries the visitor's login so its reply is personal data.

- The page opts in with `credentials: "include"` in fetch.
- The reply must carry `Access-Control-Allow-Credentials: true` or stay hidden.
- It must name the exact origin because the browser refuses `*` with credentials.

The ban is deliberate. A star plus cookies would let every website read every logged in user's data.

**The reflection trap.** Some teams dodge the ban by copying the request's Origin into the reply and turning credentials on. The error vanishes and so does all protection. It is a wildcard with cookies switched on.

The safe pattern is a fixed allow list.

```js
const ALLOWED_ORIGINS = new Set([
  "https://mintdesk.in",
  "https://www.mintdesk.in",
  "https://traders.mintdesk.in",
]);

function cors(req, res, next) {
  const origin = req.headers.origin;
  res.setHeader("Vary", "Origin");
  if (origin && ALLOWED_ORIGINS.has(origin)) {
    res.setHeader("Access-Control-Allow-Origin", origin);
    res.setHeader("Access-Control-Allow-Credentials", "true");
    res.setHeader("Access-Control-Expose-Headers", "X-Request-Id");
  }
  if (req.method === "OPTIONS") {
    res.setHeader("Access-Control-Allow-Methods", "GET, POST, PATCH, DELETE");
    res.setHeader("Access-Control-Allow-Headers", "Authorization, Content-Type");
    res.setHeader("Access-Control-Max-Age", "600");
    return res.writeHead(204).end();
  }
  next();
}
```

Compare whole strings. A suffix check for mintdesk.in also accepts `evilmintdesk.in`. A regex with an unescaped dot also matches `mintdeskxin.com`.

**Vary: Origin.** When the allowed origin changes per caller a shared cache must know. Without it a CDN can serve the reply made for one origin to another and the browser rejects it.

**The null origin trap.** Browsers send `Origin: null` from sandboxed iframes and local files. Teams allow it so a test file works. Any attacker can send the same value from a sandboxed iframe so never allow it.

![Echoing lets freerates.example and a null origin read data. A strict list blocks them and Vary Origin keeps caches apart](../images/cors/reflect-vs-list.png)

*Echoing the Origin feels like a fix but works like an open door.*

---

## 8. Reading CORS Errors in the Console

The browser hides the reason from JavaScript on purpose. Your code only sees `TypeError: Failed to fetch` while the console names the cause.

| Console Says | Usual Cause | Fix |
|---|---|---|
| No `Access-Control-Allow-Origin` header is present | Origin not listed or the server crashed before adding headers | List the origin and add headers to error replies |
| Response to preflight does not have HTTP ok status | OPTIONS hit auth or got 404 | Answer OPTIONS with 204 before auth |
| Request header field authorization is not allowed | Missing from the allowed headers | Add it to `Access-Control-Allow-Headers` |
| Must not be the wildcard when credentials mode is include | A star sent with cookies | Return the exact origin |
| Header contains multiple values | Gateway and service both added it | Set CORS in one place |

1. Find the OPTIONS row next to the failed call in the Network tab.
2. Compare the Origin with the allowed origin letter by letter because a trailing slash is enough to fail.
3. Check that a failing 500 reply still carries CORS headers.
4. Never use `mode: "no-cors"` because it returns a reply your code cannot read.

In local development a dev server proxy such as Vite's makes calls same origin.

---

## 9. Set CORS Once at the Gateway

When five services each set their own CORS headers they drift apart. One forgets Vary and another still allows an old origin.

- One allow list to review for the whole API.
- Preflights answered at the edge before any auth.
- CORS headers on error replies too.
- No header sent twice.

```plaintext
cors:
  allowOrigins:
    - https://mintdesk.in
    - https://www.mintdesk.in
    - https://traders.mintdesk.in
  allowMethods: [GET, POST, PATCH, DELETE]
  allowHeaders: [Authorization, Content-Type]
  exposeHeaders: [X-Request-Id, RateLimit-Remaining]
  allowCredentials: true
  maxAge: 600
```

Kong and NGINX and AWS API Gateway all offer a setting in this shape. Module 11 covers gateways.

---

## 10. A Real Story: The Quick Fix That Opened Every Account

Chandausi in Sambhal district of Uttar Pradesh is one of the biggest trading towns for mint oil in India. Village units distil it and traders sell it by the drum.

A startup there runs a portal where about 400 traders sell mint oil to 260 pharma and flavour companies. Founder Shefali Singhal grew up in her father's trading office and developer Zeeshan Abbasi built the API. After a rebrand the website moved to mintdesk.in but the API stayed on api.chandausioil.com. So the session cookie was set to SameSite=None to travel between the two sites.

On launch day every bid failed with a CORS error because auth answered the preflight with 401. Zeeshan pasted a snippet that echoed any Origin with credentials on and let OPTIONS skip auth. A tester also allowed `null` for a local HTML file.

Four months later a Noida flavour company buying about ₹6 crore a year asked for a security review. Its reviewer opened a test page on her own domain while logged in as a buyer. Ten lines of fetch read the open bids and contract prices and bank account. Any site a buyer visited could do the same.

![Another site fetches bids with the buyer's cookie and the echoed Origin makes the browser hand over bank details](../images/cors/story.png)

*The browser did its job. The server told it to trust everyone.*

Shefali paused the deal for a week while Zeeshan fixed it.

> 💡 **Step by Step**
> 
> - He replaced the echo with a list of three exact origins.
> - Testers lost `null` and got a local server on a listed origin.
> - OPTIONS now got 204 before auth with Max-Age set to 600.
> - When the CDN served the buyer site's cached replies to the traders site he added Vary: Origin everywhere.
> - CORS moved out of four services into the gateway.
> - Later the API moved to api.mintdesk.in and the cookie went back to SameSite=Lax.

The reviewer's test page now got nothing and the contract was signed the next month.

---

## 11. Simulate the Browser in Node.js

This demo runs a bids API with node:http. A plain JavaScript function plays the browser and checks every header. Node itself enforces no CORS and the last part proves it.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const ALLOWED = new Set(["https://mintdesk.in", "https://www.mintdesk.in", "https://traders.mintdesk.in"]);
const SESSION = "sid=b7k2";
const seen = [];
let mode = "allowlist";

function applyCors(req, res) {
  const origin = req.headers.origin;
  res.setHeader("Vary", "Origin");
  if (mode === "wildcard") {
    res.setHeader("Access-Control-Allow-Origin", "*");
    res.setHeader("Access-Control-Allow-Credentials", "true");
    return;
  }
  const ok = mode === "reflect" ? Boolean(origin) : ALLOWED.has(origin);
  if (!ok) return;
  res.setHeader("Access-Control-Allow-Origin", origin);
  res.setHeader("Access-Control-Allow-Credentials", "true");
  res.setHeader("Access-Control-Expose-Headers", "X-Request-Id");
  if (req.method === "OPTIONS") {
    res.setHeader("Access-Control-Allow-Methods", "GET, POST, PATCH, DELETE");
    res.setHeader("Access-Control-Allow-Headers", "Authorization, Content-Type");
    res.setHeader("Access-Control-Max-Age", "600");
  }
}

const server = http.createServer((req, res) => {
  seen.push(req.method);
  applyCors(req, res);
  if (req.method === "OPTIONS") return res.writeHead(204).end();
  res.setHeader("Content-Type", "application/json");
  res.setHeader("X-Request-Id", "req_41");
  if (req.url === "/prices") return res.end(JSON.stringify({ mintOilPerKg: 1040 }));
  if (req.headers.cookie !== SESSION) return res.writeHead(401).end(JSON.stringify({ error: "login_required" }));
  if (req.method === "GET") return res.end(JSON.stringify({ buyer: "B12", openBids: 3, bank: "XXXX4471" }));
  if (req.method === "PATCH") return res.end(JSON.stringify({ bid: "D88", pricePerKg: 1055 }));
  res.writeHead(405).end();
});

const send = (method, path, headers) =>
  new Promise((resolve, reject) => {
    const req = http.request({ port: server.address().port, method, path, headers }, (res) => {
      let body = "";
      res.on("data", (chunk) => (body += chunk));
      res.on("end", () => resolve({ status: res.statusCode, headers: res.headers, body }));
    });
    req.on("error", reject);
    req.end();
  });

const SAFE_METHODS = ["GET", "HEAD", "POST"];
const SAFE_HEADERS = ["accept", "accept-language", "content-language", "content-type"];
const SAFE_TYPES = ["application/x-www-form-urlencoded", "multipart/form-data", "text/plain"];
const READABLE = ["cache-control", "content-language", "content-length", "content-type", "expires", "last-modified", "pragma"];
const listOf = (value) => (value ?? "").split(",").map((s) => s.trim().toLowerCase()).filter(Boolean);

const unsafeHeaders = (headers) =>
  Object.keys(headers)
    .filter((name) => !SAFE_HEADERS.includes(name) || (name === "content-type" && !SAFE_TYPES.includes(headers[name])))
    .sort();

const corsCheck = (h, origin, withCookies) => {
  const allow = h["access-control-allow-origin"];
  if (!allow) return "no Access-Control-Allow-Origin";
  if (allow === "*" && withCookies) return "wildcard with credentials";
  if (allow !== "*" && allow !== origin) return `allows ${allow} only`;
  if (withCookies && h["access-control-allow-credentials"] !== "true") return "credentials not allowed";
  return null;
};

async function browserFetch(page, { method = "GET", path, headers = {}, credentials = true }) {
  const custom = unsafeHeaders(headers);
  const needsPreflight = !SAFE_METHODS.includes(method) || custom.length > 0;
  const start = seen.length;
  let result = null;
  if (needsPreflight) {
    const pre = await send("OPTIONS", path, {
      origin: page,
      "access-control-request-method": method,
      "access-control-request-headers": custom.join(","),
    });
    const methods = listOf(pre.headers["access-control-allow-methods"]);
    const allowedHeaders = listOf(pre.headers["access-control-allow-headers"]);
    const problem =
      (pre.status < 200 || pre.status > 299 ? `preflight status ${pre.status}` : null) ??
      corsCheck(pre.headers, page, credentials) ??
      (SAFE_METHODS.includes(method) || methods.includes(method.toLowerCase()) ? null : `${method} not allowed`) ??
      custom.filter((name) => !allowedHeaders.includes(name)).map((name) => `${name} not allowed`)[0] ??
      null;
    if (problem) result = `BLOCKED at preflight: ${problem}`;
  }
  if (!result) {
    const res = await send(method, path, { ...headers, origin: page, ...(credentials ? { cookie: SESSION } : {}) });
    const problem = corsCheck(res.headers, page, credentials);
    if (problem) result = `BLOCKED: server answered ${res.status} but ${problem}`;
    else {
      const exposed = [...READABLE, ...listOf(res.headers["access-control-expose-headers"])];
      const id = exposed.includes("x-request-id") ? res.headers["x-request-id"] : "hidden";
      result = `READS ${res.status} ${res.body} id ${id}`;
    }
  }
  const kind = needsPreflight ? `preflight for ${[!SAFE_METHODS.includes(method) ? method : null, ...custom].filter(Boolean).join(" and ")}` : "simple request";
  console.log(`${page} ${method} ${path}`);
  console.log(`  ${kind} | server saw ${seen.slice(start).join(" then ")}`);
  console.log(`  ${result}`);
}

await new Promise((resolve) => server.listen(0, resolve));

const json = { "content-type": "application/json" };
const editBid = { method: "PATCH", path: "/bids/D88", headers: json };

console.log("== allow list of three exact origins");
await browserFetch("https://mintdesk.in", { path: "/bids" });
await browserFetch("https://mintdesk.in", editBid);
await browserFetch("https://freerates.example", { path: "/bids" });
await browserFetch("https://freerates.example", editBid);
await browserFetch("https://traders.mintdesk.in", { method: "DELETE", path: "/bids/D88", headers: { "x-trader-code": "T9" } });
await browserFetch("null", { path: "/bids" });
await browserFetch("http://mintdesk.in", { path: "/bids" });

mode = "wildcard";
console.log("\n== wildcard origin with credentials true");
await browserFetch("https://mintdesk.in", { path: "/bids" });
await browserFetch("https://freerates.example", { path: "/prices", credentials: false });

mode = "reflect";
console.log("\n== reflect any Origin with credentials true");
await browserFetch("https://freerates.example", { path: "/bids" });
await browserFetch("null", { path: "/bids" });

console.log("\n== curl sends no Origin and ignores CORS headers");
const withCookie = await send("GET", "/bids", { cookie: SESSION });
console.log(`with cookie     ${withCookie.status} ${withCookie.body}`);
const noCookie = await send("GET", "/bids", {});
console.log(`without cookie  ${noCookie.status} ${noCookie.body}`);

server.close();
```

Save the file as cors.mjs and run `node cors.mjs` in a terminal.

```plaintext
== allow list of three exact origins
https://mintdesk.in GET /bids
  simple request | server saw GET
  READS 200 {"buyer":"B12","openBids":3,"bank":"XXXX4471"} id req_41
https://mintdesk.in PATCH /bids/D88
  preflight for PATCH and content-type | server saw OPTIONS then PATCH
  READS 200 {"bid":"D88","pricePerKg":1055} id req_41
https://freerates.example GET /bids
  simple request | server saw GET
  BLOCKED: server answered 200 but no Access-Control-Allow-Origin
https://freerates.example PATCH /bids/D88
  preflight for PATCH and content-type | server saw OPTIONS
  BLOCKED at preflight: no Access-Control-Allow-Origin
https://traders.mintdesk.in DELETE /bids/D88
  preflight for DELETE and x-trader-code | server saw OPTIONS
  BLOCKED at preflight: x-trader-code not allowed
null GET /bids
  simple request | server saw GET
  BLOCKED: server answered 200 but no Access-Control-Allow-Origin
http://mintdesk.in GET /bids
  simple request | server saw GET
  BLOCKED: server answered 200 but no Access-Control-Allow-Origin

== wildcard origin with credentials true
https://mintdesk.in GET /bids
  simple request | server saw GET
  BLOCKED: server answered 200 but wildcard with credentials
https://freerates.example GET /prices
  simple request | server saw GET
  READS 200 {"mintOilPerKg":1040} id hidden

== reflect any Origin with credentials true
https://freerates.example GET /bids
  simple request | server saw GET
  READS 200 {"buyer":"B12","openBids":3,"bank":"XXXX4471"} id req_41
null GET /bids
  simple request | server saw GET
  READS 200 {"buyer":"B12","openBids":3,"bank":"XXXX4471"} id req_41

== curl sends no Origin and ignores CORS headers
with cookie     200 {"buyer":"B12","openBids":3,"bank":"XXXX4471"}
without cookie  401 {"error":"login_required"}
```

Here is what each part of the code does.

1. **applyCors.** Sets headers in three modes. One uses the allow list and two copy this lesson's mistakes.
2. **The server.** Records each method it sees. Bids need the cookie while prices are open to all.
3. **unsafeHeaders.** Finds headers outside the safe list including a JSON content type.
4. **corsCheck.** The test a browser runs on every reply.
5. **browserFetch.** Sends a preflight when needed and then the real call with the cookie as if it were SameSite=None.
6. **The curl part.** Calls with no Origin and no checks.

Look at freerates.example. Its GET got a 200 the page never saw and its PATCH never ran. The DELETE failed because x-trader-code is not allowed.

With the wildcard the real site fails with cookies. Open prices still load but the request id stays hidden because no expose header was sent. Echoing leaks the bank number to freerates.example and to the null origin. Curl reads it all with a cookie and gets 401 without one. That 401 came from authentication and not from CORS.

Try these changes yourself.

1. Add x-trader-code to the allowed headers and rerun the DELETE.
2. Swap the list check for `origin.endsWith("mintdesk.in")` and call from `https://evilmintdesk.in`.
3. Add a POST with a `text/plain` body and one with JSON and see which needs a preflight.

---

## 12. Common Mistakes

Most CORS trouble comes from silencing the error instead of reading it.

- Echoing any Origin with credentials allowed.
- Leaving `null` or localhost in the production allow list.
- Matching origins with a suffix check or a loose regex.
- Forgetting Vary: Origin when the allowed origin varies.
- Running auth on OPTIONS so every preflight fails.
- Believing CORS protects the API from bots and scripts.

---

## 13. Interview Questions

CORS questions test whether you know who enforces the rule and for whom.

| Question | Short Answer |
|---|---|
| What is an origin? | The scheme and host and port of a URL. Path and query do not count. |
| Does CORS protect the server? | No. Browsers enforce it to protect users. Curl and servers ignore it so the API still needs auth. |
| What triggers a preflight? | A method other than GET or HEAD or POST. Also a header like Authorization or a JSON body. |
| Why is the wildcard banned with credentials? | It would let every site read every logged in user's data. |
| Why is echoing the Origin dangerous? | With credentials it acts like a wildcard with cookies so any site reads user data. |
| Why send Vary: Origin? | So caches keep one copy per origin and never mix their headers. |
| Where should CORS live? | Once at the gateway so every service shares one allow list. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- An origin is scheme plus host plus port.
- Browsers enforce CORS to protect users and it never replaces auth.
- Other methods and custom headers and JSON trigger an OPTIONS preflight.
- Never pair cookies with a wildcard or an echoed Origin.
- Use a strict allow list with Vary: Origin and refuse `null`.
- Configure CORS once at the gateway.

The next lesson **CSRF** shows how a request that CORS never blocks can still change data using the visitor's cookies.
