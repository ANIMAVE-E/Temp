# Request Validation

*API Design › Request & Response Design*

Source: https://algorithmxlr8.io/api-design/request-validation

Your API receives bad input every day. It comes from typing mistakes and old app versions and spreadsheets and partner scripts. **Request validation** is the set of checks the server runs before it trusts any of it. Good validation stops junk at the door with a clear message. Weak validation lets it into the database where it breaks something days later.

![Four checks in order. A body that does not parse gets 400. Missing fields or wrong types or bad formats get 422 listing every bad field. Failed business rules get 422 or 409. Then the handler saves clean data](../images/request-validation/overview.png)

*Cheap checks first and database checks last.*

This lesson covers the layers of validation and why app checks never replace server checks. You will see schema libraries and rules for Indian phones and pincodes and PAN and GSTIN and IFSC. You will normalise input and collect every error and pick between 400 and 422. A story from Muzaffarnagar shows an import page that held back a week of payments.

---

## 1. Understanding the Words

These terms come up in every talk about bad input.

- **Validation:** Checking that input is well formed and allowed before the server acts on it.
- **Schema:** A description of the fields an endpoint accepts with a type and rules for each one.
- **Normalising:** Cleaning input into one standard form such as trimming spaces.
- **Format and range rules:** Patterns and limits such as six digits for a pincode or at least one bag.
- **Business rule:** A check that needs stored data such as whether a bank branch exists.
- **Field level error:** An error that names one field and says what is wrong with it.

> 💡 **Think of It Like This**
> 
> Think about sending money home by money order from a small post office. The clerk first checks that the paper is a money order form he can read. He looks for every box such as the payee and the amount. The pincode must have six digits and the amount must be within the limit for one form.
> 
> Last he opens his pincode book to see that the destination office exists. He reads past small letters and stray spaces. A good clerk circles every mistake in one go. A helper outside fills forms for villagers but the clerk still checks every form.
> 
> **Reading the form is parsing and finding each box is the shape check. Six digits and the amount limit are format and range rules. The pincode book is a database lookup for business rules. Reading past spaces is normalising and circling every mistake is collecting all errors. The helper outside is client side validation.**

---

## 2. Why the Server Must Check Everything

An app form can mark a bad pincode before the user taps Submit. That is good design but the API cannot know which client sent a request.

![A new app and an old app and an import page and an edited curl request all reach one API. It checks every request so the database keeps only clean rows](../images/request-validation/callers.png)

*The server is the one place every request must pass.*

- **Client Side Checks**: Instant feedback with no network call. Easy to skip and often stale in old builds.
- **Server Side Checks**: Run on every request from every caller. The only checks you can trust.

> **Golden Rule**
> 
> Validate on the client for comfort and on the server for truth. Never assume a check already happened upstream.

---

## 3. The Layers of Validation in Order

Each layer assumes the earlier ones passed and costs a little more than the one before.

| Layer | What It Checks | Example Failure | Status |
|---|---|---|---|
| 1. Parse | The bytes are valid JSON and the body is an object | A trailing comma | 400 |
| 2. Shape and types | Required fields are present with the right types | bags sent as the string "40" | 422 |
| 3. Formats and ranges | Patterns and lengths and limits and allowed values and cross field rules | A pincode with five digits | 422 |
| 4. Business rules | Facts that need stored data | An IFSC that no branch uses | 422 or 409 |

Layers 1 to 3 run in memory in microseconds. Layer 4 reads the database or calls another service so a request that fails early never costs a query.

Business rules usually live in service code and not in the schema. A clash with stored data such as a phone already registered gets 409. A value no stored data could make valid such as an unknown product gets 422.

---

## 4. Schema Based Validation

Hand written checks for every field grow long and drift apart. A schema library lets you declare rules once and returns a list of problems.

```typescript
import { z } from "zod";

const CreatePickup = z.object({
  supplierId: z.number().int().positive(),
  pickupDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  bags: z.number().int().min(1).max(400),
  grade: z.enum(["A", "B", "C"]),
  note: z.string().trim().max(200).optional(),
});

const result = CreatePickup.safeParse(req.body);
if (!result.success) return res.status(422).json({ errors: result.error.issues });
```

`safeParse` returns a result instead of raising an error. It collects every issue with a path to the field.

| Stack | Common Choice | Where the Rules Live |
|---|---|---|
| Node.js and TypeScript | Zod or Joi | A schema object next to the route |
| NestJS | class-validator | Decorators such as @IsInt and @Min on a DTO class |
| Python with FastAPI | Pydantic | Type hints and Field limits on a model |
| Java with Spring Boot | Bean Validation | Annotations such as @NotBlank and @Pattern |
| Any language | JSON Schema | A JSON document that OpenAPI also uses |

OpenAPI describes request bodies in JSON Schema. So one schema can drive the docs and the validator. Ajv checks JSON Schema in Node.js.

---

## 5. Rules for Real Indian Data

Indian identifiers follow known patterns. Keep each pattern in one shared module so every route agrees.

| Field | Rule After Normalising | Valid Example |
|---|---|---|
| Mobile | 10 digits and the first is 6 to 9 | 9837055621 |
| Pincode | 6 digits and the first is never 0 | 251001 |
| PAN | 5 letters then 4 digits then 1 letter | ABHPT4821K |
| GSTIN | State code and PAN and entity digit then Z and a check character | 09ABHPT4821K1Z7 |
| IFSC | 4 letter bank code then 0 then 6 branch characters | PUNB0123400 |
| Bank account | 9 to 18 digits kept as a string | 3201517700004821 |

```js
const PATTERNS = {
  mobile: /^[6-9]\d{9}$/,
  pincode: /^[1-9]\d{5}$/,
  pan: /^[A-Z]{5}\d{4}[A-Z]$/,
  gstin: /^\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$/,
  ifsc: /^[A-Z]{4}0[A-Z0-9]{6}$/,
};
```

- **Quantities** are whole numbers above zero with a sane ceiling such as 400 bags.
- **Dates** must be real calendar dates. A pickup date cannot be before today in India time.
- **Strings** need a length limit so a 5,000 character name is refused.
- **Enums** accept only listed values such as A or B or C for a grade.
- **Cross field rules** compare fields. A GSTIN must contain the PAN and an end date cannot precede the start.

A pattern proves only the shape. The last GSTIN character is a check character that catches most typos. Only a lookup in the RBI branch list proves an IFSC is real.

---

## 6. Normalise Before You Check

People type one value in many ways. Clean it into one form first and then check and store the clean form.

| Raw Input | Normalised | Step |
|---|---|---|
| " punb0123400 " | PUNB0123400 | Trim and uppercase |
| "+91 98370 55621" | 9837055621 | Drop spaces and the country code |
| " Sisauli.Unit@Example.IN " | sisauli.unit@example.in | Trim and lowercase |
| " b " | B | Trim and uppercase an enum |

Normalising also keeps uniqueness honest. Without it `098370 12345` and `9837012345` look like two phones. Keep it gentle. Trim and change case and strip formatting but never guess a missing digit.

---

## 7. Path and Query Parameters Need Checks Too

The body is not the only input. Anyone can edit a URL.

- Query and path values always arrive as text. Turn `?limit=20` into a number on purpose and refuse `?limit=abc`.
- Cap limits because `?limit=5000` can pull a huge table into memory.
- Check filters such as `?status=active` against the allowed list.
- Check path ids before the database sees them. With Mongoose an id like `abc` raises a cast error that often becomes a 500.
- Coerce text to numbers only in the URL. In a JSON body a quoted `"40"` is a client bug.

---

## 8. Collect Every Error and Name the Field

A row with six mistakes should hear about all six in one reply.

![Stopping at the first error reports one field per upload so the row is saved on upload 7. Collecting every error reports all six fields at once so it is saved on upload 2](../images/request-validation/all-errors.png)

*Seven uploads against two for the same row.*

Fail fast still has two good uses. Stop at layer 1 because a broken body has no fields to check. Skip business rules until format checks pass. Within a layer check every field.

```json
{
  "error": "validation_failed",
  "errors": [
    { "field": "phone", "in": "body", "message": "must be 10 digits starting with 6 to 9" },
    { "field": "items[2].bags", "in": "body", "message": "must be at least 1" }
  ]
}
```

A stable path such as `items[2].bags` lets an app show each message under the right input. Messages must never leak SQL or stack traces. The Error Response Design lesson builds the full format.

---

## 9. 400 or 422: Pick One Rule

Both codes are defensible. Mixing them by accident hurts because clients cannot write one handler.

| API or Framework | Unreadable Body | Invalid Field |
|---|---|---|
| GitHub REST API | 400 | 422 |
| FastAPI | 422 | 422 |
| Stripe | 400 | 400 |
| NestJS ValidationPipe | 400 | 400 |
| Spring Boot | 400 | 400 |

This course follows the GitHub style. 400 means the server could not read the request. 422 means it read the request and a value broke a rule. Sending 400 for everything is also fine when the docs say so.

---

## 10. A Real Story: The Import That Held Back a Week of Payments

Muzaffarnagar in western Uttar Pradesh has one of the largest jaggery markets in Asia. Each winter thousands of small units boil cane juice into jaggery blocks.

A startup there bought jaggery from 1,400 units and sold it to wholesalers across North India. Founder Ombir Baliyan paid every unit by bank transfer each Saturday so they could pay cane farmers on time. Developer Farheen Zaidi built the API and the Android app for field agents.

The app checked everything on its registration screen. The API checked only that each field was present because the app was its only caller.

In November agents had to register 600 new units in two weeks. Another developer built a spreadsheet import page that posted each row to `POST /suppliers`. It had no checks because he assumed the API had them. IFSC codes carried spaces and small letters. Phones carried +91 or a leading zero. Excel had turned long account numbers into text like 3.20152E+15. Every row was saved.

On the first Saturday the bank rejected 173 of 1,920 rows in the payout file. ₹68 lakh stayed stuck over the weekend and two units stopped buying cane for three days.

![Nobody checked 600 imported rows. With only presence checks IFSC codes with spaces and accounts like 3.20152E+15 were saved. Then 173 of 1,920 payout rows bounced and ₹68 lakh was stuck](../images/request-validation/story.png)

*Each side believed the other one checked.*

Farheen moved every rule to the server that week.

> 💡 **Step by Step**
> 
> - One schema on the server guarded `POST /suppliers` for the app and the import page alike.
> - Input was normalised first. IFSC and PAN were trimmed and uppercased and phones lost spaces and +91.
> - Format rules covered phones and pincodes and PAN and IFSC and account numbers kept as strings.
> - A last layer looked up each IFSC in the RBI branch list and refused phones already registered.
> - Her first version stopped at the first error and one row came back four times. She switched to returning every error with the field and row number.
> - She ran the checks over all 2,000 stored suppliers and agents collected fresh bank details from 214 units.

The stuck money reached every unit by Tuesday. For the rest of the season the Saturday file went through with zero rejected rows.

---

## 11. Build a Layered Validator in Node.js

This demo runs a small supplier API with a home made schema checker. Today is fixed at 20 November 2026 so the output never changes.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const TODAY = "2026-11-20";
const BRANCHES = new Set(["PUNB0123400", "SBIN0001727", "BARB0MUZAFF"]);
const suppliers = new Map([[1, { id: 1, name: "Charthawal Jaggery Unit", phone: "9837012345" }]]);
let nextId = 2;
let dbReads = 0;

const GSTIN_CHARS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
const gstinCheckChar = (g) => {
  let sum = 0;
  for (let i = 0; i < 14; i++) {
    const product = GSTIN_CHARS.indexOf(g[i]) * (i % 2 ? 2 : 1);
    sum += Math.floor(product / 36) + (product % 36);
  }
  return GSTIN_CHARS[(36 - (sum % 36)) % 36];
};
const realDate = (v) => !Number.isNaN(Date.parse(`${v}T00:00:00Z`)) && new Date(`${v}T00:00:00Z`).toISOString().slice(0, 10) === v;

const SUPPLIER = {
  name: { type: "string", required: true, minLength: 3, maxLength: 60 },
  phone: { type: "string", required: true, phone: true, pattern: /^[6-9]\d{9}$/, hint: "10 digits starting with 6 to 9" },
  pincode: { type: "string", required: true, pattern: /^[1-9]\d{5}$/, hint: "6 digits not starting with 0" },
  ifsc: { type: "string", required: true, upper: true, pattern: /^[A-Z]{4}0[A-Z0-9]{6}$/, hint: "4 letters then 0 then 6 letters or digits" },
  accountNumber: { type: "string", required: true, pattern: /^\d{9,18}$/, hint: "9 to 18 digits sent as a string" },
  pan: { type: "string", required: true, upper: true, pattern: /^[A-Z]{5}\d{4}[A-Z]$/, hint: "5 letters then 4 digits then 1 letter" },
  gstin: {
    type: "string", upper: true, pattern: /^\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$/, hint: "15 characters in the GSTIN pattern",
    test: (v, all) => (gstinCheckChar(v) !== v[14] ? "has a wrong check character" : all.pan && v.slice(2, 12) !== all.pan ? "must contain the same PAN" : null),
  },
  email: { type: "string", lower: true, maxLength: 120, pattern: /^[^\s@]+@[^\s@]+\.[a-z]{2,}$/, hint: "a valid email address" },
};

const PICKUP = {
  supplierId: { type: "integer", required: true, min: 1 },
  pickupDate: { type: "string", required: true, pattern: /^\d{4}-\d{2}-\d{2}$/, hint: "a date like 2026-11-25", test: (v) => (!realDate(v) ? "is not a real date" : v < TODAY ? `cannot be before ${TODAY}` : null) },
  bags: { type: "integer", required: true, min: 1, max: 400 },
  grade: { type: "string", required: true, upper: true, oneOf: ["A", "B", "C"] },
};

const LIST_QUERY = {
  limit: { type: "integer", min: 1, max: 100 },
  status: { type: "string", lower: true, oneOf: ["active", "paused"] },
};

const normalise = (rule, value, where) => {
  if (typeof value !== "string") return value;
  let v = value.trim();
  if (rule.upper) v = v.toUpperCase();
  if (rule.lower) v = v.toLowerCase();
  if (rule.phone) v = v.replace(/[\s-]/g, "").replace(/^(\+91|91|0)(?=\d{10}$)/, "");
  if (rule.type === "integer" && where !== "body" && /^-?\d+$/.test(v)) return Number(v);
  return v;
};

const typeOk = (rule, v) => (rule.type === "integer" ? Number.isInteger(v) : typeof v === rule.type);

const problem = (rule, v, data) => {
  if (!typeOk(rule, v)) return `must be ${rule.type === "integer" ? "a whole number" : `a ${rule.type}`}`;
  if (rule.minLength && (v.length < rule.minLength || v.length > rule.maxLength)) return `must be ${rule.minLength} to ${rule.maxLength} characters`;
  if (rule.maxLength && v.length > rule.maxLength) return `must be at most ${rule.maxLength} characters`;
  if (rule.pattern && !rule.pattern.test(v)) return `must be ${rule.hint}`;
  if (rule.min !== undefined && v < rule.min) return `must be at least ${rule.min}`;
  if (rule.max !== undefined && v > rule.max) return `must be at most ${rule.max}`;
  if (rule.oneOf && !rule.oneOf.includes(v)) return `must be one of ${rule.oneOf.join(" or ")}`;
  return rule.test ? rule.test(v, data) : null;
};

const check = (schema, input, where, { firstOnly = false } = {}) => {
  const errors = [];
  const data = {};
  for (const [field, rule] of Object.entries(schema)) {
    if (input[field] === undefined || input[field] === null || input[field] === "") {
      if (rule.required) errors.push({ field, in: where, message: "is required" });
      continue;
    }
    const v = normalise(rule, input[field], where);
    const message = problem(rule, v, data);
    if (message) errors.push({ field, in: where, message });
    else data[field] = v;
    if (firstOnly && errors.length) break;
  }
  return { data, errors };
};

const send = (res, status, body) => {
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(body));
};
const invalid = (res, errors) => send(res, 422, { error: "validation_failed", errors });

const createSupplier = (res, body) => {
  const { data, errors } = check(SUPPLIER, body, "body");
  if (errors.length) return invalid(res, errors);
  dbReads++;
  if (!BRANCHES.has(data.ifsc)) return invalid(res, [{ field: "ifsc", in: "body", message: "is not a known bank branch" }]);
  dbReads++;
  const owner = [...suppliers.values()].find((s) => s.phone === data.phone);
  if (owner) return send(res, 409, { error: "conflict", errors: [{ field: "phone", in: "body", message: `is already registered to supplier ${owner.id}` }] });
  const saved = { id: nextId++, ...data };
  suppliers.set(saved.id, saved);
  send(res, 201, saved);
};

const createPickup = (res, body) => {
  const { data, errors } = check(PICKUP, body, "body");
  if (errors.length) return invalid(res, errors);
  dbReads++;
  if (!suppliers.has(data.supplierId)) return invalid(res, [{ field: "supplierId", in: "body", message: "has no supplier with this id" }]);
  send(res, 201, { pickupId: 9001, ...data });
};

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, "http://local");
  let raw = "";
  for await (const chunk of req) raw += chunk;
  if (req.method === "POST") {
    let body;
    try {
      body = JSON.parse(raw);
    } catch {
      return send(res, 400, { error: "invalid_json", message: "Body is not valid JSON" });
    }
    if (body === null || typeof body !== "object" || Array.isArray(body)) return send(res, 400, { error: "invalid_body", message: "Body must be a JSON object" });
    if (url.pathname === "/suppliers") return createSupplier(res, body);
    if (url.pathname === "/pickups") return createPickup(res, body);
  }
  if (req.method === "GET" && url.pathname === "/suppliers") {
    const { data, errors } = check(LIST_QUERY, Object.fromEntries(url.searchParams), "query");
    if (errors.length) return invalid(res, errors);
    const limit = data.limit ?? 20;
    return send(res, 200, { limit, count: Math.min(limit, suppliers.size) });
  }
  const match = url.pathname.match(/^\/suppliers\/([^/]+)$/);
  if (req.method === "GET" && match) {
    const { data, errors } = check({ id: { type: "integer", required: true, min: 1 } }, { id: match[1] }, "path");
    if (errors.length) return invalid(res, errors);
    dbReads++;
    const found = suppliers.get(data.id);
    return found ? send(res, 200, found) : send(res, 404, { error: "not_found" });
  }
  send(res, 404, { error: "not_found" });
});

await new Promise((resolve) => server.listen(0, resolve));
const base = `http://127.0.0.1:${server.address().port}`;

const call = async (method, path, body) => {
  const res = await fetch(base + path, { method, headers: { "Content-Type": "application/json" }, body: typeof body === "string" ? body : body && JSON.stringify(body) });
  return { status: res.status, json: await res.json() };
};
const show = (label, { status, json }) => {
  console.log(`${label.padEnd(42)}${status}`);
  for (const e of json.errors ?? []) console.log(`  ${`${e.in}.${e.field}`.padEnd(22)}${e.message}`);
};

const goodRow = { name: "  Sisauli Jaggery Unit ", phone: "+91 98370 55621", pincode: " 251001", ifsc: " punb0123400 ", accountNumber: "3201517700004821", pan: "abhpt4821k", gstin: "09abhpt4821k1z7", email: " Sisauli.Unit@Example.IN " };
const badRow = { name: "Ab", phone: "98370 5562", pincode: "25100", ifsc: "PUNB123400", accountNumber: "3.20152E+15", pan: "ABHPT4821K", gstin: "09ABHPT4822K1Z6" };

console.log("== 1. Parse the body ==");
for (const raw of ['{"name":"Sisauli",}', "[1,2]"]) {
  const r = await call("POST", "/suppliers", raw);
  console.log(`${raw.padEnd(42)}${r.status} ${r.json.error}`);
}

console.log("\n== 2. A messy spreadsheet row is normalised then passes ==");
const created = await call("POST", "/suppliers", goodRow);
console.log(created.status);
for (const k of ["id", "name", "phone", "pincode", "ifsc", "pan", "gstin", "email"]) console.log(`  ${k.padEnd(10)}${JSON.stringify(created.json[k])}`);

console.log("\n== 3. One bad row and two ways to report it ==");
console.log(`${"stop at the first error".padEnd(42)}${check(SUPPLIER, badRow, "body", { firstOnly: true }).errors.length} error`);
show("collect every error", await call("POST", "/suppliers", badRow));
console.log(`${"database reads so far".padEnd(42)}${dbReads}`);

console.log("\n== 4. Business rules run last and need the database ==");
show("valid IFSC shape but unknown branch", await call("POST", "/suppliers", { ...goodRow, phone: "9411022334", ifsc: "UTIB0000999" }));
show("phone already used", await call("POST", "/suppliers", { ...goodRow, phone: "098370 12345" }));
console.log(`${"database reads so far".padEnd(42)}${dbReads}`);

console.log("\n== 5. Dates and quantities and allowed values ==");
show("pickup with three mistakes", await call("POST", "/pickups", { supplierId: 2, pickupDate: "2026-11-18", bags: 0, grade: "D" }));
show("pickup with an impossible date", await call("POST", "/pickups", { supplierId: 2, pickupDate: "2026-02-30", bags: "40", grade: "a" }));
const pickup = await call("POST", "/pickups", { supplierId: 2, pickupDate: "2026-11-25", bags: 120, grade: " b " });
console.log(`${"good pickup".padEnd(42)}${pickup.status} ${JSON.stringify(pickup.json)}`);

console.log("\n== 6. Query and path parameters ==");
const badQuery = await call("GET", "/suppliers?limit=5000&status=deleted");
console.log(`${"GET /suppliers?limit=5000&status=deleted".padEnd(42)}${badQuery.status}`);
console.log(`  ${JSON.stringify(badQuery.json)}`);
const okQuery = await call("GET", "/suppliers?limit=2&status=Active");
console.log(`${"GET /suppliers?limit=2&status=Active".padEnd(42)}${okQuery.status} ${JSON.stringify(okQuery.json)}`);
show("GET /suppliers/abc", await call("GET", "/suppliers/abc"));
const one = await call("GET", "/suppliers/2");
console.log(`${"GET /suppliers/2".padEnd(42)}${one.status} ${one.json.name}`);
console.log(`${"database reads in total".padEnd(42)}${dbReads}`);

server.close();
```

Save the file as request_validation.mjs and run `node request_validation.mjs` in a terminal.

```plaintext
== 1. Parse the body ==
{"name":"Sisauli",}                       400 invalid_json
[1,2]                                     400 invalid_body

== 2. A messy spreadsheet row is normalised then passes ==
201
  id        2
  name      "Sisauli Jaggery Unit"
  phone     "9837055621"
  pincode   "251001"
  ifsc      "PUNB0123400"
  pan       "ABHPT4821K"
  gstin     "09ABHPT4821K1Z7"
  email     "sisauli.unit@example.in"

== 3. One bad row and two ways to report it ==
stop at the first error                   1 error
collect every error                       422
  body.name             must be 3 to 60 characters
  body.phone            must be 10 digits starting with 6 to 9
  body.pincode          must be 6 digits not starting with 0
  body.ifsc             must be 4 letters then 0 then 6 letters or digits
  body.accountNumber    must be 9 to 18 digits sent as a string
  body.gstin            must contain the same PAN
database reads so far                     2

== 4. Business rules run last and need the database ==
valid IFSC shape but unknown branch       422
  body.ifsc             is not a known bank branch
phone already used                        409
  body.phone            is already registered to supplier 1
database reads so far                     5

== 5. Dates and quantities and allowed values ==
pickup with three mistakes                422
  body.pickupDate       cannot be before 2026-11-20
  body.bags             must be at least 1
  body.grade            must be one of A or B or C
pickup with an impossible date            422
  body.pickupDate       is not a real date
  body.bags             must be a whole number
good pickup                               201 {"pickupId":9001,"supplierId":2,"pickupDate":"2026-11-25","bags":120,"grade":"B"}

== 6. Query and path parameters ==
GET /suppliers?limit=5000&status=deleted  422
  {"error":"validation_failed","errors":[{"field":"limit","in":"query","message":"must be at most 100"},{"field":"status","in":"query","message":"must be one of active or paused"}]}
GET /suppliers?limit=2&status=Active      200 {"limit":2,"count":2}
GET /suppliers/abc                        422
  path.id               must be a whole number
GET /suppliers/2                          200 Sisauli Jaggery Unit
database reads in total                   7
```

Here is what each part of the code does.

1. **SUPPLIER and PICKUP and LIST_QUERY.** Schemas with a type and pattern and limits per field. The GSTIN rule also tests the check character and the PAN.
2. **normalise.** Trims and changes case and cleans phones. It turns text into numbers only for query and path values.
3. **problem.** Runs the rules for one field in order and returns the first message.
4. **check.** Visits every field and collects all errors. The firstOnly option stops early for comparison.
5. **createSupplier and createPickup.** Run business rules only after the schema passes and count each read.
6. **The server.** Answers 400 for an unreadable body and 422 for broken rules and 409 for a taken phone.

Notice that the messy row in part 2 was stored in clean form. The bad row in part 3 got six errors in one reply and cost no reads. The phone `098370 12345` matched supplier 1 only because both sides were normalised.

Try these changes yourself.

1. Add an optional note to PICKUP with a 200 character limit and send 300 characters.
2. Add from and to query dates and refuse a range longer than 31 days.
3. Pass firstOnly inside createSupplier and count the calls needed to fix the bad row.

---

## 12. Common Mistakes

These mistakes let bad input in or make good input painful.

- Trusting the app and checking only presence on the server.
- Stopping at the first error so users fix one field per attempt.
- Checking before normalising so a trailing space fails a good IFSC.
- Storing account numbers as numbers so leading zeros and long digits vanish.
- Running database lookups before cheap format checks.
- Treating validation as attack protection. Input Sanitization in Module 9 covers that.

---

## 13. Interview Questions

Interviewers use these to see whether you trust input too easily.

| Question | Short Answer |
|---|---|
| Why is client side validation not enough? | Old apps and scripts and edited requests reach the API without it. |
| In what order should validation run? | Parse and then shape and types. Then formats and ranges and last the database rules. |
| When do you send 400 and when 422? | 400 when the request cannot be read. 422 when it reads fine but a value breaks a rule. Use one policy everywhere. |
| Should a validator stop at the first error? | No. Return every field error at once. Do skip database rules when format checks fail. |
| How do you validate an Indian mobile number? | Strip spaces and +91 or a leading 0. Then require 10 digits starting with 6 to 9. |
| Where does a duplicate phone check belong? | In the last layer after schema checks. It answers 409. |
| Why normalise before validating? | So one value has one form for every check and lookup. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- The server validates every request because any client can skip its own checks.
- Parse first and then check shape and formats and finally business rules.
- Schema libraries declare rules once and return every problem.
- Normalise first and keep phones and account numbers as strings.
- Check path and query values as well as the body.
- Return field level errors with 400 for unreadable input and 422 for broken rules.

The next lesson **Standard Response Structure** gives every reply from your API one predictable shape.
