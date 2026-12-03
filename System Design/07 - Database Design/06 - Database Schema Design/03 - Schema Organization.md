# Schema Organization

*Database Design › Database Schema Design*

Source: https://algorithmxlr8.io/database-design/schema-organization

A new app starts with ten tables and nobody asks where they should live. Three years later the database holds two hundred tables in one long list. Live tables sit next to raw imports and report tables and copies named orders_old2. Nobody knows which team owns what. Schema organization gives every table a home before that happens.

![One PostgreSQL database with six schemas. Three hold live data and three hold raw files and dashboard views and old rows](../images/schema-organization/overview.png)

*Each business area and each kind of data gets its own schema.*

This lesson covers schemas in PostgreSQL and MySQL and grouping tables by business area. It explains the risk inside search_path and where staging and archive tables belong. It compares shared and per service databases and three multi tenant layouts. A story from a dairy software startup in Chittoor and a SQLite demo tie it together.

---

## 1. Understanding the Words

These terms come up once a database grows past a few dozen tables.

| Term | Meaning |
|---|---|
| Schema | A named namespace inside a database that holds tables and views and functions |
| Qualified name | A name with its schema in front such as collection.farmers |
| search_path | The ordered list of schemas searched for a name with no prefix |
| Staging area | Tables where raw imported rows wait before checks |
| Reference data | Small shared lists such as rate bands or states |
| Tenant | One customer whose rows must stay apart from all others |
| Noisy neighbour | A tenant whose heavy load slows others on the same tables or server |
| Data dictionary | Every table and column with its type and meaning |

> 💡 **Think of It Like This**
> 
> Think about a district collectorate. Revenue and land records and civil supplies each have their own almirahs and one clerk in charge. Files carry the section name so revenue file 42 never mixes with land file 42.
> 
> Letters are checked first at the inward section. A corridor board shows summaries and closed files go to the basement. Every section keeps the same list of village codes. Ask a peon for file 42 with no section and he brings the first match from the almirahs he checks in order.
> 
> **The building is the database and each section is a schema with an owner. Section plus number is a qualified name. Staging is the inward section and reporting is the corridor board. The basement is the archive and the village list is reference data. The peon's order is search_path and the index register at reception is the data dictionary.**

---

## 2. What a Schema Is in PostgreSQL and MySQL

In design a schema means the whole table layout. In PostgreSQL it also means a folder of objects within one database.

![PostgreSQL goes from cluster to database to schema to table. MySQL goes from server to database to table and calls the database a schema](../images/schema-organization/hierarchy.png)

*PostgreSQL has one more level than MySQL.*

Two PostgreSQL schemas can each hold a table with the same name. One query can join across schemas and a foreign key can point between them. Reaching another database needs an extension such as postgres_fdw.

```sql
CREATE SCHEMA ref;
CREATE SCHEMA collection;

CREATE TABLE ref.rate_chart (
  band            text    PRIMARY KEY,
  min_fat_x10     integer NOT NULL,
  max_fat_x10     integer NOT NULL,
  paise_per_litre integer NOT NULL
);

CREATE TABLE collection.collections (
  id           bigint  GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  centre_id    integer NOT NULL,
  farmer_no    integer NOT NULL,
  collected_on date    NOT NULL,
  litres_x10   integer NOT NULL,
  fat_x10      integer NOT NULL
);

SELECT c.farmer_no, sum(c.litres_x10 * r.paise_per_litre / 10) AS paise
FROM collection.collections c
JOIN ref.rate_chart r ON c.fat_x10 BETWEEN r.min_fat_x10 AND r.max_fat_x10
GROUP BY c.farmer_no;
```

Other engines draw the lines elsewhere.

| Engine | Levels | Across the Boundary |
|---|---|---|
| PostgreSQL | Database then schema then table | Joins and keys cross schemas only |
| MySQL | `CREATE SCHEMA` equals `CREATE DATABASE` | Joins and keys cross databases on one server |
| SQL Server | Database then schema with dbo as the default | Joins cross databases but keys cannot |
| SQLite | ATTACH names extra database files | Joins cross files but keys cannot |

---

## 3. Grouping Tables by Business Area

The first choice is one flat public schema or one schema per business area.

- **One Flat Schema**: Simple at first and no prefixes needed. At two hundred tables sales and billing and auth blur together. Nobody owns anything and one schema grant covers it all.
- **One Schema per Area**: Sales and inventory and billing and auth each get a schema with an owner role and one team. Grants and reviews and backups work one area at a time.

Moving a table changes only the catalog and its indexes and constraints move with it. Code that still says `public.farmers` breaks at once so move one area per release.

```sql
ALTER TABLE public.farmers SET SCHEMA collection;
ALTER TABLE public.collections SET SCHEMA collection;
ALTER SCHEMA collection OWNER TO collection_owner;
```

Keep keys between schemas few and pointing one way. Live schemas point to ref and ref points to nothing. The DCL lesson covered grants per schema.

---

## 4. search_path and Its Security Risk

A name with no schema is looked up through search_path and the first schema with a match wins.

```sql
SHOW search_path;

   search_path
-----------------
 "$user", public
```

![A query names collections only. After pg_temp the lookup reaches staging first and uses its raw rows while the real table in collection is never reached](../images/schema-organization/search-path.png)

*The first schema on the path that has the name wins.*

Before PostgreSQL 15 any user could create objects in public which sits on the default path. Any login could plant a function matching a name an admin used without a schema and it then ran with admin rights. This was `CVE-2018-1058`. Temporary tables carry a smaller version of the risk because pg_temp is searched first for tables.

```sql
REVOKE CREATE ON SCHEMA public FROM PUBLIC;

ALTER ROLE dairy_app  SET search_path = collection, ref;
ALTER ROLE import_job SET search_path = staging;

BEGIN;
SET LOCAL search_path = staging;
COMMIT;
```

- **Qualify names in app code.** A query on collection.collections cannot be fooled by the path.
- **Use `SET LOCAL` in jobs.** A plain SET stays on a pooled connection for the next borrower.
- **Pin routines.** The stored procedures lesson showed SECURITY DEFINER with a fixed path.

> **Golden Rule**
> 
> Write schema qualified names in code and give each role a short fixed search_path. Only migration roles should CREATE in a schema on that path.

---

## 5. Staging and Reporting and Archive Tables

Three kinds of data look like live tables but follow other rules.

| Schema | What Lives There | Rules |
|---|---|---|
| staging | Raw files as text columns | No checks. Only the import role writes. Emptied after each load |
| reporting | Views for dashboards | Analysts get USAGE here only |
| archive | Closed rows moved out of live tables | Read only with a moved_at column |

```sql
CREATE TABLE staging.collections (
  centre text, farmer text, shift text, litres text, fat text
);

INSERT INTO collection.collections (centre_id, farmer_no, collected_on, litres_x10, fat_x10)
SELECT centre::int, farmer::int, current_date,
       round(litres::numeric * 10), round(fat::numeric * 10)
FROM staging.collections
WHERE litres ~ '^[0-9]+\.[0-9]$' AND fat ~ '^[0-9]\.[0-9]$';

CREATE VIEW reporting.centre_daily_litres AS
SELECT centre_id, collected_on, sum(litres_x10) / 10.0 AS litres
FROM collection.collections
GROUP BY centre_id, collected_on;
```

Raw rows reach live tables only through the filter. Dashboards read views so live tables can change behind them. Soft Delete later in this module covers rows hidden in place.

---

## 6. Reference Tables and Seed Data

The data types lesson compared ENUM and CHECK with lookup tables. Here is where those tables live and how their rows arrive.

- **One ref schema.** Rate bands and villages and units sit together for every area to read.
- **Loaded by migrations.** A seed file in the repo gives every environment the same rows.
- **Stable codes as keys.** Codes like A or KA match across every copy.
- **Read only for apps.** Changes go through a migration or an admin screen with history.
- **Demo data apart.** Fake test farmers live in a script that never runs in production.

```sql
INSERT INTO ref.rate_chart (band, min_fat_x10, max_fat_x10, paise_per_litre)
VALUES ('A', 30, 39, 3600), ('B', 40, 49, 4200), ('C', 50, 69, 5100)
ON CONFLICT (band) DO UPDATE
SET min_fat_x10     = EXCLUDED.min_fat_x10,
    max_fat_x10     = EXCLUDED.max_fat_x10,
    paise_per_litre = EXCLUDED.paise_per_litre;
```

The upsert is safe to run on every deploy.

---

## 7. One Database per Service or a Shared Database

When an app splits into services the same question moves up a level.

- **Shared Database**: Joins are easy and there is one backup. Billing cannot rename a column without breaking reports. One heavy query slows every service.
- **Database per Service**: Each service owns its tables and others use its API or events. Teams deploy alone but lose joins and keys across services.

Sharing tables couples services even when the code looks separate. A good middle step is one server with a schema and owner role per service and no grants for the others. Moving a schema out later is then a copy.

---

## 8. Multi Tenant Layouts

A SaaS app keeps many customers in one system. Three layouts keep their rows apart.

![Shared tables tag each row with tenant_id. A schema for each tenant copies the tables. A database for each tenant costs the most. Each has its own leak risk and migration count](../images/schema-organization/tenancy.png)

*Each layout trades isolation against cost and effort.*

| Point | Shared Tables | Schema per Tenant | Database per Tenant |
|---|---|---|---|
| Isolation | Weakest without row level security | Medium | Strongest |
| Cost | Lowest | Low | Highest |
| Migrations | Once | Once per schema | Once per database |
| Noisy neighbours | Share every index | Share the server | Can move out |
| Restore one tenant | Hard | One schema dump | One database |
| Scale | Thousands | Hundreds | Tens per server |

Shared tables need tenant_id leading every key as the composite keys lesson showed and row level security from the DCL lesson. Two thousand tenant schemas with 80 tables each put 1,60,000 tables in the catalog. And 640 tenant databases with 5 pooled connections each need 3,200 connections while PostgreSQL ships with max_connections at 100.

Many teams mix layouts. Small tenants share tables and the largest few get their own database.

---

## 9. Documenting the Schema

Keep the description inside the database and in the repo.

```sql
COMMENT ON SCHEMA collection IS 'Milk received at village centres. Owned by the collection team.';
COMMENT ON TABLE collection.collections IS 'One row per farmer per shift. Written by the centre app.';
COMMENT ON COLUMN collection.collections.fat_x10 IS 'Fat percent times 10 so 4.2 percent is stored as 42';

SELECT c.table_schema, c.table_name, c.column_name, c.data_type,
       col_description(format('%I.%I', c.table_schema, c.table_name)::regclass,
                       c.ordinal_position) AS meaning
FROM information_schema.columns c
WHERE c.table_schema IN ('ref', 'collection', 'payment')
ORDER BY 1, 2, c.ordinal_position;
```

- **Comments.** psql shows them with `\d+` and MySQL takes a COMMENT clause.
- **A data dictionary.** Generate it in CI from the query above. Hand written wiki pages drift.
- **An ER diagram in the repo.** Generate it as text so a pull request shows it change.

---

## 10. Keeping the Map Readable at Hundreds of Tables

A few habits keep a big schema easy to read.

- One owning team per schema. Past about 80 tables consider a split.
- One top level map of schemas plus a detailed diagram for each schema.
- Prefixes from the naming conventions lesson so related tables sort together.
- CI fails when a table lands in public or has no comment.
- Unread tables in pg_stat_user_tables get renamed then dropped.

```sql
SELECT n.nspname AS schema_name, c.relname AS table_name
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind IN ('r', 'p')
  AND n.nspname NOT IN ('pg_catalog', 'information_schema', 'staging')
  AND n.nspname NOT LIKE 'pg_toast%'
  AND (n.nspname = 'public' OR obj_description(c.oid, 'pg_class') IS NULL);
```

---

## 11. A Real Story: The Bill Built From a Raw File

Chittoor in south Andhra Pradesh is dairy country. Village centres there test every can of milk for fat twice a day.

A startup there runs billing software for 640 village centres at ₹600 a month each. Founder Swarnalatha Gundluru started in 2021 with every table in one flat schema. By the time developer Sudheer Thummala joined in 2024 it held 214 tables. Live tables sat beside raw imports and copies named collections_old2.

In one week of 2026 two things broke. An import job ran `SET search_path = staging, public` on a pooled connection. The ten day payment run borrowed it and read collections from a half loaded raw file. About 2,900 farmers at 41 centres were paid for morning milk only. Days later a top suppliers card shipped with no centre filter and one centre poached a rival's best suppliers at ₹2 more per litre.

Swarnalatha asked Sudheer to fix the layout.

> 💡 **Step by Step**
> 
> - He split the flat schema into six with one owner role and one team each.
> - App queries now name their schema. Roles got fixed paths and the import job uses `SET LOCAL`.
> - The rate chart and village list moved to ref with a seed file in the repo.
> - Raw files land in staging and reach collection only after the checks.
> - A database for each of 640 centres was too costly. He kept shared tables and turned on row level security on centre_id.
> - CI fails any collection or payment table with no centre_id or no comment.
> - Old rows went to archive and 37 unread backup copies were dropped.

![Analyser files land in staging. Only checked rows reach collection which has row level security. Payment uses the ref rate chart and reporting views serve the secretaries](../images/schema-organization/after.png)

*Raw rows and live rows can no longer be confused.*

The next payment run matched the analyser totals for every centre and each secretary saw only their own farmers.

---

## 12. Try Namespaces and Tenants in SQLite

SQLite has no CREATE SCHEMA. ATTACH gives another database file a name that works like a schema prefix.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");
const all = (sql) => db.prepare(sql).all();
const one = (sql) => db.prepare(sql).get();
const run = (sql) => {
  try {
    db.exec(sql);
    return "saved";
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const rupees = (paise) => `₹${new Intl.NumberFormat("en-IN", { minimumFractionDigits: 2 }).format(paise / 100)}`;
const litres = (x10) => (x10 / 10).toFixed(1);

console.log("1. Three namespaces attached next to main");
db.exec(`
  ATTACH DATABASE ':memory:' AS staging;
  ATTACH DATABASE ':memory:' AS ref;
  ATTACH DATABASE ':memory:' AS collection;

  CREATE TABLE ref.rate_chart (
    band            TEXT    PRIMARY KEY,
    min_fat_x10     INTEGER NOT NULL,
    max_fat_x10     INTEGER NOT NULL,
    paise_per_litre INTEGER NOT NULL
  ) STRICT;
  INSERT INTO ref.rate_chart VALUES ('A', 30, 39, 3600), ('B', 40, 49, 4200), ('C', 50, 69, 5100);

  CREATE TABLE collection.farmers (
    centre_id TEXT    NOT NULL,
    farmer_no INTEGER NOT NULL,
    name      TEXT    NOT NULL,
    PRIMARY KEY (centre_id, farmer_no)
  ) STRICT;

  CREATE TABLE collection.collections (
    centre_id  TEXT    NOT NULL,
    farmer_no  INTEGER NOT NULL,
    shift      TEXT    NOT NULL CHECK (shift IN ('AM', 'PM')),
    litres_x10 INTEGER NOT NULL CHECK (litres_x10 > 0),
    fat_x10    INTEGER NOT NULL CHECK (fat_x10 BETWEEN 30 AND 69),
    FOREIGN KEY (centre_id, farmer_no) REFERENCES farmers (centre_id, farmer_no)
  ) STRICT;

  CREATE TABLE staging.collections (centre TEXT, farmer TEXT, shift TEXT, litres TEXT, fat TEXT);
`);
console.log(`  ${all("PRAGMA database_list").map((r) => r.name).join(" and ")}`);
console.log("");

console.log("2. The analyser file lands in staging and only clean rows move on");
db.exec(`
  INSERT INTO collection.farmers VALUES
    ('C11', 1, 'Munirathnam'), ('C11', 2, 'Chengamma'), ('C11', 3, 'Subramanyam'),
    ('C12', 1, 'Venkatamma'), ('C12', 2, 'Govindappa'),
    ('C13', 1, 'Ramadevi'), ('C13', 2, 'Lakshmipathi');

  INSERT INTO staging.collections VALUES
    ('C11', '1', 'AM', '8.5', '4.2'), ('C11', '2', 'AM', '12.0', '5.6'),
    ('C11', '3', 'AM', '6.0', 'ERR'), ('C11', '1', 'PM', '7.5', '4.4'),
    ('C11', '2', 'PM', '', '5.4'), ('C11', '3', 'PM', '5.5', '3.8');

  INSERT INTO collection.collections (centre_id, farmer_no, shift, litres_x10, fat_x10)
  SELECT centre, CAST(farmer AS INTEGER), shift,
         CAST(round(litres * 10) AS INTEGER), CAST(round(fat * 10) AS INTEGER)
  FROM staging.collections
  WHERE litres GLOB '[0-9]*.[0-9]' AND fat GLOB '[0-9].[0-9]';

  INSERT INTO collection.collections VALUES
    ('C12', 1, 'AM', 210, 61), ('C12', 2, 'AM', 160, 58),
    ('C13', 1, 'AM', 185, 62), ('C13', 2, 'AM', 95, 41);
`);
console.log(`  rows in staging.collections: ${one("SELECT COUNT(*) AS n FROM staging.collections").n}`);
console.log(`  rows moved for centre C11: ${one("SELECT COUNT(*) AS n FROM collection.collections WHERE centre_id = 'C11'").n}`);
const rejected = all(`SELECT farmer, shift, litres, fat FROM staging.collections
  WHERE NOT (litres GLOB '[0-9]*.[0-9]' AND fat GLOB '[0-9].[0-9]')`);
for (const r of rejected) console.log(`  left behind: farmer ${r.farmer} ${r.shift} litres '${r.litres}' fat '${r.fat}'`);
console.log("");

console.log("3. One query joins two namespaces to price the C11 milk");
const pay = all(`
  SELECT f.name, SUM(c.litres_x10) AS l, SUM(c.litres_x10 * r.paise_per_litre / 10) AS paise
  FROM collection.collections c
  JOIN collection.farmers f ON f.centre_id = c.centre_id AND f.farmer_no = c.farmer_no
  JOIN ref.rate_chart r ON c.fat_x10 BETWEEN r.min_fat_x10 AND r.max_fat_x10
  WHERE c.centre_id = 'C11'
  GROUP BY f.name
  ORDER BY paise DESC`);
for (const r of pay) console.log(`  ${r.name.padEnd(12)} ${litres(r.l).padStart(5)} litres  ${rupees(r.paise)}`);
console.log("");

console.log("4. A foreign key cannot cross into another namespace");
console.log(`  REFERENCES ref.rate_chart: ${run("CREATE TABLE collection.bonus_slabs (band TEXT REFERENCES ref.rate_chart (band), bonus_paise INTEGER)")}`);
db.exec("CREATE TABLE collection.bonus_slabs (band TEXT REFERENCES rate_chart (band), bonus_paise INTEGER)");
console.log(`  REFERENCES rate_chart then an insert: ${run("INSERT INTO collection.bonus_slabs VALUES ('C', 200)")}`);
console.log("");

console.log("5. An unqualified name goes to the first namespace that has it");
console.log(`  collections with no prefix: ${one("SELECT COUNT(*) AS n FROM collections").n} rows from staging`);
console.log(`  collection.collections: ${one("SELECT COUNT(*) AS n FROM collection.collections").n} rows`);
db.exec("CREATE TEMP TABLE collections (centre TEXT)");
console.log(`  after a script makes a TEMP table named collections: ${one("SELECT COUNT(*) AS n FROM collections").n} rows`);
console.log("");

console.log("6. The top suppliers card for the C11 secretary");
const card = (from) => all(`
  SELECT c.centre_id, f.name, SUM(c.litres_x10) AS l
  FROM ${from} c
  JOIN collection.farmers f ON f.centre_id = c.centre_id AND f.farmer_no = c.farmer_no
  GROUP BY c.centre_id, c.farmer_no
  ORDER BY l DESC, c.centre_id
  LIMIT 4`);
const show = (rows) => {
  for (const r of rows) console.log(`    ${r.centre_id}  ${r.name.padEnd(12)} ${litres(r.l).padStart(5)} litres${r.centre_id === "C11" ? "" : "  LEAK"}`);
};
console.log("  shared tables and no centre filter:");
show(card("collection.collections"));
db.exec(`
  CREATE TEMP TABLE session (centre_id TEXT NOT NULL);
  INSERT INTO session VALUES ('C11');
  CREATE TEMP VIEW my_collections AS
  SELECT * FROM collection.collections WHERE centre_id = (SELECT centre_id FROM session);
`);
console.log("  the same query through a view that reads the session centre:");
show(card("my_collections"));
console.log("");

console.log("7. One database per centre");
for (const centre of ["C11", "C12", "C13"]) {
  const t = `t_${centre.toLowerCase()}`;
  db.exec(`
    ATTACH DATABASE ':memory:' AS ${t};
    CREATE TABLE ${t}.collections AS SELECT * FROM collection.collections WHERE centre_id = '${centre}';
  `);
}
console.log(`  t_c11.collections with no filter holds centres: ${one("SELECT group_concat(DISTINCT centre_id) AS c FROM t_c11.collections").c}`);
let migrations = 0;
for (const t of ["t_c11", "t_c12", "t_c13"]) {
  db.exec(`ALTER TABLE ${t}.collections ADD COLUMN snf_x10 INTEGER`);
  migrations++;
}
console.log(`  adding snf_x10 ran ${migrations} ALTER statements`);
for (let i = 14; i < 20; i++) {
  const result = run(`ATTACH DATABASE ':memory:' AS t_c${i}`);
  if (result !== "saved") {
    console.log(`  attaching centre C${i}: ${result}`);
    break;
  }
}
console.log("");

console.log("8. A data dictionary built from the catalog");
for (const ns of ["ref", "collection", "staging"]) {
  for (const { name } of all(`SELECT name FROM ${ns}.sqlite_schema WHERE type = 'table' ORDER BY name`)) {
    const cols = all(`SELECT name, type FROM pragma_table_info('${name}', '${ns}')`);
    console.log(`  ${ns}.${name}: ${cols.map((c) => `${c.name} ${c.type || "ANY"}`).join(", ")}`);
    if (ns === "collection" && !cols.some((c) => c.name === "centre_id")) console.log(`    check failed: ${ns}.${name} has no centre_id`);
  }
}
```

Save the file as schema_organization.mjs and run `node schema_organization.mjs` in a terminal.

```plaintext
1. Three namespaces attached next to main
  main and staging and ref and collection

2. The analyser file lands in staging and only clean rows move on
  rows in staging.collections: 6
  rows moved for centre C11: 4
  left behind: farmer 3 AM litres '6.0' fat 'ERR'
  left behind: farmer 2 PM litres '' fat '5.4'

3. One query joins two namespaces to price the C11 milk
  Munirathnam   16.0 litres  ₹672.00
  Chengamma     12.0 litres  ₹612.00
  Subramanyam    5.5 litres  ₹198.00

4. A foreign key cannot cross into another namespace
  REFERENCES ref.rate_chart: refused (near ".": syntax error)
  REFERENCES rate_chart then an insert: refused (no such table: collection.rate_chart)

5. An unqualified name goes to the first namespace that has it
  collections with no prefix: 6 rows from staging
  collection.collections: 8 rows
  after a script makes a TEMP table named collections: 0 rows

6. The top suppliers card for the C11 secretary
  shared tables and no centre filter:
    C12  Venkatamma    21.0 litres  LEAK
    C13  Ramadevi      18.5 litres  LEAK
    C11  Munirathnam   16.0 litres
    C12  Govindappa    16.0 litres  LEAK
  the same query through a view that reads the session centre:
    C11  Munirathnam   16.0 litres
    C11  Chengamma     12.0 litres
    C11  Subramanyam    5.5 litres

7. One database per centre
  t_c11.collections with no filter holds centres: C11
  adding snf_x10 ran 3 ALTER statements
  attaching centre C18: refused (too many attached databases - max 10)

8. A data dictionary built from the catalog
  ref.rate_chart: band TEXT, min_fat_x10 INTEGER, max_fat_x10 INTEGER, paise_per_litre INTEGER
  collection.bonus_slabs: band TEXT, bonus_paise INTEGER
    check failed: collection.bonus_slabs has no centre_id
  collection.collections: centre_id TEXT, farmer_no INTEGER, shift TEXT, litres_x10 INTEGER, fat_x10 INTEGER
  collection.farmers: centre_id TEXT, farmer_no INTEGER, name TEXT
  staging.collections: centre TEXT, farmer TEXT, shift TEXT, litres TEXT, fat TEXT
```

Here is what each part of the code does.

1. **ATTACH.** Adds staging and ref and collection next to main.
2. **The staging load.** Only rows that look like numbers move on. Two bad rows stay behind.
3. **The pay query.** Joins collection and ref to price each farmer's milk.
4. **The key test.** SQLite refuses a foreign key into another file. PostgreSQL allows keys across schemas only.
5. **The short name.** SQLite checks temp then main then attached files like a search_path.
6. **The supplier card.** No filter leaks three rows. A view on the session centre stands in for row level security.
7. **One database per centre.** No filter is needed but one column takes three ALTER statements. SQLite stops at ten attached files.
8. **The dictionary.** Lists every column from the catalog and flags a table with no centre_id.

Notice that the short name found the raw copy. The cheapest tenant layout leaked and the safest one multiplied migrations.

Try these changes yourself.

1. Attach collection before staging and see which table the short name reads.
2. Add milk for a centre C14 farmer and confirm the C11 view still hides it.
3. Create ref.column_notes with a meaning for each column and join it into the dictionary.

---

## 13. Common Mistakes

These show up in databases that grew without a plan.

- Hundreds of tables left in the public schema.
- Unqualified names in app code.
- A plain SET search_path on a pooled connection.
- CREATE rights on a schema that sits on other roles' paths.
- Raw imports and backup copies beside live tables.
- Database per tenant for thousands of small customers.
- Shared tenant tables with no row level security.

---

## 14. Interview Questions

These come up in schema design and backend design rounds.

| Question | Short Answer |
|---|---|
| What is a PostgreSQL schema? | A namespace within a database. Two schemas can hold tables with the same name. |
| How does MySQL treat schemas? | CREATE SCHEMA is a synonym for CREATE DATABASE. |
| What is search_path? | The ordered schemas searched for a name with no prefix. The first match wins. |
| Why is search_path risky? | Anyone who can create on the path can shadow a real object that then runs with the caller's rights. |
| Why give staging tables their own schema? | Raw rows have no checks so apps must never read them by mistake. |
| What goes wrong when services share a database? | They couple through tables and cannot change columns or deploy alone. |
| Compare the three tenant layouts. | Shared tables cost and isolate least. Separate databases do both most. Schemas sit between. |
| How do you document a schema? | COMMENT ON plus a dictionary and ER diagrams generated into the repo. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- A PostgreSQL schema is a namespace in one database. MySQL treats schema and database as one.
- Give each business area its own schema and owner.
- Qualify names and keep search_path short with nothing writable on it.
- Staging and reporting and archive sit apart from live tables.
- Reference data loads through migrations and is read only for apps.
- Shared databases couple services.
- Tenant layouts trade isolation against cost and migration effort.
- Comments and generated docs keep hundreds of tables readable.

The next lesson **Audit Columns** adds columns that record who created and changed each row and when.
