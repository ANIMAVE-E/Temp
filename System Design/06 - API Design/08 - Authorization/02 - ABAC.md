# ABAC

*API Design › Authorization*

Source: https://algorithmxlr8.io/api-design/abac

RBAC gave every job a role. Then the rules began to depend on facts. A manager may refund only for her own showroom and only below ₹50,000 and only while the showroom is open. Each fact became a new role and the role list exploded. **Attribute Based Access Control** or ABAC stops hiding facts in role names. It reads the facts at request time and checks them against a few written rules.

![A Golaghat manager asks to approve a ₹42,000 Golaghat refund at 11:00 on an enrolled phone. The rules allow or deny and log why](../images/abac/overview.png)

*Four groups of facts go in and one logged decision comes out.*

This lesson covers the four kinds of attributes and how to turn a policy sentence into a rule. You will mix roles with attributes and pick a source for each fact. Then come deny overrides and testing and caching and audit logs. An appliance chain in Sivasagar shows how one forgotten role paid out ₹4.6 lakh.

---

## 1. Understanding the Words

These terms follow the NIST guide to ABAC.

- **Attribute:** A named fact with a value such as `branch = Golaghat`.
- **Subject:** The user or service making the request.
- **Resource:** The record being acted on such as a refund.
- **Action:** What the subject wants to do such as `refund:approve`.
- **Environment:** Facts about the moment such as the hour or the network.
- **Rule:** A condition over attributes with an effect of allow or deny.
- **Decision point:** The one function that turns attributes into allow or deny with a reason.
- **Decision log:** A record of each decision with its rule and attribute values.

> 💡 **Think of It Like This**
> 
> Think about the fuel card a transport company gives each truck driver. At any diesel station the machine decides in a second. The card must belong to a driver still on the payroll. Its truck number must match the bill and the fuel must be diesel.
> 
> Next the machine reads the station and the clock. Fills work only in states on the route and only from 5 AM to 11 PM. A card reported lost is refused even when all else fits. Anything the owner never listed such as cash is refused too. Every swipe shows on the monthly statement with a reason.
> 
> **The driver's details are subject attributes and the truck and fuel are resource attributes. Filling diesel is the action. The station and clock are the environment. The lost card block is deny overrides allow. Refusing anything unlisted is default deny. The statement line is the decision log.**

---

## 2. The Four Kinds of Attributes

Every decision reads facts from four places. Each has its own owner and changes at its own speed.

| Kind | Example Attributes | Usual Source |
|---|---|---|
| Subject | Department and region and clearance and employment status and roles | HR system or identity provider |
| Resource | Owner and branch and amount and status and sensitivity | Your database row |
| Action | Approve or export or delete | The route called |
| Environment | Time of day and IP range and device trust | The server and the connection |

The power comes from comparing one kind with another. A good rule never names Golaghat. It says the user's branch must equal the refund's branch. That covers eight showrooms today and eighty tomorrow.

---

## 3. Writing a Rule From Attributes

Business people already speak in attributes. Here is a line from a refund policy.

**A branch manager may approve refunds up to ₹50,000 for orders from their own branch during working hours.**

Each phrase maps to one check.

| Phrase | Kind | Check |
|---|---|---|
| branch manager | Subject | `s.roles` holds branch_manager |
| approve refunds | Action | `refund:approve` |
| up to ₹50,000 | Resource | `r.amount` is at most 50000 |
| their own branch | Subject and resource | `s.branch` equals `r.branch` |
| working hours | Environment | `e.hour` from 9 up to 20 |

In code the rule becomes data with an id and an effect and named checks.

```js
const BM_OWN_BRANCH = {
  id: "BM_OWN_BRANCH",
  effect: "allow",
  role: "branch_manager",
  when: [
    ["same branch", ({ s, r }) => s.branch === r.branch],
    ["amount up to ₹50,000", ({ r }) => r.amount <= 50000],
    ["hours 09:00 to 20:00", ({ e }) => e.hour >= 9 && e.hour < 20],
  ],
};
```

Named checks pay off later. A failed request can say which check failed instead of a bare 403.

---

## 4. How Attributes Stop Role Explosion

The last lesson ended with roles multiplying for every branch and limit and shift. Here is that growth next to the attribute version.

![Roles alone needed a role per showroom per limit per shift for 52 roles. Attributes need 4 roles and 6 rules](../images/abac/explosion.png)

*Facts moved out of role names and into attributes.*

ABAC keeps roles. A role is just one more subject attribute and good designs use both.

- **Roles Decide the Kind of Work**: Coarse and stable. Can this person approve refunds at all? Checked first and cheaply from the token.
- **Attributes Decide This Request**: Fine and changing. This refund at this branch at this hour on this phone. Checked next with fresh data.

A sales clerk without `refund:approve` fails the role check before any attribute is fetched. Only requests that pass it pay for lookups.

> **Golden Rule**
> 
> Roles say who may do a kind of work. Attributes say which records and when. A role name should never contain a place or an amount or a shift.

---

## 5. Where Attributes Come From

A stale branch or a forged amount makes a perfect rule give the wrong answer. So each fact must come from the system that owns it.

![Roles come from the token. Branch and status come from HR with a short cache. Refund facts come from the refunds table. Hour and device come from the server](../images/abac/sources.png)

*Each fact comes from its owner.*

| Point | Claims in the Token | Lookup at Decision Time |
|---|---|---|
| Speed | No extra call | One read cached for 30 to 60 seconds |
| Freshness | Fixed until the token expires | Fresh on the next request or cache expiry |
| Good for | User id and roles | Branch and status and limits |
| Risk | A moved or suspended user keeps old powers | Load on the HR service |

- **Resource facts:** Read the refund row on the server. Never trust a branch or amount in the request body.
- **Environment facts:** Use the server clock and the connection IP. A client can lie about its own time.
- **Device trust:** Needs proof such as a device management certificate. A plain header can be copied.

---

## 6. Deny Overrides and Default Deny

Rules will overlap. A combining rule settles what happens when one allows and another denies.

![After the role check any matching deny rule denies. Otherwise a matching allow rule allows and no match denies with the failed checks](../images/abac/combine.png)

*Deny rules run first and silence means no.*

**Deny overrides allow** means one matching deny beats every allow. Use it for facts that must always stop the action.

- An employee whose status is not active.
- Whoever raised the refund trying to approve it.
- A refund that is on hold or already paid.
- A phone that IT has not enrolled.

**Default deny** means no matching allow gives a refusal. A missing rule fails closed and a typo refuses people loudly instead of letting everyone through.

> **Golden Rule**
> 
> Deny rules first and allow rules second and refuse when nothing matches. Never end with a rule that allows everything left over.

---

## 7. Testing Rules With a Decision Table

Rules over many attributes go wrong in small ways. A decision table lists cases with expected answers and runs on every deploy.

| Case | Changed Attribute | Expected |
|---|---|---|
| Own branch ₹42,000 at 11:00 | None | Allow |
| Exactly ₹50,000 | amount | Allow |
| ₹50,001 | amount | Deny |
| Dibrugarh refund | branch | Deny |
| At 20:00 | hour | Deny |
| Manager raised it | raisedBy | Deny |
| Suspended manager | status | Deny |

Start from one passing request and change one attribute per row. Test exact limits because off by one bugs hide there. Add a row whenever a bug or audit finds a gap.

---

## 8. Speed and Caching

ABAC needs more facts than RBAC and fetching them is most of the cost.

- Run the cheap role check before any lookup.
- Load the resource row once for both the rule check and the handler.
- Cache subject attributes for 30 to 60 seconds. That window is how long a suspension takes to bite.
- For lists turn rules into a filter such as `WHERE branch = $1` instead of checking rows one by one.
- Cache whole decisions only if the key holds every attribute the rules read. Otherwise a paid refund keeps an old allow.

The rule check takes microseconds while one HR call takes 25 ms. So most teams cache attributes and evaluate rules fresh each time.

---

## 9. Explaining Every Decision

An auditor will ask why a refund was approved. The honest answer is a rule plus a set of facts so log both.

```json
{
  "at": "2026-10-14T22:40:12+05:30",
  "user": "bm_dibrugarh",
  "action": "refund:approve",
  "refund": "R-4417",
  "decision": "deny",
  "rule": "DEFAULT_DENY",
  "reasons": ["BM_OWN_BRANCH failed same branch and hours 09:00 to 20:00"],
  "subject": { "branch": "Dibrugarh", "status": "active", "from": "lookup" },
  "resource": { "branch": "Golaghat", "amount": 18400, "status": "pending" },
  "env": { "hour": 22, "enrolled": true }
}
```

- **The rule id** names the line of policy that decided.
- **Attribute values** show what the server believed then even if HR changed them later.
- **Reasons** tell staff what to fix. Public clients get a short message that does not reveal the rules.

---

## 10. The Cost of ABAC

ABAC buys flexibility and pays in clarity.

- Who can approve this refund no longer has a list as its answer. You must run the rules against every user.
- Twenty rules with exceptions interact in ways nobody can hold in their head.
- Rules in handler code need a deploy per change and only developers can read them.
- Every attribute source is a dependency. When HR is down the gate must refuse.

Keep rules few and give each an id and an owner. When they outgrow a page teams move them into a policy language with its own engine. The next lesson covers that.

---

## 11. A Real Story: The Refunds Approved From the Wrong Showroom

Sivasagar in Upper Assam was once the seat of the Ahom kings and its Rang Ghar pavilion still draws visitors.

A family appliance chain there sells televisions and fridges from eight showrooms. Founder Bornali Rajkhowa runs it and developer Rupjyoti Borgohain built its Node.js API.

By 2026 it had 52 roles with names like `mgr_golaghat_upto_50k`. Removing a role needed an IT ticket that nobody owned.

During the Rongali Bihu sale in April manager Hiranya moved from Golaghat to open the Dibrugarh showroom. IT added his Dibrugarh role and left the Golaghat one. The new Golaghat manager held 23 return refunds until the goods reached the warehouse. She wrote the hold in a comment field the API never read.

On 11 April at 10:40 PM Hiranya cleared his queue from his phone at home. It still showed Golaghat refunds and he approved all 23 worth ₹4.6 lakh. Nine returned boxes never arrived and ₹1.9 lakh was lost.

![Hiranya keeps his old Golaghat role and approves 23 held refunds from his phone at 10:40 PM. ₹4.6 lakh is paid and nine boxes are lost](../images/abac/story.png)

*A forgotten role kept working for a showroom he had left.*

Bornali wanted one promise. A manager approves only for the showroom HR says he runs and only while it is open.

> 💡 **Step by Step**
> 
> - Rupjyoti cut 52 roles to four. They are sales staff and branch manager and regional manager and finance.
> - Branch and status now come from HR with a 60 second cache.
> - Hold became a real refund status that a deny rule reads.
> - Six rules replaced the role names with deny rules running first.
> - A decision table of 40 cases runs in CI before every deploy.
> - Every decision logs its rule id and attribute values.

In the Durga Puja sale that October the gate refused 204 of 1,480 refunds and each refusal named its rule. No branch manager approved for another showroom. By November festival exceptions had pushed the rules to 19. Rupjyoti's table caught two that contradicted each other and he began looking for a better home for policies.

---

## 12. Build ABAC in Node.js

This demo guards a refund API with a role check and attribute rules. A fake clock keeps the output stable.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

let now = 11 * 3600;
let subjectSource = "lookup";
let cacheSeconds = 0;
let hrLookups = 0;
const HR_COST_MS = 25;

const ROLE_PERMS = {
  sales_staff: ["refund:create"],
  branch_manager: ["refund:create", "refund:approve"],
  regional_manager: ["refund:approve"],
};

const REGION = { Golaghat: "west", Sivasagar: "west", Dibrugarh: "east", Sonari: "east" };

const hr = new Map([
  ["sales_7", { roles: ["sales_staff"], branch: "Golaghat", status: "active" }],
  ["bm_golaghat", { roles: ["branch_manager"], branch: "Golaghat", status: "active" }],
  ["bm_moved", { roles: ["branch_manager"], branch: "Golaghat", status: "active" }],
  ["rm_west", { roles: ["regional_manager"], branch: "Sivasagar", status: "active" }],
]);

const refunds = new Map([
  ["R-101", { branch: "Golaghat", amount: 42000, status: "pending", raisedBy: "sales_7" }],
  ["R-102", { branch: "Dibrugarh", amount: 18000, status: "pending", raisedBy: "sales_9" }],
  ["R-103", { branch: "Golaghat", amount: 64000, status: "pending", raisedBy: "sales_7" }],
  ["R-104", { branch: "Golaghat", amount: 12500, status: "on_hold", raisedBy: "sales_7" }],
  ["R-105", { branch: "Golaghat", amount: 15000, status: "pending", raisedBy: "sales_7" }],
  ["R-106", { branch: "Golaghat", amount: 21000, status: "pending", raisedBy: "sales_7" }],
  ["R-107", { branch: "Golaghat", amount: 9000, status: "pending", raisedBy: "sales_7" }],
]);
for (let i = 201; i <= 212; i++) refunds.set(`R-${i}`, { branch: "Sivasagar", amount: 8000, status: "pending", raisedBy: "sales_3" });

const enrolled = new Set(["phone-g1", "phone-m1", "phone-r1"]);
const devices = { bm_golaghat: "phone-g1", bm_moved: "phone-m1", rm_west: "phone-r1", sales_7: "phone-s7" };

const rules = [
  { id: "INACTIVE_EMPLOYEE", effect: "deny", when: [["status not active", ({ s }) => s.status !== "active"]] },
  { id: "SELF_APPROVAL", effect: "deny", when: [["approver raised it", ({ s, r }) => s.id === r.raisedBy]] },
  { id: "NOT_PENDING", effect: "deny", when: [["refund not pending", ({ r }) => r.status !== "pending"]] },
  { id: "UNENROLLED_DEVICE", effect: "deny", when: [["device not enrolled", ({ e }) => !e.enrolled]] },
  {
    id: "BM_OWN_BRANCH",
    effect: "allow",
    role: "branch_manager",
    when: [
      ["same branch", ({ s, r }) => s.branch === r.branch],
      ["amount up to ₹50,000", ({ r }) => r.amount <= 50000],
      ["hours 09:00 to 20:00", ({ e }) => e.hour >= 9 && e.hour < 20],
    ],
  },
  {
    id: "RM_OWN_REGION",
    effect: "allow",
    role: "regional_manager",
    when: [
      ["same region", ({ s, r }) => s.region === r.region],
      ["amount up to ₹2,00,000", ({ r }) => r.amount <= 200000],
    ],
  },
];

const decide = (input) => {
  for (const rule of rules.filter((x) => x.effect === "deny")) {
    if (rule.when.every(([, test]) => test(input))) return { decision: "deny", rule: rule.id, reasons: rule.when.map(([name]) => name) };
  }
  const failed = [];
  for (const rule of rules.filter((x) => x.effect === "allow" && input.s.roles.includes(x.role))) {
    const misses = rule.when.filter(([, test]) => !test(input)).map(([name]) => name);
    if (!misses.length) return { decision: "allow", rule: rule.id, reasons: rule.when.map(([name]) => name) };
    failed.push(`${rule.id} failed ${misses.join(" and ")}`);
  }
  return { decision: "deny", rule: "DEFAULT_DENY", reasons: failed.length ? failed : ["no allow rule for these roles"] };
};

const hhmm = (sec) => `${String(Math.floor(sec / 3600)).padStart(2, "0")}:${String(Math.floor((sec % 3600) / 60)).padStart(2, "0")}`;
const row = (left, right) => console.log(`  ${left.padEnd(40)}${right}`.trimEnd());

const cache = new Map();
const subjectAttributes = (claims) => {
  if (subjectSource === "token") return claims.attrs;
  const hit = cache.get(claims.sub);
  if (hit && hit.until > now) return hit.attrs;
  hrLookups++;
  const { branch, status } = hr.get(claims.sub);
  const attrs = { branch, region: REGION[branch], status };
  if (cacheSeconds) cache.set(claims.sub, { attrs, until: now + cacheSeconds });
  return attrs;
};

const tokens = new Map();
const issue = (sub) => {
  const token = `tok_${tokens.size + 1}`;
  const { roles, branch, status } = hr.get(sub);
  tokens.set(token, { sub, roles: [...roles], attrs: { branch, region: REGION[branch], status } });
  return token;
};

const log = [];
const server = http.createServer(async (req, res) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const send = (status, data) => {
    res.writeHead(status, { "Content-Type": "application/json" });
    res.end(JSON.stringify(data));
  };
  const claims = tokens.get((req.headers.authorization ?? "").replace("Bearer ", ""));
  if (!claims) return send(401, { error: "login_required" });
  const m = req.url.match(/^\/refunds\/(R-\d+)\/approve$/);
  if (req.method !== "POST" || !m) return send(404, { error: "not_found" });
  if (!claims.roles.some((role) => ROLE_PERMS[role]?.includes("refund:approve"))) {
    log.push({ at: hhmm(now), user: claims.sub, refund: m[1], decision: "deny", rule: "ROLE_CHECK" });
    return send(403, { error: "forbidden", needs: "refund:approve" });
  }
  const refund = refunds.get(m[1]);
  if (!refund) return send(404, { error: "refund_not_found" });
  const s = { id: claims.sub, roles: claims.roles, ...subjectAttributes(claims) };
  const r = { id: m[1], ...refund, region: REGION[refund.branch] };
  const e = { hour: Math.floor(now / 3600), enrolled: enrolled.has(req.headers["x-device-id"]) };
  const result = decide({ s, r, e });
  log.push({
    at: hhmm(now),
    user: s.id,
    action: "refund:approve",
    refund: r.id,
    decision: result.decision,
    rule: result.rule,
    reasons: result.reasons,
    subject: { branch: s.branch, status: s.status, from: subjectSource },
    resource: { branch: r.branch, amount: r.amount, status: r.status },
    env: { hour: e.hour, enrolled: e.enrolled },
  });
  if (result.decision === "deny") return send(403, { error: "denied", rule: result.rule, reasons: result.reasons });
  Object.assign(refund, { status: "paid", approvedBy: s.id });
  send(200, { id: r.id, status: "paid", rule: result.rule });
});

await new Promise((resolve) => server.listen(0, resolve));
const origin = `http://127.0.0.1:${server.address().port}`;

const t = Object.fromEntries([...hr.keys()].map((u) => [u, issue(u)]));

const approve = async (id, user, { token, device, body } = {}) => {
  const res = await fetch(`${origin}/refunds/${id}/approve`, {
    method: "POST",
    headers: { Authorization: `Bearer ${token ?? t[user]}`, "X-Device-Id": device ?? devices[user], "Content-Type": "application/json" },
    body: JSON.stringify(body ?? {}),
  });
  const data = await res.json();
  if (res.status === 200) return `200 paid by ${data.rule}`;
  if (data.needs) return `${res.status} role check needs ${data.needs}`;
  return `${res.status} ${data.rule}${data.rule === "DEFAULT_DENY" ? ` ${data.reasons.join(" ").replace(/^\w+ failed /, "failed ")}` : ""}`;
};

console.log("1. Rules checked in this order");
for (const rule of rules) row(`${rule.effect} ${rule.id}`, `${rule.role ? `${rule.role}: ` : ""}${rule.when.map(([name]) => name).join(" and ")}`);

console.log("\n2. Decision table run before every deploy");
const manager = { id: "bm_golaghat", roles: ["branch_manager"], branch: "Golaghat", region: "west", status: "active" };
const refund = { branch: "Golaghat", region: "west", amount: 42000, status: "pending", raisedBy: "sales_7" };
const work = { hour: 11, enrolled: true };
const cases = [
  ["own branch ₹42,000 at 11:00", {}, {}, {}, "allow"],
  ["own branch exactly ₹50,000", {}, { amount: 50000 }, {}, "allow"],
  ["own branch ₹50,001", {}, { amount: 50001 }, {}, "deny"],
  ["Dibrugarh refund", {}, { branch: "Dibrugarh", region: "east" }, {}, "deny"],
  ["own branch at 20:00", {}, {}, { hour: 20 }, "deny"],
  ["refund on hold", {}, { status: "on_hold" }, {}, "deny"],
  ["manager raised it himself", {}, { raisedBy: "bm_golaghat" }, {}, "deny"],
  ["suspended manager", { status: "suspended" }, {}, {}, "deny"],
  ["phone not enrolled", {}, {}, { enrolled: false }, "deny"],
  ["regional manager ₹64,000", { id: "rm_west", roles: ["regional_manager"], branch: "Sivasagar" }, { amount: 64000 }, {}, "allow"],
];
let passed = 0;
for (const [label, sx, rx, ex, expected] of cases) {
  const got = decide({ s: { ...manager, ...sx }, r: { ...refund, ...rx }, e: { ...work, ...ex } });
  const ok = got.decision === expected;
  if (ok) passed++;
  row(label, `${expected.padEnd(6)}${got.rule.padEnd(19)}${ok ? "pass" : "FAIL"}`);
}
row("result", `${passed} of ${cases.length} cases pass`);

console.log("\n3. Roles first and then attributes at 11:00");
row("R-101 as sales_7", await approve("R-101", "sales_7"));
row("R-101 as bm_golaghat", await approve("R-101", "bm_golaghat"));
row("R-102 Dibrugarh as bm_golaghat", await approve("R-102", "bm_golaghat", { body: { branch: "Golaghat" } }));
row("R-103 ₹64,000 as bm_golaghat", await approve("R-103", "bm_golaghat"));
row("R-103 ₹64,000 as rm_west", await approve("R-103", "rm_west"));
row("R-104 on hold as bm_golaghat", await approve("R-104", "bm_golaghat"));
row("R-105 from phone-x9", await approve("R-105", "bm_golaghat", { device: "phone-x9" }));
now = 21 * 3600;
row("R-105 at 21:00 as bm_golaghat", await approve("R-105", "bm_golaghat"));
row("HR lookups so far", `${hrLookups} because sales_7 stopped at the role check`);

console.log("\n4. Branch from the token or from HR");
now = 9 * 3600 + 1800;
const moved = issue("bm_moved");
row("09:30 bm_moved logs in", `token says branch ${tokens.get(moved).attrs.branch}`);
now = 10 * 3600;
hr.get("bm_moved").branch = "Dibrugarh";
row("10:00 HR moves bm_moved", `HR says branch ${hr.get("bm_moved").branch}`);
now = 10 * 3600 + 300;
subjectSource = "token";
row("10:05 R-106 using token claims", `${await approve("R-106", "bm_moved", { token: moved })} on a stale branch`);
subjectSource = "lookup";
row("10:05 R-107 using an HR lookup", await approve("R-107", "bm_moved", { token: moved }));

console.log("\n5. Caching subject attributes");
now = 11 * 3600;
hrLookups = 0;
for (let i = 201; i <= 205; i++) await approve(`R-${i}`, "rm_west");
row("5 approvals with no cache", `${hrLookups} HR lookups costing ${hrLookups * HR_COST_MS} ms`);
cacheSeconds = 60;
hrLookups = 0;
for (let i = 206; i <= 210; i++) await approve(`R-${i}`, "rm_west");
row("5 approvals with a 60 second cache", `${hrLookups} HR lookup costing ${hrLookups * HR_COST_MS} ms`);
now += 10;
hr.get("rm_west").status = "suspended";
row("11:00:10 HR suspends rm_west", "cached copy still says active");
row("R-211 inside the cache window", await approve("R-211", "rm_west"));
now += 60;
row("R-212 after the cache expires", await approve("R-212", "rm_west"));

console.log("\n6. The decision log");
const allowed = log.filter((x) => x.decision === "allow").length;
row("decisions logged", `${log.length} with ${allowed} allowed and ${log.length - allowed} denied`);
const entry = log.find((x) => x.refund === "R-102");
console.log(`{\n${Object.entries(entry).map(([k, v]) => `  "${k}": ${JSON.stringify(v)}`).join(",\n")}\n}`);

server.close();
```

Save the file as abac.mjs and run `node abac.mjs` in a terminal.

```plaintext
1. Rules checked in this order
  deny INACTIVE_EMPLOYEE                  status not active
  deny SELF_APPROVAL                      approver raised it
  deny NOT_PENDING                        refund not pending
  deny UNENROLLED_DEVICE                  device not enrolled
  allow BM_OWN_BRANCH                     branch_manager: same branch and amount up to ₹50,000 and hours 09:00 to 20:00
  allow RM_OWN_REGION                     regional_manager: same region and amount up to ₹2,00,000

2. Decision table run before every deploy
  own branch ₹42,000 at 11:00             allow BM_OWN_BRANCH      pass
  own branch exactly ₹50,000              allow BM_OWN_BRANCH      pass
  own branch ₹50,001                      deny  DEFAULT_DENY       pass
  Dibrugarh refund                        deny  DEFAULT_DENY       pass
  own branch at 20:00                     deny  DEFAULT_DENY       pass
  refund on hold                          deny  NOT_PENDING        pass
  manager raised it himself               deny  SELF_APPROVAL      pass
  suspended manager                       deny  INACTIVE_EMPLOYEE  pass
  phone not enrolled                      deny  UNENROLLED_DEVICE  pass
  regional manager ₹64,000                allow RM_OWN_REGION      pass
  result                                  10 of 10 cases pass

3. Roles first and then attributes at 11:00
  R-101 as sales_7                        403 role check needs refund:approve
  R-101 as bm_golaghat                    200 paid by BM_OWN_BRANCH
  R-102 Dibrugarh as bm_golaghat          403 DEFAULT_DENY failed same branch
  R-103 ₹64,000 as bm_golaghat            403 DEFAULT_DENY failed amount up to ₹50,000
  R-103 ₹64,000 as rm_west                200 paid by RM_OWN_REGION
  R-104 on hold as bm_golaghat            403 NOT_PENDING
  R-105 from phone-x9                     403 UNENROLLED_DEVICE
  R-105 at 21:00 as bm_golaghat           403 DEFAULT_DENY failed hours 09:00 to 20:00
  HR lookups so far                       7 because sales_7 stopped at the role check

4. Branch from the token or from HR
  09:30 bm_moved logs in                  token says branch Golaghat
  10:00 HR moves bm_moved                 HR says branch Dibrugarh
  10:05 R-106 using token claims          200 paid by BM_OWN_BRANCH on a stale branch
  10:05 R-107 using an HR lookup          403 DEFAULT_DENY failed same branch

5. Caching subject attributes
  5 approvals with no cache               5 HR lookups costing 125 ms
  5 approvals with a 60 second cache      1 HR lookup costing 25 ms
  11:00:10 HR suspends rm_west            cached copy still says active
  R-211 inside the cache window           200 paid by RM_OWN_REGION
  R-212 after the cache expires           403 INACTIVE_EMPLOYEE

6. The decision log
  decisions logged                        22 with 14 allowed and 8 denied
{
  "at": "11:00",
  "user": "bm_golaghat",
  "action": "refund:approve",
  "refund": "R-102",
  "decision": "deny",
  "rule": "DEFAULT_DENY",
  "reasons": ["BM_OWN_BRANCH failed same branch"],
  "subject": {"branch":"Golaghat","status":"active","from":"lookup"},
  "resource": {"branch":"Dibrugarh","amount":18000,"status":"pending"},
  "env": {"hour":11,"enrolled":true}
}
```

Here is what each part of the code does.

1. **ROLE_PERMS and hr.** Roles grant the coarse permission and HR holds branch and status.
2. **rules.** Four deny rules and two allow rules with named checks.
3. **decide.** Deny rules first and then allow rules for the user's roles. Otherwise DEFAULT_DENY with the failed checks.
4. **subjectAttributes.** Reads the token or HR through an optional cache.
5. **The server.** Checks the role first and reads the refund and hour itself.
6. **cases.** The decision table where each row changes one attribute of a passing request.

Notice that the Dibrugarh request sent `branch: Golaghat` in its body and still failed. The token copy of the branch paid `R-106` after the move. The cache saved four lookups but let one approval slip through after the suspension.

Try these changes yourself.

1. Add a deny rule for any approval from outside the office IP range 10.20.0.0/16.
2. Give finance a rule that approves any amount but only for refunds older than two days.
3. Shorten the cache to 10 seconds and count the lookups again.

---

## 13. Common Mistakes

These mistakes make attribute rules wrong or slow or impossible to audit.

- Trusting a branch or amount sent by the client.
- Keeping fast changing facts like employment status in a long lived token.
- Ending the rule list with an allow for whatever is left.
- Spreading rule conditions across many handlers.
- Logging allow or deny without the rule and attribute values.
- Testing the happy path and never the exact limits.

---

## 14. Interview Questions

These questions check whether you can go beyond roles.

| Question | Short Answer |
|---|---|
| What is ABAC? | Rules over facts about the subject and resource and action and environment. |
| How is it different from RBAC? | RBAC asks which role you hold. ABAC also checks facts about the record and the moment. |
| How does ABAC fix role explosion? | Branch and limit leave role names and become attributes a few rules compare. |
| Should you choose RBAC or ABAC? | Usually both. Roles for the kind of work and attributes for the exact record. |
| Attributes in the token or looked up? | Stable ones like roles in the token. Status and branch looked up with a short cache. |
| What does deny overrides mean? | Any matching deny rule beats all allow rules. |
| How do you test ABAC rules? | A decision table with exact limits that runs on every deploy. |
| What is the main cost of ABAC? | Rules get hard to read and who has access gets hard to answer. |

---

## 15. Quick Revision

Here is the lesson in short.

- ABAC decides with facts about the subject and resource and action and environment.
- Rules compare subject facts with resource facts so one rule covers every branch.
- Roles do the coarse check and attributes decide the single request.
- Changing facts are read at decision time and never taken from the client.
- A matching deny wins and no match means deny.
- Decision tables test the rules and logs record the rule and facts.

The next lesson **PBAC** moves rules like these out of handler code into policies with their own language and engine and tests.
