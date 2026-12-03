# PBAC

*API Design › Authorization*

Source: https://algorithmxlr8.io/api-design/pbac

The last two lessons wrote role and attribute rules inside handler code. Then a second service copies them and a third copies an older version. One day a rule changes in two places and stays old in the others. **Policy Based Access Control** or PBAC moves every rule into policy files with a version and tests and an owner. Every service asks one engine.

![A policy file is tested in CI and shipped as a versioned bundle. It runs in shadow mode before every service enforces it and logs each decision](../images/pbac/overview.png)

*A policy travels like code from one file to every service.*

This lesson covers the four parts of the standard model and the engines teams use. You will test a policy and roll out a change in shadow mode. Then come logs and speed and list filtering and when PBAC pays off. A document platform in Gandhidham shows a rule that changed in only half its services.

---

## 1. Understanding the Words

These terms come from the XACML standard and the engines built since.

- **PBAC:** Rules kept in separate policies that an engine evaluates.
- **Policy:** A versioned set of rules about who may do what to which resource.
- **Policy as code:** Policies kept in Git with review and tests.
- **PEP:** Policy enforcement point. API code that asks for a decision and carries it out.
- **PDP:** Policy decision point. The engine that answers allow or deny.
- **PIP:** Policy information point. A source of facts such as a user's status.
- **PAP:** Policy administration point. Where policies are written and reviewed and released.
- **Shadow mode:** Logging a new policy's answers without enforcing them.
- **Decision log:** A record of each decision with its rule and policy version.

> 💡 **Think of It Like This**
> 
> Think about a close run out in a cricket match. The umpire on the field draws a TV screen in the air and waits. The third umpire studies the replays and ball tracking and gives the decision. He applies playing conditions that the board publishes with a version and a start date.
> 
> A new rule can first be trialled in a domestic tournament. Picture the third umpire noting what it would say while the old rule still decides. Every decision stays in the match records.
> 
> **The umpire on the field is the PEP and the third umpire is the PDP. Replays and ball tracking are the PIP. The board that numbers the playing conditions is the PAP. The trial notes are shadow mode and the match records are the decision log.**

---

## 2. From If Statements to Policies

Authorization usually starts as a few if statements. Each new rule adds another until they hide in every handler and job.

![Rules in if statements are copied across four services and ship with every deploy. Rules as policies live in one repo with versions and tests and one decision log](../images/pbac/scatter.png)

*The rules stay the same but where they live changes.*

PBAC is not a rival to RBAC or ABAC. One policy can check roles and attributes together. ABAC names what rules read while PBAC names where they live and how they change.

---

## 3. The Four Parts of the Model

XACML is an OASIS standard from 2003 that named four parts. Few teams write its XML today but modern engines keep the split.

![The PEP sends subject and action and resource to the PDP. A PIP supplies facts and a PAP ships policies. Allow returns the document and deny returns 403](../images/pbac/parts.png)

*The API enforces and the engine decides.*

| Part | Job | Typical Form |
|---|---|---|
| PEP | Asks before acting and carries out the answer | Middleware in each service |
| PDP | Evaluates the policy against the input | A sidecar or library |
| PIP | Supplies facts the policy needs | Tables and user directory |
| PAP | Writes and reviews and ships policies | Git repo and bundle server |

Facts can be fetched by the PDP or sent in the input. Sending them keeps the engine simple and each decision easy to replay.

> **Golden Rule**
> 
> Rules belong only in the policy. A handler that keeps its own access check means the move is not finished.

---

## 4. A Policy You Can Read

A good policy reads like a sentence a business owner would say. Here is part of the demo policy.

```json
{
  "version": "docs-v2",
  "default": "deny",
  "rules": [
    { "id": "deny_inactive", "effect": "deny",
      "if": [["subject.status", "!=", "active"]] },
    { "id": "broker_appointed", "effect": "allow",
      "if": [["subject.type", "==", "broker"],
             ["resource.broker", "==", "subject.id"],
             ["resource.docType", "!=", "invoice"]] },
    { "id": "cfs_station", "effect": "allow",
      "if": [["subject.type", "==", "cfs"],
             ["resource.station", "==", "subject.station"],
             ["resource.docType", "in", ["bill_of_lading", "packing_list"]]] }
  ]
}
```

- **The version** travels with every decision so a log line points to the exact rules.
- **Default deny** means a missing rule refuses instead of allowing.
- **Deny rules run first** so an inactive user is refused whatever else matches.
- **Rule ids** tell staff which line decided.

The PEP side stays tiny. It builds the input and asks.

```js
const input = { subject: req.user, action: "doc:read", resource: await facts(req.params.id) };
const result = await pdp.decide(input);
audit.write({ ...input, ...result });
if (result.decision !== "allow") return res.status(403).json({ error: "forbidden" });
```

---

## 5. Policy Engines You Will Meet

You rarely build your own engine. These are the common ones.

**Open Policy Agent** or OPA is a CNCF graduated project with a rule language called Rego. It runs as a sidecar or Go library or WebAssembly.

```plaintext
package docs.authz

default allow := false

allow if {
    input.subject.type == "broker"
    input.resource.broker == input.subject.id
    input.resource.docType != "invoice"
}
```

**Cedar** is an open source language from AWS that sits behind Amazon Verified Permissions. A forbid always beats a permit.

```plaintext
permit (
  principal in Role::"broker",
  action == Action::"readDocument",
  resource
)
when { resource.broker == principal && resource.docType != "invoice" };

forbid (principal, action, resource)
unless { principal.status == "active" };
```

| Engine | Style | Runs As | Good Fit |
|---|---|---|---|
| OPA with Rego | Rules over JSON input | Sidecar or library or WebAssembly | APIs and Kubernetes and CI |
| Cedar | Permit and forbid statements | Rust library or AWS service | Readable rules checked against a schema |
| Casbin | Model file plus policy rows | Library in many languages | Simple rules inside one service |
| OpenFGA | Relationship tuples | Separate service | Sharing and ownership chains |

Relationship engines follow Google's Zanzibar paper from 2019. They store facts such as user 41 is an editor of folder 7 and folder 7 holds doc 12. A check walks those links to decide whether user 41 may edit doc 12. OpenFGA and SpiceDB are open source takes on the idea and pair well with a rules engine.

---

## 6. Testing Policies in CI

A policy is code so its tests run on every commit. Each test gives an input and the expected answer.

```plaintext
test_revoked_broker_denied if {
    not allow with input as {
        "subject": {"type": "broker", "id": "brk_old", "status": "active"},
        "resource": {"broker": "brk_new", "docType": "packing_list"}
    }
}
```

```bash
opa fmt --fail ./policy
opa check ./policy
opa test ./policy --coverage --threshold 90
opa build -b ./policy -o bundle.tar.gz --revision "$GIT_SHA"
```

- Check that the file loads and every operator is known.
- Write one test per rule and one per exact limit.
- Add a failing test for every bug before the fix.
- Require the policy owner's approval on changes.
- Tag each bundle so services report which version they hold.

Tests cover only the cases someone thought of. Real traffic finds the rest.

---

## 7. Rolling Out a Change in Shadow Mode

A new policy can be right on paper and still refuse real users. So it first runs without power.

![The new policy runs in shadow mode while the old one enforces. Surprises go back for a fix and a test. Then the new version is enforced with the old one ready for rollback](../images/pbac/rollout.png)

*Real traffic tests the policy before it can refuse anyone.*

1. Ship the new version beside the old. The PEP enforces only the old answer.
2. Log both answers for every request.
3. Sort the differences into expected changes and surprises.
4. Fix each surprise and add a test for it.
5. Flip enforcement and keep the old version for rollback.

Kubernetes Gatekeeper offers this as its dryrun enforcement action.

> **Golden Rule**
> 
> Never flip a policy straight to enforce. Run it in shadow mode on real traffic until every difference has a reason.

---

## 8. Decision Logs for Audit

Every decision is evidence. Log it so you can answer who saw what and why.

```json
{
  "at": "2026-09-14T11:02:47+05:30",
  "decision_id": "d_8f31",
  "service": "partner-api",
  "subject": "brk_old",
  "action": "doc:read",
  "resource": "C-71/invoice",
  "decision": "deny",
  "rule": "default_deny",
  "policy_version": "docs-v2",
  "mode": "enforce"
}
```

- **The policy version** lets you replay the same input against the same rules months later.
- **OPA** can batch decision logs to a remote service and mask fields such as phone numbers.
- **Storage** should be append only and out of reach of those audited.

---

## 9. Keeping Decisions Fast

An authorization check sits on every request so placement matters.

![Libraries cost microseconds but tie you to one language. Sidecars cost about a millisecond. A central service adds a network hop and a shared outage](../images/pbac/placement.png)

*Closer to the service means faster and fewer ways to fail.*

- Keep the PDP on the same host as the service.
- Cache PIP facts for short windows as the last lesson showed.
- Cache decisions only with the policy version and every input field in the key.
- Alert when a PDP falls behind on bundles.
- Fail closed. When the PDP cannot answer the PEP refuses.

---

## 10. Filtering Lists With a Policy

A list endpoint cannot ask the engine about 40,000 documents one by one. Dropping denied rows after fetching a page also leaves pages short.

**Partial evaluation** solves this problem. The engine knows the subject but not the rows. It simplifies the policy for that subject and returns only conditions about the resource as a WHERE clause.

```sql
SELECT id, doc_type FROM documents
WHERE (broker_id = $1 AND doc_type <> 'invoice')
   OR (broker_id = $1 AND share_invoice = TRUE)
ORDER BY id
LIMIT 50;
```

OPA offers this through its Compile API while OpenFGA and SpiceDB offer list calls. Pass values as query parameters and test that the filter and single checks agree.

---

## 11. When PBAC Is Worth It

PBAC adds an engine and a repo and a rollout process. That cost is real.

- **Stay With RBAC and a Few Checks**: One service and a handful of stable rules owned by developers. A permission table plus a few attribute checks is enough.
- **Move to PBAC**: Several services share rules that change often or need sign off outside engineering. Audits ask who saw what and why.

A middle path works well. Keep RBAC behind one central check until a second service needs the same rules.

---

## 12. A Real Story: The Broker Who Kept Reading

Gandhidham in Kutch was built in the 1950s for Sindhi families who came after Partition. It lives off Kandla port where timber and edible oil arrive by the shipload.

A startup there runs a document platform for 180 importers and 70 customs brokers and 9 container freight stations. Founder Bharti Jethwani ran a customs broking office for twelve years. Developer Jatin Motwani built a web API and a mobile API and a partner API and a nightly export job. Each held its own copy of the access rules.

In July Bharti asked for two changes. Access ends the moment an importer revokes a broker. Brokers see the commercial invoice only when the importer ticks share invoice. Jatin updated the web and mobile APIs in a day while the partner API and export job kept older copies.

In August a teak importer dropped his broker after a fight over port charges. His office software kept calling the partner API and in 11 days pulled 64 invoices with the price per cubic metre. That broker also worked for a rival who soon undercut the importer at two sawmills. The importer lost a ₹38 lakh a year contract and asked who had seen his papers. Nobody could answer.

![The revoked broker rule changes only in the web and mobile APIs. Through the partner API a dropped broker pulls 64 invoices and teak prices reach a rival](../images/pbac/story.png)

*Two services learned the new rule and two never heard of it.*

Bharti wanted one rule in one place and a record of every answer.

> 💡 **Step by Step**
> 
> - Every document rule moved into one Rego policy that Bharti approves.
> - OPA runs as a sidecar beside all four services.
> - The appointments table and the share invoice flag reach the policy as input.
> - 52 tests run in CI before a bundle gets a version.
> - The new policy ran in shadow mode for a week.
> - The export job asks for a SQL filter instead of checking 40,000 documents.
> - Every decision is logged with its rule and policy version.

The shadow week covered about 3,10,000 checks and 1,214 answers differed. Of those 1,176 were brokers losing access they should never have had. The other 38 were CFS staff reading packing lists to plan unloading. That rule had lived only in the partner API. Jatin added it with two tests and enforced after two clean shadow days. In November Bharti showed the importer every read of his papers within an hour.

---

## 13. Build a Tiny Policy Engine in Node.js

This demo builds a small PBAC engine in plain JavaScript. It runs policy tests and a shadow mode and then turns the policy into a SQL filter.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const OPS = {
  "==": (a, b) => a === b,
  "!=": (a, b) => a !== b,
  in: (a, b) => b.includes(a),
};

const loadPolicy = (text) => {
  const policy = JSON.parse(text);
  if (policy.default !== "deny") throw new Error(`${policy.version} must default to deny`);
  for (const rule of policy.rules) {
    for (const [, op] of rule.if) if (!OPS[op]) throw new Error(`${rule.id} uses unknown operator ${op}`);
  }
  return policy;
};

const isPath = (v) => typeof v === "string" && /^(subject|resource)\./.test(v);
const value = (v, input) => (isPath(v) ? v.split(".").reduce((o, k) => o?.[k], input) : v);
const holds = (input) => ([left, op, right]) => OPS[op](value(left, input), value(right, input));

const decide = (policy, input) => {
  const match = (effect) => policy.rules.find((rule) => rule.effect === effect && rule.if.every(holds(input)));
  const hit = match("deny") ?? match("allow");
  return { decision: hit?.effect ?? "deny", rule: hit?.id ?? "default_deny", version: policy.version };
};

const V1_TEXT = `{
  "version": "docs-v1",
  "default": "deny",
  "rules": [
    { "id": "deny_inactive", "effect": "deny", "if": [["subject.status", "!=", "active"]] },
    { "id": "importer_own", "effect": "allow", "if": [["subject.type", "==", "importer"], ["resource.importer", "==", "subject.org"]] },
    { "id": "broker_appointed", "effect": "allow", "if": [["subject.type", "==", "broker"], ["resource.broker", "==", "subject.id"], ["resource.docType", "!=", "invoice"]] },
    { "id": "broker_shared_invoice", "effect": "allow", "if": [["subject.type", "==", "broker"], ["resource.broker", "==", "subject.id"], ["resource.shareInvoice", "==", true]] }
  ]
}`;

const CFS_RULE = { id: "cfs_station", effect: "allow", if: [["subject.type", "==", "cfs"], ["resource.station", "==", "subject.station"], ["resource.docType", "in", ["bill_of_lading", "packing_list"]]] };

const users = {
  imp_teak: { id: "imp_teak", type: "importer", org: "teak_traders", status: "active" },
  brk_old: { id: "brk_old", type: "broker", status: "active" },
  brk_new: { id: "brk_new", type: "broker", status: "active" },
  cfs_one: { id: "cfs_one", type: "cfs", station: "CFS-1", status: "active" },
};

const consignments = {
  "C-71": { importer: "teak_traders", station: "CFS-1", shareInvoice: false, broker: "brk_new", pastBrokers: ["brk_old"] },
  "C-72": { importer: "oil_mills", station: "CFS-2", shareInvoice: true, broker: "brk_old", pastBrokers: [] },
  "C-73": { importer: "teak_traders", station: "CFS-2", shareInvoice: true, broker: "brk_new", pastBrokers: [] },
};
const docIds = Object.keys(consignments).flatMap((c) => ["bill_of_lading", "packing_list", "invoice"].map((t) => `${c}/${t}`));

const resourceOf = (docId) => {
  const [cid, docType] = docId.split("/");
  const { pastBrokers, ...facts } = consignments[cid];
  return { id: docId, docType, ...facts };
};
const pip = (userId, docId, change = {}) => ({ subject: { ...users[userId], ...change }, action: "doc:read", resource: resourceOf(docId) });

const legacyPartnerCheck = (user, docId) => {
  const [cid, docType] = docId.split("/");
  const c = consignments[cid];
  if (user.type === "importer") return c.importer === user.org;
  if (user.type === "broker") return c.broker === user.id || c.pastBrokers.includes(user.id);
  if (user.type === "cfs") return c.station === user.station && docType !== "invoice";
  return false;
};

const row = (left, right) => console.log(`  ${left.padEnd(40)}${right}`.trimEnd());
const show = (cond) => cond.map(([l, op, r]) => `${l} ${op} ${Array.isArray(r) ? r.join("|") : r}`).join(" and ");

const tests = [
  ["importer reads own invoice", "imp_teak", "C-71/invoice", "allow"],
  ["importer reads another importer's", "imp_teak", "C-72/invoice", "deny"],
  ["appointed broker reads packing list", "brk_new", "C-71/packing_list", "allow"],
  ["appointed broker unshared invoice", "brk_new", "C-71/invoice", "deny"],
  ["appointed broker shared invoice", "brk_new", "C-73/invoice", "allow"],
  ["revoked broker reads bill of lading", "brk_old", "C-71/bill_of_lading", "deny"],
  ["suspended broker", "brk_new", "C-71/packing_list", "deny", { status: "suspended" }],
];
const cfsTests = [
  ["cfs reads packing list at its station", "cfs_one", "C-71/packing_list", "allow"],
  ["cfs reads invoice", "cfs_one", "C-71/invoice", "deny"],
];

const runTests = (policy, list, print) => {
  let passed = 0;
  for (const [name, user, doc, expect, change] of list) {
    const got = decide(policy, pip(user, doc, change)).decision;
    if (got === expect) passed++;
    if (print) row(name, `${got.padEnd(6)} ${got === expect ? "pass" : `FAIL expected ${expect}`}`);
  }
  return `${passed} of ${list.length} pass`;
};

let policy = loadPolicy(V1_TEXT);
let mode = "shadow";
const log = [];

const server = http.createServer((req, res) => {
  const user = req.headers["x-user"];
  const docId = req.url.slice("/docs/".length);
  const input = pip(user, docId);
  const fromPolicy = decide(policy, input);
  const fromCode = legacyPartnerCheck(input.subject, docId) ? "allow" : "deny";
  const enforced = mode === "enforce" ? fromPolicy.decision : fromCode;
  log.push({ user, action: input.action, doc: docId, mode, enforced, legacy: fromCode, policy: fromPolicy.decision, rule: fromPolicy.rule, version: fromPolicy.version });
  res.writeHead(enforced === "allow" ? 200 : 403).end();
});
await new Promise((r) => server.listen(0, r));
const base = `http://127.0.0.1:${server.address().port}`;

const traffic = [
  ["imp_teak", "C-71/invoice"],
  ["brk_new", "C-71/packing_list"],
  ["brk_new", "C-71/invoice"],
  ["brk_old", "C-71/invoice"],
  ["brk_old", "C-71/bill_of_lading"],
  ["brk_old", "C-72/invoice"],
  ["cfs_one", "C-71/packing_list"],
  ["cfs_one", "C-71/invoice"],
  ["imp_teak", "C-72/invoice"],
];
const send = async () => {
  const statuses = [];
  for (const [user, doc] of traffic) statuses.push((await fetch(`${base}/docs/${doc}`, { headers: { "x-user": user } })).status);
  return statuses;
};
const expectedChange = (e) => users[e.user].type === "broker";

const shadowRun = async (printAll) => {
  const start = log.length;
  await send();
  const entries = log.slice(start);
  let same = 0;
  let expected = 0;
  let unexpected = 0;
  for (const e of entries) {
    const differs = e.legacy !== e.policy;
    const tag = !differs ? "same" : expectedChange(e) ? "differs expected" : "differs UNEXPECTED";
    if (!differs) same++;
    else if (expectedChange(e)) expected++;
    else unexpected++;
    if (printAll || differs) row(`${e.user.padEnd(9)}${e.doc}`, `enforced ${e.enforced.padEnd(6)}policy ${e.policy.padEnd(6)}${tag}`);
  }
  row("summary", `${entries.length} requests ${same} same ${expected} expected ${unexpected} unexpected`);
};

console.log(`1. Policy bundle ${policy.version}`);
for (const rule of policy.rules) row(`${rule.effect} ${rule.id}`, show(rule.if));
try {
  loadPolicy(V1_TEXT.replace('["resource.broker", "==", "subject.id"], ["resource.docType"', '["resource.broker", "=", "subject.id"], ["resource.docType"'));
} catch (err) {
  row("docs-bad.json rejected in CI", err.message);
}

console.log(`\n2. Policy tests in CI against ${policy.version}`);
row("result", runTests(policy, tests, true));

console.log(`\n3. Shadow mode on the partner API with ${policy.version}`);
await shadowRun(true);

const v2 = loadPolicy(JSON.stringify({ ...policy, version: "docs-v2", rules: [...policy.rules, CFS_RULE] }));
console.log(`\n4. Pull request adds ${CFS_RULE.id} and two tests`);
console.log(`  new tests against ${policy.version}`);
runTests(policy, cfsTests, true);
row(`all tests on ${v2.version}`, runTests(v2, [...tests, ...cfsTests], false));
policy = v2;
console.log(`  shadow mode again with ${policy.version}`);
await shadowRun(false);

console.log(`\n5. Enforce ${policy.version}`);
mode = "enforce";
const statuses = await send();
traffic.forEach(([user, doc], i) => row(`${user.padEnd(9)}${doc}`, String(statuses[i])));

console.log("\n6. One line from the decision log");
console.log(JSON.stringify(log.find((e) => e.mode === "enforce" && e.user === "brk_old" && e.doc === "C-71/invoice")));

const COLUMNS = { docType: "doc_type", broker: "broker_id", importer: "importer_org", station: "station", shareInvoice: "share_invoice" };
const sqlValue = (v) => (Array.isArray(v) ? `(${v.map(sqlValue).join(", ")})` : typeof v === "boolean" ? String(v).toUpperCase() : `'${v}'`);
const SQL_OPS = { "==": "=", "!=": "<>", in: "IN" };

const partial = (pol, subject) => {
  const known = { subject };
  const out = [];
  for (const rule of pol.rules) {
    const left = [];
    let possible = true;
    for (const [l, op, r] of rule.if) {
      if (!l.startsWith("resource.")) possible &&= OPS[op](value(l, known), value(r, known));
      else left.push([l, op, value(r, known)]);
    }
    if (possible) out.push({ effect: rule.effect, left });
  }
  return out;
};

const toSql = (parts) => {
  if (parts.some((p) => p.effect === "deny" && !p.left.length)) return "WHERE FALSE";
  const group = (p) => `(${p.left.map(([l, op, r]) => `${COLUMNS[l.slice(9)]} ${SQL_OPS[op]} ${sqlValue(r)}`).join(" AND ")})`;
  const allows = parts.filter((p) => p.effect === "allow").map(group);
  return allows.length ? `WHERE ${allows.join(" OR ")}` : "WHERE FALSE";
};
const residualAllows = (parts, resource) => parts.some((p) => p.effect === "allow" && p.left.every(holds({ resource })));

console.log("\n7. Listing documents with one SQL filter");
for (const userId of ["brk_new", "cfs_one", "brk_old"]) {
  const parts = partial(policy, users[userId]);
  console.log(`  ${userId} ${toSql(parts)}`);
  const byFilter = docIds.filter((d) => residualAllows(parts, resourceOf(d))).length;
  const oneByOne = docIds.filter((d) => decide(policy, pip(userId, d)).decision === "allow").length;
  row("    rows from the filter", `${byFilter} of ${docIds.length}`);
  row("    rows allowed one by one", `${oneByOne} of ${docIds.length}`);
}

server.close();
```

Save the file as pbac.mjs and run `node pbac.mjs` in a terminal.

```plaintext
1. Policy bundle docs-v1
  deny deny_inactive                      subject.status != active
  allow importer_own                      subject.type == importer and resource.importer == subject.org
  allow broker_appointed                  subject.type == broker and resource.broker == subject.id and resource.docType != invoice
  allow broker_shared_invoice             subject.type == broker and resource.broker == subject.id and resource.shareInvoice == true
  docs-bad.json rejected in CI            broker_appointed uses unknown operator =

2. Policy tests in CI against docs-v1
  importer reads own invoice              allow  pass
  importer reads another importer's       deny   pass
  appointed broker reads packing list     allow  pass
  appointed broker unshared invoice       deny   pass
  appointed broker shared invoice         allow  pass
  revoked broker reads bill of lading     deny   pass
  suspended broker                        deny   pass
  result                                  7 of 7 pass

3. Shadow mode on the partner API with docs-v1
  imp_teak C-71/invoice                   enforced allow policy allow same
  brk_new  C-71/packing_list              enforced allow policy allow same
  brk_new  C-71/invoice                   enforced allow policy deny  differs expected
  brk_old  C-71/invoice                   enforced allow policy deny  differs expected
  brk_old  C-71/bill_of_lading            enforced allow policy deny  differs expected
  brk_old  C-72/invoice                   enforced allow policy allow same
  cfs_one  C-71/packing_list              enforced allow policy deny  differs UNEXPECTED
  cfs_one  C-71/invoice                   enforced deny  policy deny  same
  imp_teak C-72/invoice                   enforced deny  policy deny  same
  summary                                 9 requests 5 same 3 expected 1 unexpected

4. Pull request adds cfs_station and two tests
  new tests against docs-v1
  cfs reads packing list at its station   deny   FAIL expected allow
  cfs reads invoice                       deny   pass
  all tests on docs-v2                    9 of 9 pass
  shadow mode again with docs-v2
  brk_new  C-71/invoice                   enforced allow policy deny  differs expected
  brk_old  C-71/invoice                   enforced allow policy deny  differs expected
  brk_old  C-71/bill_of_lading            enforced allow policy deny  differs expected
  summary                                 9 requests 6 same 3 expected 0 unexpected

5. Enforce docs-v2
  imp_teak C-71/invoice                   200
  brk_new  C-71/packing_list              200
  brk_new  C-71/invoice                   403
  brk_old  C-71/invoice                   403
  brk_old  C-71/bill_of_lading            403
  brk_old  C-72/invoice                   200
  cfs_one  C-71/packing_list              200
  cfs_one  C-71/invoice                   403
  imp_teak C-72/invoice                   403

6. One line from the decision log
{"user":"brk_old","action":"doc:read","doc":"C-71/invoice","mode":"enforce","enforced":"deny","legacy":"allow","policy":"deny","rule":"default_deny","version":"docs-v2"}

7. Listing documents with one SQL filter
  brk_new WHERE (broker_id = 'brk_new' AND doc_type <> 'invoice') OR (broker_id = 'brk_new' AND share_invoice = TRUE)
      rows from the filter                5 of 9
      rows allowed one by one             5 of 9
  cfs_one WHERE (station = 'CFS-1' AND doc_type IN ('bill_of_lading', 'packing_list'))
      rows from the filter                2 of 9
      rows allowed one by one             2 of 9
  brk_old WHERE (broker_id = 'brk_old' AND doc_type <> 'invoice') OR (broker_id = 'brk_old' AND share_invoice = TRUE)
      rows from the filter                3 of 9
      rows allowed one by one             3 of 9
```

Here is what each part of the code does.

1. **OPS and loadPolicy.** Three operators and a loader that rejects unknown ones or a fallback other than deny.
2. **decide.** Deny rules first and then allow rules or else `default_deny`.
3. **pip and legacyPartnerCheck.** Request facts and the old if statements.
4. **The server.** The PEP asks both and enforces one answer based on the mode.
5. **runTests and shadowRun.** CI tests and an old versus new comparison on traffic.
6. **partial and toSql.** Fold in the subject and turn leftover conditions into SQL.

Notice that docs v1 passed all seven tests yet refused the CFS in shadow mode because nobody wrote that test. After the flip the revoked broker got 403 on C 71. The filter and the single checks agree for every user.

Try these changes yourself.

1. Add a deny rule for consignments on hold with a test.
2. Mark the CFS change as expected and watch shadow mode hide the gap.
3. Suspend brk_new and print the SQL filter again.

---

## 14. Common Mistakes

These mistakes turn an engine into one more place for bugs.

- Leaving old checks in some handlers after the move.
- Testing only the happy path.
- Flipping straight to enforce without a shadow run.
- Logging decisions without the policy version.
- A distant central PDP with no plan for outages.
- Checking list rows one by one after fetching a page.
- Putting prices or discounts into policies.

---

## 15. Interview Questions

These questions test authorization as a system.

| Question | Short Answer |
|---|---|
| What is PBAC? | Authorization rules kept as versioned policies outside the code and run by an engine. |
| How is it different from ABAC? | ABAC is about what rules read. PBAC is about where they live. |
| What are PEP and PDP and PIP and PAP? | Enforcer in the API and the engine and the fact source and where policies are managed. |
| Name some policy engines. | OPA with Rego and AWS Cedar and Casbin. OpenFGA and SpiceDB for relationships. |
| How do you roll out a policy change safely? | Tests in CI and then shadow mode. Enforce once every difference is explained. |
| Where should the PDP run? | Close to the service as a library or sidecar. |
| How do you authorize a list endpoint? | Partial evaluation turns the policy into a database filter. |
| When is PBAC overkill? | One service with a few stable rules. |

---

## 16. Quick Revision

Here is the lesson in short.

- PBAC keeps authorization rules in versioned policies outside the code.
- The PEP enforces and the PDP decides. The PIP gives facts and the PAP manages policies.
- OPA and Cedar and Casbin run rules while OpenFGA and SpiceDB follow relationships.
- Policies are tested in CI and go live through shadow mode.
- Decisions are logged with the policy version and lists use partial evaluation.

The next lesson **Permission-Based Access** looks closely at the permissions these policies check and how to name them.
