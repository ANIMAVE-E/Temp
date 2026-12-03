# Standard Response Structure

*API Design › Request & Response Design*

Source: https://algorithmxlr8.io/api-design/standard-response-structure

Open the network tab of an app that has grown for a few years and you often find several shapes. One endpoint returns a bare array. Another wraps its list in `result` and a third adds `success: true` above the data. Every shape means another parser in every client. A **standard response structure** is one agreed layout that every endpoint follows so client teams learn it once.

![Reads and empty filters answer 200 with data. A new order gets 201 and a long job gets 202 with a URL to poll. Failures get 4xx or 5xx with an error object](../images/standard-response-structure/overview.png)

*One status and body pairing per situation.*

This lesson covers why one structure matters and the two schools for shaping replies. You will see why success flags inside a 200 cause harm and how to shape lists and empty results and created and accepted replies. A story from Abohar shows four shapes breaking a new iPhone app. Then you will run shared helpers with a contract check.

---

## 1. Understanding the Words

These terms come up whenever a team agrees on how replies look.

- **Response structure:** The agreed layout of every body plus the status and headers that go with it.
- **Plain resource body:** A body that is the resource itself while extra facts travel in headers.
- **Envelope:** A wrapper object such as `{ data, meta, links }` around the resource.
- **Metadata:** Facts about the reply such as a request id or a total count.
- **Status URL:** An address the client polls to follow a long job.
- **Contract test:** A test that checks real replies against the documented shape.

> 💡 **Think of It Like This**
> 
> Think about the salary slip a factory office prints for every worker at month end. The top block shows the employee code and the month. Two tables list earnings and deductions and the last line says where to raise a question.
> 
> A worker with no overtime still gets the overtime row showing zero. The slip never goes missing because a table was empty. Nobody prints Salary paid successfully on it because the bank credit already says that.
> 
> **One layout for every slip is your standard structure. The top block is meta and the tables are data while the help line is links. A zero overtime row is an empty list sent with 200. A line saying paid successfully would be a success flag that repeats the HTTP status.**

---

## 2. Why One Structure Matters to Client Teams

Web and mobile apps and partner scripts all parse your replies with code someone else writes.

- **One parser.** A known shape needs one helper while four shapes need four in every client.
- **Generic screens.** One list component with paging fits every list only if all lists look alike.
- **One failure path.** Retries and error toasts live in one place when the status always tells the truth.

```js
export async function api(path, options = {}) {
  const res = await fetch(BASE_URL + path, options);
  const body = res.status === 204 ? null : await res.json();
  if (!res.ok) throw new ApiError(res.status, body?.error, res.headers.get("X-Request-Id"));
  return body;
}
```

This helper stays short because it trusts the structure. The status decides success and the body always has the same slots.

> **Golden Rule**
> 
> Pick one structure and use it on every endpoint. An ordinary design followed everywhere beats a clever one that changes from route to route.

---

## 3. Two Schools: Plain Bodies or an Envelope

Teams that agree on consistency still split on where the extra facts go. Here is one page of lots both ways.

```plaintext
HTTP/1.1 200 OK
Content-Type: application/json
X-Request-Id: req_7Q2M
X-Total-Count: 37
Link: </v2/lots?grade=A&page=2>; rel="next"

[{"id":"LT_4471","grade":"A","crates":120},{"id":"LT_4475","grade":"A","crates":80}]
```

The plain body is the list itself while headers carry the count and the next page. The envelope moves those facts into the body.

```plaintext
HTTP/1.1 200 OK
Content-Type: application/json
X-Request-Id: req_7Q2M

{
  "data": [{"id":"LT_4471","grade":"A","crates":120},{"id":"LT_4475","grade":"A","crates":80}],
  "meta": {"requestId":"req_7Q2M","page":1,"pageSize":2,"total":37,"hasMore":true},
  "links": {"self":"/v2/lots?grade=A&page=1","next":"/v2/lots?grade=A&page=2"}
}
```

![The status and headers say how the call went. The body holds data and meta and links with the lots and counts and page URLs](../images/standard-response-structure/envelope.png)

*Outcome in the status line and content in three fixed keys.*

| Concern | Plain Body | Envelope |
|---|---|---|
| Room to grow | A bare array cannot gain a field | meta and links grow freely |
| Paging facts | Link and X-Total-Count headers | Inside meta and links |
| Browser clients | Custom headers need Access-Control-Expose-Headers | Everything is in the parsed body |
| Seen in | GitHub REST API | JSON:API and Twitter API v2 |

Stripe mixes the two. A single object comes back plain while a list comes back as `{ object: "list", data, has_more, url }`.

- **Plain Bodies**: Use HTTP as designed. Suits public APIs whose callers read headers easily.
- **Envelope**: Keeps paging and request ids in one parsed object. Suits apps that read many lists.

Neither school is wrong but mixing them is. If unsure use the envelope at least for lists because a bare array can never gain a total without breaking clients. This lesson uses `{ data, meta, links }` from here on.

---

## 4. The Anti Pattern: success and code Inside a 200

Many APIs wrap every reply like this and send it with status 200 even when something failed.

```json
{
  "success": false,
  "code": 500,
  "message": "Could not save the order",
  "data": null
}
```

![A failed order save still goes out as 200. The load balancer logs a success and the alert stays silent while fetch and caches trust it](../images/standard-response-structure/antipattern.png)

*Every layer that reads the status believes the call worked.*

- **Two sources of truth.** The body says 500 while the status says 200.
- **Blind monitoring.** Load balancers and alerts count status codes and see no failures.
- **Cached failures.** A CDN may store a failed GET as a good answer.
- **Double checks.** Clients must test `res.ok` and `body.success` and many test only one.

The habit dates from JSONP and old Flash clients that could not read status codes. Every client today can. A domain field such as `status: "placed"` on an order is different because it describes the order and belongs in data.

---

## 5. Single Items and Lists

Two shapes cover most reads. A single item puts one object in data and a list puts an array there.

```plaintext
GET /v2/lots/LT_4471

HTTP/1.1 200 OK
X-Request-Id: req_0002

{"data":{"id":"LT_4471","orchardId":"orc_88","grade":"A","crates":120,
 "pricePerCrate":{"amount":72000,"currency":"INR"}},"meta":{"requestId":"req_0002"}}
```

A list adds counts to meta and URLs to links.

| Key | Meaning |
|---|---|
| data | Always an array for a list even with one item |
| meta.total | How many items match across all pages |
| meta.hasMore | Whether another page exists |
| links.next | The next page or null on the last one |

Offset and cursor and keyset paging arrive in Module 6 and the same three slots hold whichever style you pick.

---

## 6. Empty Results Are Not Errors

A filter that matches nothing is a correct answer. The question was valid and the honest reply is an empty list.

![A missing orchard gets 404. An orchard with matching lots gets 200 with lots and no match gets 200 with empty data](../images/standard-response-structure/empty.png)

*Only a missing parent earns a 404.*

```json
{
  "data": [],
  "meta": { "requestId": "req_0004", "page": 1, "pageSize": 20, "total": 0, "hasMore": false },
  "links": { "self": "/v2/lots?grade=D&page=1", "next": null }
}
```

- A filter or search with no hits answers 200 with an empty array.
- A missing parent or an unknown single id answers 404.
- An empty list never gets 204 because that reply has no body and the client loses meta.

Many client helpers treat any 404 as a broken route. Sending it for empty filters turns a sold out grade into an error popup.

---

## 7. Created and Accepted Replies

Writes need their own success codes. Two of them tell the client where to look next.

```plaintext
POST /v2/orders
{"lotId":"LT_4471","crates":40}

HTTP/1.1 201 Created
Location: /v2/orders/ORD_9012
X-Request-Id: req_0006

{"data":{"id":"ORD_9012","lotId":"LT_4471","crates":40,"status":"placed",
 "createdAt":"2026-01-07T04:30:00Z"},"meta":{"requestId":"req_0006"}}
```

Use 201 when the resource exists by the time you reply. Location gives its URL and the body saves the client a second call for the id and timestamps.

A monthly statement PDF may take a minute to build. That is too long to hold a request open.

![A statement request gets 202 with a job URL. The first poll shows running and a later poll shows done with a link to the PDF](../images/standard-response-structure/accepted.png)

*Accept now and let the client check back.*

The 202 body carries the job in data and its status URL in Location and links. Each job moves through queued and running and done or failed.

| Request | Success Status | Body |
|---|---|---|
| GET one item or a list | 200 | data plus meta |
| POST that creates now | 201 with Location | The new resource |
| POST that starts a long job | 202 with a status URL | The job and its status |
| PUT or PATCH | 200 | The updated resource |
| DELETE | 204 | No body |

---

## 8. Where Metadata Belongs

Meta holds facts about the reply. Keep it small and documented.

| Fact | Where It Goes | Why |
|---|---|---|
| Request id | X-Request-Id header and meta.requestId | Support can quote it from a screen |
| createdAt and updatedAt | Inside data in UTC | They describe the resource |
| Time of the reply | The Date header | A second clock in the body adds little |
| Freshness of computed data | meta.asOf | Shows how old a cached rate board is |

Per request values make every body unique. An ETag hashed from the whole body then changes on every call. Hash data alone or keep the request id in the header on cacheable reads.

---

## 9. Document and Enforce the Structure

A structure that lives only in a wiki fades within months. Put it in code and in the spec and in tests.

```js
const meta = (req, extra = {}) => ({ requestId: req.id, ...extra });

export const sendOne = (req, res, data) => res.status(200).json({ data, meta: meta(req) });
export const sendList = (req, res, items, page) =>
  res.status(200).json({ data: items, meta: meta(req, page.meta), links: page.links });
export const sendCreated = (req, res, data, url) =>
  res.status(201).location(url).json({ data, meta: meta(req) });
export const sendAccepted = (req, res, job) =>
  res.status(202).location(`/v2/jobs/${job.id}`).set("Retry-After", "5").json({ data: job, meta: meta(req) });
```

Routes call these helpers and never build a body by hand. An ESLint rule such as `no-restricted-properties` can block raw `res.json` calls in route files.

```plaintext
components:
  schemas:
    Meta:
      type: object
      required: [requestId]
      properties:
        requestId: { type: string, example: req_0002 }
    LotList:
      type: object
      required: [data, meta, links]
      properties:
        data:
          type: array
          items: { $ref: "#/components/schemas/Lot" }
        meta:
          allOf:
            - $ref: "#/components/schemas/Meta"
            - type: object
              required: [total, hasMore]
              properties:
                total: { type: integer }
                hasMore: { type: boolean }
        links: { $ref: "#/components/schemas/Links" }
```

- **OpenAPI components** define Meta and Links once for every endpoint.
- **Spectral** can lint the spec for responses that skip the envelope.
- **Contract tests** check real replies with Ajv or Schemathesis or Dredd.

---

## 10. A Real Story: Four Shapes and One New App

Abohar in Punjab near the Rajasthan border is the centre of kinnow farming in India. Each winter its packing houses grade the fruit and load trucks for Delhi and Kolkata.

A startup there sold graded lots from about 900 orchards to 340 fruit traders through an Android app. Founder Inderjit Aulakh grew kinnow on 40 acres of family land. Developer Ishpreet Nagpal ran an API that two freelancers had started.

It had 52 endpoints in four shapes. Twenty one used success and code and data while the rest sent bare objects or arrays or used result. Empty filters answered 404 and older routes sent failures as 200 with `success: false`.

In December an agency built an iPhone app for traders. Its one network helper expected `{ success, code, data }` and broke on the other 31 endpoints.

In the first busy week of January every sold out grade showed Server error and support took 100 calls a day. Order history arrived as a bare array so the app showed No orders yet. Twenty seven traders ordered again and ₹14 lakh of duplicates had to be cancelled by hand.

Then the payment gateway went down for 50 minutes on a Saturday evening. Checkout replied 200 with code 502 inside so the 5xx alert never fired. Inderjit heard about it from a trader after 64 payments had failed.

![Before empty filters gave 404 and outages hid behind 200. After empty filters gave 200 and the next outage paged in two minutes while calls fell to 3 a day](../images/standard-response-structure/story.png)

*The pain came from shapes and not from business logic.*

Ishpreet spent two weeks giving every endpoint one structure.

> 💡 **Step by Step**
> 
> - She wrote a one page guide. The status carries the outcome and bodies hold data and meta with links on lists.
> - Four helpers built every reply and a lint rule blocked raw `res.json` in route files.
> - Empty filters answered 200 with an empty list and 404 stayed for missing orchards and lots.
> - Hidden failures became real 4xx and 5xx codes and she tested the alert by stopping the gateway in staging.
> - The envelope went into OpenAPI components and a contract test checked all 52 endpoints on every build.
> - The old shapes stayed under /v1 for ten weeks while /v2 served the new structure.

Calls about the lots screen fell to about 3 a day and the agency kept one helper for all 52 endpoints. When the gateway failed again in February the alert paged Ishpreet within two minutes.

---

## 11. Build Shared Response Helpers in Node.js

This demo runs a lots API with messy v1 routes and v2 routes built on helpers. One app helper reads both and a contract check scores every route. Ids come from counters and the clock is fixed.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const CLOCK = "2026-01-07T04:30:00Z";
const counters = { req: 0, order: 9011, job: 30 };
const nextId = (name, prefix) => `${prefix}_${String(++counters[name]).padStart(4, "0")}`;
let gatewayUp = false;

const orchards = new Set(["orc_88", "orc_91"]);
const lots = [
  { id: "LT_4471", orchardId: "orc_88", grade: "A", crates: 120, pricePerCrate: { amount: 72000, currency: "INR" } },
  { id: "LT_4472", orchardId: "orc_88", grade: "B", crates: 200, pricePerCrate: { amount: 54000, currency: "INR" } },
  { id: "LT_4475", orchardId: "orc_91", grade: "A", crates: 80, pricePerCrate: { amount: 74000, currency: "INR" } },
  { id: "LT_4478", orchardId: "orc_91", grade: "A", crates: 150, pricePerCrate: { amount: 70000, currency: "INR" } },
  { id: "LT_4480", orchardId: "orc_91", grade: "C", crates: 60, pricePerCrate: { amount: 38000, currency: "INR" } },
];
const orders = [
  { id: "ORD_9009", lotId: "LT_4472", crates: 50, status: "dispatched" },
  { id: "ORD_9010", lotId: "LT_4475", crates: 30, status: "placed" },
  { id: "ORD_9011", lotId: "LT_4478", crates: 40, status: "placed" },
];
const jobs = new Map();

const v1 = (method, path, query) => {
  if (method === "GET" && path === "/v1/lots") {
    const found = lots.filter((l) => l.grade === query.get("grade"));
    if (!found.length) return [404, { success: false, code: 404, message: "No lots found" }];
    return [200, { success: true, code: 200, data: found }];
  }
  if (method === "GET" && path === "/v1/orders") return [200, orders];
  const lot = path.match(/^\/v1\/lots\/(LT_\d+)$/);
  if (method === "GET" && lot) return [200, { lot: lots.find((l) => l.id === lot[1]) }];
  if (method === "POST" && path === "/v1/payments") {
    if (!gatewayUp) return [200, { success: false, code: 502, message: "Payment gateway timeout" }];
    return [200, { success: true, code: 200, data: { paid: true } }];
  }
  return [404, { message: "Not found" }];
};

const meta = (ctx, extra = {}) => ({ requestId: ctx.requestId, ...extra });
const one = (ctx, data, links) => [200, { data, meta: meta(ctx), ...(links ? { links } : {}) }];
const pageLink = (path, query, page) => {
  const q = new URLSearchParams(query);
  q.set("page", String(page));
  return `${path}?${q}`;
};
const list = (ctx, items, path, query) => {
  const pageSize = Number(query.get("pageSize") ?? 20);
  const page = Number(query.get("page") ?? 1);
  const hasMore = page * pageSize < items.length;
  return [200, {
    data: items.slice((page - 1) * pageSize, page * pageSize),
    meta: meta(ctx, { page, pageSize, total: items.length, hasMore }),
    links: { self: pageLink(path, query, page), next: hasMore ? pageLink(path, query, page + 1) : null },
  }];
};
const created = (ctx, data, location) => [201, { data, meta: meta(ctx) }, { Location: location }];
const accepted = (ctx, job) => {
  const status = `/v2/jobs/${job.id}`;
  return [202, { data: job, meta: meta(ctx), links: { status } }, { Location: status, "Retry-After": "5" }];
};
const fail = (ctx, status, code, message) => [status, { error: { code, message }, meta: meta(ctx) }];

const v2 = (method, path, query, body, ctx) => {
  const byGrade = (items) => (query.get("grade") ? items.filter((l) => l.grade === query.get("grade")) : items);
  if (method === "GET" && path === "/v2/lots") return list(ctx, byGrade(lots), path, query);
  if (method === "GET" && path === "/v2/orders") return list(ctx, orders, path, query);
  const orchard = path.match(/^\/v2\/orchards\/(orc_\d+)\/lots$/);
  if (method === "GET" && orchard) {
    if (!orchards.has(orchard[1])) return fail(ctx, 404, "orchard_not_found", `Orchard ${orchard[1]} does not exist`);
    return list(ctx, byGrade(lots.filter((l) => l.orchardId === orchard[1])), path, query);
  }
  const lot = path.match(/^\/v2\/lots\/(LT_\d+)$/);
  if (method === "GET" && lot) {
    const found = lots.find((l) => l.id === lot[1]);
    return found ? one(ctx, found) : fail(ctx, 404, "lot_not_found", `Lot ${lot[1]} does not exist`);
  }
  if (method === "POST" && path === "/v2/orders") {
    const order = { id: nextId("order", "ORD"), lotId: body.lotId, crates: body.crates, status: "placed", createdAt: CLOCK };
    orders.push(order);
    return created(ctx, order, `/v2/orders/${order.id}`);
  }
  if (method === "POST" && path === "/v2/statements") {
    const job = { id: `job_${++counters.job}`, kind: "statement", month: body.month, status: "queued" };
    jobs.set(job.id, job);
    return accepted(ctx, job);
  }
  const job = path.match(/^\/v2\/jobs\/(job_\d+)$/);
  if (method === "GET" && job && jobs.has(job[1])) {
    const j = jobs.get(job[1]);
    j.status = j.status === "queued" ? "running" : "done";
    return one(ctx, { ...j }, j.status === "done" ? { result: `/v2/statements/st_${j.id.slice(4)}.pdf` } : undefined);
  }
  if (method === "POST" && path === "/v2/payments") {
    if (!gatewayUp) return fail(ctx, 502, "gateway_unavailable", "The payment gateway did not answer");
    return created(ctx, { id: "pay_1", status: "captured" }, "/v2/payments/pay_1");
  }
  return fail(ctx, 404, "route_not_found", "No such route");
};

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, "http://localhost");
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const isV2 = url.pathname.startsWith("/v2/");
  const ctx = { requestId: isV2 ? nextId("req", "req") : null };
  const [status, payload, headers = {}] = isV2
    ? v2(req.method, url.pathname, url.searchParams, raw ? JSON.parse(raw) : {}, ctx)
    : v1(req.method, url.pathname, url.searchParams);
  res.writeHead(status, { "Content-Type": "application/json", ...(ctx.requestId ? { "X-Request-Id": ctx.requestId } : {}), ...headers });
  res.end(JSON.stringify(payload));
});

let base = "";
const call = async (method, path, body) => {
  const res = await fetch(base + path, { method, headers: body ? { "Content-Type": "application/json" } : {}, body: body ? JSON.stringify(body) : undefined });
  return {
    label: `${method} ${path}`,
    status: res.status,
    ok: res.ok,
    requestId: res.headers.get("x-request-id"),
    location: res.headers.get("location"),
    retryAfter: res.headers.get("retry-after"),
    body: await res.json(),
  };
};

const shapeOf = (b) => (Array.isArray(b) ? `a bare array of ${b.length}` : `{ ${Object.keys(b).join(", ")} }`);
const appHelper = (r) => {
  if (!r.ok) return `shows "${r.body.error?.message ?? "Server error. Try again"}"`;
  if (!("data" in r.body)) return `finds no data key (body is ${shapeOf(r.body)}) and shows an empty screen`;
  const { data } = r.body;
  if (Array.isArray(data)) return data.length ? `shows ${data.length} rows` : "shows the empty state";
  return `shows ${data.id}`;
};
const line = (r, note) => console.log(`${r.label.padEnd(32)} ${r.status}  ${note}`);

const contract = (r) => {
  const b = r.body;
  if (Array.isArray(b)) return ["top level array", "no request id"];
  const problems = [];
  if ("success" in b || "code" in b) problems.push("success and code repeat the status");
  if (b.success === false && r.status < 400) problems.push("failure sent as 2xx");
  if (r.status < 400 && !("data" in b)) problems.push("no data key");
  if (r.status >= 400 && !b.error) problems.push("no error object");
  if (!r.requestId || b.meta?.requestId !== r.requestId) problems.push("no request id");
  if (Array.isArray(b.data) && typeof b.meta?.total !== "number") problems.push("list without total");
  return problems;
};

server.listen(0, async () => {
  base = `http://localhost:${server.address().port}`;

  console.log("== 1. One app helper against the v1 shapes ==");
  for (const path of ["/v1/lots?grade=A", "/v1/lots/LT_4471", "/v1/orders", "/v1/lots?grade=D"]) {
    const r = await call("GET", path);
    line(r, appHelper(r));
  }

  console.log("\n== 2. The same helper against v2 ==");
  for (const path of ["/v2/lots?grade=A&pageSize=2", "/v2/lots/LT_4471", "/v2/orders", "/v2/lots?grade=D", "/v2/orchards/orc_99/lots"]) {
    const r = await call("GET", path);
    line(r, appHelper(r));
    if (path !== "/v2/orders") console.log(`   ${JSON.stringify(r.body)}`);
  }

  console.log("\n== 3. Created and accepted ==");
  const order = await call("POST", "/v2/orders", { lotId: "LT_4471", crates: 40 });
  line(order, `Location ${order.location}`);
  console.log(`   ${JSON.stringify(order.body)}`);
  const job = await call("POST", "/v2/statements", { month: "2025-12" });
  line(job, `Location ${job.location}  Retry-After ${job.retryAfter}`);
  console.log(`   ${JSON.stringify(job.body)}`);
  for (let poll = 1; poll <= 2; poll++) {
    const r = await call("GET", job.location);
    line(r, `poll ${poll}  status ${r.body.data.status}${r.body.links ? `  result ${r.body.links.result}` : ""}`);
  }

  console.log("\n== 4. The payment gateway is down for ten calls ==");
  for (const version of ["v1", "v2"]) {
    const classes = {};
    for (let i = 0; i < 10; i++) {
      const r = await call("POST", `/${version}/payments`, { orderId: "ORD_9012", amount: 2880000 });
      const key = `${String(r.status)[0]}xx`;
      classes[key] = (classes[key] ?? 0) + 1;
    }
    const rate = ((classes["5xx"] ?? 0) / 10) * 100;
    const counts = Object.entries(classes).map(([k, n]) => `${k} ${n}`).join("  ");
    console.log(`${version}  status classes ${counts}  5xx rate ${rate}%  alert ${rate >= 5 ? "fires" : "stays silent"}`);
  }

  console.log("\n== 5. Contract check on every route ==");
  const routes = [
    ["GET", "/v1/lots?grade=A"], ["GET", "/v1/lots/LT_4471"], ["GET", "/v1/orders"], ["GET", "/v1/lots?grade=D"], ["POST", "/v1/payments"],
    ["GET", "/v2/lots?grade=A"], ["GET", "/v2/lots/LT_4471"], ["GET", "/v2/orders"], ["GET", "/v2/lots?grade=D"],
    ["GET", "/v2/orchards/orc_99/lots"], ["POST", "/v2/payments"], ["GET", "/v2/jobs/job_31"],
  ];
  const passed = { v1: 0, v2: 0 };
  const total = { v1: 0, v2: 0 };
  for (const [method, path] of routes) {
    const r = await call(method, path, method === "POST" ? { orderId: "ORD_9012", amount: 2880000 } : undefined);
    const problems = contract(r);
    const version = path.slice(1, 3);
    total[version]++;
    if (!problems.length) passed[version]++;
    console.log(`${r.label.padEnd(32)} ${problems.length ? `FAIL  ${problems.join(" / ")}` : "pass"}`);
  }
  console.log(`v1 passed ${passed.v1} of ${total.v1}   v2 passed ${passed.v2} of ${total.v2}`);

  server.close();
  server.closeAllConnections();
});
```

Save the file as response_structure.mjs and run `node response_structure.mjs` in a terminal.

```plaintext
== 1. One app helper against the v1 shapes ==
GET /v1/lots?grade=A             200  shows 3 rows
GET /v1/lots/LT_4471             200  finds no data key (body is { lot }) and shows an empty screen
GET /v1/orders                   200  finds no data key (body is a bare array of 3) and shows an empty screen
GET /v1/lots?grade=D             404  shows "Server error. Try again"

== 2. The same helper against v2 ==
GET /v2/lots?grade=A&pageSize=2  200  shows 2 rows
   {"data":[{"id":"LT_4471","orchardId":"orc_88","grade":"A","crates":120,"pricePerCrate":{"amount":72000,"currency":"INR"}},{"id":"LT_4475","orchardId":"orc_91","grade":"A","crates":80,"pricePerCrate":{"amount":74000,"currency":"INR"}}],"meta":{"requestId":"req_0001","page":1,"pageSize":2,"total":3,"hasMore":true},"links":{"self":"/v2/lots?grade=A&pageSize=2&page=1","next":"/v2/lots?grade=A&pageSize=2&page=2"}}
GET /v2/lots/LT_4471             200  shows LT_4471
   {"data":{"id":"LT_4471","orchardId":"orc_88","grade":"A","crates":120,"pricePerCrate":{"amount":72000,"currency":"INR"}},"meta":{"requestId":"req_0002"}}
GET /v2/orders                   200  shows 3 rows
GET /v2/lots?grade=D             200  shows the empty state
   {"data":[],"meta":{"requestId":"req_0004","page":1,"pageSize":20,"total":0,"hasMore":false},"links":{"self":"/v2/lots?grade=D&page=1","next":null}}
GET /v2/orchards/orc_99/lots     404  shows "Orchard orc_99 does not exist"
   {"error":{"code":"orchard_not_found","message":"Orchard orc_99 does not exist"},"meta":{"requestId":"req_0005"}}

== 3. Created and accepted ==
POST /v2/orders                  201  Location /v2/orders/ORD_9012
   {"data":{"id":"ORD_9012","lotId":"LT_4471","crates":40,"status":"placed","createdAt":"2026-01-07T04:30:00Z"},"meta":{"requestId":"req_0006"}}
POST /v2/statements              202  Location /v2/jobs/job_31  Retry-After 5
   {"data":{"id":"job_31","kind":"statement","month":"2025-12","status":"queued"},"meta":{"requestId":"req_0007"},"links":{"status":"/v2/jobs/job_31"}}
GET /v2/jobs/job_31              200  poll 1  status running
GET /v2/jobs/job_31              200  poll 2  status done  result /v2/statements/st_31.pdf

== 4. The payment gateway is down for ten calls ==
v1  status classes 2xx 10  5xx rate 0%  alert stays silent
v2  status classes 5xx 10  5xx rate 100%  alert fires

== 5. Contract check on every route ==
GET /v1/lots?grade=A             FAIL  success and code repeat the status / no request id / list without total
GET /v1/lots/LT_4471             FAIL  no data key / no request id
GET /v1/orders                   FAIL  top level array / no request id
GET /v1/lots?grade=D             FAIL  success and code repeat the status / no error object / no request id
POST /v1/payments                FAIL  success and code repeat the status / failure sent as 2xx / no data key / no request id
GET /v2/lots?grade=A             pass
GET /v2/lots/LT_4471             pass
GET /v2/orders                   pass
GET /v2/lots?grade=D             pass
GET /v2/orchards/orc_99/lots     pass
POST /v2/payments                pass
GET /v2/jobs/job_31              pass
v1 passed 0 of 5   v2 passed 7 of 7
```

Here is what each part of the code does.

1. **v1.** Old routes with mixed shapes and failures sent as 200.
2. **meta and one and list.** Build success bodies with counts and links on lists.
3. **created and accepted and fail.** Add Location for 201 and 202 and wrap failures in an error object.
4. **v2.** Every route returns through one of those helpers.
5. **appHelper.** A client helper like the agency's that reads only data and error.
6. **contract.** Checks for data or error and a matching request id.

Notice that the app helper fails three times on v1 and never on v2. The empty v2 filter shows an empty state while the unknown orchard gets a real 404. During the outage only v2 trips the alert and only v2 passes the contract check.

Try these changes yourself.

1. Add an `asOf` time to list meta and make the contract check require it.
2. Make the job fail on its second poll and return status failed with an error inside data.
3. Make one v2 route build its own body and watch the contract check catch it.

---

## 12. Common Mistakes

These mistakes force every client team to write special cases.

- Returning a bare array for a list and breaking clients when paging arrives.
- Sending failures as 200 with success false in the body.
- Answering 404 or 204 when a filter matches nothing.
- Replying 200 with no Location header after creating a resource.
- Letting each route build its own body instead of using shared helpers.

---

## 13. Interview Questions

These questions test whether you design for the people who call your API.

| Question | Short Answer |
|---|---|
| Why should every endpoint share one response structure? | Clients write one parser and one failure path for every endpoint. |
| Envelope or plain body: which is better? | Neither in general. Plain bodies lean on headers and envelopes leave room for meta. Pick one and never mix. |
| What is wrong with success true and code 200 in the body? | It repeats the status and lets failures travel as 200 so monitoring and caches see successes. |
| What should a filter with no results return? | 200 with an empty data array and a total of 0. 404 is for a missing resource or parent. |
| When do you return 202? | When work continues after the reply. Include a status URL the client can poll. |
| How do you enforce one structure? | Shared helpers and OpenAPI components and contract tests on every build. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- One structure on every endpoint lets each client write a single parser.
- Plain bodies and envelopes both work but never mix them.
- The HTTP status carries the outcome so never repeat it as success and code.
- Lists hold items in data with counts in meta and the next page in links.
- An empty result is 200 with an empty array and a missing parent is 404.
- New resources get 201 with Location and long jobs get 202 with a status URL.

The next lesson **Error Response Design** fills in the error object that every failed reply carries.
