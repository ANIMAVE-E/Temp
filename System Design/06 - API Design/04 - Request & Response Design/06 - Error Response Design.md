# Error Response Design

*API Design › Request & Response Design*

Source: https://algorithmxlr8.io/api-design/error-response-design

Every API fails many times a day. A bank declines a payment or a crate runs out or a field is left blank. A body like `{"error": "Something went wrong"}` leaves the app guessing. A well designed **error response** tells the app what to do and the person what went wrong. It also tells support where to look.

![Seven parts of a good error. A status and an error code for programs. Title and detail for people and field pointers for forms. A request id for logs and a docs URL and a retry hint](../images/error-response-design/overview.png)

*Each part has its own reader.*

This lesson covers the parts of a good error and the RFC 9457 format. You will design stable codes and keep internals out of replies. You will localise messages and handle batches and retry hints. A story from Muzaffarpur shows a Hindi translation getting 38 buyers blocked. Then you will run a demo API.

---

## 1. Understanding the Words

These terms come up whenever a team designs how its API fails.

- **Error code:** A short stable string such as `PAYMENT_DECLINED` that programs compare.
- **Problem Details:** The standard error body from RFC 9457 sent as `application/problem+json`.
- **Extension member:** Any key added to a problem beyond the five standard ones.
- **Error catalogue:** The documented list of every code and its meaning.
- **Retryable error:** A failure where the same request sent later can succeed.

> 💡 **Think of It Like This**
> 
> Think about a registered letter that India Post brings back. A printed slip lists fixed reasons such as addressee left and door locked and the postman ticks one.
> 
> Every post office prints the same list in Hindi and English. Its article number lets the clerk trace the letter. Door locked means another visit tomorrow while addressee left means no visit will help. The slip never says which sorting van broke down.
> 
> **The ticked box is the error code and the printed reason is the message. Two languages with one box is localisation. The article number is the request id. Door locked is retryable and addressee left is not. Leaving out the van is hiding internals.**

---

## 2. What a Good Error Contains

A vague body helps nobody. A good error carries these parts.

| Part | Example | Who Reads It |
|---|---|---|
| Status code | 402 | Every tool on the path |
| Error code | INSUFFICIENT_FUNDS | App code that picks a screen |
| Human message | Your bank declined ₹18,400 | The person using the app |
| Field details | #/crates must be at least 10 | Forms that mark bad input |
| Request id | req_0001 | Support staff |
| Docs link | /errors/insufficient-funds | A developer seeing it first |
| Retry hint | retryable or Retry-After | Client retry logic |

The status is coarse on purpose. A 422 can mean many things while the error code names the exact cause. Stripe sends a `code` plus a `doc_url` and a `param` for the bad field.

---

## 3. RFC 9457 Problem Details

You do not need to invent a format. RFC 9457 from July 2023 defines one and replaces RFC 7807.

| Member | Meaning |
|---|---|
| type | A URI naming the kind of problem and pointing at its docs. Missing means about:blank |
| title | A short summary that stays fixed for the type unless translated |
| status | The HTTP status copied into the body |
| detail | What went wrong this time. It helps the client and never debugs the server |
| instance | A URI for this occurrence such as the failed payment |

Here is a declined payment in full.

```plaintext
HTTP/1.1 402 Payment Required
Content-Type: application/problem+json
Content-Language: en
X-Request-Id: req_0001

{
  "type": "https://docs.crateline.in/errors/insufficient-funds",
  "title": "Not enough balance",
  "status": 402,
  "detail": "Your bank declined ₹18,400 because the balance is low. No money was taken.",
  "instance": "/v2/payments/pay_7001",
  "code": "INSUFFICIENT_FUNDS",
  "retryable": false,
  "requestId": "req_0001"
}
```

The last three keys are extension members. Clients ignore extensions they do not know so adding one breaks nobody. The RFC treats type as the main identifier while a short code suits switch statements. Keep the two one to one.

Field level details are an extension too. The RFC shows an `errors` array with a JSON Pointer per bad field.

```json
{
  "type": "https://docs.crateline.in/errors/validation-failed",
  "title": "Some fields need attention",
  "status": 422,
  "detail": "Fix the fields listed in errors and send again.",
  "instance": "/v2/bookings",
  "code": "VALIDATION_FAILED",
  "retryable": false,
  "requestId": "req_0003",
  "errors": [
    { "pointer": "#/crates", "code": "BELOW_MINIMUM", "detail": "must be at least 10" },
    { "pointer": "#/deliverTo", "code": "CITY_NOT_SERVED", "detail": "Jaipur is not a city we deliver to" }
  ]
}
```

For problems of different kinds the RFC says to report the most urgent one. Spring Framework 6 has a `ProblemDetail` class and ASP.NET Core has `AddProblemDetails`. The envelope error object from the last lesson still works but this course uses Problem Details from here on.

---

## 4. A Catalogue of Codes Clients Can Switch On

Clients branch on codes. So the list of codes is part of your contract just like your URLs.

![The app reads the code. INSUFFICIENT_FUNDS opens top up and CRATES_SOLD_OUT suggests other orchards. RATE_LIMITED waits and an unknown code shows the reference](../images/error-response-design/switch.png)

*Unknown codes still land somewhere safe.*

| Code | Status | Retryable | App Action |
|---|---|---|---|
| VALIDATION_FAILED | 422 | No | Mark each field |
| INSUFFICIENT_FUNDS | 402 | No | Open top up |
| PAYMENT_DECLINED | 402 | No | Ask for another account |
| CRATES_SOLD_OUT | 409 | No | Suggest other orchards |
| RATE_LIMITED | 429 | Yes | Wait for Retry-After |
| BANK_UNAVAILABLE | 503 | Yes | Pause and try again |
| INTERNAL_ERROR | 500 | No | Show the reference |

402 is reserved in the HTTP spec but Stripe uses it for declined cards. Pick 402 or 422 and write it down. Then follow four rules.

- **Readable strings.** `CRATES_SOLD_OUT` explains itself while E1043 needs a lookup. Google AIP 193 uses this `UPPER_SNAKE_CASE` style.
- **One code per client action.** Split codes only when the app would act differently.
- **Fixed meanings.** Never change a meaning or reuse a retired code. Add a new one instead.
- **Room to grow.** Clients keep a fallback branch so a new code never crashes an old app.

```js
switch (problem.code) {
  case "INSUFFICIENT_FUNDS": return openTopUp(problem.detail);
  case "CRATES_SOLD_OUT": return suggestOrchards();
  case "VALIDATION_FAILED": return markFields(problem.errors);
  default: return showError(problem.detail, problem.requestId);
}
```

> **Golden Rule**
> 
> Programs read the code and people read the message. Never make a program read the message because the words will change.

---

## 5. Safe Messages and Hidden Details

Users need plain words and developers need exact facts. Neither should see the insides of your server.

- **Safe to Send**: Plain title and detail. The code and type and field pointers. The request id.
- **Logs Only**: Stack traces and SQL. Internal host names and IP addresses. Raw vendor replies.

Here is a leak from the demo.

```json
{
  "error": "connect ETIMEDOUT pg-main.internal:5432",
  "query": "SELECT * FROM bookings JOIN wholesalers USING (wholesaler_id) WHERE booking_id = 'BK_5001'"
}
```

A catch block passed `err.message` to the client and gave away the database host and two table names.

![A database timeout is tagged req_0011. The client gets a safe 500 while the log keeps the stack and SQL. Support finds that log by its id](../images/error-response-design/two-audiences.png)

*One failure split between two readers.*

- Answer every 500 with one generic title and the request id.
- Map bank and vendor errors to your own codes.
- Keep login failures vague so nobody learns which accounts exist.
- Turn off debug pages. Express sends stack traces unless NODE_ENV is production.

> **Golden Rule**
> 
> Log the full cause and send only the safe summary. The request id ties the two together.

---

## 6. Localised Messages

Many users read Hindi or Tamil or Bengali more easily than English. Translate the words and never the identifiers.

| Member | Translated? | Why |
|---|---|---|
| type and code | Never | Programs compare them |
| Pointers and field codes | Never | Forms match them to inputs |
| title and detail | Yes | People read them |

The client sends `Accept-Language: hi` and the server names the language it chose in `Content-Language`. It falls back to English when a line is missing. Keep templates keyed by code and language with placeholders such as `{amount}`.

---

## 7. Errors in a Batch Request

Some batch items can succeed while others fail.

| Approach | Status | When to Use It |
|---|---|---|
| All or nothing | 422 with errors pointing at bad items | Items depend on each other like invoice lines |
| Partial success | 207 Multi-Status with a result per item | Items stand alone like separate bookings |
| Broken batch | 400 or 413 | Nothing could be tried |

![A 207 reply with 2 succeeded and 2 failed. Items 0 and 2 got 201 Created. Item 1 got 409 with CRATES_SOLD_OUT and item 3 got 422 because 5 crates is below 10](../images/error-response-design/batch.png)

*A status for every item.*

```json
{
  "summary": { "total": 4, "succeeded": 2, "failed": 2 },
  "results": [
    { "index": 0, "status": 201, "data": { "id": "BK_5001" } },
    { "index": 1, "status": 409, "problem": {
        "type": "https://docs.crateline.in/errors/crates-sold-out",
        "title": "Not enough crates left", "status": 409,
        "detail": "Orchard orc_14 has 40 crates left.",
        "code": "CRATES_SOLD_OUT", "retryable": false } }
  ],
  "requestId": "req_0004"
}
```

207 comes from WebDAV and some teams use 200. Either way each item has its own status. Never send a plain 201 when two of four bookings failed.

---

## 8. Retry Hints

A client that retries everything makes outages worse and repeats payments that will never pass.

- **A retryable flag.** It comes from the catalogue and says whether the same request can succeed later.
- **The Retry-After header.** Seconds or an HTTP date on 429 and 503 so clients stop guessing.

| Failure | Retry? | Hint |
|---|---|---|
| 400 or 422 | No | Fix the input |
| 402 declined | No | Use another method |
| 409 conflict | Not unchanged | Read the latest state |
| 429 and 503 | Yes | Wait for Retry-After |
| 500 internal | Only safe reads | Show the request id |

Retrying a payment also needs an idempotency key. Module 10 covers keys and backoff.

---

## 9. Make Errors Searchable in Logs

One id joins what the user saw to what the server logged.

1. Make a request id at the edge.
2. Return it in the X-Request-Id header and the problem body.
3. Log one structured line per error with the id and code and route.
4. Show the id on the error screen.

```plaintext
{"requestId":"req_0011","status":500,"code":"INTERNAL_ERROR","route":"GET /v2/bookings/BK_5001",
 "cause":{"message":"connect ETIMEDOUT pg-main.internal:5432","sql":"SELECT * FROM bookings JOIN ..."}}
```

The log keeps the cause the reply left out. Counting codes also warns you when BANK_UNAVAILABLE suddenly jumps.

---

## 10. A Real Story: The Litchi Payments Blocked by Their Own Retries

Muzaffarpur in north Bihar is famous for Shahi litchi. The season lasts about four weeks and picked fruit starts to spoil in two days.

A startup there let 620 wholesalers in Delhi and Kolkata and Mumbai book crates from 1,100 orchards. Each booking needed an advance paid in the app. Founder Sweta Ojha grew up on a litchi orchard. Developer Rupesh Sahni built the API and the Android app.

Every failure came back as 400 with one English sentence and the app searched that sentence. The word balance opened top up and the word sold opened the sold out screen. Anything else was retried three more times.

Before the 2026 season Sweta asked for Hindi messages. Rupesh translated the sentences on the server using the phone's language. His tests ran on English phones and passed.

In June the Hindi sentence for a low balance had no word balance in it. Each such decline went out four times in seconds. The payment gateway blocks a payer for 24 hours after four declines in a minute. It blocked 38 wholesalers and 2,900 crates worth ₹13 lakh missed the night trucks.

That week a database timeout sent `pg-main.internal` and the SQL to a buyer who posted it in a traders' group. Callers only said payment error so each support call took 25 minutes.

![Before 38 accounts were blocked and the host and SQL leaked and calls took 25 minutes. After the app reads INSUFFICIENT_FUNDS and nobody was blocked and calls take under 2 minutes](../images/error-response-design/story.png)

*One translated sentence changed what the app did.*

Rupesh spent five days on errors alone.

> 💡 **Step by Step**
> 
> - He wrote a catalogue of 17 codes with a status and retryable flag and English and Hindi text.
> - Every failure became `application/problem+json` with code and retryable and requestId as extensions.
> - The app switched on the code and the text search was deleted. Unknown codes went to a fallback screen.
> - Retries happened only when retryable was true and followed Retry-After.
> - Every 500 got one safe message while the stack and SQL went to a log line keyed by request id.
> - The error screen showed the reference with a copy button.

No account was blocked for the rest of the season and support found failed payments in under two minutes. Later Sweta added Bengali with one new catalogue column and no app release.

---

## 11. Build Problem Details Errors in Node.js

This demo runs a litchi booking API with an old v1 and a new v2. The bank and database are fake so the output never changes. Error raising stays short because the next lesson builds a full handler.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const DOCS = "https://docs.crateline.in/errors";
const counters = { req: 0, booking: 5000, payment: 7000 };
const nextId = (name, prefix) => `${prefix}_${String(++counters[name]).padStart(4, "0")}`;
const rupees = (n) => n.toLocaleString("en-IN");

const CATALOGUE = {
  VALIDATION_FAILED: { status: 422, retryable: false, title: { en: "Some fields need attention" }, detail: { en: "Fix the fields listed in errors and send again." } },
  INSUFFICIENT_FUNDS: {
    status: 402, retryable: false,
    title: { en: "Not enough balance", hi: "खाते में पैसे कम हैं" },
    detail: { en: "Your bank declined ₹{amount} because the balance is low. No money was taken.", hi: "बैंक ने ₹{amount} का भुगतान रोक दिया क्योंकि खाते में पैसे कम हैं। कोई पैसा नहीं कटा।" },
  },
  PAYMENT_DECLINED: { status: 402, retryable: false, title: { en: "Payment declined" }, detail: { en: "Your bank declined ₹{amount}. Try another account or UPI ID." } },
  CRATES_SOLD_OUT: { status: 409, retryable: false, title: { en: "Not enough crates left" }, detail: { en: "Orchard {orchardId} has {left} crates left." } },
  RATE_LIMITED: { status: 429, retryable: true, retryAfter: 30, title: { en: "Too many requests" }, detail: { en: "Wait {retryAfter} seconds and try again." } },
  BANK_UNAVAILABLE: { status: 503, retryable: true, retryAfter: 5, title: { en: "Bank not reachable" }, detail: { en: "The bank did not answer and no money was taken. Try again in {retryAfter} seconds." } },
  INTERNAL_ERROR: { status: 500, retryable: false, title: { en: "Something went wrong on our side" }, detail: { en: "Please try again later. Quote reference {requestId} if it keeps happening." } },
};

const logs = [];
const problem = (ctx, code, params = {}, extra = {}) => {
  const c = CATALOGUE[code];
  const lang = c.title[ctx.lang] ? ctx.lang : "en";
  const fill = (t) => t.replace(/\{(\w+)\}/g, (_, k) => params[k] ?? c[k] ?? ctx[k]);
  const body = {
    type: `${DOCS}/${code.toLowerCase().replaceAll("_", "-")}`,
    title: c.title[lang],
    status: c.status,
    detail: fill(c.detail[lang]),
    instance: ctx.path,
    code,
    retryable: c.retryable,
    requestId: ctx.requestId,
    ...extra,
  };
  const headers = { "Content-Type": "application/problem+json", "Content-Language": lang };
  if (c.retryAfter) headers["Retry-After"] = String(c.retryAfter);
  return [c.status, body, headers];
};

const wallets = { W_201: 6000, W_202: 6000, W_203: 6000, W_204: 6000, W_209: 90000, W_210: 90000 };
const bankRefuses = new Set(["W_209"]);
const declines = {};
const blocked = new Set();
const stock = { orc_12: 200, orc_14: 40 };
const CITIES = ["Delhi", "Kolkata", "Mumbai", "Lucknow"];
let bankUp = true;
let dbUp = true;
let quotes = 0;

const bank = (who, amount) => {
  if (!bankUp) return "down";
  if (blocked.has(who)) return "blocked";
  if (bankRefuses.has(who) || wallets[who] < amount) {
    declines[who] = (declines[who] ?? 0) + 1;
    if (declines[who] >= 4) blocked.add(who);
    return bankRefuses.has(who) ? "declined" : "low";
  }
  wallets[who] -= amount;
  return "paid";
};

const checkBooking = (b, at) => {
  const errors = [];
  if (!Number.isInteger(b.crates) || b.crates < 10) errors.push({ pointer: `${at}/crates`, code: "BELOW_MINIMUM", detail: "must be at least 10" });
  if (!CITIES.includes(b.deliverTo)) errors.push({ pointer: `${at}/deliverTo`, code: "CITY_NOT_SERVED", detail: `${b.deliverTo} is not a city we deliver to` });
  return errors;
};
const book = (ctx, b, at) => {
  const errors = checkBooking(b, at);
  if (errors.length) return problem(ctx, "VALIDATION_FAILED", {}, { errors });
  if (stock[b.orchardId] < b.crates) return problem(ctx, "CRATES_SOLD_OUT", { orchardId: b.orchardId, left: stock[b.orchardId] });
  stock[b.orchardId] -= b.crates;
  return [201, { id: nextId("booking", "BK"), ...b }, {}];
};

const db = {
  findBooking: () => {
    if (!dbUp) throw Object.assign(new Error("connect ETIMEDOUT pg-main.internal:5432"), { sql: "SELECT * FROM bookings JOIN wholesalers USING (wholesaler_id) WHERE booking_id = 'BK_5001'" });
    return { id: "BK_5001" };
  },
};

const V1_LOW = { en: "Payment failed. Insufficient balance in your account.", hi: "भुगतान नहीं हुआ। खाते में पैसे कम हैं।" };
const v1 = (method, path, body, lang) => {
  if (method === "POST" && path === "/v1/payments") {
    const result = bank(body.wholesalerId, body.amount);
    if (result === "paid") return [200, { paid: true }];
    return [400, { error: result === "low" ? V1_LOW[lang] ?? V1_LOW.en : "Payment failed." }];
  }
  try {
    return [200, db.findBooking()];
  } catch (err) {
    return [500, { error: err.message, query: err.sql }];
  }
};

const v2 = (method, path, body, ctx) => {
  if (method === "POST" && path === "/v2/payments") {
    const result = bank(body.wholesalerId, body.amount);
    const amount = rupees(body.amount);
    const instance = `/v2/payments/${nextId("payment", "pay")}`;
    if (result === "low") return problem(ctx, "INSUFFICIENT_FUNDS", { amount }, { instance });
    if (result === "declined") return problem(ctx, "PAYMENT_DECLINED", { amount }, { instance });
    if (result === "down") return problem(ctx, "BANK_UNAVAILABLE");
    return [201, { paid: true }, {}];
  }
  if (method === "POST" && path === "/v2/bookings") return book(ctx, body, "#");
  if (method === "POST" && path === "/v2/bookings/batch") {
    const results = body.items.map((item, index) => {
      const [status, out] = book(ctx, item, `#/items/${index}`);
      if (status < 400) return { index, status, data: { id: out.id } };
      const { instance, requestId, ...itemProblem } = out;
      return { index, status, problem: itemProblem };
    });
    const failed = results.filter((r) => r.status >= 400).length;
    return [207, { summary: { total: results.length, succeeded: results.length - failed, failed }, results, requestId: ctx.requestId }, {}];
  }
  if (method === "GET" && path === "/v2/quotes") {
    if (++quotes > 3) return problem(ctx, "RATE_LIMITED");
    return [200, { orchardId: "orc_12", pricePerCrate: 460 }, {}];
  }
  return [200, db.findBooking(), {}];
};

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, "http://localhost");
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const body = raw ? JSON.parse(raw) : {};
  const lang = (req.headers["accept-language"] ?? "en").split(",")[0].split("-")[0].trim();
  if (url.pathname.startsWith("/v1/")) {
    const [status, payload] = v1(req.method, url.pathname, body, lang);
    res.writeHead(status, { "Content-Type": "application/json" });
    return res.end(JSON.stringify(payload));
  }
  const ctx = { requestId: nextId("req", "req"), path: url.pathname, lang };
  let out;
  try {
    out = v2(req.method, url.pathname, body, ctx);
  } catch (err) {
    out = problem(ctx, "INTERNAL_ERROR");
    out[1].cause = { message: err.message, sql: err.sql };
  }
  const [status, payload, headers] = out;
  const { cause, ...safe } = payload;
  if (status >= 400) logs.push({ requestId: ctx.requestId, status, code: payload.code, route: `${req.method} ${url.pathname}`, ...(cause ? { cause } : {}) });
  res.writeHead(status, { "Content-Type": "application/json", ...headers, "X-Request-Id": ctx.requestId });
  res.end(JSON.stringify(safe));
});

let base = "";
const seen = { v1: [], v2: [] };
const call = async (method, path, body, lang = "en") => {
  const res = await fetch(base + path, { method, headers: { "Accept-Language": lang, ...(body ? { "Content-Type": "application/json" } : {}) }, body: body ? JSON.stringify(body) : undefined });
  const text = await res.text();
  seen[path.slice(1, 3)].push(text);
  return { status: res.status, ok: res.ok, headers: res.headers, body: JSON.parse(text) };
};
const pay = (version, who, lang) => call("POST", `/${version}/payments`, { wholesalerId: who, amount: 18400 }, lang);
const gateway = (who) => `gateway saw ${declines[who]} decline${declines[who] > 1 ? "s" : ""}${blocked.has(who) ? " and blocked the account" : ""}`;

const oldApp = async (who, lang) => {
  for (let attempt = 1; attempt <= 4; attempt++) {
    const r = await pay("v1", who, lang);
    if (r.body.error.toLowerCase().includes("balance")) return `attempts ${attempt}  top up screen`;
  }
  return "attempts 4  retried a decline 3 times";
};
const SCREENS = { INSUFFICIENT_FUNDS: "top up screen", PAYMENT_DECLINED: "asks for another account" };
const newApp = async (who, lang) => {
  for (let attempt = 1; ; attempt++) {
    const r = await pay("v2", who, lang);
    if (r.body.retryable && attempt < 3) continue;
    return { line: `attempts ${attempt}  ${SCREENS[r.body.code] ?? `shows detail and ${r.body.requestId}`}`, r };
  }
};

server.listen(0, async () => {
  base = `http://localhost:${server.address().port}`;

  console.log("== 1. Old app looks for the word balance ==");
  console.log(`en  W_201  ${await oldApp("W_201", "en")}  ${gateway("W_201")}`);
  console.log(`hi  W_202  ${await oldApp("W_202", "hi")}  ${gateway("W_202")}`);

  console.log("\n== 2. New app switches on the code ==");
  const en = await newApp("W_203", "en");
  console.log(`en  W_203  ${en.line}  ${gateway("W_203")}`);
  const hi = await newApp("W_204", "hi");
  console.log(`hi  W_204  ${hi.line}  ${gateway("W_204")}`);

  console.log("\n== 3. One problem in full ==");
  console.log(`HTTP/1.1 ${en.r.status} ${http.STATUS_CODES[en.r.status]}`);
  for (const h of ["content-type", "content-language", "x-request-id"]) console.log(`${h}: ${en.r.headers.get(h)}`);
  console.log(JSON.stringify(en.r.body, null, 2));
  console.log(`hi reply  code ${hi.r.body.code}  content-language ${hi.r.headers.get("content-language")}`);
  console.log(`  title   ${hi.r.body.title}`);
  console.log(`  detail  ${hi.r.body.detail}`);

  console.log("\n== 4. Field level details ==");
  const bad = await call("POST", "/v2/bookings", { orchardId: "orc_12", crates: 6, deliverTo: "Jaipur" });
  console.log(`POST /v2/bookings  ${bad.status}  ${bad.body.code}  ${bad.body.title}`);
  for (const e of bad.body.errors) console.log(`  ${e.pointer.padEnd(13)}${e.code.padEnd(17)}${e.detail}`);

  console.log("\n== 5. A batch where some items fail ==");
  const batch = await call("POST", "/v2/bookings/batch", { items: [
    { orchardId: "orc_12", crates: 40, deliverTo: "Delhi" },
    { orchardId: "orc_14", crates: 60, deliverTo: "Kolkata" },
    { orchardId: "orc_12", crates: 50, deliverTo: "Mumbai" },
    { orchardId: "orc_12", crates: 5, deliverTo: "Lucknow" },
  ] });
  const s = batch.body.summary;
  console.log(`${batch.status}  total ${s.total}  succeeded ${s.succeeded}  failed ${s.failed}  ${batch.body.requestId}`);
  for (const r of batch.body.results) {
    const what = r.data ? r.data.id : `${r.problem.code}  ${r.problem.errors ? r.problem.errors[0].pointer : r.problem.detail}`;
    console.log(`  item ${r.index}  ${r.status}  ${what}`);
  }

  console.log("\n== 6. Retry hints ==");
  const declined = await pay("v2", "W_209", "en");
  for (let i = 0; i < 3; i++) await call("GET", "/v2/quotes?orchardId=orc_12");
  const limited = await call("GET", "/v2/quotes?orchardId=orc_12");
  bankUp = false;
  const down = await pay("v2", "W_210", "en");
  bankUp = true;
  for (const r of [declined, limited, down]) {
    const wait = r.headers.get("retry-after");
    const plan = r.body.retryable ? `wait ${wait} s from Retry-After then try again` : "do not repeat this request";
    console.log(`${r.body.code.padEnd(18)}${r.status}  retryable ${String(r.body.retryable).padEnd(7)}${plan}`);
  }

  console.log("\n== 7. The database times out ==");
  dbUp = false;
  const leak = await call("GET", "/v1/bookings/BK_5001");
  const safe = await call("GET", "/v2/bookings/BK_5001");
  dbUp = true;
  console.log(`v1 ${leak.status}  ${JSON.stringify(leak.body)}`);
  console.log(`v2 ${safe.status}  ${JSON.stringify(safe.body)}`);
  const leaky = /SELECT|\.internal|ETIMEDOUT/;
  for (const v of ["v1", "v2"]) console.log(`${v} replies that leak internals: ${seen[v].filter((t) => leaky.test(t)).length} of ${seen[v].length}`);

  console.log("\n== 8. Support searches the logs ==");
  console.log(`error log lines: ${logs.length}`);
  console.log(`search ${safe.body.requestId}`);
  console.log(JSON.stringify(logs.find((l) => l.requestId === safe.body.requestId)));

  server.close();
  server.closeAllConnections();
});
```

Save the file as error_responses.mjs and run `node error_responses.mjs` in a terminal.

```plaintext
== 1. Old app looks for the word balance ==
en  W_201  attempts 1  top up screen  gateway saw 1 decline
hi  W_202  attempts 4  retried a decline 3 times  gateway saw 4 declines and blocked the account

== 2. New app switches on the code ==
en  W_203  attempts 1  top up screen  gateway saw 1 decline
hi  W_204  attempts 1  top up screen  gateway saw 1 decline

== 3. One problem in full ==
HTTP/1.1 402 Payment Required
content-type: application/problem+json
content-language: en
x-request-id: req_0001
{
  "type": "https://docs.crateline.in/errors/insufficient-funds",
  "title": "Not enough balance",
  "status": 402,
  "detail": "Your bank declined ₹18,400 because the balance is low. No money was taken.",
  "instance": "/v2/payments/pay_7001",
  "code": "INSUFFICIENT_FUNDS",
  "retryable": false,
  "requestId": "req_0001"
}
hi reply  code INSUFFICIENT_FUNDS  content-language hi
  title   खाते में पैसे कम हैं
  detail  बैंक ने ₹18,400 का भुगतान रोक दिया क्योंकि खाते में पैसे कम हैं। कोई पैसा नहीं कटा।

== 4. Field level details ==
POST /v2/bookings  422  VALIDATION_FAILED  Some fields need attention
  #/crates     BELOW_MINIMUM    must be at least 10
  #/deliverTo  CITY_NOT_SERVED  Jaipur is not a city we deliver to

== 5. A batch where some items fail ==
207  total 4  succeeded 2  failed 2  req_0004
  item 0  201  BK_5001
  item 1  409  CRATES_SOLD_OUT  Orchard orc_14 has 40 crates left.
  item 2  201  BK_5002
  item 3  422  VALIDATION_FAILED  #/items/3/crates

== 6. Retry hints ==
PAYMENT_DECLINED  402  retryable false  do not repeat this request
RATE_LIMITED      429  retryable true   wait 30 s from Retry-After then try again
BANK_UNAVAILABLE  503  retryable true   wait 5 s from Retry-After then try again

== 7. The database times out ==
v1 500  {"error":"connect ETIMEDOUT pg-main.internal:5432","query":"SELECT * FROM bookings JOIN wholesalers USING (wholesaler_id) WHERE booking_id = 'BK_5001'"}
v2 500  {"type":"https://docs.crateline.in/errors/internal-error","title":"Something went wrong on our side","status":500,"detail":"Please try again later. Quote reference req_0011 if it keeps happening.","instance":"/v2/bookings/BK_5001","code":"INTERNAL_ERROR","retryable":false,"requestId":"req_0011"}
v1 replies that leak internals: 1 of 6
v2 replies that leak internals: 0 of 11

== 8. Support searches the logs ==
error log lines: 7
search req_0011
{"requestId":"req_0011","status":500,"code":"INTERNAL_ERROR","route":"GET /v2/bookings/BK_5001","cause":{"message":"connect ETIMEDOUT pg-main.internal:5432","sql":"SELECT * FROM bookings JOIN wholesalers USING (wholesaler_id) WHERE booking_id = 'BK_5001'"}}
```

Here is what each part of the code does.

1. **CATALOGUE.** Each code with its status and retryable flag and text per language.
2. **problem.** Builds the body and picks a language and adds Retry-After.
3. **bank and book.** Fake services that decline low balances and block repeat offenders.
4. **v1 and v2.** Old routes send a sentence or the raw database error while new routes use the helper.
5. **The server.** Tags each v2 request and keeps a thrown error's cause for the log only.
6. **oldApp and newApp.** One searches the message and the other switches on the code.

Notice that the Hindi phone made the old app send four declines and get blocked. The new app tried once in both languages. Only v1 leaked internals while the log line for req_0011 holds what the reply left out.

Try these changes yourself.

1. Add a Bengali title and detail for INSUFFICIENT_FUNDS and call it with Accept-Language bn.
2. Make the new app wait for the Retry-After seconds before its second try on BANK_UNAVAILABLE.
3. Change INSUFFICIENT_FUNDS from 402 to 422 and see that both apps still pick the same screen.

---

## 12. Common Mistakes

These mistakes turn every failure into a support ticket.

- Making clients search the message text to choose a screen.
- Sending one generic code such as BAD_REQUEST for every failure.
- Changing what a code means or reusing a retired one.
- Passing `err.message` or vendor errors straight to the client.
- Translating codes or field names along with the messages.
- Letting clients retry declined payments.

---

## 13. Interview Questions

Interviewers ask these to see whether you design for failure.

| Question | Short Answer |
|---|---|
| What should an error response contain? | A status and a stable code and a human message plus field details and a request id and a docs link. |
| What is RFC 9457? | The Problem Details standard with type and title and status and detail and instance. |
| Why add an error code when you have a status? | A 422 has many causes and the code names the exact one. |
| Why must a code never change its meaning? | Old app versions switch on it for years. |
| What must never appear in an error body? | Stack traces and SQL and internal host names. |
| How do you localise errors? | Translate title and detail by Accept-Language but never codes. |
| How do you report a batch with some failures? | 207 or 200 with a summary and a status per item. |
| How does a client know it may retry? | A retryable flag and Retry-After on 429 and 503. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- A good error has a correct status and a stable code and a human message.
- Field pointers and a request id and a docs link complete it.
- Problem Details gives a standard shape as application/problem+json.
- Codes live in a catalogue and their meanings never change.
- Translate messages but never codes or field names.
- Batches report a status per item and retry hints say when to retry.

The next lesson **Global Exception Handling** builds the one place in your server that turns every thrown error into these responses.
