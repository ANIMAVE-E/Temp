# DCL

*Database Design › SQL Fundamentals*

Source: https://algorithmxlr8.io/database-design/dcl

Data Control Language is the small part of SQL that decides who may do what. GRANT gives a privilege to a role and REVOKE takes it back. Get it wrong and a reporting login can drop your loans table or read every Aadhaar number you hold. Get it right and a leaked password does limited damage.

![Four logins in four group roles. branch_app writes loan tables and ledger_owner owns every table. report_ro reads reporting views and only kyc_officer reads aadhaar_no](../images/dcl/overview.png)

*People and services log in as themselves and borrow privileges from a group.*

This lesson uses PostgreSQL and notes MySQL where it differs. It covers roles and every level where GRANT works and then grant options and default privileges. A least privilege setup follows with hidden columns and filtered rows and audits and rotation. A gold loan company in Malappuram shows what one shared superuser login costs.

---

## 1. Understanding the Words

These terms come up in every talk about database access.

| Term | Meaning |
|---|---|
| Role | An identity that owns objects and holds privileges. With LOGIN it is a user |
| Group role | A NOLOGIN role whose privileges pass to its members |
| Owner | The role that created an object. Only it may ALTER or DROP the object |
| PUBLIC | A built in group that every role belongs to |
| Superuser | A role that skips every permission check |
| Grant option | The right to pass a privilege on |

> 💡 **Think of It Like This**
> 
> Think about passes at a cricket stadium on match day. The organisers print pass types such as media and catering and ground staff. Each person gets one type and the type decides the zones.
> 
> A media pass opens the gate and the press box but never the dressing room. Ground staff roll the pitch but only the association may dig it up. A manager can sign guest passes that die with his own. A new stand gets the zone rules on day one. The accreditation desk keeps a register.
> 
> **Pass types are group roles and each person is a login role. The gate is CONNECT and each zone is a schema or table privilege. Digging up the pitch is DROP which stays with the owner. Guest passes are WITH GRANT OPTION and voiding them is REVOKE CASCADE. The new stand rule is default privileges and the register is the catalog.**

---

## 2. Users and Roles

PostgreSQL has one kind of account called a role. With LOGIN it acts as a user and without it as a group.

```sql
CREATE ROLE ledger_owner NOLOGIN;
CREATE ROLE branch_app   NOLOGIN;
CREATE ROLE report_ro    NOLOGIN;
CREATE ROLE kyc_officer  NOLOGIN;

CREATE ROLE app_v1   LOGIN PASSWORD 'from the secret store' IN ROLE branch_app;
CREATE ROLE migrator LOGIN PASSWORD 'from the secret store' IN ROLE ledger_owner;
CREATE ROLE analyst1 LOGIN PASSWORD 'from the secret store' IN ROLE report_ro;

GRANT report_ro TO analyst2;
REVOKE report_ro FROM analyst2;
```

- **Grant to groups and never to people.** When an analyst leaves you drop one login and no table grant changes.
- **Members inherit privileges.** A role made with NOINHERIT must run `SET ROLE report_ro` first.
- **DROP is not grantable.** Only members of the owning role may ALTER an object. The schema owner may also drop it.
- **A superuser skips every check.** It can even run shell commands through `COPY FROM PROGRAM`. One SQL injection in an app that logs in as superuser hands over the server.

- **PostgreSQL**: Users and groups are both roles. Where a login may connect from lives in pg_hba.conf.
- **MySQL**: A user is a name plus the host it connects from. Roles arrived in 8.0 and stay inactive until SET DEFAULT ROLE turns them on.

---

## 3. Where GRANT and REVOKE Work

Privileges live at several levels. A query must pass every level above the object it touches.

![CONNECT on the database then USAGE on the schema then SELECT on the table or column then the row policy. Only the last fails without an error](../images/dcl/checks.png)

*A table grant is useless without CONNECT and schema USAGE above it.*

| Object | Privileges | Example |
|---|---|---|
| Database | CONNECT and CREATE and TEMPORARY | `GRANT CONNECT ON DATABASE goldbank TO report_ro` |
| Schema | USAGE and CREATE | `GRANT USAGE ON SCHEMA ledger TO branch_app` |
| Table or view | SELECT and INSERT and UPDATE and DELETE and TRUNCATE and REFERENCES | `GRANT SELECT ON ledger.loans TO branch_app` |
| Column | SELECT and INSERT and UPDATE | `GRANT UPDATE (phone) ON ledger.customers TO kyc_officer` |
| Sequence | USAGE and SELECT and UPDATE | `GRANT USAGE ON SEQUENCE ledger.receipt_no_seq TO branch_app` |
| Function | EXECUTE | `GRANT EXECUTE ON FUNCTION ledger.close_loan(bigint) TO branch_app` |

PUBLIC gets CONNECT and TEMPORARY on every new database and EXECUTE on every new function. Before PostgreSQL 15 it could also CREATE in the public schema. Close these doors first.

```sql
REVOKE ALL ON DATABASE goldbank FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION ledger.close_loan(bigint) FROM PUBLIC;
ALTER DEFAULT PRIVILEGES FOR ROLE ledger_owner REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
```

---

## 4. The Privileges That Matter

Each privilege maps to a few statements. The last column is the usual answer for an app login.

| Privilege | Allows | Give It to the App? |
|---|---|---|
| SELECT | Reading rows. UPDATE and DELETE need it for WHERE | Yes |
| INSERT and UPDATE | Adding and changing rows | Yes on what it edits |
| DELETE | Removing rows | Rarely. Ledgers close rows |
| TRUNCATE | Emptying a table at once | No |
| REFERENCES | Pointing a foreign key at the table | No. It lets others block your deletes |
| EXECUTE | Calling a function or procedure | Only the ones it calls |
| USAGE | Entering a schema or drawing sequence numbers | Yes on its own |
| CREATE | Making objects in a database or schema | No. Migrations do that |

- **Identity columns need no sequence grant.** A serial column needs USAGE on its sequence while GENERATED AS IDENTITY does not.
- **MySQL folds privileges together.** TRUNCATE there needs DROP and `GRANT ALL ON goldbank.*` includes DROP.
- **Column grants break star queries.** A role with SELECT on four columns gets an error from `SELECT *` and `RETURNING *`.

> **Golden Rule**
> 
> Grant the smallest set a role needs today. Adding a grant later takes one line. Taking one back after a leak takes a whole night.

---

## 5. WITH GRANT OPTION and Its Risks

A grant can carry the right to pass it on. That creates grants the owner never chose.

```sql
GRANT SELECT ON reporting.campaign_leads TO ops_lead WITH GRANT OPTION;

SET ROLE ops_lead;
GRANT SELECT ON reporting.campaign_leads TO agency, intern;
RESET ROLE;

REVOKE SELECT ON reporting.campaign_leads FROM ops_lead;
REVOKE SELECT ON reporting.campaign_leads FROM ops_lead CASCADE;
REVOKE GRANT OPTION FOR SELECT ON reporting.campaign_leads FROM ops_lead CASCADE;
```

The first REVOKE fails because two grants hang from it.

```plaintext
ERROR:  dependent privileges exist
HINT:  Use CASCADE to revoke them too.
```

![ledger_owner grants SELECT with grant option to ops_lead. ops_lead passes it to an agency login and an intern login. REVOKE from ops_lead with CASCADE drops all three grants](../images/dcl/grant-chain.png)

*Each grant records who gave it so a revoke can follow the chain.*

- **The owner loses track.** The agency grant names ops_lead as grantor and is in no owner script.
- **Revoke fails or spreads.** CASCADE quietly removes every grant further down. REVOKE GRANT OPTION FOR keeps the lead's own access.

---

## 6. Default Privileges for Later Tables

`GRANT SELECT ON ALL TABLES IN SCHEMA` loops once over the tables that exist now. A table added next month gets nothing.

![A one time GRANT covers only views that exist today. Next month migrator adds auction_list and report_ro gets permission denied. ALTER DEFAULT PRIVILEGES set for ledger_owner makes every later view readable at once](../images/dcl/defaults.png)

*Default privileges are a promise about the future and never touch the past.*

```sql
ALTER DEFAULT PRIVILEGES FOR ROLE ledger_owner IN SCHEMA reporting
  GRANT SELECT ON TABLES TO report_ro;

ALTER DEFAULT PRIVILEGES FOR ROLE ledger_owner IN SCHEMA ledger
  GRANT USAGE ON SEQUENCES TO branch_app;
```

- **FOR ROLE names the creator.** If migrator creates a table as itself the rule never fires. Start every migration with `SET ROLE ledger_owner`.
- **ON TABLES covers views too.** psql lists defaults with `\ddp`.
- **Mind sensitive tables.** A default giving branch_app every new ledger table also hands it the next table of bank accounts. Keep secrets in a schema with no defaults.

---

## 7. Least Privilege in a Real Setup

Least privilege means each role gets only what its job needs. Here is the setup for the gold loan system in the story.

| Role | Job | Gets | Never Gets |
|---|---|---|---|
| ledger_owner | Owns schemas and tables | Everything on its objects | A password |
| migrator | Runs migrations from the pipeline | Membership in ledger_owner | Daily use by a human |
| branch_app | The API behind branch screens | Read and write on loan tables | DELETE or TRUNCATE or DDL or aadhaar_no |
| report_ro | Analysts and dashboards | SELECT on reporting views | The ledger schema |
| kyc_officer | The identity check desk | SELECT on customers and UPDATE of phone | Loans and payments |

```sql
REVOKE ALL ON DATABASE goldbank FROM PUBLIC;
GRANT CONNECT ON DATABASE goldbank TO branch_app, report_ro, kyc_officer, ledger_owner;

CREATE SCHEMA ledger AUTHORIZATION ledger_owner;
CREATE SCHEMA reporting AUTHORIZATION ledger_owner;

GRANT USAGE ON SCHEMA ledger TO branch_app, kyc_officer;
GRANT SELECT, INSERT, UPDATE ON ledger.loans, ledger.payments TO branch_app;
GRANT SELECT (id, name, phone, branch_id), INSERT ON ledger.customers TO branch_app;
GRANT USAGE ON SEQUENCE ledger.receipt_no_seq TO branch_app;
GRANT EXECUTE ON FUNCTION ledger.close_loan(bigint) TO branch_app;

GRANT SELECT, UPDATE (phone) ON ledger.customers TO kyc_officer;

GRANT USAGE ON SCHEMA reporting TO report_ro;
GRANT SELECT ON ALL TABLES IN SCHEMA reporting TO report_ro;

ALTER ROLE app_v1 CONNECTION LIMIT 60;
ALTER ROLE analyst1 SET statement_timeout = '2min';
```

- A SQL injection through branch_app can still edit rows but cannot empty or drop a table.
- Only the pipeline holds the migrator password.
- Limits and timeouts go on login roles because groups do not pass settings on.

---

## 8. Hiding Sensitive Columns

The Database Architecture lesson hid a cost column behind a view. Column grants are the other tool.

- **Column Grants**: SELECT on a list of columns. The app writes aadhaar_no through INSERT yet can never read it back.
- **Views**: A view can drop one column and mask another and filter rows. Readers need SELECT on the view and nothing on the base table.

```sql
CREATE VIEW reporting.customers_masked AS
SELECT id, name, branch_id,
       'XXXXXX' || right(phone, 4) AS phone_masked
FROM ledger.customers;

CREATE VIEW reporting.campaign_leads
WITH (security_barrier) AS
SELECT id, name, phone, branch_id
FROM ledger.customers
WHERE marketing_consent;
```

- A view normally runs with its owner's rights. So report_ro reads it with no grant on ledger.customers.
- Since PostgreSQL 15 `security_invoker = true` checks the caller instead.
- security_barrier stops a crafted function in the caller's WHERE clause from peeking at filtered rows.
- Hiding is not encrypting. Backups still hold full Aadhaar numbers so keep them in an encrypted vault.

---

## 9. Row Level Security in Brief

Grants decide which tables and columns a role may touch. Row level security decides which rows.

```sql
ALTER TABLE ledger.loans ENABLE ROW LEVEL SECURITY;

CREATE POLICY branch_only ON ledger.loans
  FOR ALL TO branch_app
  USING (branch_id = current_setting('app.branch_id')::int)
  WITH CHECK (branch_id = current_setting('app.branch_id')::int);

SELECT set_config('app.branch_id', '12', true);
```

- USING filters what the role sees. WITH CHECK refuses new rows that break the rule.
- A role with no matching policy sees zero rows and gets no error.
- Superusers and BYPASSRLS roles always skip policies. The owner does too unless the table has FORCE ROW LEVEL SECURITY.
- The last argument of set_config keeps the value for one transaction so a pooled connection cannot leak branch 12 into the next request. MySQL has no row level security.

---

## 10. Auditing Who Has What

Grants pile up over years. The system catalog knows who holds what so ask it on a schedule.

```sql
SELECT grantee, table_schema, table_name, privilege_type, is_grantable
FROM information_schema.role_table_grants
WHERE table_schema IN ('ledger', 'reporting')
ORDER BY grantee, table_name, privilege_type;

SELECT rolname
FROM pg_roles
WHERE rolcanlogin
  AND has_column_privilege(rolname, 'ledger.customers', 'aadhaar_no', 'SELECT');

SELECT rolname FROM pg_roles WHERE rolsuper OR rolbypassrls;
```

- Run them as an admin. information_schema lists only grants that involve roles you belong to.
- has_column_privilege also counts ownership. Alert when its list changes.
- psql shows the same with `\dp` and `\du`. MySQL uses `SHOW GRANTS FOR 'app'@'10.0.%'`.

---

## 11. Rotating Credentials

Passwords leak through laptops and chats and old config files. Make rotation routine so a leak is a small job.

1. Create app_v2 in branch_app with a fresh password from the secret store.
2. Deploy with the new login. Both work during the rollout because both share one group.
3. Watch pg_stat_activity until no session uses app_v1. Then run `ALTER ROLE app_v1 NOLOGIN` and drop it later.

- A new password does not end open sessions. After a leak call `pg_terminate_backend` on them too.
- `VALID UNTIL` expires a password on a date. Give vendor logins the contract end date.

---

## 12. A Real Story: One Login for Everyone

Malappuram in north Kerala has a gold loan counter in almost every town. Families pledge jewellery and repay when money arrives from the Gulf.

A gold loan company there runs 38 branches with 1,62,400 customers on PostgreSQL. Managing director Shafeeq Kunnath grew it from one counter in 2009. The branch app and six analysts and the dashboard all connected as one superuser login named goldapp.

In June 2026 marketing hired a call agency for a festival offer and someone sent it the goldapp password. The agency exported every customer with phone and full Aadhaar number. Three weeks later strangers called borrowers quoting loan numbers and asked for a renewal fee over UPI. Branches logged 63 complaints in a week.

![The shared superuser login goldapp reached a call agency that exported 1,62,400 customers with Aadhaar and phone. Fraud calls followed](../images/dcl/story.png)

*One shared password opened every column.*

Shafeeq asked developer Ameena Thottathil to make sure one leaked password could never expose everything.

> 💡 **Step by Step**
> 
> - She changed the goldapp password that night and ended its open sessions.
> - pg_stat_activity showed 11 tools and laptops connected as goldapp.
> - She created the four group roles and gave every person and service its own login.
> - The branch app got column grants on customers that leave out aadhaar_no.
> - Analysts moved to reporting views with masked phones.
> - The agency got a login valid until the campaign ended that reads only campaign_leads.
> - goldapp lost SUPERUSER and was dropped. A weekly job lists every login that sees aadhaar_no.

That list shows two logins. The agency called 41,250 customers who had agreed to offers. When an analyst laptop was stolen in October one login was disabled in two minutes.

---

## 13. Simulate PostgreSQL Privileges in JavaScript

SQLite has no users and no GRANT because one program opens its file. So this demo models the PostgreSQL rules in plain JavaScript and replays the gold loan setup.

The code needs Node.js 18 or newer. No packages are needed.

```js
const roles = new Map();
const objects = new Map();
const defaults = [];
let grants = [];

const role = (name, opts = {}) => roles.set(name, { login: false, superuser: false, inRole: [], ...opts });
const member = (group, ...logins) => logins.forEach((l) => roles.get(l).inRole.push(group));
const chain = (name) => {
  const out = new Set(["PUBLIC"]);
  const walk = (r) => {
    if (out.has(r)) return;
    out.add(r);
    roles.get(r).inRole.forEach(walk);
  };
  walk(name);
  return out;
};
const schemaOf = (name) => name.split(".")[0];
const short = (name) => name.split(".").pop();

const define = (kind, name, owner) => {
  objects.set(name, { kind, owner });
  if (kind === "function") grants.push({ object: name, privilege: "EXECUTE", column: null, grantee: "PUBLIC", grantor: owner, grantable: false });
  for (const d of defaults) {
    if (d.owner !== owner || d.schema !== schemaOf(name) || !d.kinds.includes(kind)) continue;
    d.privileges.forEach((privilege) => grants.push({ object: name, privilege, column: null, grantee: d.grantee, grantor: owner, grantable: false }));
  }
};

const owns = (who, object) => roles.get(who).superuser || chain(who).has(objects.get(object).owner);
const has = (who, privilege, object, column = null) =>
  owns(who, object) ||
  grants.some((g) => g.object === object && g.privilege === privilege && chain(who).has(g.grantee) && (g.column === null || g.column === column));

const grant = (grantor, privileges, object, grantee, { columns = [null], grantable = false } = {}) => {
  for (const privilege of privileges) {
    for (const column of columns) {
      const mine = owns(grantor, object);
      if (!mine && !grants.some((g) => g.object === object && g.privilege === privilege && g.grantee === grantor && g.grantable)) return `WARNING: no privileges were granted for "${short(object)}"`;
      grants.push({ object, privilege, column, grantee, grantor: mine ? objects.get(object).owner : grantor, grantable });
    }
  }
  return "GRANT";
};

const revoke = (privilege, object, grantee, cascade = false) => {
  const hit = grants.filter((g) => g.object === object && g.privilege === privilege && g.grantee === grantee);
  const doomed = new Set();
  const walk = (g) => {
    doomed.add(g);
    if (!g.grantable) return;
    grants.filter((d) => d.object === object && d.privilege === privilege && d.grantor === g.grantee && !doomed.has(d)).forEach(walk);
  };
  hit.forEach(walk);
  if (!cascade && doomed.size > hit.length) return "ERROR: dependent privileges exist";
  grants = grants.filter((g) => !doomed.has(g));
  return `REVOKE removed ${doomed.size} grant${doomed.size === 1 ? "" : "s"}`;
};

const run = (who, needs) => {
  for (const [privilege, object, column] of needs) {
    const { kind } = objects.get(object);
    if (privilege === "OWNER" && !owns(who, object)) return `must be owner of ${kind} ${short(object)}`;
    if (privilege !== "OWNER" && !has(who, privilege, object, column)) return `permission denied for ${kind} ${short(object)}`;
  }
  return "ok";
};
const inSchema = (object, ...needs) => [["USAGE", schemaOf(object)], ...needs];
const readCols = (object, cols) => inSchema(object, ...cols.map((c) => ["SELECT", object, c]));
const loginsThatRead = (object, column) => [...roles].filter(([n, r]) => r.login && has(n, "SELECT", object, column)).map(([n]) => n).join(" and ");

role("goldapp", { login: true, superuser: true });
role("ledger_owner");
["ledger", "reporting"].forEach((s) => define("schema", s, "ledger_owner"));
["ledger.customers", "ledger.loans", "ledger.payments"].forEach((t) => define("table", t, "ledger_owner"));
define("sequence", "ledger.receipt_no_seq", "ledger_owner");
define("function", "ledger.close_loan", "ledger_owner");
define("view", "reporting.customers_masked", "ledger_owner");
define("view", "reporting.campaign_leads", "ledger_owner");

console.log("Before the fix");
console.log(`  logins that can read aadhaar_no: ${loginsThatRead("ledger.customers", "aadhaar_no")}`);
console.log(`  goldapp DROP TABLE ledger.loans: ${run("goldapp", inSchema("ledger.loans", ["OWNER", "ledger.loans"]))}`);
console.log("");

["branch_app", "report_ro", "kyc_officer", "ops_lead"].forEach((r) => role(r));
["app_v1", "migrator", "analyst1", "kyc1", "agency", "intern"].forEach((r) => role(r, { login: true }));
member("branch_app", "app_v1");
member("ledger_owner", "migrator");
member("report_ro", "analyst1");
member("kyc_officer", "kyc1");

grant("ledger_owner", ["USAGE"], "ledger", "branch_app");
grant("ledger_owner", ["USAGE"], "ledger", "kyc_officer");
grant("ledger_owner", ["USAGE"], "reporting", "report_ro");
["ledger.loans", "ledger.payments"].forEach((t) => grant("ledger_owner", ["SELECT", "INSERT", "UPDATE"], t, "branch_app"));
grant("ledger_owner", ["SELECT"], "ledger.customers", "branch_app", { columns: ["id", "name", "phone", "branch_id"] });
grant("ledger_owner", ["INSERT"], "ledger.customers", "branch_app");
grant("ledger_owner", ["USAGE"], "ledger.receipt_no_seq", "branch_app");
grant("ledger_owner", ["SELECT"], "ledger.customers", "kyc_officer");
grant("ledger_owner", ["UPDATE"], "ledger.customers", "kyc_officer", { columns: ["phone"] });
grant("ledger_owner", ["SELECT"], "reporting.customers_masked", "report_ro");

const closeLoan = inSchema("ledger.close_loan", ["EXECUTE", "ledger.close_loan"]);
console.log("The PUBLIC default on functions");
console.log(`  kyc1 SELECT ledger.close_loan(41): ${run("kyc1", closeLoan)}`);
console.log(`  REVOKE EXECUTE FROM PUBLIC: ${revoke("EXECUTE", "ledger.close_loan", "PUBLIC")}`);
grant("ledger_owner", ["EXECUTE"], "ledger.close_loan", "branch_app");
console.log(`  kyc1 SELECT ledger.close_loan(41): ${run("kyc1", closeLoan)}`);
console.log("");

const checks = [
  ["SELECT name, phone FROM customers", readCols("ledger.customers", ["name", "phone"])],
  ["SELECT aadhaar_no FROM customers", readCols("ledger.customers", ["aadhaar_no"])],
  ["INSERT INTO loans", inSchema("ledger.loans", ["INSERT", "ledger.loans"])],
  ["DELETE FROM loans", inSchema("ledger.loans", ["DELETE", "ledger.loans"])],
  ["TRUNCATE payments", inSchema("ledger.payments", ["TRUNCATE", "ledger.payments"])],
  ["nextval on receipt_no_seq", inSchema("ledger.receipt_no_seq", ["USAGE", "ledger.receipt_no_seq"])],
  ["SELECT ledger.close_loan(41)", closeLoan],
  ["SELECT * FROM customers_masked", inSchema("reporting.customers_masked", ["SELECT", "reporting.customers_masked"])],
  ["ALTER TABLE loans ADD COLUMN", inSchema("ledger.loans", ["OWNER", "ledger.loans"])],
  ["DROP TABLE loans", inSchema("ledger.loans", ["OWNER", "ledger.loans"])],
];
const who = ["goldapp", "app_v1", "migrator", "analyst1", "kyc1"];
console.log(`${"Who can do what".padEnd(38)}${who.map((w) => w.padEnd(10)).join("")}`.trimEnd());
for (const [label, needs] of checks) console.log(`  ${label.padEnd(36)}${who.map((w) => (run(w, needs) === "ok" ? "yes" : "no").padEnd(10)).join("")}`.trimEnd());
console.log("");

console.log("Errors the database would print");
[["app_v1", 3], ["app_v1", 9], ["app_v1", 1], ["analyst1", 0], ["kyc1", 6]].forEach(([w, i]) => console.log(`  ${w.padEnd(10)}${checks[i][0].padEnd(36)}${run(w, checks[i][1])}`));
console.log("");

console.log("WITH GRANT OPTION");
grant("ledger_owner", ["USAGE"], "reporting", "ops_lead", { grantable: true });
grant("ledger_owner", ["SELECT"], "reporting.campaign_leads", "ops_lead", { grantable: true });
["agency", "intern"].forEach((w) => {
  grant("ops_lead", ["USAGE"], "reporting", w);
  grant("ops_lead", ["SELECT"], "reporting.campaign_leads", w);
});
const leads = inSchema("reporting.campaign_leads", ["SELECT", "reporting.campaign_leads"]);
console.log(`  ops_lead passed SELECT on campaign_leads to agency and intern`);
console.log(`  agency reads campaign_leads: ${run("agency", leads)}`);
console.log(`  REVOKE SELECT FROM ops_lead: ${revoke("SELECT", "reporting.campaign_leads", "ops_lead")}`);
console.log(`  REVOKE SELECT FROM ops_lead CASCADE: ${revoke("SELECT", "reporting.campaign_leads", "ops_lead", true)}`);
console.log(`  agency reads campaign_leads: ${run("agency", leads)}`);
console.log(`  intern reads campaign_leads: ${run("intern", leads)}`);
console.log(`  REVOKE USAGE ON SCHEMA reporting FROM ops_lead CASCADE: ${revoke("USAGE", "reporting", "ops_lead", true)}`);
console.log("");

console.log("Default privileges");
const view = (name) => inSchema(name, ["SELECT", name]);
define("view", "reporting.auction_list", "ledger_owner");
console.log(`  new view auction_list, analyst1 reads it: ${run("analyst1", view("reporting.auction_list"))}`);
defaults.push({ owner: "ledger_owner", schema: "reporting", kinds: ["table", "view"], privileges: ["SELECT"], grantee: "report_ro" });
define("view", "reporting.renewals_due", "ledger_owner");
console.log(`  after ALTER DEFAULT PRIVILEGES, new view renewals_due: ${run("analyst1", view("reporting.renewals_due"))}`);
console.log(`  the older view auction_list: ${run("analyst1", view("reporting.auction_list"))}`);
console.log("");

console.log("Row level security on ledger.loans");
const loans = [12, 17, 12, 23, 12, 17, 23, 17];
const visible = (w, branch) => (owns(w, "ledger.loans") ? loans : loans.filter((b) => b === branch)).length;
console.log(`  app_v1 with app.branch_id 12 sees ${visible("app_v1", 12)} of ${loans.length} loans`);
console.log(`  app_v1 with app.branch_id 23 sees ${visible("app_v1", 23)} of ${loans.length} loans`);
console.log(`  migrator sees ${visible("migrator", 12)} of ${loans.length} because owners skip policies`);
console.log("");

console.log("Rotating the app login");
role("app_v2", { login: true });
member("branch_app", "app_v2");
roles.delete("app_v1");
console.log(`  app_v2 joined branch_app and app_v1 was dropped`);
console.log(`  app_v2 INSERT INTO loans: ${run("app_v2", checks[2][1])}`);
console.log(`  grants that name a login directly: ${grants.filter((g) => roles.get(g.grantee)?.login).length}`);
console.log("");

roles.delete("goldapp");
console.log("After the fix");
console.log(`  logins that can read aadhaar_no: ${loginsThatRead("ledger.customers", "aadhaar_no")}`);
console.log(`  logins that can read phone: ${loginsThatRead("ledger.customers", "phone")}`);
console.log(`  superuser logins: ${[...roles.values()].filter((r) => r.superuser).length}`);
```

Save the file as dcl.mjs and run `node dcl.mjs` in a terminal.

```plaintext
Before the fix
  logins that can read aadhaar_no: goldapp
  goldapp DROP TABLE ledger.loans: ok

The PUBLIC default on functions
  kyc1 SELECT ledger.close_loan(41): ok
  REVOKE EXECUTE FROM PUBLIC: REVOKE removed 1 grant
  kyc1 SELECT ledger.close_loan(41): permission denied for function close_loan

Who can do what                       goldapp   app_v1    migrator  analyst1  kyc1
  SELECT name, phone FROM customers   yes       yes       yes       no        yes
  SELECT aadhaar_no FROM customers    yes       no        yes       no        yes
  INSERT INTO loans                   yes       yes       yes       no        no
  DELETE FROM loans                   yes       no        yes       no        no
  TRUNCATE payments                   yes       no        yes       no        no
  nextval on receipt_no_seq           yes       yes       yes       no        no
  SELECT ledger.close_loan(41)        yes       yes       yes       no        no
  SELECT * FROM customers_masked      yes       no        yes       yes       no
  ALTER TABLE loans ADD COLUMN        yes       no        yes       no        no
  DROP TABLE loans                    yes       no        yes       no        no

Errors the database would print
  app_v1    DELETE FROM loans                   permission denied for table loans
  app_v1    DROP TABLE loans                    must be owner of table loans
  app_v1    SELECT aadhaar_no FROM customers    permission denied for table customers
  analyst1  SELECT name, phone FROM customers   permission denied for schema ledger
  kyc1      SELECT ledger.close_loan(41)        permission denied for function close_loan

WITH GRANT OPTION
  ops_lead passed SELECT on campaign_leads to agency and intern
  agency reads campaign_leads: ok
  REVOKE SELECT FROM ops_lead: ERROR: dependent privileges exist
  REVOKE SELECT FROM ops_lead CASCADE: REVOKE removed 3 grants
  agency reads campaign_leads: permission denied for view campaign_leads
  intern reads campaign_leads: permission denied for view campaign_leads
  REVOKE USAGE ON SCHEMA reporting FROM ops_lead CASCADE: REVOKE removed 3 grants

Default privileges
  new view auction_list, analyst1 reads it: permission denied for view auction_list
  after ALTER DEFAULT PRIVILEGES, new view renewals_due: ok
  the older view auction_list: permission denied for view auction_list

Row level security on ledger.loans
  app_v1 with app.branch_id 12 sees 3 of 8 loans
  app_v1 with app.branch_id 23 sees 2 of 8 loans
  migrator sees 8 of 8 because owners skip policies

Rotating the app login
  app_v2 joined branch_app and app_v1 was dropped
  app_v2 INSERT INTO loans: ok
  grants that name a login directly: 0

After the fix
  logins that can read aadhaar_no: migrator and kyc1
  logins that can read phone: migrator and kyc1 and app_v2
  superuser logins: 0
```

Here is what each part of the code does.

1. **role and chain.** Each role lists the groups it joined. chain walks them and adds PUBLIC.
2. **define.** Records the owner and applies PUBLIC EXECUTE and default privileges.
3. **has.** Says yes for a superuser or an owner or a matching grant.
4. **grant and revoke.** Store who gave each grant. revoke follows the chain and refuses without CASCADE.
5. **run.** Checks schema USAGE and then each privilege and returns the PostgreSQL message.

The goldapp column says yes everywhere and that is the whole problem. app_v1 writes loans but cannot drop them or read Aadhaar numbers. The default privilege reaches renewals_due and never auction_list.

Try these changes yourself.

1. Give report_ro USAGE on ledger and SELECT on customers and see which cells turn yes.
2. Store the default privilege for migrator and watch renewals_due stay locked.
3. Make owners obey the branch policy like FORCE does.

---

## 14. Common Mistakes

These show up in security reviews.

- Letting the app log in as a superuser or as the table owner.
- Granting to individual logins instead of group roles.
- Forgetting that GRANT ON ALL TABLES skips tables created later.
- Leaving EXECUTE and CONNECT with PUBLIC.
- Handing WITH GRANT OPTION to people.
- Changing a leaked password and leaving its sessions running.

---

## 15. Interview Questions

These come up in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| User or role in PostgreSQL? | Both are roles. A user is a role with LOGIN. |
| Can you GRANT DROP on a table? | Not in PostgreSQL. Only the owner or schema owner may drop it. MySQL has a DROP privilege. |
| What does WITH GRANT OPTION do? | It lets the grantee pass the privilege on. REVOKE with CASCADE removes the chain. |
| Why is a new table unreadable after GRANT ON ALL TABLES? | That grant covers existing tables. ALTER DEFAULT PRIVILEGES covers future ones. |
| How do you hide one column? | Grant SELECT on the other columns or expose a view without it. |
| How do you limit rows per tenant? | Row level security with a policy on the tenant column. |
| How do you rotate a password with no downtime? | Two logins in one group role. Switch the app and drop the old login. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- Grant to NOLOGIN group roles and give every person and service a login.
- A query needs CONNECT and schema USAGE and then table or column privileges.
- Only owners ALTER or DROP and superusers skip every check.
- Revoke PUBLIC defaults and avoid grant options.
- Default privileges cover objects created later by the named owner.
- Column grants and views hide columns and row level security filters rows.
- Audit the catalog on a schedule and rotate logins through group roles.

The next lesson **TCL** groups several statements into one unit with BEGIN and COMMIT and ROLLBACK.
