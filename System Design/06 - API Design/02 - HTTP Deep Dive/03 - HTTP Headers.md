# HTTP Headers

*API Design › HTTP Deep Dive*

Source: https://algorithmxlr8.io/api-design/http-headers

Every request and response carries a few labelled lines before the body. These are **headers**. They say who is calling and which formats the client reads. They give the body size and say whether a saved copy is still good. When the body looks fine and an API still misbehaves the cause is often a header.

![Request headers from the app such as Host and Accept and Authorization. Response headers from the server such as Content-Type and ETag and Retry-After](../images/http-headers/overview.png)

*Headers travel both ways and each one answers a single question.*

This lesson covers how headers are written and grouped and the ones API designers use daily. You will see how an ETag saves a download and why names ignore capitals. You will learn the size limits and why secrets stay out of custom headers and logs. A story from Byadgi shows lowercase names taking an API down before you run a server that uses every header here.

---

## 1. Understanding the Words

These terms appear throughout this lesson.

- **Header:** A name and value on one line such as `Accept: application/json`.
- **Request and response headers:** What the client says about itself and what the server says about the result.
- **Representation header:** Describes the body such as its format and size.
- **Custom header:** A name your own API defines when no standard one fits.
- **ETag:** A version tag the server puts on a response body.
- **Request id:** A unique value that ties together the log lines of one call.

> 💡 **Think of It Like This**
> 
> Think about depositing cash at a bank branch. The deposit slip names the branch and your account. A small table counts the notes and you sign at the bottom. The cashier reads the slip before touching the cash.
> 
> A stamped counterfoil comes back with a transaction number. Some days you hear come back after lunch. Sometimes your account has moved to the Station Road branch. The passbook printer prints nothing when no entry came after your last line. Nobody writes your ATM PIN on the slip.
> 
> **The slip holds the request headers and your signature is Authorization. The note count is Content-Length and the cash is the body. The transaction number is a request id. Come back after lunch is Retry-After and the other branch is Location. Your last printed line is an ETag and a printer with nothing new is a 304. The PIN is the secret that stays out of headers and logs.**

---

## 2. How Headers Are Written

Here is a request from a farmer's rates app.

```plaintext
GET /rates/today HTTP/1.1
Host: api.example.in
Accept: application/json
Authorization: Bearer tok_farmer_17
User-Agent: chilli-rates-android/3.2
If-None-Match: "v7"
X-Request-Id: tnd_0042
```

- Names ignore capitals so `Accept` and `accept` are one header.
- Values usually keep their capitals. A token or an ETag must come back exactly as sent.
- One line can carry a list such as `Accept: application/json, text/csv`.
- Values should be plain ASCII. A ₹ sign or Kannada text belongs in the body.

The HTTP version changes how names look.

- **HTTP/1.1**: Names keep the sender's capitals like Content-Type. The whole block repeats as plain text on every request.
- **HTTP/2 and HTTP/3**: Names must be lowercase like content-type. Repeated headers are compressed down to a few bytes.

Node.js lowercases incoming names in `req.headers` and fetch Headers ignore capitals. A plain object does not so a lookup with capitals finds nothing.

> **Golden Rule**
> 
> Never read a header by its exact spelling. Use a lookup that ignores capitals or lowercase the name first.

---

## 3. The Four Groups of Headers

Sorting headers by their job makes them easier to remember.

| Group | What It Describes | Examples |
|---|---|---|
| Request | The client and what it wants | Host, Accept and Authorization |
| Response | The result and what to do next | Location, Retry-After and ETag |
| Representation | The body in the message | Content-Type and Content-Length |
| Custom | Anything your own API needs | X-Request-Id and X-Api-Key |

Cache-Control travels both ways. Cookies get their own lesson at the end of this module and Access-Control headers belong to CORS.

---

## 4. Request Headers You Send Every Day

Most calls need only a handful of these.

| Header | What It Tells the Server | Example |
|---|---|---|
| Host | Which site on this machine the call is for | api.example.in |
| Accept | Formats the client can read | application/json |
| Content-Type | What the request body is | application/json on a POST |
| Authorization | Who is calling | Bearer tok_farmer_17 |
| User-Agent | Which app and version is calling | chilli-rates-android/3.2 |
| If-None-Match | The version the client already holds | "v7" |

- **Accept** that the server cannot match gets 406 Not Acceptable.
- **User-Agent** holds whatever a client types so never trust it for security.

---

## 5. Response Headers You Send Back

Response headers tell the client what to do with the result.

| Header | Sent With | What It Tells the Client |
|---|---|---|
| Content-Type | Any reply with a body | The body format and its charset |
| Content-Length | Any reply with a body | Body size in bytes |
| Location | 201 and 3xx | Where the new or moved resource lives |
| Retry-After | 429 and 503 | Seconds to wait or a date to return |
| ETag | Data that can change | A version tag for this body |
| Cache-Control | Most GET replies | Who may keep a copy and for how long |

Here is a busy server asking a client to slow down.

```plaintext
HTTP/1.1 429 Too Many Requests
Content-Type: application/json; charset=utf-8
Content-Length: 29
Retry-After: 60
X-Request-Id: req_8812

{"error":"Too many requests"}
```

Retry-After takes seconds or an HTTP date. For Cache-Control two values are enough for now. `max-age=30` allows reuse for 30 seconds and `no-store` keeps the answer out of every cache. The Response Caching lesson covers the rest.

---

## 6. ETag and If-None-Match

These two headers let the server skip a body the client already has.

![The app gets 200 with the rates sheet and ETag v7 and saves both. Its next poll sends that tag back. Unchanged data gets 304 with no body while changed data gets 200 with ETag v8](../images/http-headers/etag.png)

*The server sends a body only when the tag the client holds is old.*

On the wire the second poll is tiny.

```plaintext
GET /rates/today HTTP/1.1
If-None-Match: "v7"

HTTP/1.1 304 Not Modified
ETag: "v7"
Cache-Control: max-age=30
```

The tag can be a version number or a hash of the body. A W/ prefix marks a weak tag that promises the same meaning but not the same bytes. A client can also send If-Match on a write and get 412 when the data changed first.

---

## 7. Custom Headers and Request Ids

Sometimes no standard header fits. A request id is the classic example.

Custom names used to start with X-. RFC 6648 retired that habit in 2012 but old names like X-Request-Id are fine to keep. First check whether a standard header already says what you need.

| To Say This | Do Not Invent | Use Instead |
|---|---|---|
| Who is calling | X-Auth-Token | Authorization |
| Wait before trying again | X-Retry-In | Retry-After |
| Where the new item lives | X-New-Url | Location |

A request id needs every layer to play along.

1. The first service reuses the incoming id or makes one if it is missing.
2. Every service passes it on and prints it in each log line.
3. The response returns it so the app can show it on an error screen.

The W3C traceparent header does this for tracing tools and Module 14 covers it.

---

## 8. Size Limits

Servers cap header size to protect memory and block abuse.

| Server | Default Limit | Answer When Crossed |
|---|---|---|
| Node.js | 16 KB for all headers together | 431 Request Header Fields Too Large |
| Nginx | 8 KB for any one header line | 400 Bad Request |
| Apache httpd | 8190 bytes per header and 100 headers | 400 Bad Request |

Load balancers and CDNs add their own limits and the smallest on the path wins. HTTP/1.1 also repeats the block uncompressed on every request. So keep permission lists out of headers and keep tokens short. Test with your largest real user.

---

## 9. Secrets in Headers and Logs

Headers get copied to places you rarely look. A secret in the wrong one leaks quietly.

![A secret in X-Api-Key lands in gateway logs and tracing tools. It follows redirects to other hosts and shows up in HAR files on support tickets](../images/http-headers/leak.png)

*One custom header and four places it can leak.*

Authorization is different because the whole HTTP world knows it is secret.

- Shared caches do not reuse a response to a request with Authorization unless told they may.
- The fetch standard drops Authorization on a redirect to another host but keeps custom headers.
- Many log tools mask Authorization and Cookie by themselves but not X-Farmer-Pin.

So send credentials in Authorization and never put passwords or OTPs or card numbers in custom headers. If a partner insists on X-Api-Key then mask it from day one. In your own logs print values only for an allow list of harmless headers.

> **Golden Rule**
> 
> A secret belongs in Authorization or an HTTPS body and never in a custom header or a log line.

---

## 10. A Real Story: The Chilli Rates That Lost Their Capital Letters

Byadgi in Haveri district of Karnataka runs one of the largest dried chilli markets in India. Its deep red chillies colour curries across the country.

A startup there built an app showing the tender rate for every lot. Farmers checked it each afternoon as results came out in batches. Founder Gangadhar Kumbar wanted it light on cheap phones. So developer Sahana Talawar made it poll every 30 seconds with If-None-Match and most polls came back as an empty 304. A busy server answered 429 with Retry-After set to 60 and the app waited.

In January the team moved behind a managed load balancer that spoke HTTP/2 to phones. HTTP/2 sends header names in lowercase. The app copied headers into a plain map and looked up ETag and Retry-After with capitals. Both lookups came back empty. The app stopped sending its tag and retried after one second.

For three weeks the only sign was farmers saying the app ate their data. Then on a February Monday more than two lakh bags reached the yard. At three o'clock about 58,000 phones opened the app together. Each pulled the full 180 KB sheet and the server began answering 429. Every phone retried a second later against a limit near 4,000 requests a second. The API stayed down for 50 minutes at the busiest hour of the season.

![Names arrived in lowercase over HTTP/2 so both lookups failed. Polls pulled the full sheet and retried each second until the API fell over](../images/http-headers/bug.png)

*Two lookups with capitals turned a calm afternoon into a flood.*

Sahana called the API with curl over HTTP/2 and saw `retry-after: 60` in small letters. One search found `headers["Retry-After"]` in the app.

> 💡 **Step by Step**
> 
> - The app swapped its plain map for a lookup that ignores capitals.
> - It sent its saved tag again so most polls went back to 304.
> - On a 429 it waited the given seconds plus up to 20 random seconds and gave up after five tries.
> - A new test fed the app headers in lowercase and in capitals.
> - Every response carried X-Request-Id and the error screen showed it for support calls.

![Before the fix polls pulled 180 KB and retried after one second with a peak near 58,000 calls a second. After it polls get 304 and wait 60 seconds with a peak near 2,000](../images/http-headers/before-after.png)

*Same app and same traffic with honest header lookups.*

Gangadhar now asks one thing about every client library. Does it read header names without caring about capitals?

---

## 11. Read and Send Headers in Node.js

This demo runs a small rates API and calls it with fetch. A second server stands in for another host to show what survives a redirect.

The code needs Node.js 20 or newer and uses no packages. Some older Node.js 18 builds still forward Authorization on a redirect so their output can differ in that block.

```js
import http from "node:http";

const SAFE_TO_LOG = ["accept", "user-agent", "x-request-id", "if-none-match"];
const market = { version: 7, busy: false, nextLot: 103 };
const lots = [
  { lot: "L101", variety: "Dabbi", rupeesPerQuintal: 41200 },
  { lot: "L102", variety: "Kaddi", rupeesPerQuintal: 29650 },
];
const unsafeLog = [];
const safeLog = [];
let nextId = 1;

const writeLogs = (req, id, status) => {
  const all = Object.entries(req.headers).filter(([k]) => k !== "host" && k !== "connection" && !k.startsWith("sec-") && !k.startsWith("accept-")).sort(([a], [b]) => a.localeCompare(b));
  unsafeLog.push(`${id} ${req.method} ${req.url} ${status} ${all.map(([k, v]) => `${k}=${v}`).join(" ")}`);
  const shown = all.filter(([k]) => SAFE_TO_LOG.includes(k)).map(([k, v]) => `${k}=${v}`);
  const hidden = all.filter(([k]) => !SAFE_TO_LOG.includes(k)).map(([k]) => k);
  safeLog.push(`${id} ${req.method} ${req.url} ${status} ${shown.join(" ")} hidden=${hidden.join(",")}`);
};

const reply = (req, res, status, headers, body) => {
  const id = req.headers["x-request-id"] ?? `req_${String(nextId++).padStart(3, "0")}`;
  const text = body === undefined ? "" : JSON.stringify(body);
  const out = { "X-Request-Id": id, ...headers };
  if (text) Object.assign(out, { "Content-Type": "application/json; charset=utf-8", "Content-Length": Buffer.byteLength(text) });
  res.writeHead(status, out);
  res.end(text);
  writeLogs(req, id, status);
};

const api = http.createServer({ maxHeaderSize: 8192 }, (req, res) => {
  if (req.url === "/echo") {
    const raw = req.rawHeaders.filter((_, i) => i % 2 === 0);
    return reply(req, res, 200, {}, {
      lower: req.headers["x-request-id"] ?? "undefined",
      capital: req.headers["X-Request-Id"] ?? "undefined",
      rawName: raw.find((n) => n.toLowerCase() === "x-request-id"),
    });
  }
  if (req.url === "/old/rates") return reply(req, res, 302, { Location: `http://127.0.0.1:${mirror.address().port}/rates/today` });
  if (!req.headers.authorization?.startsWith("Bearer ")) return reply(req, res, 401, { "WWW-Authenticate": 'Bearer realm="rates"' }, { error: "Login needed" });
  if (market.busy) return reply(req, res, 429, { "Retry-After": "60" }, { error: "Too many requests" });
  if (req.url === "/lots" && req.method === "POST") return reply(req, res, 201, { Location: `/lots/L${market.nextLot++}` }, { lot: `L${market.nextLot - 1}` });
  if (req.url === "/rates/today") {
    const accept = req.headers.accept ?? "*/*";
    if (!accept.includes("application/json") && !accept.includes("*/*")) return reply(req, res, 406, {}, { error: "Only application/json is available" });
    const tag = `"v${market.version}"`;
    const cache = { ETag: tag, "Cache-Control": "max-age=30" };
    if (req.headers["if-none-match"] === tag) return reply(req, res, 304, cache);
    return reply(req, res, 200, cache, { version: market.version, lots });
  }
  return reply(req, res, 404, {}, { error: "Not found" });
});

const mirror = http.createServer((req, res) => {
  res.writeHead(200, { "Content-Type": "application/json" });
  res.end(JSON.stringify({ authorization: Boolean(req.headers.authorization), apiKey: Boolean(req.headers["x-api-key"]) }));
});

await new Promise((r) => api.listen(0, "127.0.0.1", r));
await new Promise((r) => mirror.listen(0, "127.0.0.1", r));
const base = `http://127.0.0.1:${api.address().port}`;
const app = { Authorization: "Bearer tok_farmer_17", "User-Agent": "chilli-rates-android/3.2" };
const call = (path, headers = {}, method = "GET") => fetch(base + path, { method, headers, redirect: "manual" });
const show = (res, names) => names.map((n) => `${n}: ${res.headers.get(n)}`).join("  ");
const row = (left, right) => console.log(`  ${left.padEnd(28)}${right}`);

console.log("Header names ignore case");
const echo = await (await call("/echo", { "X-Request-Id": "tnd_0042" })).json();
row("sent", "X-Request-Id: tnd_0042");
row('headers["x-request-id"]', echo.lower);
row('headers["X-Request-Id"]', echo.capital);
row("rawHeaders keeps", echo.rawName);

console.log("\nRequest headers shape the answer");
let res = await call("/rates/today", { "User-Agent": "chilli-rates-android/3.2" });
row("no Authorization", `${res.status} ${show(res, ["WWW-Authenticate"])}`);
res = await call("/rates/today", { ...app, Accept: "application/xml" });
row("Accept: application/xml", `${res.status} ${(await res.json()).error}`);
res = await call("/rates/today", { ...app, Accept: "application/json" });
const firstBody = await res.text();
row("Accept: application/json", `${res.status} ${show(res, ["Content-Type", "Content-Length"])}`);
row("", show(res, ["ETag", "Cache-Control", "X-Request-Id"]));

console.log("\nETag and If-None-Match");
res = await call("/rates/today", { ...app, "If-None-Match": '"v7"' });
row('If-None-Match: "v7"', `${res.status} body ${(await res.text()).length} bytes instead of ${Buffer.byteLength(firstBody)}`);
market.version = 8;
lots[1].rupeesPerQuintal = 30100;
res = await call("/rates/today", { ...app, "If-None-Match": '"v7"' });
row("after a new tender result", `${res.status} ${show(res, ["ETag"])} body ${(await res.text()).length} bytes`);

console.log("\nLocation after a create");
res = await call("/lots", { ...app, "Content-Type": "application/json" }, "POST");
row("POST /lots", `${res.status} ${show(res, ["Location"])}`);

console.log("\nRetry-After when the server is busy");
market.busy = true;
res = await call("/rates/today", app);
const plain = Object.fromEntries(res.headers);
row("GET /rates/today", `${res.status} ${show(res, ["Retry-After"])}`);
row('plain["Retry-After"]', String(plain["Retry-After"]));
row('plain["retry-after"]', plain["retry-after"]);
row('headers.get("RETRY-AFTER")', res.headers.get("RETRY-AFTER"));
market.busy = false;

console.log("\nHeader size limit of 8 KB");
for (const kb of [2, 12]) {
  res = await call("/rates/today", { ...app, "X-Allowed-Lots": "L".repeat(kb * 1024) });
  row(`${kb} KB custom header`, `${res.status} ${res.statusText}`);
}

console.log("\nRedirect to another host");
res = await fetch(`${base}/old/rates`, { headers: { ...app, "X-Api-Key": "byd_live_9f3k2" } });
const seen = await res.json();
row("sent", "Authorization and X-Api-Key");
row("Authorization arrived", seen.authorization ? "yes" : "no");
row("X-Api-Key arrived", seen.apiKey ? "yes" : "no");

console.log("\nOne request in two kinds of log");
await call("/rates/today", { ...app, Accept: "application/json", "X-Api-Key": "byd_live_9f3k2", "X-Request-Id": "tnd_0077" });
console.log(`  unsafe  ${unsafeLog.at(-1)}`);
console.log(`  safe    ${safeLog.at(-1)}`);

api.close();
mirror.close();
```

Save the file as headers.mjs and run `node headers.mjs` in a terminal.

```plaintext
Header names ignore case
  sent                        X-Request-Id: tnd_0042
  headers["x-request-id"]     tnd_0042
  headers["X-Request-Id"]     undefined
  rawHeaders keeps            X-Request-Id

Request headers shape the answer
  no Authorization            401 WWW-Authenticate: Bearer realm="rates"
  Accept: application/xml     406 Only application/json is available
  Accept: application/json    200 Content-Type: application/json; charset=utf-8  Content-Length: 138
                              ETag: "v7"  Cache-Control: max-age=30  X-Request-Id: req_003

ETag and If-None-Match
  If-None-Match: "v7"         304 body 0 bytes instead of 138
  after a new tender result   200 ETag: "v8" body 138 bytes

Location after a create
  POST /lots                  201 Location: /lots/L103

Retry-After when the server is busy
  GET /rates/today            429 Retry-After: 60
  plain["Retry-After"]        undefined
  plain["retry-after"]        60
  headers.get("RETRY-AFTER")  60

Header size limit of 8 KB
  2 KB custom header          200 OK
  12 KB custom header         431 Request Header Fields Too Large

Redirect to another host
  sent                        Authorization and X-Api-Key
  Authorization arrived       no
  X-Api-Key arrived           yes

One request in two kinds of log
  unsafe  tnd_0077 GET /rates/today 200 accept=application/json authorization=Bearer tok_farmer_17 user-agent=chilli-rates-android/3.2 x-api-key=byd_live_9f3k2 x-request-id=tnd_0077
  safe    tnd_0077 GET /rates/today 200 accept=application/json user-agent=chilli-rates-android/3.2 x-request-id=tnd_0077 hidden=authorization,x-api-key
```

Here is what each part of the code does.

1. **reply.** Reuses the caller's request id or makes one and adds Content-Type and a byte based Content-Length.
2. **The api server.** Checks Authorization and then the busy flag and Accept. It answers 304 for a matching tag and caps headers at 8 KB.
3. **The echo route.** Reads one header through `req.headers` with two spellings and through `req.rawHeaders`.
4. **The mirror server.** Runs on another port so it counts as another origin.
5. **writeLogs.** Logs each request twice and the safe line hides values not on SAFE_TO_LOG.

Look at the Retry-After block. The plain object has only lowercase keys so the lookup with capitals prints undefined just like in Byadgi. In the redirect block fetch dropped Authorization but carried X-Api-Key to the other host. Only the safe log line could go into a support ticket.

Try these changes yourself.

1. Send the If-None-Match tag without its quotes and see why the server answers 200.
2. Raise maxHeaderSize to 16384 and find the smallest header that still fails.
3. Make the client wait the Retry-After seconds plus some randomness before calling again.

---

## 12. Common Mistakes

These mistakes turn up in clients and servers alike.

- Looking up header names with exact capitals in a plain object or map.
- Putting passwords or OTPs or card numbers in custom headers.
- Logging every header value as it arrives.
- Inventing X-Auth-Token when Authorization already exists.
- Stuffing permission lists or huge tokens into headers until servers reply 431.
- Leaving out Location on a 201 or Retry-After on a 429.

---

## 13. Interview Questions

Header questions show whether you have debugged real traffic.

| Question | Short Answer |
|---|---|
| Are header names case sensitive? | No. HTTP/2 and HTTP/3 even require lowercase names. |
| Accept or Content-Type? | Accept says what the client can read in the reply. Content-Type says what the body being sent is. |
| How do ETag and If-None-Match work together? | The client sends back the tag it holds and gets 304 with no body when nothing changed. |
| When do you send Location and Retry-After? | Location with 201 and redirects. Retry-After with 429 and 503. |
| What happens when request headers are too large? | The server answers 431 or 400. Node.js allows 16 KB in total and Nginx 8 KB per line. |
| Why send credentials in Authorization? | Caches and redirects and log tools treat it as secret. A custom header gets copied everywhere. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- A header is a name and a value on one line and names ignore capitals.
- Headers fall into request and response and representation and custom groups.
- Accept and Authorization shape the request. Location and Retry-After guide the client.
- A matching If-None-Match turns a full download into an empty 304.
- Servers cap headers near 8 to 16 KB.
- Credentials go in Authorization and never in custom headers or logs.

The next lesson **Request and Response Body** moves past the blank line to the data these headers describe.
