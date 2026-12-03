# Role and Permission Mapping

*API Design › Authorization*

Source: https://algorithmxlr8.io/api-design/role-and-permission-mapping

A database must remember which role carries which permission and who holds which role and where. That memory is five small tables. Get their keys right and authorization becomes a quick lookup. Get them wrong and one dropdown can hand a new joiner the power of a credit head.

![Users reach roles through user_roles which holds the scope. Roles reach permissions through role_permissions. A guard writes grants and one query reads them](../images/role-and-permission-mapping/overview.png)

*Five tables answer who may do what.*

This lesson builds the tables in SQL and scopes a role to one branch. It covers roles in code or an admin screen and safe migrations and a permission matrix. Then come one query for effective permissions and a guarded admin screen with approvals and audits. A vehicle finance company in Chitradurga shows how one wrong pick approved ₹58 lakh of loans.

---

## 1. Understanding the Words

These terms appear whenever roles meet a database.

- **Role assignment:** One row saying this user holds this role in this place.
- **Scope:** The place an assignment covers such as a branch or a region or the whole company.
- **System role:** A role defined in config that the admin screen can only show.
- **Permission matrix:** A grid with permissions as rows and roles as columns.
- **Privilege escalation:** Gaining a power that nobody holding it agreed to give.
- **Access review:** A regular check where managers confirm or remove the assignments of their staff.

> 💡 **Think of It Like This**
> 
> Think about polling day in a district. The election office keeps a list of teachers and clerks who can be put on duty. A handbook lists posts such as presiding officer and the duties under each post.
> 
> An appointment order names one teacher as presiding officer for booth 112 alone. A presiding officer cannot appoint himself or post anyone above his own rank. Counting supervisors need the district election officer's signature. Lists are checked before every election and observers may ask for them.
> 
> **The staff list is the users table and the posts are roles. Duties under each post are permissions joined through role_permissions. An appointment order with a booth number is a user_roles row with a scope. The rank rule is the escalation guard and the signature is an approval. The checks are access reviews and the observer's copy is the audit export.**

---

## 2. The Five Tables

Three tables hold things and two link them. Each key and constraint here stops a real bug.

```sql
CREATE TABLE users (
  id           bigint PRIMARY KEY,
  email        text NOT NULL UNIQUE,
  perm_version integer NOT NULL DEFAULT 1
);

CREATE TABLE permissions (
  id   smallint PRIMARY KEY,
  name text NOT NULL UNIQUE CHECK (name ~ '^[a-z_]+:[a-z_]+$')
);

CREATE TABLE roles (
  id         smallint PRIMARY KEY,
  name       text NOT NULL UNIQUE,
  scope_kind text NOT NULL CHECK (scope_kind IN ('branch', 'region', 'global')),
  sensitive  boolean NOT NULL DEFAULT false,
  is_system  boolean NOT NULL DEFAULT true
);

CREATE TABLE role_permissions (
  role_id       smallint NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
  permission_id smallint NOT NULL REFERENCES permissions(id) ON DELETE RESTRICT,
  PRIMARY KEY (role_id, permission_id)
);

CREATE TABLE user_roles (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id     bigint NOT NULL REFERENCES users(id),
  role_id     smallint NOT NULL REFERENCES roles(id) ON DELETE RESTRICT,
  scope_type  text NOT NULL CHECK (scope_type IN ('branch', 'region', 'global')),
  scope_id    text NOT NULL,
  status      text NOT NULL CHECK (status IN ('pending', 'active', 'revoked')),
  granted_by  bigint NOT NULL REFERENCES users(id),
  approved_by bigint REFERENCES users(id),
  granted_at  timestamptz NOT NULL DEFAULT now(),
  expires_at  timestamptz,
  revoked_at  timestamptz,
  CHECK (granted_by <> user_id),
  CHECK (approved_by IS NULL OR approved_by NOT IN (granted_by, user_id))
);

CREATE UNIQUE INDEX one_live_grant
  ON user_roles (user_id, role_id, scope_type, scope_id)
  WHERE status <> 'revoked';
CREATE INDEX user_roles_by_user ON user_roles (user_id) WHERE status = 'active';
CREATE INDEX role_permissions_by_permission ON role_permissions (permission_id);
```

| Table | Constraint That Matters |
|---|---|
| permissions | A name pattern check. A permission still mapped to a role cannot be dropped |
| roles | scope_kind says where it may be given and sensitive means grants need approval |
| role_permissions | The composite key makes a duplicate pair impossible |
| user_roles | One live row per user and role and scope. Revoked rows stay as history |

A revoke sets `revoked_at` instead of removing the row so history survives. The partial index lets a role be granted again after a revoke. The two CHECK rules stop a buggy endpoint from storing a self grant or a self approval.

---

## 3. Scoping a Role to a Place

A company with branches needs one job in many places. One person may be branch_manager for branch 12 alone.

A role per place such as `branch_manager_12` gives 28 copies of one job. Keep one role and put the place on the assignment.

![credit_officer at branch 12 may approve a branch 12 loan but not a branch 21 loan. area_manager at region north covers branch 12 only. credit_head at global scope covers both](../images/role-and-permission-mapping/scope.png)

*One permission reaches different places through different scopes.*

- **Global needs a value:** Store `global` and `*` and never NULL. Unique constraints treat every NULL as different so duplicate global grants slip in.
- **Match the role:** `roles.scope_kind` says where a role may be given. A credit head for one branch should be refused.
- **Wider covers narrower:** A region covers its branches through a branches table.
- **Transfers:** A move to branch 4 revokes the old row and adds a new one. Editing `scope_id` in place erases the history.

Checks on one loan record come in the next lesson and separate customer companies in the one after.

---

## 4. Roles in Code or in an Admin Screen

Someone must decide where roles and their permissions live. Real products use both answers.

- **Roles in Code or Config**: A YAML file reviewed in pull requests and seeded on deploy. Git keeps the history. A new role waits for a release.
- **Roles in an Admin Screen**: Staff or customers edit roles live. Changes need their own history table and guard. Environments drift apart.

| Point | Code or Config | Admin Screen |
|---|---|---|
| Speed of change | One deploy | Seconds |
| History | Git log for free | Needs an audit table |
| Tests | Can assert the whole matrix | Hard because data moves |
| Escalation risk | Low | High without a guard |

Most teams mix them. Permissions live in code and system roles in config shown read only. Custom roles exist only where customers need them and hold only what their editor holds.

---

## 5. The Permission Matrix

Mapping rows are easy to store and hard to read. Show them as a grid with permissions down the side and roles across the top.

![loans approve goes to credit_officer and branch_manager for their own branch and to credit_head everywhere. Large approvals and penalty waivers belong to credit_head alone. roles assign belongs to branch_manager](../images/role-and-permission-mapping/matrix.png)

*One grid that product and security and engineering all sign.*

This grid is the shared document between teams that each ask something different.

| Reader | Question They Ask |
|---|---|
| Product | Can each job do its work on day one? |
| Security | Who can move money or export data or grant access? |
| Engineering | Does each permission match a route that checks it? |
| Auditors | What did the grid look like on a given date? |

- Generate it from config and commit it so git keeps its history.
- A test fails the build when the seeded database and the grid differ.

---

## 6. Adding a New Permission Safely

Roles change most often when a feature brings a new permission. The migration decides who gets it.

```sql
BEGIN;

INSERT INTO permissions (id, name)
VALUES (19, 'loans:waive_penalty')
ON CONFLICT (name) DO NOTHING;

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.name = 'loans:waive_penalty'
WHERE r.name IN ('credit_head')
ON CONFLICT DO NOTHING;

COMMIT;
```

Step one adds a permission with no holders. Step two names each role in plain sight of the reviewer. Never loop over every existing role.

Default to no roles for three reasons.

- A new permission guards a new action so no existing job depends on it.
- Giving it to everyone hands out power nobody approved.
- Adding a role later takes one line. Proving nobody misused a power takes weeks.

Splitting a permission is the exception. When large loans move from `loans:approve` to `loans:approve_large` the old holders must keep their power during the deploy. Copy them first and trim in the matrix review.

```sql
INSERT INTO role_permissions (role_id, permission_id)
SELECT rp.role_id, large.id
FROM role_permissions rp
JOIN permissions old ON old.id = rp.permission_id AND old.name = 'loans:approve'
JOIN permissions large ON large.name = 'loans:approve_large'
ON CONFLICT DO NOTHING;
```

- **Idempotent seeds:** Upserts let a seed run on every deploy without duplicates.
- **Data before code:** Ship the mapping before the code that checks it.
- **Code before removal:** Drop every check before the row. `ON DELETE RESTRICT` blocks the rest.
- **Report drift:** Seeds print mappings that config lacks and never remove them silently.

> **Golden Rule**
> 
> A new permission starts with no roles and each holder is named in a reviewed migration. Copy holders only when you split one so nobody loses access mid deploy.

---

## 7. Effective Permissions in One Query

Each request needs everything the caller holds and where. One query over the mapping tables builds it.

```sql
SELECT DISTINCT p.name AS permission, ur.scope_type, ur.scope_id
FROM user_roles ur
JOIN role_permissions rp ON rp.role_id = ur.role_id
JOIN permissions p ON p.id = rp.permission_id
WHERE ur.user_id = $1
  AND ur.status = 'active'
  AND (ur.expires_at IS NULL OR ur.expires_at > now())
ORDER BY p.name;
```

The check asks whether any row names the permission with a scope covering the target. Cache the list per user and key it on `perm_version` plus a global role version. Triggers raise them when assignments or mappings change. The last lesson covered versioned caches.

---

## 8. Guarding the Admin Screen Itself

The admin screen writes to `user_roles` so it is the most powerful endpoint you own.

![A grant is refused for your own roles or when roles assign misses the target scope. Sensitive roles wait for an approver. Others need the granter to hold every permission inside](../images/role-and-permission-mapping/guard.png)

*The person who hands out a power must already hold it.*

- **No self edits:** Nobody changes their own assignments. The CHECK on `granted_by` backs this up.
- **Granter scope:** A branch manager with `roles:assign` at branch 12 grants only at branch 12.
- **Subset rule:** The granter holds every permission in the role at a covering scope.
- **Role edits:** Editors of a custom role must hold each permission put in it.
- **Server side:** A filtered dropdown helps people but the API must run the same checks.

```js
const canGrant = (actor, target, role, scope) => {
  if (actor.id === target.id) return "nobody edits their own roles";
  if (role.scopeKind !== scope.type) return `${role.name} is given per ${role.scopeKind}`;
  if (!holds(actor, "roles:assign", scope)) return "roles:assign does not cover this scope";
  if (role.sensitive) return "needs approval";
  const missing = role.permissions.filter((p) => !holds(actor, p, scope));
  return missing.length ? `missing ${missing.join(" ")}` : "ok";
};
```

> **Golden Rule**
> 
> Nobody grants a power they do not hold and nobody changes their own access. Enforce both in the API and back them with database checks.

---

## 9. Approvals and Reviews and Audit Exports

Some grants are too risky for one person and every grant goes stale.

**Approvals.** Sensitive roles move money above a limit or grant access or export personal data. Requesting one writes a pending row with a reason. A second person who is neither requester nor target and who holds the role's permissions makes it live. Sensitive grants end within 90 days.

**Access reviews.** Each quarter managers confirm or remove every assignment in their scope. Anything unconfirmed for 14 days is revoked and HR events remove leavers.

**Audit exports.** Auditors ask who could approve large loans on a given date. Dated rows answer it.

```sql
SELECT u.email, r.name AS role, ur.scope_type, ur.scope_id,
       ur.granted_by, ur.approved_by, ur.granted_at, ur.revoked_at
FROM user_roles ur
JOIN users u ON u.id = ur.user_id
JOIN roles r ON r.id = ur.role_id
JOIN role_permissions rp ON rp.role_id = ur.role_id
JOIN permissions p ON p.id = rp.permission_id
WHERE p.name = 'loans:approve_large'
  AND ur.status IN ('active', 'revoked')
  AND ur.granted_at <= '2026-02-15'
  AND (ur.revoked_at IS NULL OR ur.revoked_at > '2026-02-15')
ORDER BY r.name, u.email;
```

The committed matrix covers older role changes. Export the result as CSV on a schedule.

---

## 10. A Real Story: The Credit Head Nobody Approved

Chitradurga in central Karnataka is known for its stone fort with seven rings of walls.

A vehicle finance company there funds tractors and two wheelers for farmers through 28 branches. Founder Sumalatha Doddamani once ran a cooperative bank branch. Developer Praveen Hanchinal built its Node.js API on PostgreSQL.

Any ops user could edit roles on an admin page with no history. `user_roles` held only a user and a role. The branch sat on the user row and the loan check skipped it for head office roles.

Before Ugadi the branches hired 40 people for the tractor season. Sumalatha let branch managers create logins and pick roles. The dropdown listed every role alphabetically and credit_head sat just above credit_officer.

The Hiriyur manager of branch 12 added a new credit officer and picked the wrong line. Nothing asked for approval. He saw 212 pending loans from all 28 branches and cleared the queue as told. In nine days he approved 64 loans worth ₹58 lakh. Eleven were tractor loans above ₹3 lakh that needed a head office field visit.

![The branch 12 manager picks credit_head from a dropdown of every role. With no scope column the new officer sees all 28 branches and approves 64 loans](../images/role-and-permission-mapping/story.png)

*One wrong line in a dropdown became power over every branch.*

An internal audit sample found a ₹4.6 lakh approval by someone with nine days of service. Field visits showed 4 of the 11 tractors never reached a farmer and ₹19 lakh was at risk. The auditor then asked who could approve large loans during the quarter. Praveen took six days to answer.

> 💡 **Step by Step**
> 
> - He added `scope_type` and `scope_id` and filled them from each user's branch. Head office roles got global scope.
> - Roles moved into config seeded on deploy and the admin page shows them read only.
> - The grant API refuses self edits and applies the subset rule. Branch managers now see two roles for their own branch.
> - Grants of credit_head and ops_admin wait for a holder of that role and end after 90 days.
> - A nightly job commits the matrix and exports every assignment to an audit bucket.
> - Area managers recertify their branches each quarter.

The first review removed 37 stale assignments including 9 left behind by transfers. Next quarter the same audit question took four minutes.

---

## 11. Build Role Mapping in Node.js

This demo builds the five tables in SQLite and runs the effective permissions query and the guard.

The code needs Node.js 22.13 or newer because it uses the built in `node:sqlite` module. It uses no packages.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
PRAGMA foreign_keys = ON;
CREATE TABLE branches (id TEXT PRIMARY KEY, region TEXT NOT NULL);
CREATE TABLE users (id TEXT PRIMARY KEY, perm_version INTEGER NOT NULL DEFAULT 1);
CREATE TABLE meta (role_version INTEGER NOT NULL);
CREATE TABLE permissions (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL UNIQUE CHECK (name GLOB '[a-z]*:[a-z]*')
);
CREATE TABLE roles (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  scope_kind TEXT NOT NULL CHECK (scope_kind IN ('branch', 'region', 'global')),
  sensitive INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE role_permissions (
  role_id INTEGER NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
  permission_id INTEGER NOT NULL REFERENCES permissions(id) ON DELETE RESTRICT,
  PRIMARY KEY (role_id, permission_id)
);
CREATE TABLE user_roles (
  id INTEGER PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id),
  role_id INTEGER NOT NULL REFERENCES roles(id) ON DELETE RESTRICT,
  scope_type TEXT NOT NULL CHECK (scope_type IN ('branch', 'region', 'global')),
  scope_id TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending', 'active', 'revoked')),
  granted_by TEXT NOT NULL REFERENCES users(id),
  approved_by TEXT REFERENCES users(id),
  CHECK (granted_by <> user_id),
  CHECK (approved_by IS NULL OR approved_by NOT IN (granted_by, user_id))
);
CREATE UNIQUE INDEX one_live_grant ON user_roles (user_id, role_id, scope_type, scope_id) WHERE status <> 'revoked';
CREATE TRIGGER grant_added AFTER INSERT ON user_roles BEGIN
  UPDATE users SET perm_version = perm_version + 1 WHERE id = NEW.user_id;
END;
CREATE TRIGGER grant_changed AFTER UPDATE OF status ON user_roles BEGIN
  UPDATE users SET perm_version = perm_version + 1 WHERE id = NEW.user_id;
END;
CREATE TRIGGER mapping_added AFTER INSERT ON role_permissions BEGIN
  UPDATE meta SET role_version = role_version + 1;
END;
INSERT INTO meta VALUES (1);
INSERT INTO branches VALUES ('7', 'north'), ('12', 'north'), ('21', 'south');
`);

const PERMISSIONS = ["loans:read", "loans:create", "loans:approve", "loans:approve_large", "staff:read", "roles:assign", "roles:approve", "access:export"];
const ROLES = {
  field_officer: { scope: "branch", perms: ["loans:read", "loans:create"] },
  credit_officer: { scope: "branch", perms: ["loans:read", "loans:approve"] },
  branch_manager: { scope: "branch", perms: ["loans:read", "loans:create", "loans:approve", "staff:read", "roles:assign"] },
  area_manager: { scope: "region", perms: ["loans:read", "loans:create", "loans:approve", "staff:read", "roles:assign", "access:export"] },
  credit_head: { scope: "global", sensitive: 1, perms: ["loans:read", "loans:approve", "loans:approve_large", "roles:approve"] },
  ops_admin: { scope: "global", sensitive: 1, perms: ["staff:read", "roles:assign", "roles:approve", "access:export"] },
};

const addPermission = db.prepare("INSERT INTO permissions (name) VALUES (?) ON CONFLICT (name) DO NOTHING");
const addRole = db.prepare("INSERT INTO roles (name, scope_kind, sensitive) VALUES (?, ?, ?) ON CONFLICT (name) DO NOTHING");
const link = db.prepare(`INSERT INTO role_permissions (role_id, permission_id)
  SELECT r.id, p.id FROM roles r, permissions p WHERE r.name = ? AND p.name = ?
  ON CONFLICT DO NOTHING`);

const seed = () => {
  db.exec("BEGIN");
  for (const name of PERMISSIONS) addPermission.run(name);
  for (const [name, role] of Object.entries(ROLES)) {
    addRole.run(name, role.scope, role.sensitive ?? 0);
    for (const perm of role.perms) link.run(name, perm);
  }
  db.exec("COMMIT");
  return db.prepare(`SELECT (SELECT COUNT(*) FROM permissions) AS p, (SELECT COUNT(*) FROM roles) AS r,
    (SELECT COUNT(*) FROM role_permissions) AS m`).get();
};

console.log("1. Seed from config twice");
for (const run of [1, 2]) {
  const c = seed();
  console.log(`   run ${run}: ${c.p} permissions, ${c.r} roles, ${c.m} mappings`);
}

const holders = db.prepare(`SELECT COUNT(DISTINCT rp.role_id) AS roles, COUNT(DISTINCT ur.user_id) AS users
  FROM permissions p
  LEFT JOIN role_permissions rp ON rp.permission_id = p.id
  LEFT JOIN user_roles ur ON ur.role_id = rp.role_id AND ur.status = 'active'
  WHERE p.name = ?`);

console.log("\n2. Migration adds loans:waive_penalty");
addPermission.run("loans:waive_penalty");
let h = holders.get("loans:waive_penalty");
console.log(`   after insert: ${h.roles} roles and ${h.users} users hold it`);
link.run("credit_head", "loans:waive_penalty");
ROLES.credit_head.perms.push("loans:waive_penalty");
h = holders.get("loans:waive_penalty");
console.log(`   after matrix review: ${h.roles} role holds it (credit_head)`);

console.log("\n3. Permission matrix");
const cols = Object.keys(ROLES);
const short = ["FO", "CO", "BM", "AM", "CH", "OA"];
const mapped = new Set(db.prepare(`SELECT r.name || '|' || p.name AS k FROM role_permissions rp
  JOIN roles r ON r.id = rp.role_id JOIN permissions p ON p.id = rp.permission_id`).all().map((x) => x.k));
console.log(`   ${"permission".padEnd(22)}${short.map((s) => s.padEnd(4)).join("")}`.trimEnd());
for (const { name } of db.prepare("SELECT name FROM permissions ORDER BY id").all()) {
  console.log(`   ${name.padEnd(22)}${cols.map((c) => (mapped.has(`${c}|${name}`) ? "x" : ".").padEnd(4)).join("")}`.trimEnd());
}
console.log(`   ${cols.map((c, i) => `${short[i]}=${c}`).join(" ")}`);

for (const id of ["system", "ops_1", "ops_2", "ch_1", "am_n", "bm_12", "co_12", "new_1", "new_2"]) {
  db.prepare("INSERT INTO users (id) VALUES (?)").run(id);
}
const insertGrant = db.prepare(`INSERT INTO user_roles (user_id, role_id, scope_type, scope_id, status, granted_by)
  SELECT ?, id, ?, ?, ?, ? FROM roles WHERE name = ?`);
for (const [user, role, type, id] of [
  ["ops_1", "ops_admin", "global", "*"], ["ops_2", "ops_admin", "global", "*"], ["ch_1", "credit_head", "global", "*"],
  ["am_n", "area_manager", "region", "north"], ["bm_12", "branch_manager", "branch", "12"], ["co_12", "credit_officer", "branch", "12"],
]) insertGrant.run(user, type, id, "active", "system", role);

const EFFECTIVE = db.prepare(`
  SELECT p.name AS permission, ur.scope_type || ':' || ur.scope_id AS scope
  FROM user_roles ur
  JOIN role_permissions rp ON rp.role_id = ur.role_id
  JOIN permissions p ON p.id = rp.permission_id
  WHERE ur.user_id = ? AND ur.status = 'active'
  GROUP BY p.name, ur.scope_type, ur.scope_id
  ORDER BY p.name, scope`);
const versions = db.prepare("SELECT u.perm_version AS uv, m.role_version AS rv FROM users u, meta m WHERE u.id = ?");
const cache = new Map();
let rebuilds = 0;
let lookups = 0;
const effective = (user) => {
  lookups++;
  const { uv, rv } = versions.get(user);
  const key = `${uv}.${rv}`;
  const hit = cache.get(user);
  if (hit && hit.key === key) return hit.list;
  rebuilds++;
  const list = EFFECTIVE.all(user);
  cache.set(user, { key, list });
  return list;
};

const REGION = Object.fromEntries(db.prepare("SELECT id, region FROM branches").all().map((b) => [b.id, b.region]));
const covers = (scope, type, id) => {
  if (scope === "global:*") return true;
  if (scope === `${type}:${id}`) return true;
  return type === "branch" && scope === `region:${REGION[id]}`;
};
const can = (user, perm, type, id) => effective(user).some((r) => r.permission === perm && covers(r.scope, type, id));

console.log("\n4. Effective permissions from one query");
for (const user of ["bm_12", "am_n"]) {
  console.log(`   ${user}: ${effective(user).map((r) => `${r.permission}@${r.scope}`).join(" ")}`);
}

console.log("\n5. Scoped checks with a versioned cache");
for (const [user, perm, branch] of [
  ["bm_12", "loans:approve", "12"], ["bm_12", "loans:approve", "7"],
  ["am_n", "loans:approve", "7"], ["am_n", "loans:approve", "21"], ["co_12", "loans:approve_large", "12"],
]) {
  console.log(`   ${user.padEnd(6)} ${perm.padEnd(20)} branch ${branch.padEnd(3)} ${can(user, perm, "branch", branch) ? "allow" : "deny"}`);
}
console.log(`   ${lookups} lookups so far and ${rebuilds} cache rebuilds`);

const permsOf = (role) => ROLES[role].perms;
const grantRole = (actor, target, role, type, id) => {
  const def = ROLES[role];
  const reasons = [];
  if (actor === target) reasons.push("nobody edits their own roles");
  else {
    if (def.scope !== type) reasons.push(`${role} is given per ${def.scope}`);
    if (!can(actor, "roles:assign", type, id)) reasons.push(`no roles:assign at ${type}:${id}`);
    const missing = permsOf(role).filter((p) => !can(actor, p, type, id));
    if (!def.sensitive && missing.length) reasons.push(`missing ${missing.join(" ")}`);
  }
  const label = `${actor} gives ${target} ${role} at ${type}:${id}`;
  if (reasons.length) return console.log(`   ${label}\n      refused: ${reasons.join("; ")}`);
  const status = def.sensitive ? "pending" : "active";
  const { lastInsertRowid } = insertGrant.run(target, type, id, status, actor, role);
  console.log(`   ${label}\n      ${status === "active" ? "granted" : `pending approval as grant ${lastInsertRowid}`}`);
};

const approve = (approver, grantId) => {
  const g = db.prepare("SELECT ur.*, r.name AS role FROM user_roles ur JOIN roles r ON r.id = ur.role_id WHERE ur.id = ?").get(grantId);
  const reasons = [];
  if ([g.granted_by, g.user_id].includes(approver)) reasons.push("requester and target cannot approve");
  else {
    const missing = [...permsOf(g.role), "roles:approve"].filter((p) => !can(approver, p, g.scope_type, g.scope_id));
    if (missing.length) reasons.push(`approver lacks ${missing.join(" ")}`);
  }
  const label = `${approver} approves grant ${grantId} (${g.role} for ${g.user_id})`;
  if (reasons.length) return console.log(`   ${label}\n      refused: ${reasons.join("; ")}`);
  db.prepare("UPDATE user_roles SET status = 'active', approved_by = ? WHERE id = ?").run(approver, grantId);
  console.log(`   ${label}\n      active`);
};

console.log("\n6. Escalation guard on the admin API");
grantRole("bm_12", "new_1", "credit_officer", "branch", "12");
grantRole("bm_12", "bm_12", "credit_officer", "branch", "12");
grantRole("bm_12", "new_1", "credit_officer", "branch", "7");
grantRole("bm_12", "new_2", "credit_head", "branch", "12");
grantRole("ops_1", "co_12", "credit_head", "global", "*");

console.log("\n7. Approval for a sensitive role");
approve("co_12", 8);
approve("ops_2", 8);
approve("ch_1", 8);
console.log(`   co_12 loans:approve_large branch 21: ${can("co_12", "loans:approve_large", "branch", "21") ? "allow" : "deny"}`);

console.log("\n8. Export for auditors");
console.log("   user,role,scope,granted_by,approved_by");
for (const r of db.prepare(`SELECT ur.user_id, r.name AS role, ur.scope_type || ':' || ur.scope_id AS scope,
    ur.granted_by, COALESCE(ur.approved_by, '') AS approved_by
  FROM user_roles ur JOIN roles r ON r.id = ur.role_id
  WHERE ur.status = 'active' ORDER BY ur.user_id, r.name`).all()) {
  console.log(`   ${r.user_id},${r.role},${r.scope},${r.granted_by},${r.approved_by}`);
}
```

Save the file as role_mapping.mjs and run `node role_mapping.mjs` in a terminal.

```plaintext
1. Seed from config twice
   run 1: 8 permissions, 6 roles, 23 mappings
   run 2: 8 permissions, 6 roles, 23 mappings

2. Migration adds loans:waive_penalty
   after insert: 0 roles and 0 users hold it
   after matrix review: 1 role holds it (credit_head)

3. Permission matrix
   permission            FO  CO  BM  AM  CH  OA
   loans:read            x   x   x   x   x   .
   loans:create          x   .   x   x   .   .
   loans:approve         .   x   x   x   x   .
   loans:approve_large   .   .   .   .   x   .
   staff:read            .   .   x   x   .   x
   roles:assign          .   .   x   x   .   x
   roles:approve         .   .   .   .   x   x
   access:export         .   .   .   x   .   x
   loans:waive_penalty   .   .   .   .   x   .
   FO=field_officer CO=credit_officer BM=branch_manager AM=area_manager CH=credit_head OA=ops_admin

4. Effective permissions from one query
   bm_12: loans:approve@branch:12 loans:create@branch:12 loans:read@branch:12 roles:assign@branch:12 staff:read@branch:12
   am_n: access:export@region:north loans:approve@region:north loans:create@region:north loans:read@region:north roles:assign@region:north staff:read@region:north

5. Scoped checks with a versioned cache
   bm_12  loans:approve        branch 12  allow
   bm_12  loans:approve        branch 7   deny
   am_n   loans:approve        branch 7   allow
   am_n   loans:approve        branch 21  deny
   co_12  loans:approve_large  branch 12  deny
   7 lookups so far and 3 cache rebuilds

6. Escalation guard on the admin API
   bm_12 gives new_1 credit_officer at branch:12
      granted
   bm_12 gives bm_12 credit_officer at branch:12
      refused: nobody edits their own roles
   bm_12 gives new_1 credit_officer at branch:7
      refused: no roles:assign at branch:7; missing loans:read loans:approve
   bm_12 gives new_2 credit_head at branch:12
      refused: credit_head is given per global
   ops_1 gives co_12 credit_head at global:*
      pending approval as grant 8

7. Approval for a sensitive role
   co_12 approves grant 8 (credit_head for co_12)
      refused: requester and target cannot approve
   ops_2 approves grant 8 (credit_head for co_12)
      refused: approver lacks loans:read loans:approve loans:approve_large loans:waive_penalty
   ch_1 approves grant 8 (credit_head for co_12)
      active
   co_12 loans:approve_large branch 21: allow

8. Export for auditors
   user,role,scope,granted_by,approved_by
   am_n,area_manager,region:north,system,
   bm_12,branch_manager,branch:12,system,
   ch_1,credit_head,global:*,system,
   co_12,credit_head,global:*,ops_1,ch_1
   co_12,credit_officer,branch:12,system,
   new_1,credit_officer,branch:12,bm_12,
   ops_1,ops_admin,global:*,system,
   ops_2,ops_admin,global:*,system,
```

Here is what each part of the code does.

1. **The schema.** Five tables with a partial unique index and checks against self grants. Triggers raise versions.
2. **seed.** Writes ROLES and PERMISSIONS with upserts so a second run changes nothing.
3. **The migration.** Adds `loans:waive_penalty` with no holders and links it to one role by name.
4. **EFFECTIVE and effective.** One query lists each permission with its scope and a cache keyed on versions.
5. **covers and can.** Global covers everything and a region covers its branches.
6. **grantRole and approve.** The guard and the approval step for sensitive roles.

Notice that the second seed added no rows. bm_12 could grant at branch 12 but not at branch 7. ops_2 could not approve the credit_head grant without loan permissions.

Try these changes yourself.

1. Remove the self edit check from grantRole and watch the database CHECK reject the insert.
2. Add branch 4 to region north and confirm that am_n covers it.
3. Revoke the grant held by new_1 and watch the next lookup rebuild the cache.

---

## 12. Common Mistakes

These mistakes turn a tidy mapping into a back door.

- A role per branch instead of a scope column.
- NULL for global scope so duplicates slip past unique constraints.
- Migrations that give a new permission to every role.
- A dropdown offering roles the granter does not hold.
- Removing revoked rows so last quarter cannot be audited.
- A matrix spreadsheet nobody regenerates.

---

## 13. Interview Questions

These questions test the storage behind authorization.

| Question | Short Answer |
|---|---|
| Which tables back RBAC? | users and roles and permissions plus two mapping tables with composite or unique keys. |
| How do you give a role for one branch? | Add scope_type and scope_id to user_roles and keep one role. |
| Why not NULL for global scope? | Unique constraints treat NULLs as distinct. Store a fixed value. |
| Roles in code or in an admin UI? | System roles in reviewed config. Custom roles in a UI only with a guard and history. |
| Which roles get a new permission? | None by default. Name each in the migration. Copy holders only when splitting. |
| How do you stop escalation in the admin UI? | No self edits and granters hold what they grant. Sensitive roles need a second approver. |

---

## 14. Quick Revision

Here is the lesson in short.

- Five tables map users to roles to permissions with keys that block duplicates.
- Scope lives on the assignment so one role serves every branch.
- Permissions live in code and system roles in reviewed config.
- The matrix is the document product and security and engineering share.
- New permissions start with no roles and one cached query builds the effective list.
- Granters hold what they grant and sensitive grants need approval and regular review.

The next lesson **Resource-Level Authorization** moves from places to single records and checks whether this caller may touch this exact loan.
