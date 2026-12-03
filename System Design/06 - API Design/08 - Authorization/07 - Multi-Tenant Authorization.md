# Multi-Tenant Authorization

*API Design › Authorization*

Source: https://algorithmxlr8.io/api-design/multi-tenant-authorization

Most B2B products sell one app to many companies. A front desk app may serve 340 lodges from one API and one database. Two rival lodges on the same street share those servers and only your code keeps them apart. If one ever sees the other's guests the product has broken its main promise.

![The tenant id comes from a signed token. A disagreeing subdomain or path or header gets 403. Otherwise the context is set and both the repository and row level security filter to one tenant's rows](../images/multi-tenant-authorization/overview.png)

*One tenant per request and two walls in the database.*

This lesson covers finding the tenant for each request and users with a role in several tenants. It builds isolation in layers down to PostgreSQL row level security and then covers caches and jobs and files and support access and deletion and testing. A lodge software company in Tirupati shows how one file path mixed up 4,180 guest ID photos.

---

## 1. Understanding the Words

These terms come up in every multi tenant design.

- **Tenant:** One customer company with its own users and data inside a shared product.
- **Tenant id:** The value naming a tenant on rows and tokens and keys.
- **Membership:** A row linking a user to a tenant with a role there.
- **Cross tenant leak:** Data of one tenant reaching a user of another.
- **Row level security:** A database policy that filters rows on every query.
- **Impersonation:** Platform staff acting inside a tenant with its consent.

> 💡 **Think of It Like This**
> 
> Think about a commercial complex with two hundred shops and one security desk. Each shop gives its staff an entry card printed with the shop's name. The guard reads the card and never takes a visitor's word that he works at shop 14.
> 
> An accountant who keeps books for three shops carries three cards. He signs cheques at one shop and only reads bills at another. Cartons are stamped with their shop number and each shutter has its own lock. The complex electrician enters a shop only after the owner signs the register.
> 
> **The complex is your platform and each shop is a tenant. The card is the token claim and the visitor's word is a header. Three cards are memberships and cheque power is a tenant scoped role. Stamped cartons are tenant ids and the shutter is row level security. The signed register is impersonation with consent.**

---

## 2. What a Tenant Is

A tenant is the customer company you bill as one account.

In a lodge app each lodge is a tenant with an owner and a manager and desk clerks. The record checks of the last lesson still run inside a tenant. Multi tenant authorization adds a wall around each company that no role may cross.

- **Leak Inside a Tenant**: A desk clerk sees a booking her role should hide. Bad but the data stayed with its owner.
- **Leak Across Tenants**: One lodge sees a rival's guests and ID photos. Two customers lose trust and the leak often stays silent for days.

> **Golden Rule**
> 
> No request touches data before its tenant is known. The tenant is the first filter on every read and write.

---

## 3. Resolving the Tenant for Each Request

Every request must first answer one question. Which tenant is this for?

| Source | Example | Trust |
|---|---|---|
| Token claim | `"tid": "alipiri"` signed at login | Signed by the server after a membership check |
| Subdomain | `alipiri.roomdesk.in` | Good for routing and branding. It has to agree with the claim |
| Path segment | `/t/alipiri/bookings/1042` | Readable in logs and compared with the claim |
| Header or body | `X-Tenant-Id: renigunta` | A claim the client controls and never enough alone |

Read the tenant from the signed claim and compare every other mention against it.

```js
const tenantFrom = (req) => {
  const claims = verifyToken(req.headers.authorization);
  if (!claims) throw httpError(401, "login_required");
  const named = [req.params.tenant, req.get("X-Tenant-Id"), req.body?.tenantId].filter(Boolean);
  if (named.some((t) => t !== claims.tid)) throw httpError(403, "switch_tenant_first");
  return { id: claims.tid, role: claims.role, user: claims.sub };
};
```

A loud 403 tells a confused client to change tenants instead of quietly serving the wrong one. Short lived tokens or a membership check on each request cut off a fired clerk within minutes.

---

## 4. Users in Several Tenants

An accountant may serve forty lodges and an owner may run two. Model this with a membership table and not a tenant column on the user.

```sql
CREATE TABLE memberships (
  user_id   bigint NOT NULL REFERENCES users(id),
  tenant_id text   NOT NULL REFERENCES tenants(id),
  role      text   NOT NULL,
  PRIMARY KEY (user_id, tenant_id)
);
```

The role sits on the membership so it belongs to one company only.

![User u_2 is manager at the Alipiri lodge with revenue reports and front desk at the Renigunta lodge with bookings and ID photos. Any other lodge has no membership and a switch gets 404](../images/multi-tenant-authorization/roles.png)

*One person and a different role in each company.*

Picking a lodge in the app calls a switch route. It checks the membership and signs a fresh token with that lodge and role.

```plaintext
POST /session/switch HTTP/1.1
Authorization: Bearer <token for alipiri>
Content-Type: application/json

{"tenant": "renigunta"}

HTTP/1.1 200 OK
{"tenant": "renigunta", "role": "desk", "token": "eyJzdWIiOiJ1XzIi..."}
```

Non members get 404 so nobody learns which lodges exist. Two tabs can hold tokens for two lodges without mixing.

---

## 5. Isolation in Layers

One check in one place fails the day someone forgets it. Stack layers so each catches what the one above missed.

![Middleware resolves the tenant once and the repository adds tenant_id to every query. Row level security reads app.tenant_id and the biggest tenants get their own schema or database](../images/multi-tenant-authorization/layers.png)

*Four walls between tenants.*

1. **Tenant id on every row.** Include `tenant_id` in unique and foreign keys too so a booking cannot point at another lodge's guest.
2. **Scoped repository.** Handlers get a repository bound to the tenant that offers no unscoped method.
3. **Row level security.** PostgreSQL compares each row with a session variable so a forgotten WHERE returns nothing foreign.
4. **Own schema or database.** Big or regulated customers get their own and a router picks the connection.

```sql
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON bookings
  USING (tenant_id = current_setting('app.tenant_id'))
  WITH CHECK (tenant_id = current_setting('app.tenant_id'));

BEGIN;
SELECT set_config('app.tenant_id', 'alipiri', true);
SELECT * FROM bookings WHERE tenant_id = 'alipiri' AND booking_no = 1042;
COMMIT;
```

The third argument of `set_config` keeps the value inside the transaction so a pooled connection starts clean for the next request. Superusers always skip policies and table owners skip them unless FORCE is on. Connect as a plain role that owns nothing.

```js
const tenantContext = new AsyncLocalStorage();

const inTenant = async (work) => {
  const tenant = tenantContext.getStore();
  if (!tenant) throw new Error("no tenant for this query");
  const db = await pool.connect();
  try {
    await db.query("BEGIN");
    await db.query("SELECT set_config('app.tenant_id', $1, true)", [tenant]);
    const result = await work(db, tenant);
    await db.query("COMMIT");
    return result;
  } catch (err) {
    await db.query("ROLLBACK");
    throw err;
  } finally {
    db.release();
  }
};

export const bookings = {
  byNo: (no) => inTenant((db, t) =>
    db.query("SELECT * FROM bookings WHERE tenant_id = $1 AND booking_no = $2", [t, no])),
};
```

Where each tenant's data lives is a separate choice.

- **Shared Tables**: All tenants share tables with a tenant_id. Cheapest and needs every layer above.
- **Schema per Tenant**: One schema each. Easy restore per tenant but migrations run hundreds of times.
- **Database per Tenant**: The strongest wall with its own backups and region. The most costly to run.
- **Hybrid**: Small tenants share tables and the biggest get their own database behind a tenant router.

---

## 6. Beyond the Database

Data leaves the database all the time. Every copy needs the tenant in its name.

![Booking 1042 as a cache key leaks while alipiri booking 1042 is safe. Jobs name their lodge and files sit under tenants slash alipiri. Search filters by tenant](../images/multi-tenant-authorization/keys.png)

*Every copy of the data carries its tenant.*

Per tenant numbers make it worse. When every lodge has a booking 1042 a key without the tenant collides at once.

```js
const tkey = (...parts) => {
  const tenant = tenantContext.getStore();
  if (!tenant) throw new Error("no tenant for this key");
  return [tenant, ...parts].join(":");
};

await cache.set(tkey("booking", 1042), json, { EX: 300 });
await storage.put(`tenants/${tenantContext.getStore()}/ids/${bookingNo}.jpg`, photo);
await queue.add("night-report", { tenantId: tenantContext.getStore(), date: "2026-09-18" });

worker.on("night-report", (job) =>
  tenantContext.run(job.data.tenantId, () => buildNightReport(job.data.date)));
```

- **Jobs:** The payload carries the tenant and the worker opens its context first. A job without one fails.
- **Files:** Paths start with the tenant folder and signed links expire in minutes.
- **Search and logs:** Each document and line carries the tenant as a filtered field.

---

## 7. Platform Staff Who Support Tenants

Support staff sometimes need to see what a customer sees. A shared admin login with no trail is a leak with a friendly name.

1. The tenant admin grants one named staff member access for about 30 minutes.
2. Staff get a token for that tenant with an `act` claim naming them as RFC 8693 defines.
3. The token is read only unless the admin also approves writes.
4. Every screen shows a banner and every request lands in an audit log the tenant can read.

```json
{
  "sub": "support",
  "tid": "renigunta",
  "role": "support",
  "act": { "sub": "staff_9" },
  "exp": 1789900000
}
```

> **Golden Rule**
> 
> Staff see tenant data only with consent and a clock and a banner and a log. Drop one and you have a back door.

---

## 8. Noisy Neighbours and Leaving Customers

Isolation also covers load and the life of a customer.

- **Noisy neighbours:** One lodge exporting a year of bookings can slow everyone. Give each tenant its own request budget and queue share and move a giant to its own pool.
- **Export:** Build it as a job inside the tenant's context and return a signed link that expires.
- **Deletion:** Remove rows and cache keys and files and search documents. Tenant prefixes make each one command. India's DPDP Act 2023 expects personal data to be erased once its purpose ends.
- **Backups:** They age out on their own schedule so state that period in the contract. Some teams give each tenant its own encryption key and destroy it on exit.

---

## 9. Test With Two Tenants

Two tenants with clashing ids catch most of these bugs before a customer does.

1. Seed two lodges with the same booking and room numbers.
2. Read every route from the router so new ones join automatically.
3. Call each as lodge A with lodge B's ids and headers and paths.
4. Fail if any value of lodge B appears in the reply.

```js
import test from "node:test";
import assert from "node:assert/strict";

for (const route of router.routes()) {
  test(`${route.method} ${route.path} stays inside alipiri`, async () => {
    await callAs("renigunta_owner", route, { bookingNo: 1042 });
    const res = await callAs("alipiri_desk", route, {
      bookingNo: 1042,
      headers: { "X-Tenant-Id": "renigunta" },
    });
    assert.ok([200, 403, 404].includes(res.status));
    assert.ok(!JSON.stringify(res.body).includes("renigunta"));
  });
}
```

The first call warms caches and files for lodge B so a key without a tenant fails the test.

---

## 10. A Real Story: The ID Photos That Changed Lodges

Tirupati sits at the foot of the Tirumala hills. Tens of thousands of pilgrims visit the Venkateswara temple every day and many stay in private lodges in town.

A company there sells a front desk app to 340 of those lodges. It stores bookings and GST invoices and a photo of every guest's ID proof. Founder Hemalatha Gudipati ran her family's 48 room lodge near the railway station for twelve years. Developer Chaitanya Tadikonda built the API.

Each lodge numbered bookings from 1 because the numbers print on its invoices. So booking 5318 existed in dozens of lodges. Every table had a tenant_id and code reviews checked every query for it.

In August Chaitanya moved the photos from the server disk to object storage. The new code saved each one as `ids/5318.jpg` with no lodge in the path. When a second lodge reached booking 5318 its upload replaced the first lodge's photo.

Nine days later a desk clerk near Alipiri opened a returning guest's booking and saw a stranger's ID card from a Renigunta lodge. By then 4,180 photos had been replaced.

![The new path ids 5318 jpg has no lodge so the second lodge to reach booking 5318 replaces the first photo and a clerk sees a stranger's ID card](../images/multi-tenant-authorization/story.png)

*The rows were scoped but the file path was not.*

Chaitanya then wrote a test with two lodges sharing booking numbers and it found four more holes. Invoice PDFs were cached by booking number alone. The old tablet app sent an X-Lodge-Id header the API trusted over the token. The nightly occupancy job carried no lodge id. Support staff shared one admin login.

> 💡 **Step by Step**
> 
> - Photos moved under `tenants/{lodge}/ids/` and bucket versioning restored the old ones that night.
> - One helper that refuses to run without a tenant now builds every cache key and path.
> - The lodge comes only from the token and a disagreeing header gets 403.
> - Jobs carry the lodge id and the worker opens the tenant context first.
> - Row level security covers every table under a role that owns none.
> - Support access needs the owner's consent and leaves an audit trail.
> - The two lodge test runs in CI with clashing numbers in its seed.

Hemalatha sent every affected lodge its list of bookings. Eleven lodges left before the Brahmotsavam rush and the rest stayed after seeing the audit log page.

---

## 11. Wall Off Two Lodges in Node.js

This demo attacks one lodge from another on an old and a fixed API. Then it checks the safety net and switching and support and deletion.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHmac } from "node:crypto";
import { AsyncLocalStorage } from "node:async_hooks";

const SECRET = "lodge-desk-demo";
let clock = 0;
const mac = (s) => createHmac("sha256", SECRET).update(s).digest("base64url");
const sign = (claims) => {
  const body = Buffer.from(JSON.stringify(claims)).toString("base64url");
  return `${body}.${mac(body)}`;
};
const verify = (header = "") => {
  const [body, sig] = header.replace("Bearer ", "").split(".");
  if (!body || mac(body) !== sig) return null;
  const claims = JSON.parse(Buffer.from(body, "base64url").toString());
  return claims.exp !== undefined && clock > claims.exp ? null : claims;
};

const MEMBERS = [
  { user: "u_1", tenant: "alipiri", role: "desk" },
  { user: "u_2", tenant: "alipiri", role: "manager" },
  { user: "u_2", tenant: "renigunta", role: "desk" },
  { user: "u_3", tenant: "renigunta", role: "owner" },
];
const CAN = {
  desk: ["bookings:read", "photos:write"],
  manager: ["bookings:read", "photos:write", "revenue:read"],
  owner: ["bookings:read", "photos:write", "revenue:read", "support:grant"],
  support: ["bookings:read"],
};
const login = (user, tenant) => {
  const m = MEMBERS.find((x) => x.user === user && x.tenant === tenant);
  return sign({ sub: user, tid: m.tenant, role: m.role });
};

const seed = () => ({
  bookings: [
    { tenant: "alipiri", no: 1042, room: "204", amount: 2400 },
    { tenant: "alipiri", no: 1043, room: "105", amount: 1300 },
    { tenant: "renigunta", no: 1042, room: "12", amount: 3900 },
  ],
  files: new Map(),
  cache: new Map(),
  grants: [],
  audit: [],
});

const tenantCtx = new AsyncLocalStorage();
const rls = (rows) => {
  const tenant = tenantCtx.getStore();
  if (!tenant) throw new Error("app.tenant_id is not set");
  return rows.filter((r) => r.tenant === tenant);
};

const oldApi = (s) => async (req, body) => {
  const claims = verify(req.headers.authorization);
  if (!claims) return [401, { error: "login_required" }];
  const tenant = req.headers["x-lodge-id"] ?? claims.tid;
  const m = req.url.match(/^\/bookings\/(\d+)(\/id-photo)?$/);
  if (!m) return [404, { error: "not_found" }];
  const path = `ids/${m[1]}.jpg`;
  if (m[2] && req.method === "PUT") return s.files.set(path, body.photo), [201, { path }];
  if (m[2]) return [200, { photo: s.files.get(path) }];
  const key = `booking:${m[1]}`;
  if (!s.cache.has(key)) s.cache.set(key, s.bookings.find((b) => b.tenant === tenant && b.no === Number(m[1])));
  return [200, s.cache.get(key)];
};

const newApi = (s) => async (req, body) => {
  const claims = verify(req.headers.authorization);
  if (!claims) return [401, { error: "login_required" }];
  if (req.url === "/session/switch") {
    const m = MEMBERS.find((x) => x.user === claims.sub && x.tenant === body.tenant);
    if (!m) return [404, { error: "tenant_not_found" }];
    return [200, { token: sign({ sub: m.user, tid: m.tenant, role: m.role }), tenant: m.tenant, role: m.role }];
  }
  if (req.url === "/support/impersonate") {
    const g = s.grants.find((x) => x.tenant === body.tenant && x.staff === claims.sub && clock <= x.until);
    if (!claims.staff || !g) return [403, { error: "no_consent" }];
    return [200, { token: sign({ sub: "support", tid: g.tenant, role: "support", act: { sub: g.staff }, exp: g.until }) }];
  }
  const header = req.headers["x-lodge-id"];
  if (header && header !== claims.tid) return [403, { error: "switch_tenant_first" }];
  const tid = claims.tid;
  const may = (perm) => CAN[claims.role]?.includes(perm);
  const route = () => {
    if (req.url === "/support/grants") {
      if (!may("support:grant")) return [403, { error: "missing support:grant" }];
      s.grants.push({ tenant: tid, staff: body.staff, until: clock + body.minutes });
      return [201, { staff: body.staff, minutes: body.minutes }];
    }
    if (req.url === "/reports/revenue") {
      if (!may("revenue:read")) return [403, { error: "missing revenue:read" }];
      return [200, { total: rls(s.bookings).reduce((t, b) => t + b.amount, 0) }];
    }
    const m = req.url.match(/^\/bookings\/(\d+)(\/id-photo)?$/);
    const booking = m && rls(s.bookings).find((b) => b.tenant === tid && b.no === Number(m[1]));
    if (!booking) return [404, { error: "not_found" }];
    const path = `tenants/${tid}/ids/${booking.no}.jpg`;
    if (m[2] && req.method === "PUT") {
      if (!may("photos:write")) return [403, { error: "missing photos:write" }];
      return s.files.set(path, body.photo), [201, { path }];
    }
    if (m[2]) return [200, { photo: s.files.get(path) }];
    const key = `t:${tid}:booking:${booking.no}`;
    if (!s.cache.has(key)) s.cache.set(key, booking);
    return [200, s.cache.get(key)];
  };
  const result = tenantCtx.run(tid, route);
  if (claims.act) {
    s.audit.push(`${tid} ${claims.act.sub} ${req.method} ${req.url} ${result[0]}`);
    result[2] = { "x-acting-as": claims.act.sub };
  }
  return result;
};

const start = async (app) => {
  const server = http.createServer(async (req, res) => {
    let raw = "";
    for await (const chunk of req) raw += chunk;
    const [status, body, headers = {}] = await app(req, raw ? JSON.parse(raw) : {});
    res.writeHead(status, { "content-type": "application/json", ...headers });
    res.end(JSON.stringify(body));
  });
  await new Promise((r) => server.listen(0, r));
  const base = `http://localhost:${server.address().port}`;
  const call = async (token, method, path, body, headers = {}) => {
    const res = await fetch(base + path, {
      method,
      headers: { authorization: `Bearer ${token}`, "content-type": "application/json", ...headers },
      body: body ? JSON.stringify(body) : undefined,
    });
    return { status: res.status, acting: res.headers.get("x-acting-as"), body: await res.json() };
  };
  return { call, close: () => server.close() };
};

const A = login("u_1", "alipiri");
const R = login("u_3", "renigunta");
const CASES = [
  ["header names the other lodge", (call) => call(A, "GET", "/bookings/1042", null, { "x-lodge-id": "renigunta" })],
  ["cache key without the lodge", async (call) => {
    await call(R, "GET", "/bookings/1042");
    return call(A, "GET", "/bookings/1042");
  }],
  ["file path without the lodge", async (call) => {
    await call(A, "PUT", "/bookings/1042/id-photo", { photo: "alipiri guest ID" });
    await call(R, "PUT", "/bookings/1042/id-photo", { photo: "renigunta guest ID" });
    return call(A, "GET", "/bookings/1042/id-photo");
  }],
];
const short = (r) => `${r.status} ${r.body.error ?? r.body.photo ?? `${r.body.tenant} room ${r.body.room}`}`;
const verdict = (r) => (JSON.stringify(r.body).includes("renigunta") ? "LEAK" : "safe");

console.log("== Two lodges and every case across them");
for (const [name, run] of CASES) {
  const results = [];
  for (const api of [oldApi, newApi]) {
    const srv = await start(api(seed()));
    const r = await run(srv.call);
    results.push(`${verdict(r)} ${short(r)}`.padEnd(28));
    srv.close();
  }
  console.log(`${name.padEnd(29)} old: ${results[0]} new: ${results[1]}`.trimEnd());
}

console.log("\n== Safety net under a repository that forgot the tenant");
const s0 = seed();
const buggyFind = (rows) => rows.find((b) => b.no === 1042);
const plain = buggyFind(s0.bookings);
const guarded = tenantCtx.run("renigunta", () => buggyFind(rls(s0.bookings)));
console.log(`renigunta without RLS gets room ${plain.room} of ${plain.tenant}`);
console.log(`renigunta with RLS gets room ${guarded.room} of ${guarded.tenant}`);
try {
  rls(s0.bookings);
} catch (e) {
  console.log(`query with no tenant set is refused: ${e.message}`);
}

const state = seed();
const srv = await start(newApi(state));
const { call } = srv;

console.log("\n== One user in two lodges with a role in each");
const B = login("u_2", "alipiri");
const rev = await call(B, "GET", "/reports/revenue");
console.log(`u_2 in alipiri as manager reads revenue: ${rev.status} total ₹${rev.body.total}`);
const sw = await call(B, "POST", "/session/switch", { tenant: "renigunta" });
console.log(`u_2 switches to renigunta: ${sw.status} role ${sw.body.role}`);
console.log(`u_2 in renigunta as desk reads revenue: ${short(await call(sw.body.token, "GET", "/reports/revenue"))}`);
console.log(`u_1 tries to switch to renigunta: ${short(await call(A, "POST", "/session/switch", { tenant: "renigunta" }))}`);

console.log("\n== Support staff with consent");
const STAFF = sign({ sub: "staff_9", staff: true });
console.log(`staff_9 asks for renigunta: ${short(await call(STAFF, "POST", "/support/impersonate", { tenant: "renigunta" }))}`);
console.log(`u_3 grants staff_9 for 30 minutes: ${(await call(R, "POST", "/support/grants", { staff: "staff_9", minutes: 30 })).status}`);
const imp = await call(STAFF, "POST", "/support/impersonate", { tenant: "renigunta" });
const read = await call(imp.body.token, "GET", "/bookings/1042");
console.log(`staff_9 reads booking 1042: ${short(read)} with banner header ${read.acting}`);
console.log(`staff_9 uploads a photo: ${short(await call(imp.body.token, "PUT", "/bookings/1042/id-photo", { photo: "x" }))}`);
clock = 31;
console.log(`31 minutes later staff_9 reads again: ${short(await call(imp.body.token, "GET", "/bookings/1042"))}`);
console.log("audit log shown to renigunta:");
for (const line of state.audit) console.log(`  ${line}`);

console.log("\n== Deleting one lodge by its prefix");
await call(A, "GET", "/bookings/1042");
await call(A, "PUT", "/bookings/1042/id-photo", { photo: "alipiri guest ID" });
await call(R, "PUT", "/bookings/1042/id-photo", { photo: "renigunta guest ID" });
const count = (t) => [
  state.bookings.filter((b) => b.tenant === t).length,
  [...state.cache.keys()].filter((k) => k.startsWith(`t:${t}:`)).length,
  [...state.files.keys()].filter((k) => k.startsWith(`tenants/${t}/`)).length,
];
const [rows, keys, files] = count("renigunta");
state.bookings = state.bookings.filter((b) => b.tenant !== "renigunta");
for (const k of [...state.cache.keys()]) if (k.startsWith("t:renigunta:")) state.cache.delete(k);
for (const k of [...state.files.keys()]) if (k.startsWith("tenants/renigunta/")) state.files.delete(k);
console.log(`renigunta removed: ${rows} booking rows ${keys} cache keys ${files} files`);
const [aRows, aKeys, aFiles] = count("alipiri");
console.log(`alipiri keeps: ${aRows} booking rows ${aKeys} cache keys ${aFiles} files`);
srv.close();
```

Save the file as tenants.mjs and run `node tenants.mjs` in a terminal.

```plaintext
== Two lodges and every case across them
header names the other lodge  old: LEAK 200 renigunta room 12   new: safe 403 switch_tenant_first
cache key without the lodge   old: LEAK 200 renigunta room 12   new: safe 200 alipiri room 204
file path without the lodge   old: LEAK 200 renigunta guest ID  new: safe 200 alipiri guest ID

== Safety net under a repository that forgot the tenant
renigunta without RLS gets room 204 of alipiri
renigunta with RLS gets room 12 of renigunta
query with no tenant set is refused: app.tenant_id is not set

== One user in two lodges with a role in each
u_2 in alipiri as manager reads revenue: 200 total ₹3700
u_2 switches to renigunta: 200 role desk
u_2 in renigunta as desk reads revenue: 403 missing revenue:read
u_1 tries to switch to renigunta: 404 tenant_not_found

== Support staff with consent
staff_9 asks for renigunta: 403 no_consent
u_3 grants staff_9 for 30 minutes: 201
staff_9 reads booking 1042: 200 renigunta room 12 with banner header staff_9
staff_9 uploads a photo: 403 missing photos:write
31 minutes later staff_9 reads again: 401 login_required
audit log shown to renigunta:
  renigunta staff_9 GET /bookings/1042 200
  renigunta staff_9 PUT /bookings/1042/id-photo 403

== Deleting one lodge by its prefix
renigunta removed: 1 booking rows 1 cache keys 1 files
alipiri keeps: 2 booking rows 1 cache keys 1 files
```

Here is what each part of the code does.

1. **sign and verify.** HMAC tokens with the user and lodge and role. A fake clock expires support tokens.
2. **MEMBERS and CAN.** A role per lodge and the permissions of each role.
3. **rls.** Stands in for row level security by filtering on the tenant held in AsyncLocalStorage.
4. **oldApi.** Trusts X-Lodge-Id and keys caches and photos by booking number alone.
5. **newApi.** Reads the lodge from the token only and checks memberships and support grants.
6. **CASES.** The two lodge test run on fresh data against both APIs.

Notice that the old booking query did filter by lodge yet every old case leaked through a header or a cache key or a file path. The buggy repository returned the right room once RLS sat under it.

Try these changes yourself.

1. Add a night report job to both APIs and a case where the job runs with no tenant.
2. Give u_2 tokens for both lodges at once and confirm each sees only its own lodge.
3. Add a request counter per lodge and show one busy lodge getting 429 while the other is served.

---

## 12. Common Mistakes

These mistakes cause most cross tenant leaks.

- Reading the tenant from a header or body the client controls.
- One role on the user row instead of one per membership.
- Cache keys and file paths built from per tenant numbers alone.
- Jobs that pick the tenant from a global variable.
- Running the app as the table owner so policies never apply.
- A shared support login with no consent and no audit log.

---

## 13. Interview Questions

These questions come up in SaaS backend and system design rounds.

| Question | Short Answer |
|---|---|
| Where should an API read the tenant from? | A signed token claim. Subdomains and paths are checked against it. |
| Why not trust an X-Tenant-Id header? | The client controls it. Use it only after it equals the token tenant. |
| How do you model a user in several tenants? | Memberships with a role each and a switch route that signs a token per tenant. |
| What does row level security add? | A database policy on a session variable so a forgotten WHERE clause cannot cross tenants. |
| Shared tables or a database per tenant? | Shared tables for most and dedicated databases for big or regulated tenants. |
| How should support staff enter a tenant? | With consent and a time limit and a banner and an audit log. |
| How do you test tenant isolation? | Seed two tenants with clashing ids and call every route across them in CI. |

---

## 14. Quick Revision

Here is the lesson in short.

- A tenant is one customer company and a cross tenant leak is the worst SaaS bug.
- The tenant comes from a signed claim and other mentions must equal it.
- Memberships carry a role per tenant and switching signs a fresh token.
- Tenant ids and scoped repositories and row level security stack into layers.
- Cache keys and job payloads and file paths start with the tenant.
- Support access needs consent and a log and two tenant tests guard every route.

This completes Module 8. The next lesson **Rate Limiting** opens Module 9 by capping how many requests each client and each tenant may send.
