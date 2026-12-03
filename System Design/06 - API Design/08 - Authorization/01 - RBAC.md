# RBAC

*API Design › Authorization*

Source: https://algorithmxlr8.io/api-design/rbac

Module 7 proved who is calling. A valid token says the caller is a known user but not what that user is allowed to touch. Can a support agent read any order or issue a ₹480 refund or approve her own refund? **Authorization** answers that on every request. The most common way to organise the answers is **Role Based Access Control** or RBAC. Users get roles and roles grant permissions.

![Shoppers hold customer and the complaints desk holds support_agent. Outlet managers hold store_manager and accounts staff hold finance while IT owners hold admin](../images/rbac/overview.png)

*Each job maps to one role with a short list of permissions.*

This lesson covers the 401 and 403 and 404 choice and five real roles checked at one central gate. Then come hierarchies and separation of duties and least privilege and break glass. You will weigh roles in tokens against a lookup and see why roles explode. A bakery chain in Thalassery shows a shortcut that paid out ₹2.6 lakh in fake refunds.

---

## 1. Understanding the Words

These terms come up in every authorization design.

- **Authorization:** Deciding what a known caller may do to a thing.
- **Permission:** One action on one resource type such as `refund:create`.
- **Role:** A named bundle of permissions that matches a job.
- **Role assignment:** A user linked to a role with an optional end date.
- **Least privilege:** Each role gets only what its job needs.
- **Default deny:** Anything not clearly allowed is refused.
- **Separation of duties:** A risky task is split so one person cannot finish it alone.
- **Break glass access:** Emergency access that is time limited and loudly logged.

> 💡 **Think of It Like This**
> 
> Think about the office of a big construction contractor. People join and leave but the posts stay the same. A sheet on the wall lists the duties of each post. The accountant writes payment vouchers and the general manager signs them.
> 
> A new accountant simply gets the accountant post and nobody rewrites the sheet. The cashier checks each voucher against the sheet and never goes by the face of the person asking. Nobody may sign a voucher they wrote. A spare cash room key sits in a sealed envelope and opening it needs a register entry with the reason.
> 
> **Each post is a role and each line on the sheet is a permission. Giving the new joiner a post is a role assignment. The cashier's check is the central gate. A second signature is separation of duties. The sealed envelope and its register are break glass with an audit log.**

---

## 2. Authentication First and Then Authorization

Login proves who the caller is. Authorization then decides what that caller may touch.

| Question | Answered By | Failure |
|---|---|---|
| Who are you? | A token or session | 401 Unauthorized |
| May you take this action? | Roles and permissions | 403 Forbidden |
| May you even know this record exists? | A check on the record | 404 Not Found |

401 says Unauthorized but really means unauthenticated. It tells the client to log in again while 403 says logging in again will not help.

Use 404 when a 403 would leak a fact. A customer asking for someone else's order gets the same 404 as for an order that never existed. Module 3 showed this for nested resources and a later lesson here goes deeper.

---

## 3. Designing a Small Set of Real Roles

Start from jobs in the business and not from screens or people. A bakery chain that sells online needs about five roles.

| Role | Who Holds It | Main Permissions |
|---|---|---|
| customer | Anyone who buys | `order:create` and `order:read_own` |
| support_agent | The complaints desk | `order:read_any` and `refund:create` |
| store_manager | One person per outlet | `menu:update` and `stock:update` |
| finance | The accounts team | `refund:approve` and `payout:approve` |
| admin | One or two IT owners | `user:manage` and `role:assign` |

- Name permissions as resource and action so they read well in code and logs.
- Keep roles few. Five to fifteen cover most products.
- Admin manages people and roles and does not hold every permission.
- A user with two roles gets the union of both lists.

---

## 4. Check Permissions and Not Role Names

The most common RBAC mistake hides in one line.

```js
if (req.user.role === "admin" || req.user.role === "finance") {
  await approveRefund(req.params.id);
}
```

Now every handler knows job titles. Adding a finance lead means finding and editing every such line. Adding support agents to one line in a hurry hands them everything else it guards.

```js
const ROLE_PERMISSIONS = {
  support_agent: ["order:read_any", "customer:read", "refund:create"],
  finance: ["order:read_any", "refund:create", "refund:approve", "payout:approve"],
};

const can = (user, permission) =>
  user.roles.some((role) => ROLE_PERMISSIONS[role]?.includes(permission));

if (!can(req.user, "refund:approve")) {
  return res.status(403).json({ error: "forbidden", needs: "refund:approve" });
}
```

The code now asks only whether this caller may approve a refund. Which roles carry that power lives in one table. A new role needs a row of data and no deploy.

- **Checking Role Names**: Job titles spread through handlers. Each new role means a hunt through the code.
- **Checking Permissions**: Code names the action it guards. Roles change in one table and every route follows.

> **Golden Rule**
> 
> Write `can(user, "refund:create")` and never `role === "admin"`. Permissions belong in code and roles belong in data.

---

## 5. One Central Check on the Server

Checks scattered through handlers get forgotten. Put them in one middleware or policy layer that every request passes.

![No valid token gets 401. A route with no listed permission gets 403 and so do roles without the permission. A record the caller may not see gets 404. Otherwise the handler runs and writes an audit row](../images/rbac/check.png)

*Every route passes the same gate in the same order.*

Each route declares its permission beside its path. The gate reads it before any handler runs.

```js
const routes = [
  { method: "POST", path: "/refunds", needs: "refund:create" },
  { method: "POST", path: "/refunds/:id/approve", needs: "refund:approve" },
  { method: "PATCH", path: "/menu/:item", needs: "menu:update" },
  { method: "GET", path: "/reports/gst" },
];
```

- **Default deny:** The GST report lists no permission so the gate refuses it. A forgotten rule fails closed.
- **The UI is not a guard:** Hiding the Approve button helps people. Anyone with the token can still call the API with curl.
- **Test the grid:** Call every route as every role and compare the answers with an expected table.

---

## 6. Role Hierarchies and Separation of Duties

Two refinements arrive once the basic table works.

**Hierarchies** let one role inherit another. A support lead can inherit support agent and add `customer:export` on top. Keep chains short and never let admin inherit every other role.

**Separation of duties** splits a risky task so one person cannot finish it alone. Whoever creates a payout or refund cannot approve it.

| Kind | Rule | Bakery Example |
|---|---|---|
| Static | Nobody holds both conflicting roles | No user is both support_agent and finance |
| Dynamic | Both roles allowed but one per session | A manager covering the support desk acts as one at a time |
| Per record | Whoever started an item cannot finish it | The clerk who raised R-2 cannot approve R-2 |

NIST's RBAC standard defines the first two. The per record rule needs the record so it runs in the handler after the role check.

```js
if (refund.createdBy === req.user.id) {
  return res.status(403).json({ error: "creator_cannot_approve" });
}
```

---

## 7. Least Privilege and Break Glass Access

Give each role the smallest set of permissions its job needs and grow it only when a real task demands it.

- A store manager edits menus but never approves refunds.
- Admin assigns roles but cannot move money.
- Seasonal staff get role assignments with an end date.

Emergencies still happen. A payment gateway fails at midnight and no finance staff are awake. Break glass covers this without permanent power.

1. A user holding `break_glass:use` asks for a temporary incident role and types a reason.
2. The role expires by itself after a short window such as 60 minutes.
3. The owner gets an alert the moment it opens.
4. Every action in the window is logged and reviewed the next morning.

```json
{
  "at": "2026-12-21T23:14:05+05:30",
  "user": "usr_admin_1",
  "action": "POST /refunds/R-3/approve",
  "permission": "refund:approve",
  "decision": "allow",
  "via": "break_glass",
  "reason": "gateway outage INC-77"
}
```

Log denials too. A burst of 403 answers from one account often means a stolen token or a curious insider.

---

## 8. Roles in the Token or Looked Up per Request

Roles can ride inside the access token or come from the database on each request.

![A token issued at 09:00 says finance and the role is removed at 09:02. The token keeps approving refunds until 09:15 while a lookup returns 403 on the next call](../images/rbac/staleness.png)

*A role inside a token is a photo taken at login.*

| Point | Roles in the Token | Lookup per Request |
|---|---|---|
| Speed | No database call | One read often cached for 30 to 60 seconds |
| Freshness | Stale until the token expires | Applies on the next request |
| Token size | Grows with every role | Only the user id |
| Removing access | Wait for expiry or keep a deny list | Change one row |

A common middle path keeps role names in a token that lives 5 to 15 minutes and looks up fresh roles for money and admin routes. Never pack the full permission list into a JWT because it bloats every request.

---

## 9. When Roles Explode

RBAC works while roles match jobs. Trouble starts when every exception becomes a new role.

![The first year has 5 roles such as support_agent. Splits by outlet and shift and limit bring 64 roles by the third year with names such as manager_outlet_3_cakes](../images/rbac/explosion.png)

*Each exception added a role and nobody removed one.*

- Role names carry places or shifts like `support_night_kannur`.
- People hold six roles to do one job.
- Rules like refunds under ₹2,000 or only your own outlet cannot be a role at all.

That last sign is the real limit. Such rules depend on facts about the user and the record and the time. The next lesson handles them with attributes.

---

## 10. A Real Story: The Christmas Refunds

Thalassery on the Malabar coast is often called the town where India's first Christmas cake was baked in 1883.

A family bakery chain there runs seven outlets around Thalassery and Kannur plus an online shop that ships plum cakes across India. Founder Shahana Moideen took over from her father. Developer Nithin Kannoth built the API in Node.js on PostgreSQL.

Refunds and price changes and customer exports sat behind 31 checks of `role === "admin"`. In December orders jumped from about 120 a day to 1,900 and complaints about crushed cakes poured in. Twelve seasonal agents could read orders but not refund them. Editing 31 checks would take a week so Shahana had Nithin make them admins until January.

Admin could also approve its own refunds and change the UPI ID on a cash on delivery refund. Each refund row stored `approvedBy: "admin"` and not the person. One seasonal agent raised 143 refunds on delivered cash orders to three UPI IDs he controlled and approved each himself. In 19 days ₹2.6 lakh left the account before finance caught it at the January GST reconciliation.

![Refunds need admin in 31 places so twelve seasonal agents become admins. One raises and approves 143 refunds while rows name only admin and ₹2.6 lakh goes in 19 days](../images/rbac/story.png)

*One shortcut handed the whole system to temporary staff.*

The bank recovered ₹1.1 lakh. Nithin rebuilt authorization before the next season.

> 💡 **Step by Step**
> 
> - He mapped 14 permissions to five roles in one database table.
> - One middleware replaced the 31 checks. Routes with no permission listed answer 403.
> - Support agents got `refund:create` and only finance got `refund:approve`. Nobody approves a refund they raised.
> - Admin shrank to users and roles plus a 60 minute break glass role that texts Shahana.
> - Every decision writes an audit row with the user id and permission and refund id.
> - Seasonal agents get `support_agent` ending on 10 January and roles are looked up on every refund call.

The next December brought 1,180 refund requests and each needed two people. Then Shahana asked that each manager edit only his own outlet's menu. Nithin's first idea was seven new roles and he stopped right there.

---

## 11. Build RBAC in Node.js

This demo runs a bakery API on `node:http` with one permission gate and a fake clock.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

let minute = 0;
let roleSource = "lookup";

const ROLES = {
  customer: ["order:create", "order:read_own"],
  support_agent: ["order:read_any", "customer:read", "refund:create"],
  store_manager: ["order:read_any", "menu:update", "stock:update"],
  finance: ["order:read_any", "refund:create", "refund:approve", "payout:approve"],
  admin: ["user:manage", "role:assign", "audit:read", "break_glass:use"],
  incident: ["order:read_any", "refund:approve", "menu:update"],
};

const users = new Map([
  ["cust_41", ["customer"]],
  ["cust_52", ["customer"]],
  ["agent_7", ["support_agent"]],
  ["mgr_3", ["store_manager"]],
  ["fin_1", ["finance"]],
  ["fin_2", ["finance"]],
  ["admin_1", ["admin"]],
]);

const orders = new Map([
  ["ORD-2041", { owner: "cust_41", total: 850 }],
  ["ORD-2042", { owner: "cust_52", total: 480 }],
  ["ORD-2043", { owner: "cust_52", total: 1200 }],
]);
const menu = new Map([["plum-cake", 600]]);
const refunds = new Map();
const grants = [];
const alerts = [];
const audit = [];
const tokens = new Map();

const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;
const row = (left, right) => console.log(`  ${left.padEnd(40)}${right}`.trimEnd());

const issue = (sub, ttl) => {
  const token = `tok_${tokens.size + 1}`;
  tokens.set(token, { sub, roles: [...users.get(sub)], exp: minute + ttl });
  return token;
};

const baseRoles = (claims) => (roleSource === "token" ? claims.roles : users.get(claims.sub));
const tempRoles = (sub) => grants.filter((g) => g.user === sub && g.until > minute).map((g) => g.role);
const permissionsOf = (roles) => new Set(roles.flatMap((r) => ROLES[r] ?? []));

const fail = (status, error) => ({ status, data: { error } });

const routes = [
  {
    method: "GET",
    path: "/orders/:id",
    needs: ["order:read_any", "order:read_own"],
    run: ({ user, perms, params }) => {
      const order = orders.get(params.id);
      if (!order || (!perms.has("order:read_any") && order.owner !== user)) return fail(404, "order_not_found");
      return { status: 200, data: { id: params.id, ...order } };
    },
  },
  {
    method: "PATCH",
    path: "/menu/:item",
    needs: ["menu:update"],
    run: ({ params, body }) => {
      menu.set(params.item, body.price);
      return { status: 200, data: { item: params.item, price: body.price } };
    },
  },
  {
    method: "POST",
    path: "/refunds",
    needs: ["refund:create"],
    run: ({ user, body }) => {
      const id = `R-${refunds.size + 1}`;
      refunds.set(id, { order: body.order, amount: body.amount, createdBy: user, status: "pending" });
      return { status: 201, data: { id, ...refunds.get(id) } };
    },
  },
  {
    method: "POST",
    path: "/refunds/:id/approve",
    needs: ["refund:approve"],
    run: ({ user, params }) => {
      const refund = refunds.get(params.id);
      if (!refund) return fail(404, "refund_not_found");
      if (refund.createdBy === user) return fail(403, "creator_cannot_approve");
      if (refund.status !== "pending") return fail(409, "already_paid");
      Object.assign(refund, { status: "paid", approvedBy: user });
      return { status: 200, data: { id: params.id, ...refund } };
    },
  },
  {
    method: "POST",
    path: "/break-glass",
    needs: ["break_glass:use"],
    run: ({ user, body }) => {
      if (!body.reason) return fail(400, "reason_required");
      grants.push({ user, role: "incident", until: minute + 60, reason: body.reason });
      alerts.push(`SMS to owner: ${user} used break glass "${body.reason}"`);
      return { status: 200, data: { role: "incident", until: minute + 60 } };
    },
  },
  {
    method: "DELETE",
    path: "/users/:user/roles/:role",
    needs: ["role:assign"],
    run: ({ params }) => {
      users.set(params.user, users.get(params.user).filter((r) => r !== params.role));
      return { status: 200, data: { user: params.user, roles: users.get(params.user) } };
    },
  },
  {
    method: "GET",
    path: "/reports/gst",
    run: () => ({ status: 200, data: { rows: 0 } }),
  },
];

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
  if (!claims || claims.exp <= minute) return send(401, { error: "login_required" });
  const found = match(req.method, req.url);
  if (!found) return send(404, { error: "not_found" });
  const { route, params } = found;
  const base = permissionsOf(baseRoles(claims));
  const perms = permissionsOf([...baseRoles(claims), ...tempRoles(claims.sub)]);
  const log = (permission, result) => audit.push({ minute, user: claims.sub, route: `${req.method} ${req.url}`, permission, result });
  if (!route.needs) {
    log("none listed", "deny 403");
    return send(403, { error: "no_rule_for_route" });
  }
  const held = route.needs.find((p) => perms.has(p));
  if (!held) {
    log(route.needs[0], "deny 403");
    return send(403, { error: "forbidden", needs: route.needs[0] });
  }
  const out = route.run({ user: claims.sub, perms, params, body });
  log(held, `${out.status < 400 ? "allow" : "deny"} ${out.status}${base.has(held) ? "" : " break glass"}`);
  send(out.status, out.data);
});

await new Promise((resolve) => server.listen(0, resolve));
const origin = `http://127.0.0.1:${server.address().port}`;

const call = async (method, path, token, body) => {
  const headers = {};
  if (token) headers.Authorization = `Bearer ${token}`;
  if (body) headers["Content-Type"] = "application/json";
  const res = await fetch(origin + path, { method, headers, body: body ? JSON.stringify(body) : undefined });
  return { status: res.status, data: await res.json() };
};

const show = (label, { status, data }, good) => {
  if (status >= 400) return row(label, `${status} ${data.needs ? `needs ${data.needs}` : data.error}`);
  row(label, `${status} ${good(data)}`);
};

const t = Object.fromEntries([...users.keys()].map((u) => [u, issue(u, 200)]));

console.log("1. Roles expand to permissions");
for (const [role, perms] of Object.entries(ROLES)) row(role, perms.join(" "));

console.log("\n2. One check before every handler");
show("GET /orders/ORD-2041 with no token", await call("GET", "/orders/ORD-2041"));
show("GET /orders/ORD-2041 as cust_41", await call("GET", "/orders/ORD-2041", t.cust_41), (d) => `own order ${rupees(d.total)}`);
show("GET /orders/ORD-2042 as cust_41", await call("GET", "/orders/ORD-2042", t.cust_41));
show("GET /orders/ORD-2042 as agent_7", await call("GET", "/orders/ORD-2042", t.agent_7), (d) => `order of ${d.owner}`);
show("PATCH /menu/plum-cake as agent_7", await call("PATCH", "/menu/plum-cake", t.agent_7, { price: 650 }));
show("PATCH /menu/plum-cake as mgr_3", await call("PATCH", "/menu/plum-cake", t.mgr_3, { price: 650 }), (d) => `plum cake now ${rupees(d.price)}`);
show("GET /reports/gst as fin_1", await call("GET", "/reports/gst", t.fin_1));

console.log("\n3. Separation of duties on refunds");
const refundRow = (d) => `${d.id} ${rupees(d.amount)} for ${d.order} ${d.status}`;
show("POST /refunds as agent_7", await call("POST", "/refunds", t.agent_7, { order: "ORD-2042", amount: 480 }), refundRow);
show("approve R-1 as agent_7", await call("POST", "/refunds/R-1/approve", t.agent_7));
show("approve R-1 as fin_1", await call("POST", "/refunds/R-1/approve", t.fin_1), (d) => `${d.id} ${d.status}`);
show("POST /refunds as fin_1", await call("POST", "/refunds", t.fin_1, { order: "ORD-2043", amount: 1200 }), refundRow);
show("approve R-2 as fin_1", await call("POST", "/refunds/R-2/approve", t.fin_1));
show("approve R-2 as fin_2", await call("POST", "/refunds/R-2/approve", t.fin_2), (d) => `${d.id} ${d.status}`);

console.log("\n4. Break glass for the admin");
minute = 10;
for (const amount of [300, 250, 520, 640]) await call("POST", "/refunds", t.agent_7, { order: "ORD-2043", amount });
row("agent_7 raises R-3 to R-6", "201 four refunds pending");
show("approve R-3 as admin_1", await call("POST", "/refunds/R-3/approve", t.admin_1));
show("POST /break-glass with no reason", await call("POST", "/break-glass", t.admin_1, {}));
show("POST /break-glass with a reason", await call("POST", "/break-glass", t.admin_1, { reason: "gateway outage INC-77" }), (d) => `${d.role} role until minute ${d.until}`);
row("alert", alerts[0]);
show("approve R-3 as admin_1", await call("POST", "/refunds/R-3/approve", t.admin_1), (d) => `${d.id} ${d.status}`);
minute = 71;
show("approve R-4 as admin_1 at minute 71", await call("POST", "/refunds/R-4/approve", t.admin_1));

console.log("\n5. Roles in the token or looked up per request");
minute = 80;
const short = issue("fin_2", 15);
row("minute 80 fin_2 gets a new token", `roles [${tokens.get(short).roles}] until minute 95`);
minute = 82;
show("minute 82 admin_1 removes finance", await call("DELETE", "/users/fin_2/roles/finance", t.admin_1), (d) => `fin_2 roles [${d.roles}]`);
minute = 83;
roleSource = "token";
show("approve R-4 with roles from the token", await call("POST", "/refunds/R-4/approve", short), (d) => `${d.id} ${d.status} on a stale role`);
roleSource = "lookup";
show("approve R-5 with roles looked up", await call("POST", "/refunds/R-5/approve", short));
minute = 96;
roleSource = "token";
show("minute 96 old token", await call("POST", "/refunds/R-5/approve", short));
const fresh = issue("fin_2", 15);
row("fin_2 refreshes the token", `roles [${tokens.get(fresh).roles}]`);
show("approve R-5 with the new token", await call("POST", "/refunds/R-5/approve", fresh));

console.log("\n6. The audit log");
const denied = audit.filter((a) => a.result.startsWith("deny")).length;
row("decisions logged", `${audit.length} with ${audit.length - denied} allowed and ${denied} denied`);
for (const a of audit.filter((x) => x.user === "admin_1" || x.result.includes("break glass"))) {
  row(`minute ${a.minute} ${a.user}`, `${a.route}  ${a.permission}  ${a.result}`);
}

server.close();
```

Save the file as rbac.mjs and run `node rbac.mjs` in a terminal.

```plaintext
1. Roles expand to permissions
  customer                                order:create order:read_own
  support_agent                           order:read_any customer:read refund:create
  store_manager                           order:read_any menu:update stock:update
  finance                                 order:read_any refund:create refund:approve payout:approve
  admin                                   user:manage role:assign audit:read break_glass:use
  incident                                order:read_any refund:approve menu:update

2. One check before every handler
  GET /orders/ORD-2041 with no token      401 login_required
  GET /orders/ORD-2041 as cust_41         200 own order ₹850
  GET /orders/ORD-2042 as cust_41         404 order_not_found
  GET /orders/ORD-2042 as agent_7         200 order of cust_52
  PATCH /menu/plum-cake as agent_7        403 needs menu:update
  PATCH /menu/plum-cake as mgr_3          200 plum cake now ₹650
  GET /reports/gst as fin_1               403 no_rule_for_route

3. Separation of duties on refunds
  POST /refunds as agent_7                201 R-1 ₹480 for ORD-2042 pending
  approve R-1 as agent_7                  403 needs refund:approve
  approve R-1 as fin_1                    200 R-1 paid
  POST /refunds as fin_1                  201 R-2 ₹1,200 for ORD-2043 pending
  approve R-2 as fin_1                    403 creator_cannot_approve
  approve R-2 as fin_2                    200 R-2 paid

4. Break glass for the admin
  agent_7 raises R-3 to R-6               201 four refunds pending
  approve R-3 as admin_1                  403 needs refund:approve
  POST /break-glass with no reason        400 reason_required
  POST /break-glass with a reason         200 incident role until minute 70
  alert                                   SMS to owner: admin_1 used break glass "gateway outage INC-77"
  approve R-3 as admin_1                  200 R-3 paid
  approve R-4 as admin_1 at minute 71     403 needs refund:approve

5. Roles in the token or looked up per request
  minute 80 fin_2 gets a new token        roles [finance] until minute 95
  minute 82 admin_1 removes finance       200 fin_2 roles []
  approve R-4 with roles from the token   200 R-4 paid on a stale role
  approve R-5 with roles looked up        403 needs refund:approve
  minute 96 old token                     401 login_required
  fin_2 refreshes the token               roles []
  approve R-5 with the new token          403 needs refund:approve

6. The audit log
  decisions logged                        25 with 15 allowed and 10 denied
  minute 10 admin_1                       POST /refunds/R-3/approve  refund:approve  deny 403
  minute 10 admin_1                       POST /break-glass  break_glass:use  deny 400
  minute 10 admin_1                       POST /break-glass  break_glass:use  allow 200
  minute 10 admin_1                       POST /refunds/R-3/approve  refund:approve  allow 200 break glass
  minute 71 admin_1                       POST /refunds/R-4/approve  refund:approve  deny 403
  minute 82 admin_1                       DELETE /users/fin_2/roles/finance  role:assign  allow 200
```

Here is what each part of the code does.

1. **ROLES and users.** Each role maps to permissions and each user holds roles. Only break glass grants the incident role.
2. **routes.** Each route names the permissions it accepts. The GST report names none.
3. **The server gate.** It answers 401 without a live token and 403 when no held permission matches. It logs every decision.
4. **The handlers.** Orders answer 404 to a customer who is not the owner. Approvals refuse whoever created the refund.
5. **The break glass route.** It demands a reason and grants the incident role for 60 minutes.
6. **roleSource.** It switches between roles copied into the token and roles read from the users map.

Notice that fin_1 holds `refund:approve` and still could not approve R-2. The admin approved only inside the break glass window. The token copy approved R-4 after its role was gone.

Try these changes yourself.

1. Add a support_lead role that inherits support_agent and adds `customer:export`.
2. Refuse to start when a route lists no permission.
3. Stop anyone from holding both support_agent and finance.

---

## 12. Common Mistakes

These mistakes turn roles into a false sense of safety.

- Checking role names in handlers instead of permissions.
- Hiding buttons in the UI and skipping the server check.
- New routes that stay open until someone remembers to protect them.
- An admin role that can also move money.
- One person creating and approving the same refund.
- A new role for every exception.

---

## 13. Interview Questions

These questions test authorization beyond a login check.

| Question | Short Answer |
|---|---|
| How is authorization different from authentication? | Authentication proves who the caller is. Authorization decides what that caller may do. |
| What is RBAC? | Each user holds roles and each role carries a list of permissions. Code checks permissions. |
| Why check permissions instead of role names? | Roles then change in one table with no code edit. |
| When do you return 401 or 403 or 404? | 401 when not logged in and 403 when not allowed. 404 when admitting the record exists would leak data. |
| Where should authorization run? | In one server middleware or policy layer. The UI only hides buttons. |
| What is separation of duties? | Splitting a risky task so the creator of a payout cannot approve it. |
| Roles in a JWT or looked up? | Token roles skip a lookup but stay stale until expiry. Short tokens plus a lookup on money routes is common. |
| How do roles differ from OAuth scopes? | Scopes limit what a client app may do for a user. Roles limit what the user may do at all. |

---

## 14. Quick Revision

Here is the lesson in short.

- 401 means log in and 403 means not allowed.
- A role bundles permissions named like `refund:create` and code checks the permission.
- One central gate refuses any route without a rule and hides other people's records with 404.
- Nobody creates and approves the same payout.
- Admin stays narrow and break glass is short and audited.
- Token roles are fast but stale. Too many roles means the rules need attributes.

The next lesson **ABAC** replaces exploding roles with rules built from attributes of the user and the resource and the request.
