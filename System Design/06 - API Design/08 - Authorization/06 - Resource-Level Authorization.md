# Resource-Level Authorization

*API Design › Authorization*

Source: https://algorithmxlr8.io/api-design/resource-level-authorization

Roles tell you that a customer may read projects. They cannot tell you whether this customer may read project 118 because every customer holds the same role. That answer depends on how the caller is linked to one record. OWASP ranks the failure to ask it as the top API risk.

![The request names project 118 and the server loads it with the caller's relations in the query. No row gives 404 like a missing id. A blocked action gives 403. Otherwise field rules trim the reply to allowed fields](../images/resource-level-authorization/overview.png)

*Two questions guard every single record.*

This lesson covers BOLA and the places ids sneak in. It models owners and teams and branches and shares and expiring links. It puts the check inside the query and covers lists and bulk calls and 404 versus 403. Field rules and Zanzibar and second user tests follow. A house builder in Tumakuru shows how one copied field released ₹6.2 lakh.

---

## 1. Understanding the Words

These terms come up whenever a check is about one record.

- **Resource level authorization:** Deciding whether this caller may act on this exact record. Also called object level authorization.
- **BOLA:** Broken Object Level Authorization. The API acts on a record the client names without checking the caller. Its older name is IDOR.
- **BOPLA:** Broken Object Property Level Authorization. The caller may see the record but reads or writes a field they should not.
- **Relation:** How a caller is linked to a record such as owner or crew member or branch manager.
- **Scoped query:** A query that carries those links in its WHERE clause so other rows never come back.
- **Share link:** A URL with a long random token that opens one record for a limited time without a login.

> 💡 **Think of It Like This**
> 
> Think about a jeweller in the old market who repairs ornaments. Each piece goes into a packet with a slip number. Slip numbers just count upwards. So the counter checks the phone number on the slip and never trusts the number alone.
> 
> The craftsman upstairs sees only his own tray. The branch manager sees every packet in her branch. You may send your sister with a signed note and a texted pickup code works until Saturday. The bill hides what the craftsman is paid and you cannot mark your own repair as done. A stranger asking about slip 418 hears that no slip exists under his number.
> 
> **The slip number is the id and the phone check is the ownership check. The tray is a team and the branch is a branch scope. The note is a share and the texted code is an expiring link. Hidden pay and the locked repair status are field rules. The careful reply is a 404 instead of a 403.**

---

## 2. Broken Object Level Authorization

Function level checks ask whether a caller may use an endpoint. Object level checks ask whether they may use it on this record. BOLA is the second check missing.

Both customers hold `projects:read` so both pass the route guard. If the handler then loads whatever id it is given each can read the other's house. OWASP ranked BOLA first in its API Security Top 10 in 2019 and again in 2023. Every route that takes an id needs its own check and one forgotten route is enough.

| Where the Id Hides | Example | Typical Slip |
|---|---|---|
| Path | `GET /projects/119` | Counting ids are easy to guess |
| Body | `{"project_id": 118}` | No id in the path so nobody checks |
| Query string | `/stage-bills/pdf?project_id=118` | Download routes skip the usual guard |
| Bulk list | `{"ids": [119, 118]}` | The guard looks at one id and trusts the rest |
| Header | `X-Project-Id: 118` | Nobody treats headers as input |

The nested resources lesson covered a child loaded without its parent. Here is an id swapped in a body.

```plaintext
POST /site-visits HTTP/1.1
Authorization: Bearer <token of customer c_202>
Content-Type: application/json

{"project_id": 118, "date": "2026-03-14", "note": "Bring the slab drawings"}
```

The token proves who c_202 is but says nothing about project 118. Random UUIDs slow guessing but do not fix BOLA because ids leak through screenshots and emails and logs.

> **Golden Rule**
> 
> Every id from a client is only a claim. Check it against the caller wherever it arrived.

---

## 3. Who May Touch This Record

You need a clear list of the ways a caller can relate to a record. Most products mix five.

| Relation | Rule | Example |
|---|---|---|
| Owner | `owner_id` is the caller | The family that signed |
| Team | The caller is in the assigned crew | The site engineer of crew 3 |
| Branch | The caller manages the record's branch | The Tumakuru branch manager |
| Shared | A live share row names the caller | A brother abroad |
| Share link | A valid token that has not expired | A bank officer |

Each relation also sets what the caller may change. The owner edits the phone and a crew engineer moves the stage.

```js
const relationTo = (user, project) => {
  if (project.owner === user.id) return "owner";
  if (user.kind === "manager" && user.branch === project.branch) return "manager";
  if (user.kind === "engineer" && user.crews.includes(project.crew)) return "engineer";
  if (project.sharedWith.includes(user.id)) return "viewer";
  return null;
};
```

- **Weak Share Link**: `/share/projects/118` reuses the record id so anyone can try 119. It never expires.
- **Safe Share Link**: A token of 128 or more random bits stored as a SHA 256 hash. It opens one record read only and expires in 72 hours.

Log every open and let the owner revoke a link. Whole customer companies get their own wall in the next lesson.

---

## 4. Put the Check Inside the Query

Loading by id and then running an if statement works until a new route forgets that line. Make the relation part of the only query that can load the record.

```sql
SELECT p.*
FROM projects p
WHERE (
    p.owner_id = $1
    OR p.crew_id = ANY($2)
    OR p.branch_id = ANY($3)
    OR EXISTS (
      SELECT 1 FROM project_shares s
      WHERE s.project_id = p.id
        AND s.user_id = $1
        AND s.revoked_at IS NULL
    )
  )
  AND p.id = $4;
```

With no relation there is no row and the handler cannot leak what it never received. A repository takes the caller and offers only scoped methods.

```js
const VISIBLE = `SELECT p.* FROM projects p WHERE (p.owner_id = $1 OR p.crew_id = ANY($2)
  OR p.branch_id = ANY($3) OR EXISTS (SELECT 1 FROM project_shares s
  WHERE s.project_id = p.id AND s.user_id = $1 AND s.revoked_at IS NULL))`;
const scope = (u) => [u.id, u.crewIds, u.managedBranchIds];

export const projectsFor = (user) => ({
  one: async (id) => (await db.query(`${VISIBLE} AND p.id = $4`, [...scope(user), id])).rows[0],
  list: async (afterId, limit) =>
    (await db.query(`${VISIBLE} AND p.id > $4 ORDER BY p.id LIMIT $5`, [...scope(user), afterId, limit])).rows,
  many: async (ids) => (await db.query(`${VISIBLE} AND p.id = ANY($4)`, [...scope(user), ids])).rows,
});

app.get("/projects/:id", async (req, res) => {
  const project = await projectsFor(req.user).one(req.params.id);
  if (!project) return res.status(404).json(NOT_FOUND);
  res.json(view(project, relationTo(req.user, project)));
});
```

Handlers never touch the raw table. PostgreSQL row level security can add a second wall with the same clause.

![Checking after the fetch relies on an if statement that can be missed and gives short pages with a leaked total. A scoped query returns no row without a relation and full pages with a true total](../images/resource-level-authorization/query-scope.png)

*A forgotten check has nothing to leak.*

**Lists.** Fetch 20 rows and drop the hidden ones and the page shows three items with a company wide total. Search and export and count routes need the same clause.

**Bulk calls.** Load the ids through `many` and compare the count with the distinct ids sent. If one is missing refuse the whole batch with the usual 404. Cap the batch size too.

---

## 5. Choosing Between 404 and 403

Answer 403 for a stranger's project and 404 for a missing one and anyone can count your projects by walking ids.

| Situation | Answer |
|---|---|
| The id does not exist | 404 |
| It exists but the caller has no relation | 404 with the same body |
| The caller sees it but may not take this action | 403 naming the rule |
| An unknown share token | 404 |
| A real token past its expiry | 410 Gone |

Keep bodies and headers identical and run the same query in both cases so timing gives nothing away.

> **Golden Rule**
> 
> If the caller cannot see a record answer as if it did not exist. Use 403 only when they can already see it.

---

## 6. Field Level Rules

OWASP lists Broken Object Property Level Authorization third in 2023. One half sends fields the caller should not see. The other accepts fields they should not change.

![The owner reads stage and contract value and edits only the phone. The crew engineer sees no money fields and edits the stage. The branch manager reads material cost and edits stage and contract value](../images/resource-level-authorization/fields.png)

*Same record with different fields per relation.*

Keep two allow lists keyed by relation. Build replies from one and test writes against the other.

```js
const READ = {
  owner: ["id", "site", "stage", "contractValue", "contactPhone"],
  viewer: ["id", "site", "stage"],
  engineer: ["id", "site", "stage", "contactPhone"],
  manager: ["id", "site", "stage", "contractValue", "materialCost", "contactPhone"],
};
const WRITE = { owner: ["contactPhone"], viewer: [], engineer: ["stage"], manager: ["stage", "contractValue"] };

const view = (project, rel) => Object.fromEntries(READ[rel].map((f) => [f, project[f]]));

const blocked = Object.keys(req.body).filter((f) => !WRITE[rel].includes(f));
if (blocked.length) return res.status(403).json({ error: "forbidden_fields", fields: blocked });
```

- **Reads:** A field hidden on screen still travels in the JSON.
- **Writes:** Never copy a request body into a row. Reject blocked fields with a 403 that names them.
- **Money moves:** A field like stage that releases money deserves its own action route and audit row.

---

## 7. Relationship Checks Like Zanzibar

Sharing grows. Folders hold projects and teams nest and one share can cover a group. Google's 2019 Zanzibar paper stores each relation as a tuple and derives permissions from a schema.

```plaintext
project:118#owner@user:c_201
project:118#viewer@user:f_301
project:118#crew@crew:3#member
crew:3#member@user:e_401
project:118#branch@branch:tumakuru
branch:tumakuru#manager@user:m_501

definition crew {
  relation member: user
}

definition branch {
  relation manager: user
}

definition project {
  relation owner: user
  relation viewer: user
  relation crew: crew#member
  relation branch: branch
  permission view = owner + viewer + crew + branch->manager
  permission edit_stage = crew + branch->manager
}

check project:118 view user:c_202   =>  false
check project:118 view user:e_401   =>  true
```

![User c_201 owns project 118 and f_301 views it. Crew 3 and the tumakuru managers also reach it. View means any of these so c_202 gets false](../images/resource-level-authorization/zanzibar.png)

*Relations are data and permissions are derived.*

SpiceDB and OpenFGA and Ory Keto run this model as a service with a lookup call for lists. Writes return a consistency token so checks never miss a removed share. It costs one more service to sync. Use scoped SQL for a few fixed relations and tuples when shares nest or many services ask.

---

## 8. Test Every Endpoint as a Second User

Review misses the one route that forgot its check. A test that attacks every route does not.

1. Create two users with the same role and one record each.
2. Read routes from the router so new ones join automatically.
3. Call each id route as the owner and expect 2xx.
4. Call it as the other user with the owner's id and expect 404.
5. Fail the build when an id route has no test.

```js
import test from "node:test";
import assert from "node:assert/strict";

for (const route of routes.filter((r) => r.takesProjectId)) {
  test(`${route.method} ${route.path} hides project 118 from c_202`, async () => {
    const mine = await call(route, { as: "c_201", projectId: 118 });
    assert.ok(mine.status < 300);
    const theirs = await call(route, { as: "c_202", projectId: 118 });
    assert.equal(theirs.status, 404);
    assert.deepEqual(theirs.body, NOT_FOUND);
  });
}
```

In production alert on bursts of 404s from one account.

---

## 9. A Real Story: The Slab That Was Never Poured

Tumakuru sits about 70 km north west of Bengaluru and is known for the Siddaganga Mutt and its coconut trade. Land is cheap so many families who work in Bengaluru build houses there.

A builder there finishes about 240 houses a year from offices in Tumakuru and Tiptur. Founder Shashikala Lingaraju is a civil engineer who ran sites for fifteen years. Developer Nandan Puttaswamy built the customer app with photos and stage bills.

Most families pay through home loans released in stages. For middle stages a partner bank accepted a link from the app with dated photos. The link was `/share/projects/118` and never expired.

A customer changed his phone number in the app. `PATCH /projects/118` checked that he owned the project and copied the whole body into the row. His son is a developer in Bengaluru. He saw a stage field in the JSON and sent `slab_complete` while only columns stood on site.

The bank saw roof slab complete and released ₹6.2 lakh. Its site check three weeks later found bare columns. It paused stage links for all 63 of the builder's customers with loans there.

![A son adds stage slab_complete to a phone number change. PATCH checks the owner and copies every field. The bank sees the slab complete and releases ₹6.2 lakh for a slab not yet poured](../images/resource-level-authorization/story.png)

*The owner check passed and no field check existed.*

Nandan found the request in the logs. A script that called all 41 routes as a second customer found five more holes. The stage bill PDF trusted its query id. Bulk photos checked one id. Share ids counted upwards. JSON carried material cost and strangers got 403 instead of 404.

> 💡 **Step by Step**
> 
> - PATCH checks a write list per relation. Stage moves only through a stage route that the branch manager approves.
> - Handlers load projects only through a scoped repository.
> - Lists and bulk routes filter in the query and refuse any hidden id.
> - Share links became random tokens stored as hashes that expire after 72 hours.
> - Hidden and missing projects return one 404 body.
> - The second user script runs in CI and an alert watches 404 bursts.

The bank restored links after eleven days. The family's release waited until the slab was poured. In six months the alert fired twice and both were old bookmarks.

---

## 10. Check Every Record in Node.js

This demo runs the old and fixed APIs side by side and attacks project 118 as customer c_202. Then it tests fields and lists and bulk calls and share links.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHash } from "node:crypto";

const hash = (s) => createHash("sha256").update(s).digest("hex");
let clockHours = 0;

const users = {
  c_201: { id: "c_201", kind: "customer" },
  c_202: { id: "c_202", kind: "customer" },
  f_301: { id: "f_301", kind: "customer" },
  e_401: { id: "e_401", kind: "engineer", crews: ["crew_3"] },
  m_501: { id: "m_501", kind: "manager", branch: "tumakuru" },
};

const seed = () => ({
  links: [],
  projects: [
    { id: 118, owner: "c_201", branch: "tumakuru", crew: "crew_3", sharedWith: ["f_301"], site: "Plot 14 Sira Road", stage: "columns", contractValue: 3120000, materialCost: 1980000, contactPhone: "98450 11873" },
    { id: 119, owner: "c_202", branch: "tumakuru", crew: "crew_5", sharedWith: [], site: "Plot 3 Kunigal Road", stage: "plinth", contractValue: 2640000, materialCost: 1710000, contactPhone: "98450 22764" },
    { id: 120, owner: "c_203", branch: "tiptur", crew: "crew_3", sharedWith: [], site: "Site 9 BH Road", stage: "slab", contractValue: 2980000, materialCost: 1890000, contactPhone: "98450 35120" },
    { id: 121, owner: "c_204", branch: "tiptur", crew: "crew_7", sharedWith: [], site: "Plot 41 Gubbi Road", stage: "plaster", contractValue: 3460000, materialCost: 2240000, contactPhone: "98450 47031" },
    { id: 122, owner: "c_202", branch: "tumakuru", crew: "crew_5", sharedWith: [], site: "Plot 6 Kyathsandra", stage: "footing", contractValue: 1980000, materialCost: 1290000, contactPhone: "98450 22764" },
  ],
});

const NOT_FOUND = [404, { error: "not_found", message: "No project with that id" }];

const oldApi = (db) => ({ method, path, query, user, body }) => {
  const find = (id) => db.projects.find((p) => p.id === Number(id));
  if (method === "GET" && path === "/projects") {
    const limit = Number(query.get("limit") ?? 10);
    const page = db.projects.slice(0, limit).filter((p) => p.owner === user.id);
    return [200, { items: page.map((p) => p.id), total: db.projects.length }];
  }
  const m = path.match(/^\/projects\/(\d+)$/);
  if (m) {
    const p = find(m[1]);
    if (!p) return NOT_FOUND;
    if (p.owner !== user.id) return [403, { error: "forbidden", message: "Not your project" }];
    if (method === "PATCH") Object.assign(p, body);
    return [200, p];
  }
  if (path === "/stage-bills/pdf") {
    const p = find(query.get("project_id"));
    return p ? [200, { project: p.id, billFor: p.stage, phone: p.contactPhone }] : NOT_FOUND;
  }
  if (method === "POST" && path === "/projects/bulk-photos") {
    const first = find(body.ids[0]);
    if (!first || first.owner !== user.id) return NOT_FOUND;
    return [200, { photos: body.ids.map((id) => `${id}/latest.jpg`) }];
  }
  const s = path.match(/^\/share\/projects\/(\d+)$/);
  if (s && find(s[1])) return [200, { id: find(s[1]).id, stage: find(s[1]).stage, contractValue: find(s[1]).contractValue }];
  return NOT_FOUND;
};

const READ = {
  owner: ["id", "site", "stage", "contractValue", "contactPhone"],
  viewer: ["id", "site", "stage"],
  engineer: ["id", "site", "stage", "contactPhone"],
  manager: ["id", "site", "stage", "contractValue", "materialCost", "contactPhone"],
  bank: ["id", "stage", "contractValue"],
};
const WRITE = { owner: ["contactPhone"], viewer: [], engineer: ["stage"], manager: ["stage", "contractValue"] };

const relationTo = (u, p) => {
  if (p.owner === u.id) return "owner";
  if (u.kind === "manager" && u.branch === p.branch) return "manager";
  if (u.kind === "engineer" && u.crews.includes(p.crew)) return "engineer";
  if (p.sharedWith.includes(u.id)) return "viewer";
  return null;
};

const scoped = (db, u) => {
  const rows = () => db.projects.filter((p) => relationTo(u, p));
  return {
    list: (limit) => rows().slice(0, limit),
    count: () => rows().length,
    one: (id) => rows().find((p) => p.id === Number(id)),
    many: (ids) => {
      const found = rows().filter((p) => ids.includes(p.id));
      return found.length === new Set(ids).size ? found : null;
    },
  };
};

const view = (p, rel) => Object.fromEntries(READ[rel].map((f) => [f, p[f]]));

const newApi = (db) => ({ method, path, query, user, body }) => {
  const s = path.match(/^\/share\/([\w-]+)$/);
  if (s) {
    const link = db.links.find((l) => l.tokenHash === hash(s[1]));
    if (!link) return NOT_FOUND;
    if (clockHours >= link.expiresAt) return [410, { error: "link_expired" }];
    return [200, view(db.projects.find((p) => p.id === link.projectId), "bank")];
  }
  if (!user) return [401, { error: "login_required" }];
  const repo = scoped(db, user);
  if (method === "GET" && path === "/projects") {
    const limit = Number(query.get("limit") ?? 10);
    return [200, { items: repo.list(limit).map((p) => p.id), total: repo.count() }];
  }
  const m = path.match(/^\/projects\/(\d+)(\/share-links)?$/);
  if (m) {
    const p = repo.one(m[1]);
    if (!p) return NOT_FOUND;
    const rel = relationTo(user, p);
    if (m[2]) {
      if (rel !== "owner") return [403, { error: "only_owner_can_share" }];
      const token = createHash("sha256").update(`link-${p.id}-${db.links.length}`).digest("base64url").slice(0, 32);
      db.links.push({ tokenHash: hash(token), projectId: p.id, expiresAt: clockHours + body.hours });
      return [201, { url: `/share/${token}`, expiresInHours: body.hours }];
    }
    if (method === "PATCH") {
      const blocked = Object.keys(body).filter((f) => !WRITE[rel].includes(f));
      if (blocked.length) return [403, { error: "forbidden_fields", fields: blocked }];
      Object.assign(p, body);
    }
    return [200, view(p, rel)];
  }
  if (path === "/stage-bills/pdf") {
    const p = repo.one(query.get("project_id"));
    return p ? [200, { project: p.id, billFor: p.stage }] : NOT_FOUND;
  }
  if (method === "POST" && path === "/projects/bulk-photos") {
    const found = repo.many(body.ids);
    return found ? [200, { photos: found.map((p) => `${p.id}/latest.jpg`) }] : NOT_FOUND;
  }
  return NOT_FOUND;
};

const start = (api) =>
  new Promise((resolve) => {
    const server = http.createServer(async (req, res) => {
      let raw = "";
      for await (const chunk of req) raw += chunk;
      const url = new URL(req.url, "http://local");
      const [status, out] = api({ method: req.method, path: url.pathname, query: url.searchParams, user: users[req.headers["x-user"]], body: raw ? JSON.parse(raw) : {} });
      res.writeHead(status, { "content-type": "application/json" });
      res.end(JSON.stringify(out));
    });
    server.listen(0, () => resolve({ server, base: `http://127.0.0.1:${server.address().port}` }));
  });

const call = async (base, method, path, user, body) => {
  const headers = { "content-type": "application/json", ...(user ? { "x-user": user } : {}) };
  const res = await fetch(base + path, { method, headers, body: body ? JSON.stringify(body) : undefined });
  return { status: res.status, body: await res.json() };
};

const CASES = [
  ["GET", "/projects/118", null, null],
  ["PATCH", "/projects/118", { contactPhone: "98450 11873" }, { contactPhone: "90000 00000" }],
  ["GET", "/stage-bills/pdf?project_id=118", null, null],
  ["POST", "/projects/bulk-photos", { ids: [118] }, { ids: [119, 118] }],
];
const verdict = (s) => (s === 404 ? "ok" : s === 403 ? "REVEALS" : "LEAK");

const secondUserTest = async (base) => {
  for (const [method, path, ownerBody, otherBody] of CASES) {
    const a = await call(base, method, path, "c_201", ownerBody);
    const b = await call(base, method, path, "c_202", otherBody);
    console.log(`   ${`${method} ${path}`.padEnd(38)} owner ${a.status}  other ${b.status}  ${verdict(b.status)}`);
  }
};

const line = (label, r, extra = "") => console.log(`   ${label.padEnd(38)} ${r.status} ${extra}`.trimEnd());
const keys = (r) => Object.keys(r.body).join(" ");

const oldS = await start(oldApi(seed()));
const newS = await start(newApi(seed()));
const O = oldS.base;
const N = newS.base;

console.log("1. Second user test on every route (c_202 attacks project 118)");
console.log("   old server");
await secondUserTest(O);
const guessed = await call(O, "GET", "/share/projects/119");
console.log(`   ${"GET /share/projects/119".padEnd(38)} ${`anyone ${guessed.status}`.padEnd(22)}LEAK`);
console.log("   new server");
await secondUserTest(N);

console.log("\n2. 404 for hidden and missing look the same");
const hidden = await call(N, "GET", "/projects/118", "c_202");
const missing = await call(N, "GET", "/projects/999", "c_202");
console.log(`   hidden ${hidden.status} missing ${missing.status} same body: ${JSON.stringify(hidden.body) === JSON.stringify(missing.body)}`);

console.log("\n3. Field rules for reads and writes");
const oldRead = await call(O, "GET", "/projects/118", "c_201");
line("old: owner reads 118", oldRead, `fields: ${keys(oldRead)}`);
const oldStage = await call(O, "PATCH", "/projects/118", "c_201", { stage: "slab_complete" });
line("old: owner sets stage", oldStage, `stage is now ${oldStage.body.stage}`);
for (const [label, method, user, body] of [
  ["new: owner reads 118", "GET", "c_201"],
  ["new: owner sets stage", "PATCH", "c_201", { stage: "slab_complete" }],
  ["new: shared viewer reads 118", "GET", "f_301"],
  ["new: shared viewer sets phone", "PATCH", "f_301", { contactPhone: "90000 00000" }],
  ["new: crew engineer sets stage", "PATCH", "e_401", { stage: "slab" }],
  ["new: crew engineer sets contractValue", "PATCH", "e_401", { contractValue: 2900000 }],
  ["new: branch manager reads 118", "GET", "m_501"],
]) {
  const r = await call(N, method, "/projects/118", user, body);
  line(label, r, r.status === 200 ? `fields: ${keys(r)}` : `${r.body.error} ${r.body.fields ?? ""}`);
}

console.log("\n4. Lists filter inside the query");
const oldList = await call(O, "GET", "/projects?limit=2", "c_202");
const newList = await call(N, "GET", "/projects?limit=2", "c_202");
const mgrList = await call(N, "GET", "/projects?limit=10", "m_501");
line("old: c_202 asks for 2", oldList, `items ${oldList.body.items} total ${oldList.body.total}`);
line("new: c_202 asks for 2", newList, `items ${newList.body.items} total ${newList.body.total}`);
line("new: tumakuru manager asks for 10", mgrList, `items ${mgrList.body.items} total ${mgrList.body.total}`);

console.log("\n5. Bulk checks every id");
const bulkOk = await call(N, "POST", "/projects/bulk-photos", "c_202", { ids: [119, 122] });
line("new: c_202 asks for 119 and 122", bulkOk, `photos ${bulkOk.body.photos.length}`);
line("new: c_202 asks for 119 and 118", await call(N, "POST", "/projects/bulk-photos", "c_202", { ids: [119, 118] }), "whole batch refused");

console.log("\n6. Share link for the bank with an expiry");
const made = await call(N, "POST", "/projects/118/share-links", "c_201", { hours: 72 });
line("owner creates a 72 hour link", made);
line("viewer tries to create one", await call(N, "POST", "/projects/118/share-links", "f_301", { hours: 72 }), "only_owner_can_share");
const bank = await call(N, "GET", made.body.url);
line("bank opens the link", bank, `fields: ${keys(bank)}`);
line("someone guesses a link", await call(N, "GET", "/share/119"));
clockHours = 80;
line("bank opens it at hour 80", await call(N, "GET", made.body.url), "link_expired");

for (const s of [oldS, newS]) {
  s.server.closeAllConnections();
  s.server.close();
}
```

Save the file as record_auth.mjs and run `node record_auth.mjs` in a terminal.

```plaintext
1. Second user test on every route (c_202 attacks project 118)
   old server
   GET /projects/118                      owner 200  other 403  REVEALS
   PATCH /projects/118                    owner 200  other 403  REVEALS
   GET /stage-bills/pdf?project_id=118    owner 200  other 200  LEAK
   POST /projects/bulk-photos             owner 200  other 200  LEAK
   GET /share/projects/119                anyone 200            LEAK
   new server
   GET /projects/118                      owner 200  other 404  ok
   PATCH /projects/118                    owner 200  other 404  ok
   GET /stage-bills/pdf?project_id=118    owner 200  other 404  ok
   POST /projects/bulk-photos             owner 200  other 404  ok

2. 404 for hidden and missing look the same
   hidden 404 missing 404 same body: true

3. Field rules for reads and writes
   old: owner reads 118                   200 fields: id owner branch crew sharedWith site stage contractValue materialCost contactPhone
   old: owner sets stage                  200 stage is now slab_complete
   new: owner reads 118                   200 fields: id site stage contractValue contactPhone
   new: owner sets stage                  403 forbidden_fields stage
   new: shared viewer reads 118           200 fields: id site stage
   new: shared viewer sets phone          403 forbidden_fields contactPhone
   new: crew engineer sets stage          200 fields: id site stage contactPhone
   new: crew engineer sets contractValue  403 forbidden_fields contractValue
   new: branch manager reads 118          200 fields: id site stage contractValue materialCost contactPhone

4. Lists filter inside the query
   old: c_202 asks for 2                  200 items 119 total 5
   new: c_202 asks for 2                  200 items 119,122 total 2
   new: tumakuru manager asks for 10      200 items 118,119,122 total 3

5. Bulk checks every id
   new: c_202 asks for 119 and 122        200 photos 2
   new: c_202 asks for 119 and 118        404 whole batch refused

6. Share link for the bank with an expiry
   owner creates a 72 hour link           201
   viewer tries to create one             403 only_owner_can_share
   bank opens the link                    200 fields: id stage contractValue
   someone guesses a link                 404
   bank opens it at hour 80               410 link_expired
```

Here is what each part of the code does.

1. **seed.** Five projects in two branches with an owner and a crew and a share list.
2. **oldApi.** Answers 403 to strangers and trusts the PDF query id. Bulk checks one id and PATCH copies the body.
3. **relationTo and scoped.** Find the relation. The scoped repository is the only way the new API reads projects.
4. **READ and WRITE.** Allow lists that shape replies and guard changes.
5. **newApi.** One 404 for hidden and missing projects and 403 for blocked fields. Share links use hashed tokens that expire.
6. **secondUserTest.** Calls each route as the owner and then as c_202.

Notice that the old main route never showed project 118 to c_202. Yet the PDF and bulk routes leaked it and its 403 confirmed it exists. The old list gave one item with a total of five while the new one gave two with a total of two.

Try these changes yourself.

1. Add a `POST /site-visits` route with the project id in the body and add it to CASES.
2. Let the shared viewer edit `contactPhone` and rerun the field checks.
3. Make bulk return a result per id while hidden and missing ids look identical.

---

## 11. Common Mistakes

These mistakes show up in most BOLA reports.

- Checking the role and never the record.
- Filtering a list after fetching a page.
- Trusting every bulk id after the first.
- Copying the request body into the row.
- Answering 403 to strangers.
- Share links built on record ids that never expire.

---

## 12. Interview Questions

These questions come up in backend and security rounds.

| Question | Short Answer |
|---|---|
| What is BOLA? | Acting on a record the client names without checking this caller. |
| Do UUIDs prevent BOLA? | No. They slow guessing but ids leak. |
| 404 or 403 for another user's record? | 404 with the body of a missing record. 403 only when they can see it. |
| How do you secure a list endpoint? | Put the relation clause in the WHERE so pages and totals cover visible rows only. |
| How should a bulk endpoint check ids? | Load every id through the scoped query and refuse the batch if any is missing. |
| What is BOPLA? | Reading or writing a field the caller should not such as cost price or status. |
| What is Zanzibar? | Google's relationship system where tuples and a schema answer check calls. |
| How do you test for BOLA? | Call every id route as a second user with the first user's ids and expect 404. |

---

## 13. Quick Revision

Here is the lesson in short.

- Roles pick the actions and record checks pick the records.
- Ids in paths and bodies and query strings and headers are all claims.
- Owner and team and branch and shares decide access and share links expire.
- The relation clause lives in the only query that loads records.
- Hidden records get the missing 404 and field rules trim reads and writes.
- Zanzibar helps when sharing grows and a second user test guards every route.

The next lesson **Multi-Tenant Authorization** closes Module 8 by walling off whole customer companies from one another.
