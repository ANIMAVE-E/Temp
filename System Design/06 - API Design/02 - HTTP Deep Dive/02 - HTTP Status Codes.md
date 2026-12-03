# HTTP Status Codes

*API Design › HTTP Deep Dive*

Source: https://algorithmxlr8.io/api-design/http-status-codes

Every HTTP response starts with a three digit number. It is the first thing a client reads and often the only thing a machine checks. Browsers and caches and dashboards all act on it before anyone opens the body. A good **status code** tells the caller what happened at a glance. A wrong one quietly fools every tool that trusted it.

![Five families. 1xx says hold on and 2xx says it worked. 3xx says look elsewhere and 4xx says fix the request. 5xx says the server failed](../images/http-status-codes/overview.png)

*The first digit sorts every response into one of five families.*

This lesson covers the five classes and the twenty codes API designers really use. You will learn to choose between close pairs such as 401 and 403 or 400 and 422. You will see why a 200 with an error inside does real damage. A real story from Krishnagiri shows 62 mango trucks queuing at units with no space. Then you will run an API that answers with eighteen codes.

---

## 1. Understanding the Words

These terms come up whenever people argue about status codes.

- **Status code:** The three digit number on the first line of a response.
- **Reason phrase:** The text after the number such as Not Found. Clients ignore it and HTTP/2 drops it.
- **Client error:** A 4xx. The same request sent again unchanged will fail again.
- **Server error:** A 5xx. The request may have been fine but the server could not finish it.
- **Upstream:** The server behind a gateway that does the real work.
- **Precondition:** A condition the client attaches such as change this only if it is still version 1.

> 💡 **Think of It Like This**
> 
> Think about the fair price ration shop in your ward. You press your thumb on the ePoS machine and ask for this month's rice. Most days the shopkeeper weighs it and hands it over. Sometimes the stock is late so he notes your name and says come on Thursday. Sometimes your card has moved to another ward and he sends you there.
> 
> Other answers are about you. The machine cannot match your thumb so it has no idea who you are. Or it knows you but your card type does not cover sugar. Or your family already took this month's quota. Some days the fault is his. The machine has no network and he asks everyone to come back after lunch.
> 
> **Rice handed over is 200 and come on Thursday is 202. Go to the other ward is a 3xx redirect. A thumb that does not match is 401 and a card that does not cover sugar is 403. Quota already taken is 409. No network on the machine is 503.**

---

## 2. The Five Classes

The first digit carries most of the meaning. A client that meets an unknown code must treat it like the x00 code with the same first digit. So an unknown 451 is handled as a 400.

| Class | Meaning | What the Client Does |
|---|---|---|
| 1xx | Information while the request goes on | Keeps waiting. APIs rarely send these except 101 for WebSockets |
| 2xx | It worked | Uses the body if there is one |
| 3xx | Look somewhere else | Follows Location or uses its cached copy |
| 4xx | The request was wrong | Fixes the request before trying again |
| 5xx | The server failed | May try the same request later |

That last column is why the class matters. An app shows a form error for a 4xx and a try again screen for a 5xx.

---

## 3. Success and Redirect Codes

These codes tell the client what kind of success it got or where to look next.

| Code | Use It When | Example |
|---|---|---|
| 200 OK | The body holds the result | GET /units/U1 |
| 201 Created | A new resource was made | POST /bookings |
| 202 Accepted | The work was queued for later | POST /reports |
| 204 No Content | It worked and there is no body | DELETE /bookings/B1 |
| 301 Moved Permanently | The URL changed for good | GET /plants/U1 |
| 302 Found | Look elsewhere for now | GET /reports/latest |
| 304 Not Modified | The client's cached copy is still fresh | GET /units/U1 with a version tag |

Here is a good 201 in full.

```plaintext
HTTP/1.1 201 Created
Location: /bookings/B1
Content-Type: application/json

{"id":"B1","unit":"U1","tonnes":6,"version":1}
```

A few habits make these codes far more useful.

- Send 201 with a Location header so the client never guesses the new id.
- Send 202 with a link where the client can check the job.
- Browsers may turn a POST into a GET when following 301 or 302. Use 308 or 307 when the method must stay.
- Send 304 only in reply to a conditional GET. The Response Caching lesson covers version tags.

---

## 4. Client Error Codes

A 4xx tells the caller to change something. The exact code tells it what to change.

| Code | Use It When |
|---|---|
| 400 Bad Request | The request cannot be read such as broken JSON |
| 401 Unauthorized | Credentials are missing or wrong. Send a WWW-Authenticate header |
| 403 Forbidden | The caller is known but not allowed |
| 404 Not Found | Nothing lives at this URL or the caller may not see it |
| 405 Method Not Allowed | The URL exists but not for this method. Send an Allow header |
| 409 Conflict | It clashes with current state such as a full unit |
| 412 Precondition Failed | The version the client sent is out of date |
| 422 Unprocessable Content | It parses fine yet a value is invalid |
| 429 Too Many Requests | Too many calls in a window. Send Retry-After |

To pick one ask these questions in turn. The first no gives you the code.

![Six questions in order. A no to each gives 401 then 400 then 422 then 403 then 404 then 409](../images/http-status-codes/pick-4xx.png)

*Walk down the questions and stop at the first no.*

RFC 9110 renamed 422 from Unprocessable Entity to Unprocessable Content in 2022. Node.js still prints the old name.

---

## 5. Choosing Between Close Pairs

Most arguments in API reviews are about two codes that sound alike. The most common pair is 401 and 403.

- **401 Unauthorized**: The server has no idea who you are. The token is missing or expired or fake. Logging in again can fix it. The name is a historical slip for unauthenticated.
- **403 Forbidden**: The server knows you and still refuses. A shop owner reading another shop's orders gets 403. Logging in again changes nothing.

> **Golden Rule**
> 
> 401 asks who are you. 403 says I know you and the answer is still no.

For the other pairs ask what the client should do next.

| Pair | Pick the First When | Pick the Second When |
|---|---|---|
| 400 or 422 | The body cannot be parsed | It parses but fails a business rule |
| 403 or 404 | The caller may see the item but not change it | The caller should not learn the item exists |
| 409 or 422 | The request is valid but clashes with stored data | The request is wrong whatever is stored |
| 409 or 412 | Two writes clash such as a taken name | A version check sent by the client failed |
| 500 or 503 | Your code hit a bug | The server is overloaded or paused |

Some teams send 400 for every validation failure and skip 422. That is fine if the whole API follows one rule. GitHub returns 404 for private repositories so strangers cannot confirm they exist.

---

## 6. Server Error Codes

A 5xx says the server side failed. The four common ones point to different places.

![The gateway answers 502 for a bad reply and 504 for a slow app. The app answers 500 for a bug and 503 when overloaded or paused](../images/http-status-codes/server-errors.png)

*502 and 504 come from the middle layer. 500 and 503 come from the app.*

- **500 Internal Server Error:** An unhandled bug. Log the details and send a plain message with no stack trace.
- **502 Bad Gateway:** The gateway got a broken reply or a refused connection.
- **503 Service Unavailable:** Overloaded or in maintenance. Add Retry-After if you know the wait.
- **504 Gateway Timeout:** The gateway waited for the upstream and gave up.

A 5xx means the same request might work later. The Retry Mechanism lesson covers retrying safely.

---

## 7. Why 200 With an Error Body Is Wrong

Some APIs answer every call with 200 and put the real result inside the body. It feels simple and it breaks almost every tool around the API.

```plaintext
HTTP/1.1 200 OK
Content-Type: application/json

{"ok":false,"error":"Unit U1 has only 2 tonnes free"}
```

- Client code that checks `res.ok` treats the failure as success.
- Dashboards count 200s as healthy so the error rate looks like zero.
- Caches may store the error and hand it to the next caller.
- Gateways and load balancers never react because nothing looks wrong.
- Each partner must learn a custom field and guess what it means.

The honest version costs nothing extra.

```plaintext
HTTP/1.1 409 Conflict
Content-Type: application/json

{"error":"Unit U1 has only 2 tonnes free"}
```

> **Golden Rule**
> 
> If a request failed the status code must say so. The body explains the failure and never replaces the code.

GraphQL is a known exception that Module 11 explains. The Error Response Design lesson covers what an error body should hold.

---

## 8. A Real Story: The Mango Trucks With Nowhere to Go

Krishnagiri in north Tamil Nadu grows more mangoes than any other district in the state. Dozens of pulp units around the town turn Totapuri mangoes into pulp for juice makers.

A startup there ran a slot booking platform for these units. Traders booked unloading space a day ahead so trucks would not wait in the heat. Founder Thenmozhi Sivakumar wanted partner apps to connect quickly. So developer Gowtham Velmurugan kept the API simple. Every call answered 200 and the body carried an ok field.

For two seasons the partners read the body. Then the largest trader group connected its own billing software which checked only the status code. In the first big week of June two units filled up by noon. Every later booking got 200 with ok set to false and the message unit full. The software printed a slot slip for each one.

Next morning 62 trucks carrying 540 tonnes of ripe mangoes queued outside two full units. Ripe Totapuri lasts about two days in that heat. A fifth of the fruit went cheaply to local juice shops and the traders lost close to ₹11 lakh. Gowtham's dashboard had shown 100 percent success all week.

![Full units still replied 200 so the billing software printed a slip for every truck and 62 trucks queued](../images/http-status-codes/bug.png)

*Nothing in the status code hinted at a problem.*

Thenmozhi asked for one rule. The code would tell the truth and the body would explain it.

> 💡 **Step by Step**
> 
> - A full unit now answered 409 Conflict with the free tonnes in the body.
> - Broken JSON answered 400. Tonnes above the truck limit answered 422.
> - An expired partner key answered 401. A unit outside the trader's contract answered 403.
> - More than 30 calls a minute got 429 with Retry-After.
> - The ok field stayed one more season for older partners.
> - The dashboard graphed 4xx and 5xx rates per partner and alerted when 409s jumped.

![Before the fix every case got 200 with an ok field. After it the six cases get 201 and 409 and 422 and 401 and 403 and 429](../images/http-status-codes/before-after.png)

*Six outcomes and now six different codes.*

The billing team added four lines to check the status. Slips for full units stopped that day. Within a week the dashboard showed a 6 percent conflict rate that had been invisible for two seasons.

---

## 9. See Every Status Code in Node.js

This demo runs a small booking API for pulp units. One tour of calls draws out eighteen codes. Then five bookings go to an honest server and to one that always says 200.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const makeApi = () => {
  const units = new Map([
    ["U1", { id: "U1", capacity: 40, booked: 32 }],
    ["U3", { id: "U3", capacity: 50, booked: 10 }],
  ]);
  const partners = {
    key_traders: { units: ["U1"], calls: 0, limit: 50 },
    key_growers: { units: ["U3"], calls: 0, limit: 1 },
  };
  const bookings = new Map();
  const state = { maintenance: false, nextBooking: 1 };

  const handle = (method, path, headers, raw) => {
    if (state.maintenance) return [503, { "Retry-After": "120" }, { error: "Down for maintenance" }];
    if (path === "/plants/U1") return [301, { Location: "/units/U1" }];

    const unitPath = path.match(/^\/units\/(\w+)(\/forecast)?$/);
    if (unitPath) {
      const unit = units.get(unitPath[1]);
      if (!unit) return [404, {}, { error: "Unit not found" }];
      if (unitPath[2]) return [200, {}, { tomorrow: unit.forecast.tonnes }];
      const tag = `"${unit.id}-${unit.booked}"`;
      if (headers["if-none-match"] === tag) return [304, { ETag: tag }];
      return [200, { ETag: tag }, { id: unit.id, freeTonnes: unit.capacity - unit.booked }];
    }

    const partner = partners[headers["x-api-key"]];
    if (!partner) return [401, { "WWW-Authenticate": "ApiKey" }, { error: "Missing or unknown API key" }];
    if (++partner.calls > partner.limit) return [429, { "Retry-After": "60" }, { error: "Too many requests" }];

    if (path === "/reports" && method === "POST") return [202, { Location: "/reports/R7" }, { id: "R7", status: "queued" }];
    if (path === "/reports/latest") return [302, { Location: "/reports/R6" }];

    if (path === "/bookings") {
      if (method !== "POST") return [405, { Allow: "POST" }, { error: `${method} is not allowed here` }];
      let body;
      try {
        body = JSON.parse(raw);
      } catch {
        return [400, {}, { error: "Body is not valid JSON" }];
      }
      if (!Number.isInteger(body.tonnes) || body.tonnes < 1 || body.tonnes > 10) return [422, {}, { error: "tonnes must be 1 to 10" }];
      if (!partner.units.includes(body.unit)) return [403, {}, { error: `Your contract does not cover ${body.unit}` }];
      const unit = units.get(body.unit);
      const free = unit.capacity - unit.booked;
      if (body.tonnes > free) return [409, {}, { error: `${unit.id} has only ${free} tonnes free` }];
      unit.booked += body.tonnes;
      const booking = { id: `B${state.nextBooking++}`, unit: unit.id, tonnes: body.tonnes, version: 1 };
      bookings.set(booking.id, booking);
      return [201, { Location: `/bookings/${booking.id}` }, booking];
    }

    const bookingPath = path.match(/^\/bookings\/(\w+)$/);
    const booking = bookingPath && bookings.get(bookingPath[1]);
    if (!booking) return [404, {}, { error: "Booking not found" }];
    if (method === "GET") return [200, {}, booking];
    if (method === "PATCH") {
      if (headers["if-match"] !== `"v${booking.version}"`) return [412, {}, { error: `Booking is now at v${booking.version}` }];
      booking.slot = JSON.parse(raw).slot;
      booking.version++;
      return [200, {}, booking];
    }
    if (method === "DELETE") {
      units.get(booking.unit).booked -= booking.tonnes;
      bookings.delete(booking.id);
      return [204];
    }
    return [405, { Allow: "GET, PATCH, DELETE" }, { error: `${method} is not allowed here` }];
  };

  return { handle, state, units };
};

const serve = (api, always200) =>
  http.createServer(async (req, res) => {
    let raw = "";
    for await (const chunk of req) raw += chunk;
    let out;
    try {
      out = api.handle(req.method, req.url, req.headers, raw);
    } catch {
      out = [500, {}, { error: "Something went wrong on our side" }];
    }
    let [status, headers = {}, body] = out;
    if (always200) {
      body = { ok: status < 400, ...body };
      status = 200;
      headers = {};
    }
    const text = body === undefined ? "" : JSON.stringify(body);
    res.writeHead(status, text ? { ...headers, "Content-Type": "application/json" } : headers);
    res.end(text);
  });

const start = (server) => new Promise((done) => server.listen(0, () => done(`http://localhost:${server.address().port}`)));

const call = async (base, [method, path, key, body, extra = {}]) => {
  const headers = { ...extra, ...(key ? { "X-Api-Key": key } : {}) };
  const res = await fetch(base + path, { method, headers, body, redirect: "manual" });
  const text = await res.text();
  const hint = ["location", "allow", "retry-after", "etag"].map((h) => res.headers.get(h) && `${h}: ${res.headers.get(h)}`).find(Boolean);
  return { status: res.status, ok: res.ok, text, hint };
};

const T = "key_traders";
const G = "key_growers";
const book = (unit, tonnes) => JSON.stringify({ unit, tonnes });

const tour = [
  ["read a unit", "GET", "/units/U1"],
  ["read it again with its ETag", "GET", "/units/U1", null, undefined, { "If-None-Match": '"U1-32"' }],
  ["use the old plants path", "GET", "/plants/U1"],
  ["book 6 tonnes at U1", "POST", "/bookings", T, book("U1", 6)],
  ["ask for a stock report", "POST", "/reports", T],
  ["open the latest report", "GET", "/reports/latest", T],
  ["change slot with v1", "PATCH", "/bookings/B1", T, JSON.stringify({ slot: "06:00" }), { "If-Match": '"v1"' }],
  ["change slot with v1 again", "PATCH", "/bookings/B1", T, JSON.stringify({ slot: "07:00" }), { "If-Match": '"v1"' }],
  ["book with no API key", "POST", "/bookings", null, book("U1", 2)],
  ["book with broken JSON", "POST", "/bookings", T, '{"unit":"U1",'],
  ["book 25 tonnes", "POST", "/bookings", T, book("U1", 25)],
  ["book at U3 outside contract", "POST", "/bookings", T, book("U3", 4)],
  ["read booking B9", "GET", "/bookings/B9", T],
  ["PUT on the collection", "PUT", "/bookings", T],
  ["book 5 tonnes at U1", "POST", "/bookings", T, book("U1", 5)],
  ["cancel booking B1", "DELETE", "/bookings/B1", T],
  ["growers book 4 tonnes", "POST", "/bookings", G, book("U3", 4)],
  ["growers book again", "POST", "/bookings", G, book("U3", 4)],
  ["read the U3 forecast", "GET", "/units/U3/forecast"],
];

const api = makeApi();
const server = serve(api, false);
const base = await start(server);
console.log("== one tour of the booking API ==");
const show = (label, r) => console.log(`${label.padEnd(30)}${String(r.status).padEnd(5)}${http.STATUS_CODES[r.status].padEnd(23)}${r.hint ?? r.text}`.trimEnd());
for (const [label, ...step] of tour) show(label, await call(base, step));
api.state.maintenance = true;
show("read a unit in maintenance", await call(base, ["GET", "/units/U1"]));
server.close();

const sameCalls = [
  ["POST", "/bookings", T, book("U1", 6)],
  ["POST", "/bookings", T, book("U1", 5)],
  ["POST", "/bookings", null, book("U1", 2)],
  ["POST", "/bookings", T, book("U1", 25)],
  ["POST", "/bookings", T, book("U3", 4)],
];

console.log("");
console.log("== five booking calls against two APIs ==");
for (const always200 of [false, true]) {
  const fresh = makeApi();
  const s = serve(fresh, always200);
  const b = await start(s);
  const results = [];
  for (const step of sameCalls) results.push(await call(b, step));
  const booked = fresh.units.get("U1").booked - 32;
  console.log(`${always200 ? "always 200 API" : "honest API    "}  statuses ${results.map((r) => r.status).join(" ")}  res.ok true for ${results.filter((r) => r.ok).length} of 5  tonnes really booked ${booked}`);
  if (always200) console.log(`second reply body: ${results[1].text}`);
  s.close();
}
```

Save the file as status_codes.mjs and run `node status_codes.mjs` in a terminal.

```plaintext
== one tour of the booking API ==
read a unit                   200  OK                     etag: "U1-32"
read it again with its ETag   304  Not Modified           etag: "U1-32"
use the old plants path       301  Moved Permanently      location: /units/U1
book 6 tonnes at U1           201  Created                location: /bookings/B1
ask for a stock report        202  Accepted               location: /reports/R7
open the latest report        302  Found                  location: /reports/R6
change slot with v1           200  OK                     {"id":"B1","unit":"U1","tonnes":6,"version":2,"slot":"06:00"}
change slot with v1 again     412  Precondition Failed    {"error":"Booking is now at v2"}
book with no API key          401  Unauthorized           {"error":"Missing or unknown API key"}
book with broken JSON         400  Bad Request            {"error":"Body is not valid JSON"}
book 25 tonnes                422  Unprocessable Entity   {"error":"tonnes must be 1 to 10"}
book at U3 outside contract   403  Forbidden              {"error":"Your contract does not cover U3"}
read booking B9               404  Not Found              {"error":"Booking not found"}
PUT on the collection         405  Method Not Allowed     allow: POST
book 5 tonnes at U1           409  Conflict               {"error":"U1 has only 2 tonnes free"}
cancel booking B1             204  No Content
growers book 4 tonnes         201  Created                location: /bookings/B2
growers book again            429  Too Many Requests      retry-after: 60
read the U3 forecast          500  Internal Server Error  {"error":"Something went wrong on our side"}
read a unit in maintenance    503  Service Unavailable    retry-after: 120

== five booking calls against two APIs ==
honest API      statuses 201 409 401 422 403  res.ok true for 1 of 5  tonnes really booked 6
always 200 API  statuses 200 200 200 200 200  res.ok true for 5 of 5  tonnes really booked 6
second reply body: {"ok":false,"error":"U1 has only 2 tonnes free"}
```

Here is what each part of the code does.

1. **makeApi.** Holds the data. Its handle function returns a status and headers and a body.
2. **The order of checks.** Auth comes first and then the rate limit and parsing and the rules. Contract and capacity come last.
3. **serve.** Turns any thrown error into a plain 500. With always200 set it rewrites every answer as 200 with an ok field.
4. **call.** Uses manual redirects so 301 and 302 stay visible.
5. **The last loop.** Sends the same five bookings to both servers and counts what `res.ok` reports.

Look at the last three lines. Both servers booked the same 6 tonnes. The honest one showed four failures with a code for each. The always 200 server made all five look fine and only the body revealed the conflict.

Try these changes yourself.

1. Put a small gateway in front that answers 504 when the app takes longer than 100 ms.
2. Return 404 instead of 403 for units outside the contract and decide which leaks less.
3. Add a trader name check that answers 409 for a taken name and 422 for a name with digits.

---

## 10. Common Mistakes

These mistakes show up in almost every first version of an API.

- Answering 200 with an error hidden in the body.
- Sending 401 to a logged in user who lacks permission.
- Sending 500 for bad input when a client mistake is always a 4xx.
- Returning 200 with an empty object for a missing item.
- Using different codes for the same failure across endpoints.

---

## 11. Interview Questions

Status code questions appear in nearly every backend interview.

| Question | Short Answer |
|---|---|
| What are the five classes of status codes? | Information and success and redirect for 1xx to 3xx. Then client error for 4xx and server error for 5xx. |
| What is the difference between 401 and 403? | 401 means the caller is not identified. 403 means it is identified and still not allowed. |
| When do you use 400 and when 422? | 400 when the request cannot be read. 422 when it reads fine but a value is invalid. |
| Why is 200 with an error body a bad idea? | Clients and caches and monitoring trust the status code. They all treat the failure as success. |
| What is the difference between 502 and 504? | 502 means the upstream sent a broken reply. 504 means it did not answer in time. |
| When should an API return 202? | When it accepts work that finishes later and gives a link to check progress. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- The first digit says who acts next. 4xx is on the client and 5xx is on the server.
- Use 201 with Location for creates and 202 for queued work and 204 when there is no body.
- 401 means who are you and 403 means you may not.
- 400 means unreadable and 422 means readable but invalid. 409 means it clashes with current state.
- 500 is your bug and 503 is a pause. 502 and 504 come from gateways.
- Never send 200 for a failure. The code tells the truth and the body explains it.

The next lesson **HTTP Headers** looks at the name and value pairs such as Location and Retry-After that travel with every status code.
