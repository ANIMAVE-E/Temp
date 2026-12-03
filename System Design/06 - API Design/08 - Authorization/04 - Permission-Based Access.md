# Permission-Based Access

*API Design › Authorization*

Source: https://algorithmxlr8.io/api-design/permission-based-access

The last three lessons repeated one piece of advice. Check a permission and never a role name. This lesson studies that permission. It is the smallest unit of access such as `credit_notes:approve`. Roles and direct grants and OAuth scopes only hand permissions out. Get the names and size and plumbing right and every model above stays simple.

![Role grants and direct grants feed effective permissions cached with a version. The frontend hides buttons while the server checks each route after a scope trims the list for apps. A grant log closes the loop](../images/permission-based-access/overview.png)

*Many ways to grant and one set to check.*

This lesson covers naming and size and direct grants. Then come wildcards and one central check and OAuth scopes. You will send permissions to the frontend and cache and audit them. A granite firm in Ongole shows how one wildcard put a delete button before 14 people.

---

## 1. Understanding the Words

These terms come up whenever permissions are designed.

- **Permission:** One action on one resource type such as `orders:cancel`.
- **Grant:** A record giving a permission to a role or a user.
- **Direct grant:** A permission given to one user outside any role.
- **Effective permissions:** All a user holds right now.
- **Verb list:** The fixed actions that names may use.
- **Wildcard:** A pattern such as `orders:*` standing for many permissions.
- **Time bound grant:** A grant that stops counting after its end time.
- **Scope:** A coarse name a user approves for a third party app.
- **Grant log:** Who granted what to whom and why.

> 💡 **Think of It Like This**
> 
> Think about the schedule of powers in a big public sector plant. A thick book lists each power on its own line such as sanction leave or approve purchases up to ₹50,000. Every line uses the same few verbs.
> 
> An officer on leave hands additional charge to a colleague through an office order with the signer and reason and last date. An outside auditor gets a letter to inspect one ledger and sign nothing. One careless order said all powers of the general manager so a later power to write off losses reached the deputy too. The cashier still checks the book before paying any signed file. Every few years a committee strikes out unused powers.
> 
> **Each line is a permission and the fixed verbs are your verb list. An office order is a direct grant with an end and the auditor's letter is an OAuth scope. All powers of the general manager is a wildcard. The cashier is the server check and the committee is your unused permission review.**

---

## 2. The Smallest Unit of Access

Every authorization model ends in one question. Does this caller hold this permission right now?

| Layer | Example | Changes When |
|---|---|---|
| Permission | `credit_notes:approve` | A new action is built |
| Role | accounts | A job changes |
| Direct grant | One user until Friday | An exception is approved |
| Scope | `orders.read` | A partner app needs access |

Handlers and logs and the frontend all depend on these names so treat the list like a public contract. The next lesson designs the role table so this one stays with permissions and grants.

---

## 3. Naming Permissions Well

One naming pattern keeps code and audits honest.

Use `resource:action` in lowercase with a plural resource such as orders or credit_notes. The action comes from a short fixed verb list.

| Verb | Means | Example |
|---|---|---|
| read | See records | `orders:read` |
| create | Make a record | `orders:create` |
| update | Change fields | `dealers:update` |
| cancel | Stop it but keep it | `orders:cancel` |
| delete | Remove it for good | `orders:delete` |
| approve | Pass a money or stock step | `credit_notes:approve` |
| export | Take data out in bulk | `orders:export` |

| Bad Name | Problem | Better |
|---|---|---|
| `orders:view` beside `invoices:read` | Two verbs for one meaning | `orders:read` |
| `btn_approve_note` | Named after a screen | `credit_notes:approve` |
| `orders:manage` | Hides which actions it covers | Split into real verbs |

Keep a registry with an owner and a description for every name. Check it at startup so a typo fails the deploy and not a user.

```js
const VERBS = ["read", "create", "update", "cancel", "delete", "approve", "export"];
const PERMISSIONS = {
  "orders:cancel": { owner: "sales", about: "Cancel one dealer order before cutting starts" },
  "credit_notes:approve": { owner: "accounts", about: "Approve a credit note for broken slabs" },
};

for (const name of Object.keys(PERMISSIONS)) {
  const [resource, verb] = name.split(":");
  if (!/^[a-z_]+s$/.test(resource) || !VERBS.includes(verb)) throw new Error(`bad permission ${name}`);
}
```

A new verb needs a design review. Avoid suffixes like `orders:read_own` because record rules get a later lesson of their own.

---

## 4. Choosing the Right Size

Granularity is how much one permission covers. Both extremes hurt.

![Too coarse is 8 names like orders write so a packer can issue credit notes. Right size is 40 to 120 names that match real decisions. Too fine is 900 names like orders edit pincode that nobody can review](../images/permission-based-access/granularity.png)

*Coarse names leak power and tiny names hide it.*

Split a permission when any of these holds.

- Two different jobs need different halves of it.
- One half moves money or deletes data or exports personal details.
- An auditor would ask about one half on its own.

Never split by field or screen because validation and record checks handle those.

---

## 5. Direct Grants and Time Limits

Sometimes one person needs one extra power for a few days. A direct grant covers that without a new role.

- **Only Through Roles**: Every power traces to a job. Exceptions become one person roles that never die.
- **Direct Grants Allowed**: Exceptions stay small and visible. Without rules they pile up and nobody knows why.

Allow direct grants but give each one paperwork.

```json
{
  "user": "acc_4",
  "permission": "credit_notes:approve",
  "granted_by": "admin_1",
  "reason": "year end dealer credit notes",
  "ticket": "OPS-412",
  "starts_at": "2026-03-28T09:00:00+05:30",
  "ends_at": "2026-03-30T09:00:00+05:30"
}
```

- Refuse a grant with no reason or no end. Thirty days is a sensible ceiling.
- Check the end inside every decision because a cleanup job can fail quietly.
- An extension is a new grant with a new reason.
- Many direct holders of one permission means a missing role.

---

## 6. Wildcards and Their Risks

A wildcard such as `orders:*` means every orders action that exists today and every one added later.

![Sales ops holds orders star when orders delete ships. A live pattern lets every sales user delete at once while an expanded list waits for a decision](../images/permission-based-access/wildcard.png)

*A pattern grants permissions nobody has built yet.*

The developer adding a powerful permission never sees which roles silently receive it.

- **Expand at grant time:** Save the list the wildcard covers today so new permissions start with no holders.
- **Match on parts:** Split on the colon before comparing. A prefix check lets `orders*` match `orders_archive:delete`.
- **Ban the widest forms:** `*` and `*:delete` should fail the startup check. Superuser power belongs in a short break glass role.

> **Golden Rule**
> 
> A new permission starts with zero holders. Everyone who gets it gets it because a person decided so.

---

## 7. One Check in One Place

Handlers should declare what they need and never work it out themselves. One function decides for every route.

```js
const requires = (...needed) => (req, res, next) => {
  const missing = needed.filter((p) => !req.permissions.has(p));
  if (missing.length) return res.status(403).json({ error: "forbidden", needs: missing });
  next();
};

app.post("/credit-notes/:id/approve", requires("credit_notes:approve"), approveCreditNote);
app.delete("/orders/stale", requires("orders:delete"), cleanStaleOrders);
```

Frameworks with decorators read the same way.

```typescript
@Post(":id/approve")
@RequiresPermission("credit_notes:approve")
approve(@Param("id") id: string) {
  return this.creditNotes.approve(id);
}
```

- **Load once:** Middleware builds `req.permissions` once per request so handlers never query grants.
- **Refuse unknown names:** At startup compare every route's permission with the registry. A typo such as `dispatch:update` stops the deploy.
- **Name what is missing:** A 403 body that names the permission saves hours of support.

---

## 8. OAuth Scopes Are Not Internal Permissions

An app connected through OAuth gets scopes. They look like permissions but do another job.

![acc_4 holds orders read and a credit notes permission. The scope keeps only orders read so a credit note call gets 403](../images/permission-based-access/scopes.png)

*A scope can only narrow what the user already holds.*

The app gets only what both the user and the scope allow. A scope never adds power.

| Point | Internal Permission | OAuth Scope |
|---|---|---|
| Limits | What a person may do | What an app may do for that person |
| Size | Fine such as `credit_notes:approve` | Coarse such as `orders.read` |
| Renaming | A refactor and a deploy | Breaks every connected app |

Map each scope to internal permissions on the server so internal names can change while scopes stay put.

---

## 9. Showing Permissions to the Frontend

The frontend needs to know which buttons to draw. Give it the effective list from one endpoint.

```plaintext
GET /me/permissions

{
  "version": 7,
  "permissions": ["orders:read", "orders:create", "orders:cancel"],
  "expiring": [{ "permission": "credit_notes:approve", "ends_at": "2026-03-30T09:00:00+05:30" }]
}
```

- Send effective permissions and not roles so the UI never learns job titles.
- Include the version so the app refetches when it changes.
- A hidden button protects nothing. Anyone with a token can call the API with curl.

> **Golden Rule**
> 
> The frontend hides and the server decides. Every request is checked on the server even when its button was never shown.

---

## 10. Caching Permissions and Dropping the Cache

Building the list takes several reads so most APIs cache it per user. The hard part is dropping that copy when a grant changes.

![A grant change moves that user's version from 6 to 7. A cached copy marked 7 is used and older ones are rebuilt](../images/permission-based-access/cache.png)

*Version numbers turn a stale copy into a miss.*

- **Version per user:** A counter rises on every grant change and a cached copy counts only when it matches.
- **Shared version:** Editing a role bumps one counter for everyone.
- **Never outlive a grant:** A copy expires at its earliest grant end.
- **Short TTL:** Five to fifteen minutes catches a missed bump.
- **Many servers:** Keep versions in Redis so every instance sees each bump.

Permissions inside a JWT go stale as the RBAC lesson showed.

---

## 11. Auditing Grants and Removing Unused Ones

The decision log says who used what. The grant log says who handed out what and why.

- Log every grant and revoke and role edit with the actor and reason and ticket.
- Keep the grant log append only and away from the admins it records.
- Record when each user last used each permission. One write per day is enough.

That last record finds idle permissions.

```sql
SELECT g.permission,
       COUNT(DISTINCT g.user_id) AS holders,
       COUNT(DISTINCT u.user_id) AS used_in_90_days
FROM effective_grants g
LEFT JOIN permission_use u
  ON u.user_id = g.user_id AND u.permission = g.permission
 AND u.last_used_at > now() - interval '90 days'
GROUP BY g.permission
ORDER BY used_in_90_days, holders DESC;
```

Remove idle permissions after a week of notice. Retire names no route needs.

---

## 12. A Real Story: The Delete Button Nobody Was Given

Ongole in Prakasam district of Andhra Pradesh sits near the Chimakurthi quarries known for black galaxy granite.

A firm there cuts and polishes slabs for 1,100 dealers across three states. Each dealer order waits in an app until its slabs are cut. Founder Haritha Yarlagadda runs the firm and developer Prudhvi Koneru built the API.

In 2024 Prudhvi gave sales_ops `orders:*` so staff would stop asking for each new screen. Nobody recorded who approved it. In March 2026 he added a tool to clear duplicate orders older than seven days and put it behind `orders:delete` for the yard manager. The wildcard handed it to all 14 sales staff and their screens showed a Clean up button.

One Saturday a trainee tried to clear six duplicates for one dealer. The dealer filter failed to load so the tool took every waiting order older than a week. 312 orders worth ₹46 lakh vanished and each dealer got a cancellation SMS.

![Sales held orders star when orders delete arrived for a clean up tool. 14 staff saw the button and an empty filter deleted 312 orders worth ₹46 lakh](../images/permission-based-access/story.png)

*Nobody gave sales the delete power and all of sales had it.*

Prudhvi removed the wildcard within the hour but six hour caches kept the button alive until evening. A backup restored the orders by Sunday noon after 19 dealers had moved ₹7 lakh of orders to rival units.

Haritha asked who gave sales that power and why. Nobody knew. A review also found four direct grants marked two weeks that were still live a year later. `orders:export` had 22 holders and one user in 90 days.

> 💡 **Step by Step**
> 
> - Every wildcard became the explicit list it covered that day.
> - A registry and verb list check names at startup.
> - `orders:delete` went to one role with a logged reason. The tool now refuses an empty filter.
> - Direct grants need a reason and an end within 30 days. The four old ones were removed.
> - A permission version per user makes a revoke apply on the next request.
> - A monthly report lists idle permissions. `orders:export` fell from 22 holders to 3.

Nine new permissions shipped the next quarter and each started with zero holders.

---

## 13. Build Permission Checks in Node.js

This demo runs a dealer order API with a registry and direct grants and a versioned cache. A fake clock keeps the output stable.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

let now = 9;
let cacheMode = "version";
let lastCache = "";
let nextOrder = 885;

const VERBS = ["read", "create", "update", "cancel", "delete", "approve", "export"];
const registry = new Set();
const register = (name) => {
  const m = /^([a-z][a-z_]*):([a-z]+)$/.exec(name);
  if (!m) return "rejected bad format";
  if (!VERBS.includes(m[2])) return `rejected unknown verb ${m[2]}`;
  if (!m[1].endsWith("s")) return "rejected resource must be plural";
  registry.add(name);
  return "ok";
};

const ROLE_DEFS = {
  sales_ops: ["orders:*"],
  warehouse_head: ["orders:read"],
  accounts: ["orders:read", "credit_notes:create"],
  admin: ["grants:create", "users:update"],
};
const matches = (held, wanted) => held === wanted || (held.endsWith(":*") && held.split(":")[0] === wanted.split(":")[0]);
const expand = (list) => [...registry].filter((p) => list.some((h) => matches(h, p)));
const roles = {};

const userRoles = new Map([
  ["ops_1", ["sales_ops"]],
  ["ops_2", ["sales_ops"]],
  ["ops_3", ["sales_ops"]],
  ["wh_head", ["warehouse_head"]],
  ["acc_4", ["accounts"]],
  ["admin_1", ["admin"]],
]);
const SCOPES = { "orders.read": ["orders:read"], "credit_notes.write": ["credit_notes:create"] };

const grants = [];
const grantLog = [];
const lastUsed = new Map();
const versions = new Map();
const cache = new Map();
const orders = new Map([
  ["ORD-881", { dealer: "D-204", total: 184000, status: "waiting_for_stock", ageDays: 12 }],
  ["ORD-882", { dealer: "D-311", total: 96000, status: "waiting_for_stock", ageDays: 9 }],
  ["ORD-883", { dealer: "D-118", total: 52000, status: "duplicate", ageDays: 8 }],
  ["ORD-884", { dealer: "D-118", total: 52000, status: "duplicate", ageDays: 8 }],
]);
const notes = new Map([["CN-12", { amount: 18500, status: "pending" }], ["CN-13", { amount: 7200, status: "pending" }]]);

const clock = (h) => `day ${Math.floor(h / 24)} ${String(h % 24).padStart(2, "0")}:00`;
const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;
const row = (left, right) => console.log(`  ${left.padEnd(42)}${right}`.trimEnd());
const bump = (user) => versions.set(user, (versions.get(user) ?? 0) + 1);

const computePerms = (user) => {
  const fromRoles = userRoles.get(user).flatMap((r) => roles[r]);
  const live = grants.filter((g) => g.user === user && g.until > now);
  return { perms: new Set([...fromRoles, ...live.map((g) => g.permission)]), ends: live.map((g) => g.until) };
};
const permsFor = (user) => {
  const hit = cache.get(user);
  const version = versions.get(user) ?? 0;
  if (hit && hit.expires > now && (cacheMode === "ttl" || hit.version === version)) {
    lastCache = ` (cache hit v${hit.version})`;
    return hit.perms;
  }
  const { perms, ends } = computePerms(user);
  cache.set(user, { perms, version, expires: Math.min(now + 6, ...ends) });
  lastCache = ` (fresh read v${version})`;
  return perms;
};

const fail = (status, error) => ({ status, data: { error } });
const ROUTE_DEFS = [
  { method: "GET", path: "/me/permissions", self: true },
  { method: "GET", path: "/orders/:id", needs: "orders:read", run: ({ params }) => ({ status: 200, data: { id: params.id, ...orders.get(params.id) } }) },
  { method: "POST", path: "/orders", needs: "orders:create", run: ({ body }) => {
    const id = `ORD-${nextOrder++}`;
    orders.set(id, { dealer: body.dealer, total: body.total, status: "waiting_for_stock", ageDays: 0 });
    return { status: 201, data: { id } };
  } },
  { method: "POST", path: "/orders/:id/cancel", needs: "orders:cancel", run: ({ params }) => {
    orders.get(params.id).status = "cancelled";
    return { status: 200, data: { id: params.id, status: "cancelled" } };
  } },
  { method: "DELETE", path: "/orders/stale", needs: "orders:delete", run: () => {
    const gone = [...orders].filter(([, o]) => o.status === "duplicate" && o.ageDays > 7).map(([id]) => id);
    gone.forEach((id) => orders.delete(id));
    return { status: 200, data: { removed: gone } };
  } },
  { method: "POST", path: "/dispatches/:id", needs: "dispatch:update" },
  { method: "POST", path: "/credit-notes", needs: "credit_notes:create", run: () => ({ status: 201, data: { id: "CN-14" } }) },
  { method: "POST", path: "/credit-notes/:id/approve", needs: "credit_notes:approve", run: ({ params }) => {
    notes.get(params.id).status = "approved";
    return { status: 200, data: { id: params.id, status: "approved" } };
  } },
  { method: "POST", path: "/grants", needs: "grants:create", run: ({ user, body }) => {
    if (!registry.has(body.permission)) return fail(400, "unknown_permission");
    if (!body.reason) return fail(400, "reason_required");
    if (!body.hours) return fail(400, "end_required");
    if (body.hours > 720) return fail(400, "longest_grant_is_30_days");
    const grant = { user: body.user, permission: body.permission, until: now + body.hours };
    grants.push(grant);
    grantLog.push({ at: now, by: user, what: `${body.permission} to ${body.user} until ${clock(grant.until)}`, reason: body.reason });
    bump(body.user);
    return { status: 201, data: grant };
  } },
  { method: "DELETE", path: "/users/:user/roles/:role", needs: "users:update", run: ({ user, params, body }) => {
    userRoles.set(params.user, userRoles.get(params.user).filter((r) => r !== params.role));
    grantLog.push({ at: now, by: user, what: `removed ${params.role} from ${params.user}`, reason: body.reason });
    bump(params.user);
    return { status: 200, data: { roles: userRoles.get(params.user) } };
  } },
];

const tokens = new Map([
  ["t_ops1", { sub: "ops_1" }],
  ["t_ops2", { sub: "ops_2" }],
  ["t_ops3", { sub: "ops_3" }],
  ["t_wh", { sub: "wh_head" }],
  ["t_acc", { sub: "acc_4" }],
  ["t_admin", { sub: "admin_1" }],
  ["t_books", { sub: "acc_4", client: "books_sync", scopes: ["orders.read"] }],
]);

let routes = [];
const match = (method, url) => {
  const parts = url.split("/");
  for (const route of routes) {
    const shape = route.path.split("/");
    if (route.method !== method || shape.length !== parts.length) continue;
    const params = {};
    const ok = shape.every((s, i) => {
      if (s.startsWith(":")) params[s.slice(1)] = parts[i];
      return s.startsWith(":") || s === parts[i];
    });
    if (ok) return { route, params };
  }
  return null;
};

const server = http.createServer(async (req, res) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const body = raw ? JSON.parse(raw) : {};
  const send = (status, data) => {
    res.writeHead(status, { "Content-Type": "application/json" });
    res.end(JSON.stringify(data));
  };
  const claims = tokens.get((req.headers.authorization ?? "").replace("Bearer ", ""));
  if (!claims) return send(401, { error: "login_required" });
  const found = match(req.method, req.url);
  if (!found) return send(404, { error: "not_found" });
  const { route, params } = found;
  const perms = permsFor(claims.sub);
  if (route.self) return send(200, { version: versions.get(claims.sub) ?? 0, permissions: [...perms] });
  const allowed = claims.scopes ? new Set(claims.scopes.flatMap((s) => SCOPES[s]).filter((p) => perms.has(p))) : perms;
  if (!allowed.has(route.needs)) {
    const error = claims.scopes && perms.has(route.needs) ? "insufficient_scope" : "forbidden";
    return send(403, { error, needs: route.needs });
  }
  lastUsed.set(`${claims.sub} ${route.needs}`, now);
  const out = route.run({ user: claims.sub, params, body });
  send(out.status, out.data);
});

await new Promise((resolve) => server.listen(0, resolve));
const origin = `http://127.0.0.1:${server.address().port}`;
const call = async (method, path, token, body) => {
  const headers = { Authorization: `Bearer ${token}` };
  if (body) headers["Content-Type"] = "application/json";
  const res = await fetch(origin + path, { method, headers, body: body ? JSON.stringify(body) : undefined });
  return { status: res.status, data: await res.json() };
};
const show = (label, { status, data }, good, extra = "") => {
  if (status >= 400) return row(label, `${status} ${data.needs ? `${data.error} needs ${data.needs}` : data.error}${extra}`);
  row(label, `${status} ${good(data)}${extra}`);
};

console.log("1. Permission names checked at startup");
const NAMES = ["orders:read", "orders:create", "orders:cancel", "orders:export", "credit_notes:create", "credit_notes:approve", "grants:create", "users:update", "Orders:Read", "orders.read", "orders:view", "order:cancel"];
for (const name of NAMES) row(name, register(name));

console.log("\n2. A wildcard kept as a pattern or expanded once");
row("sales_ops as written", ROLE_DEFS.sales_ops.join(" "));
for (const [role, list] of Object.entries(ROLE_DEFS)) roles[role] = expand(list);
row("sales_ops expanded on day 0", roles.sales_ops.join(" "));
register("orders:delete");
roles.warehouse_head = [...roles.warehouse_head, "orders:delete"];
row("day 2 orders:delete ships", "added to warehouse_head only");
row("pattern orders:* matches orders:delete", matches("orders:*", "orders:delete") ? "yes so every sales_ops user has it" : "no");
row("expanded list holds orders:delete", roles.sales_ops.includes("orders:delete") ? "yes" : "no until someone adds it on purpose");

console.log("\n3. One check per route and a list for the frontend");
for (const r of ROUTE_DEFS) {
  if (r.self || registry.has(r.needs)) routes.push(r);
  else row(`${r.method} ${r.path}`, `refused to start this route because ${r.needs} is not registered`);
}
row("routes loaded", `${routes.length} of ${ROUTE_DEFS.length}`);
const me = await call("GET", "/me/permissions", "t_ops1");
row("GET /me/permissions as ops_1", `v${me.data.version} ${me.data.permissions.join(" ")}`);
const button = (perm, text) => `${text} ${me.data.permissions.includes(perm) ? "shown" : "hidden"}`;
row("buttons for ops_1", `${button("orders:cancel", "Cancel")} and ${button("orders:delete", "Clean up")}`);
show("DELETE /orders/stale as ops_1 with curl", await call("DELETE", "/orders/stale", "t_ops1"));
show("DELETE /orders/stale as wh_head", await call("DELETE", "/orders/stale", "t_wh"), (d) => `removed ${d.removed.join(" ")}`);
show("POST /orders as ops_3", await call("POST", "/orders", "t_ops3", { dealer: "D-402", total: 61000 }), (d) => `${d.id} created`);

console.log("\n4. Direct grants need a reason and an end");
const g = (body) => call("POST", "/grants", "t_admin", { user: "acc_4", permission: "credit_notes:approve", hours: 48, reason: "year end dealer credit notes", ...body });
show("grant credit_note:approve", await g({ permission: "credit_note:approve" }));
show("grant with no reason", await g({ reason: "" }));
show("grant with no end", await g({ hours: 0 }));
show("grant for 45 days", await g({ hours: 1080 }));
show("grant for 48 hours with a reason", await g({}), (d) => `${d.user} until ${clock(d.until)}`);
now = 55;
show(`approve CN-12 as acc_4 on ${clock(now)}`, await call("POST", "/credit-notes/CN-12/approve", "t_acc"), (d) => `${d.id} ${d.status}`, lastCache);
now = 58;
show(`approve CN-13 as acc_4 on ${clock(now)}`, await call("POST", "/credit-notes/CN-13/approve", "t_acc"), (d) => d.status, lastCache);

console.log("\n5. Cached permissions after a role is removed");
now = 106;
for (const [mode, user, token, id, reason] of [["ttl", "ops_1", "t_ops1", "ORD-881", "moved to dispatch desk"], ["version", "ops_2", "t_ops2", "ORD-882", "left the company"]]) {
  cacheMode = mode;
  console.log(mode === "ttl" ? "  6 hour cache only" : "  cache plus a version number");
  show(`  ${user} cancels ${id}`, await call("POST", `/orders/${id}/cancel`, token), (d) => d.status, lastCache);
  show(`  admin_1 removes sales_ops from ${user}`, await call("DELETE", `/users/${user}/roles/sales_ops`, "t_admin", { reason }), (d) => `roles [${d.roles}]`);
  show(`  ${user} cancels ${id} again`, await call("POST", `/orders/${id}/cancel`, token), (d) => `${d.status} after the removal`, lastCache);
}

console.log("\n6. A third party app limited by its scope");
row("acc_4 holds", [...permsFor("acc_4")].join(" "));
row("books_sync token scope", tokens.get("t_books").scopes.join(" "));
show("GET /orders/ORD-881 as books_sync", await call("GET", "/orders/ORD-881", "t_books"), (d) => `${d.id} ${d.dealer} ${rupees(d.total)}`);
show("POST /credit-notes as books_sync", await call("POST", "/credit-notes", "t_books"));
show("POST /credit-notes as acc_4 herself", await call("POST", "/credit-notes", "t_acc"), (d) => `${d.id} created`);

console.log("\n7. The grant log and unused permissions");
for (const e of grantLog) row(`${clock(e.at)} ${e.by}`, `${e.what} "${e.reason}"`);
const users = [...userRoles.keys()];
const needed = new Set(routes.map((r) => r.needs));
for (const p of registry) {
  const holders = users.filter((u) => computePerms(u).perms.has(p)).length;
  const used = users.filter((u) => lastUsed.has(`${u} ${p}`)).length;
  row(p, `held by ${holders} used by ${used}${needed.has(p) ? "" : " and no route needs it"}`);
}

server.close();
```

Save the file as permissions.mjs and run `node permissions.mjs` in a terminal.

```plaintext
1. Permission names checked at startup
  orders:read                               ok
  orders:create                             ok
  orders:cancel                             ok
  orders:export                             ok
  credit_notes:create                       ok
  credit_notes:approve                      ok
  grants:create                             ok
  users:update                              ok
  Orders:Read                               rejected bad format
  orders.read                               rejected bad format
  orders:view                               rejected unknown verb view
  order:cancel                              rejected resource must be plural

2. A wildcard kept as a pattern or expanded once
  sales_ops as written                      orders:*
  sales_ops expanded on day 0               orders:read orders:create orders:cancel orders:export
  day 2 orders:delete ships                 added to warehouse_head only
  pattern orders:* matches orders:delete    yes so every sales_ops user has it
  expanded list holds orders:delete         no until someone adds it on purpose

3. One check per route and a list for the frontend
  POST /dispatches/:id                      refused to start this route because dispatch:update is not registered
  routes loaded                             9 of 10
  GET /me/permissions as ops_1              v0 orders:read orders:create orders:cancel orders:export
  buttons for ops_1                         Cancel shown and Clean up hidden
  DELETE /orders/stale as ops_1 with curl   403 forbidden needs orders:delete
  DELETE /orders/stale as wh_head           200 removed ORD-883 ORD-884
  POST /orders as ops_3                     201 ORD-885 created

4. Direct grants need a reason and an end
  grant credit_note:approve                 400 unknown_permission
  grant with no reason                      400 reason_required
  grant with no end                         400 end_required
  grant for 45 days                         400 longest_grant_is_30_days
  grant for 48 hours with a reason          201 acc_4 until day 2 09:00
  approve CN-12 as acc_4 on day 2 07:00     200 CN-12 approved (fresh read v1)
  approve CN-13 as acc_4 on day 2 10:00     403 forbidden needs credit_notes:approve (fresh read v1)

5. Cached permissions after a role is removed
  6 hour cache only
    ops_1 cancels ORD-881                   200 cancelled (fresh read v0)
    admin_1 removes sales_ops from ops_1    200 roles []
    ops_1 cancels ORD-881 again             200 cancelled after the removal (cache hit v0)
  cache plus a version number
    ops_2 cancels ORD-882                   200 cancelled (fresh read v0)
    admin_1 removes sales_ops from ops_2    200 roles []
    ops_2 cancels ORD-882 again             403 forbidden needs orders:cancel (fresh read v1)

6. A third party app limited by its scope
  acc_4 holds                               orders:read credit_notes:create
  books_sync token scope                    orders.read
  GET /orders/ORD-881 as books_sync         200 ORD-881 D-204 ₹1,84,000
  POST /credit-notes as books_sync          403 insufficient_scope needs credit_notes:create
  POST /credit-notes as acc_4 herself       201 CN-14 created

7. The grant log and unused permissions
  day 0 09:00 admin_1                       credit_notes:approve to acc_4 until day 2 09:00 "year end dealer credit notes"
  day 4 10:00 admin_1                       removed sales_ops from ops_1 "moved to dispatch desk"
  day 4 10:00 admin_1                       removed sales_ops from ops_2 "left the company"
  orders:read                               held by 3 used by 1
  orders:create                             held by 1 used by 1
  orders:cancel                             held by 1 used by 2
  orders:export                             held by 1 used by 0 and no route needs it
  credit_notes:create                       held by 1 used by 1
  credit_notes:approve                      held by 0 used by 1
  grants:create                             held by 1 used by 1
  users:update                              held by 1 used by 1
  orders:delete                             held by 1 used by 1
```

Here is what each part of the code does.

1. **register.** Checks the pattern and verb and a plural resource.
2. **matches and expand.** A wildcard as a pattern beside one expanded at load time.
3. **ROUTE_DEFS.** Each route names one permission and an unregistered one never loads.
4. **The server.** Trims permissions by scope for apps and answers 403 with the missing name.
5. **POST /grants and permsFor.** Grants need a known name and a reason and an end. Cached lists carry a version.
6. **Section 7.** Prints the grant log and who holds and uses each permission.

Notice that the expanded list never picked up `orders:delete`. The six hour cache let ops_1 cancel after losing the role while the version refused ops_2 at once. CN-13 failed because no cached copy outlives its grant. The report flags `orders:export` as idle.

Try these changes yourself.

1. Keep `orders:*` as a live pattern and watch ops_1 pass the clean up route.
2. Drop the grant end from the cache expiry and see CN-13 approved too late.
3. Add the `credit_notes.write` scope to the books_sync token and retry.

---

## 14. Common Mistakes

These mistakes let power spread without anyone deciding.

- Granting `orders:*` so new permissions flow to old roles.
- Using view and read and get for one meaning.
- One coarse `orders:write` covering cancel and deletion.
- Direct grants with no reason or end.
- Caches that a revoke cannot clear.
- Treating a scope as extra power instead of a limit.

---

## 15. Interview Questions

These questions test whether you can design permissions and not only check them.

| Question | Short Answer |
|---|---|
| What is a permission? | The smallest grantable action such as orders:cancel. Roles and scopes bundle them. |
| How fine should they be? | One per real decision. Split where money or deletion or export is involved. |
| Are wildcards safe? | No. A live pattern grants future permissions. Expand at grant time. |
| When do you grant a permission directly? | For a short exception with a reason and an end. |
| How do OAuth scopes differ? | Scopes limit an app acting for a user. It gets the overlap with the user's permissions. |
| How do you invalidate cached permissions? | A version per user bumped on each grant change plus a short TTL. |
| How do you find unused permissions? | Track last use per user and review anything idle for 90 days. |

---

## 16. Quick Revision

Here is the lesson in short.

- Every model hands out the same unit which is a named action on a resource.
- Names follow resource:action with a verb list and a registry.
- Split where risk differs and give direct grants a reason and an end.
- Expand wildcards so new permissions start empty.
- One middleware checks routes while scopes narrow apps and the frontend only hides buttons.
- Caches carry a version and every grant is logged and idle ones pruned.

The next lesson **Role and Permission Mapping** designs the tables that link roles to these permissions and keeps them tidy as a company grows.
