# Foreign Keys

*Database Design › Relational Database Design*

Source: https://algorithmxlr8.io/database-design/foreign-keys

A foreign key is a promise that a value in one table names a real row in another. Module 1 showed the idea and the one to many lesson put the key on the many side. This lesson opens the key itself to show what gets checked and when and what it costs.

![pick_charges.parcel_id points at parcels. Child writes find the parent in its unique index while parent deletes search the child column which needs an index you build](../images/foreign-keys/overview.png)

*Two directions of checking and the index behind each.*

This lesson covers the parent column and NULL and composite and self referencing keys. It explains the child index and what keys cost on busy tables and bulk loads and across services. A story from Chakan shows orphan charges reaching seller invoices.

---

## 1. Understanding the Words

These terms come up whenever two tables are linked.

| Term | Meaning |
|---|---|
| Parent table | The table being pointed at |
| Child table | The table holding the foreign key |
| Orphan row | A child row whose parent is gone |
| Deferrable key | A key whose check can wait until COMMIT |
| Reconciliation job | A scheduled query that compares ids across two systems |

> 💡 **Think of It Like This**
> 
> Think about the transport desk of a big school. Each bus pass names a route and a stop. The desk will not print a pass for stop 14 on a route with 12 stops. A child who walks home has the stop box left blank.
> 
> Before dropping a stop the clerk checks that no pass still names it. With passes filed by class he reads every file but a copy filed by stop needs one folder. A private van owner keeps his own register and sends his list every Saturday for the clerk to match.
> 
> **The stop list is the parent table and each pass is a child row. Refusing stop 14 is the insert check and the blank box is a NULL key. Checking passes before dropping a stop is the delete check and the copy filed by stop is the child index. The Saturday list is a reconciliation job.**

---

## 2. What a Foreign Key Checks and When

A foreign key promises that every non NULL child value matches a parent row.

| Write | Checked | Looks For |
|---|---|---|
| Insert a child | Yes | The parent in its key index |
| Change the key column of a child | Yes | The new parent |
| Delete a child | No | Nothing |
| Insert a parent | No | Nothing |
| Change other parent columns | No | Nothing |
| Change the key of a parent | Yes | Children holding the old value |
| Delete a parent | Yes | Children holding its value |

PostgreSQL runs each check as an internal trigger at the end of the statement and skips it when an UPDATE leaves the key alone. MySQL checks row by row.

```sql
INSERT INTO pick_charges (parcel_id, paise) VALUES (9999, 1400);
ERROR:  insert or update on table "pick_charges" violates foreign key constraint "pick_charges_parcel_fk"
DETAIL:  Key (parcel_id)=(9999) is not present in table "parcels".

DELETE FROM parcels WHERE id = 1042;
ERROR:  update or delete on table "parcels" violates foreign key constraint "pick_charges_parcel_fk" on table "pick_charges"
DETAIL:  Key (id)=(1042) is still referenced from table "pick_charges".
```

The default action NO ACTION gives that error. CASCADE and SET NULL and the rest belong to the Referential Integrity lesson at the end of this module.

---

## 3. What the Parent Column Needs

The referenced column must identify exactly one row. So it must be the PRIMARY KEY or carry a UNIQUE constraint. A child must never match two parents and the check needs a unique index.

```sql
CREATE TABLE stock (
  sku_code TEXT REFERENCES skus (code)
);
ERROR:  there is no unique constraint matching given keys for referenced table "skus"
```

PostgreSQL refuses this at CREATE time. SQLite creates the table and fails on the first insert. MySQL long allowed any indexed parent column and 8.4 refuses a non unique one unless a setting is changed.

Both columns also need the same type.

| Database | Mismatch | Result |
|---|---|---|
| PostgreSQL | TEXT child and BIGINT parent | Refused |
| PostgreSQL | INTEGER child and BIGINT parent | Accepted until parent ids pass 2,147,483,647 |
| MySQL | INT child and BIGINT or INT UNSIGNED parent | Refused because size and sign must match |
| SQLite | TEXT child and INTEGER parent | Accepted but a search for 3 misses '003' |

---

## 4. Nullable Foreign Keys

A NULL in a foreign key column is never checked. It means this row has no parent right now.

A packed parcel has no manifest until a courier takes it so its manifest_id stays NULL.

```sql
CREATE TABLE parcels (
  id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  seller_id   BIGINT NOT NULL REFERENCES sellers (id),
  manifest_id BIGINT REFERENCES manifests (id)
);

CREATE INDEX parcels_manifest_idx ON parcels (manifest_id)
  WHERE manifest_id IS NOT NULL;
```

- **NULL means no link.** If every row needs a parent then mark the column NOT NULL.
- **No fake parents.** An Unknown row with id 0 lets the column be NOT NULL but every count then treats it as real.
- **Partial index.** When most rows hold NULL the index above stays small and still serves the delete check.

---

## 5. Composite Foreign Keys

A composite foreign key spans several columns. The parent needs a PRIMARY KEY or UNIQUE on exactly that set of columns.

Its best use guards tenants. An order line of seller 1 must never name a SKU of seller 2. A key on sku_id alone cannot see that but a key on both columns can.

```sql
ALTER TABLE skus ADD CONSTRAINT skus_seller_sku_key UNIQUE (seller_id, id);

CREATE TABLE order_lines (
  id        BIGINT  GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  seller_id BIGINT  NOT NULL,
  sku_id    BIGINT  NOT NULL,
  qty       INTEGER NOT NULL CHECK (qty > 0),
  CONSTRAINT order_lines_sku_fk
    FOREIGN KEY (seller_id, sku_id) REFERENCES skus (seller_id, id)
);
```

The extra UNIQUE looks redundant but the composite key needs it as a target.

NULL brings a trap. Under the default MATCH SIMPLE one NULL column skips the whole check so seller 77 with a NULL SKU passes.

![1 and 101 is saved and 1 and 201 is refused. 77 and NULL passes under MATCH SIMPLE but the CHECK refuses it](../images/foreign-keys/null-match.png)

*One NULL column switches off the whole check.*

PostgreSQL offers MATCH FULL which wants all columns NULL or none. MySQL and SQLite read MATCH and ignore it. The portable fix is NOT NULL on every column or `CHECK ((seller_id IS NULL) = (sku_id IS NULL))`.

---

## 6. Self Referencing Foreign Keys

A self referencing key points at its own table. Warehouse locations form a tree of zones and racks and bins where each row names its parent and the top row holds NULL.

```sql
CREATE TABLE locations (
  id        BIGINT PRIMARY KEY,
  code      TEXT   NOT NULL UNIQUE,
  parent_id BIGINT REFERENCES locations (id) DEFERRABLE INITIALLY DEFERRED
);

CREATE INDEX locations_parent_idx ON locations (parent_id);
```

- **Load order.** An immediate key refuses a bin before its rack. Sort rows by depth or defer the key as above. MySQL cannot defer keys.
- **Loops.** Rack 5 under rack 6 and rack 6 under rack 5 pass every check because a key only proves the parent exists. Stopping loops needs a trigger.
- **Index parent_id.** Every delete searches the same table for rows naming the deleted one.

---

## 7. Index the Child Column Yourself

The parent side always has an index because the referenced column is unique. The child side gets nothing in PostgreSQL and SQL Server and SQLite. MySQL InnoDB builds one when no usable index exists.

The PostgreSQL manual says the index is not always needed and can be built many ways. A six row status table never loses a row so indexing parcels.status_id gains nothing. An index on parcel_id and scanned_at already serves the key and the tracking screen.

Index the child column when parents get deleted or rekeyed or screens load children by parent. This query lists PostgreSQL keys whose first column leads no index.

```sql
SELECT c.conrelid::regclass  AS child_table,
       a.attname            AS fk_column,
       c.confrelid::regclass AS parent_table
FROM pg_constraint c
JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = c.conkey[1]
WHERE c.contype = 'f'
  AND NOT EXISTS (
    SELECT 1 FROM pg_index i
    WHERE i.indrelid = c.conrelid AND i.indkey[0] = c.conkey[1]
  );
```

To find the key that makes a delete slow run it under EXPLAIN ANALYZE inside a transaction and roll back. Each key prints its time in milliseconds.

```sql
BEGIN;
EXPLAIN ANALYZE DELETE FROM parcels WHERE id = 1042;
ROLLBACK;

Trigger for constraint scans_parcel_fk: time=0.081 calls=1
Trigger for constraint weight_checks_parcel_fk: time=21412.640 calls=1
```

> **Golden Rule**
> 
> Decide the index for every foreign key column when you add the key. Build it unless parents are never deleted and nothing reads children by parent.

---

## 8. Do Foreign Keys Slow Down Writes

An old argument says every child insert must look up its parent so keys slow writes and big companies skip them. Part of that is right.

- **One lookup per child write.** The parent index pages it needs are nearly always in memory.
- **A lock on the parent row.** PostgreSQL takes KEY SHARE which blocks deleting or rekeying that parent until you commit but not other updates.
- **Stricter locks in InnoDB.** MySQL takes a shared lock so updates to that parent wait. Two order transactions that each bump one seller counter can deadlock.

On most workloads the check costs a few percent. Big slowdowns blamed on keys usually come from an unindexed child column or a hot parent row or a bulk load checked row by row. Each has a fix that keeps the key.

- **Keep the Key**: Orders and stock and money written in normal transactions. That is almost every table.
- **Drop It With Care**: Append only event tables at huge write rates and tables split across shards or services. Add a reconciliation job.

Some large MySQL users skip keys partly because gh-ost does not support them.

---

## 9. Bulk Loads

Loading crores of rows checks the parent once per row. There are three safe routes and one trap.

1. **Parents first.** Load in dependency order and every check passes.
2. **Drop and add back.** The PostgreSQL manual suggests this for big loads because adding the key runs one join. Use NOT VALID and then VALIDATE so writes keep flowing.
3. **Defer to COMMIT.** Rows may arrive in any order but one orphan at COMMIT fails the batch.

```sql
ALTER TABLE weight_checks DROP CONSTRAINT weight_checks_parcel_fk;

COPY weight_checks FROM '/data/weight_checks_2025.csv' WITH (FORMAT csv);

ALTER TABLE weight_checks
  ADD CONSTRAINT weight_checks_parcel_fk
  FOREIGN KEY (parcel_id) REFERENCES parcels (id) NOT VALID;

ALTER TABLE weight_checks VALIDATE CONSTRAINT weight_checks_parcel_fk;
```

The trap is in MySQL. `SET foreign_key_checks = 1` does not recheck rows loaded while checks were off and SQLite behaves the same. After any such load run an orphan query or `PRAGMA foreign_key_check`.

---

## 10. Foreign Keys Across Services

A foreign key lives inside one database on one server.

- PostgreSQL cannot point a key at another database or at a postgres_fdw foreign table.
- MySQL can reach another schema on the same server because a schema is what it calls a database.
- Citus allows keys between sharded tables only when both share the shard column.

Once billing has its own database the key turns into a process.

![Charge events flow through an outbox and a queue to billing which keeps charge_id with no key. A nightly job compares both sides](../images/foreign-keys/services.png)

*Events carry changes and a nightly comparison catches what they miss.*

1. **Store the id anyway** with exactly the source type.
2. **Publish events** through an outbox and mark shared rows reversed instead of deleting them.
3. **Reconcile every night** and report ids missing on either side.

> **Golden Rule**
> 
> Every foreign key you cannot declare needs a reconciliation job in its place. Without one a customer finds the orphans first.

---

## 11. A Real Story: Charges for Parcels That Were Gone

Chakan near Pune grew from an onion market town into a belt of car plants and warehouses.

A fulfilment warehouse there packs about 40,000 parcels a day for 260 online sellers. Owner Dhananjay Kalbhor bought its software from an agency that left out every foreign key so 2 lakh daily scans would stay fast. Developer Pranjali Landge now runs the code.

Seven months ago she added a night job to delete cancelled parcels. About 185 of the 600 removed each night already had a ₹14 pick charge and those charges stayed. Invoice totals summed every charge while invoice lines joined parcels and skipped the orphans.

In November a seller's accountant found her October total ₹16,520 above its lines. Pranjali found 38,600 orphan charges worth ₹5,40,400 across all sellers.

![Deleted parcels leave ₹14 charges behind and the total adds them while the lines skip them](../images/foreign-keys/story.png)

*The charges outlived their parcels.*

Dhananjay credited every seller and asked for keys.

> 💡 **Step by Step**
> 
> - She moved the 38,600 orphans to a hold table that fed the credits.
> - She added keys from three child tables to parcels as NOT VALID and validated them overnight.
> - The night job now deletes each cancelled parcel with its charges and scans in one transaction. Both already had parcel_id indexes.
> - Its first run took 3 hours 40 minutes and EXPLAIN ANALYZE blamed the weight_checks key.
> - Each delete read 2.8 crore weight checks to prove a cancelled parcel had none. An index built CONCURRENTLY cut the job to 11 seconds.
> - A replay of the busiest scan hour ran 3 percent slower with keys so they stayed.
> - Billing has its own database so a nightly job now compares charge ids.

![612 deletes took 3 hours 40 minutes when each read 2.8 crore rows and 11 seconds once an index served them](../images/foreign-keys/delete-cost.png)

*The missing index was slow and not the key.*

December invoices matched their lines to the rupee. The keys also refused 41 scans from a handheld that still cached cancelled parcels.

---

## 12. Test Every Rule in SQLite

This demo builds the warehouse tables and tests each rule above.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");
const run = (sql, ...params) => {
  try {
    const { changes } = db.prepare(sql).run(...params);
    return `saved (${changes} row${changes === 1 ? "" : "s"})`;
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const exec = (sql) => {
  try {
    db.exec(sql);
    return "saved";
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const one = (sql, ...params) => db.prepare(sql).get(...params);
const count = (table) => one(`SELECT COUNT(*) AS n FROM ${table}`).n;
const plan = (sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).filter((d) => !d.startsWith("SEARCH parcels")).join(" then ");
const fmt = (n) => new Intl.NumberFormat("en-IN").format(n);

db.exec(`
  CREATE TABLE sellers (
    id   INTEGER PRIMARY KEY,
    name TEXT    NOT NULL
  ) STRICT;
  CREATE TABLE parcels (
    id        INTEGER PRIMARY KEY,
    seller_id INTEGER NOT NULL REFERENCES sellers (id),
    status    TEXT    NOT NULL
  ) STRICT;
  CREATE TABLE pick_charges (
    id        INTEGER PRIMARY KEY AUTOINCREMENT,
    parcel_id INTEGER NOT NULL REFERENCES parcels (id),
    paise     INTEGER NOT NULL
  ) STRICT;
  CREATE TABLE scans (
    id        INTEGER PRIMARY KEY,
    parcel_id INTEGER NOT NULL REFERENCES parcels (id),
    kind      TEXT    NOT NULL
  ) STRICT;
  CREATE INDEX idx_scans_parcel ON scans (parcel_id);
  INSERT INTO sellers VALUES (1, 'Kurti seller'), (2, 'Spice seller');
  INSERT INTO parcels VALUES (1, 1, 'picked'), (2, 1, 'cancelled');
  INSERT INTO pick_charges VALUES (1, 1, 1400), (2, 1, 1400);
  INSERT INTO scans (parcel_id, kind) VALUES (1, 'pick'), (2, 'pick');
`);
console.log("When the foreign key is checked");
console.log(`  charge for parcel 9999: ${run("INSERT INTO pick_charges (parcel_id, paise) VALUES (9999, 1400)")}`);
console.log(`  move charge 2 to parcel 9999: ${run("UPDATE pick_charges SET parcel_id = 9999 WHERE id = 2")}`);
console.log(`  remove charge 2: ${run("DELETE FROM pick_charges WHERE id = 2")}`);
console.log(`  add parcel 3: ${run("INSERT INTO parcels VALUES (3, 2, 'picked')")}`);
console.log(`  parcel 1 status to packed: ${run("UPDATE parcels SET status = 'packed' WHERE id = 1")}`);
console.log(`  parcel 1 id to 501: ${run("UPDATE parcels SET id = 501 WHERE id = 1")}`);
console.log(`  remove parcel 1 that has a charge: ${run("DELETE FROM parcels WHERE id = 1")}`);
console.log(`  remove scans of parcel 2 and then parcel 2: ${run("DELETE FROM scans WHERE parcel_id = 2")} and ${run("DELETE FROM parcels WHERE id = 2")}`);
console.log("");

db.exec(`
  CREATE TABLE sellers_loose (code TEXT NOT NULL, name TEXT NOT NULL);
  INSERT INTO sellers_loose VALUES ('KT', 'Kurti seller');
`);
console.log("The parent column must be unique");
console.log(`  key to a column that is not unique: ${exec("CREATE TABLE skus_loose (id INTEGER PRIMARY KEY, seller_code TEXT REFERENCES sellers_loose (code))")}`);
console.log(`  first sku for seller KT: ${run("INSERT INTO skus_loose VALUES (1, 'KT')")}`);
db.exec("CREATE UNIQUE INDEX ux_sellers_loose_code ON sellers_loose (code)");
console.log(`  after a UNIQUE index on code: ${run("INSERT INTO skus_loose VALUES (1, 'KT')")}`);
console.log("");

db.exec(`
  CREATE TABLE charges_text (id INTEGER PRIMARY KEY, parcel_id TEXT REFERENCES parcels (id));
  CREATE TABLE charges_int (id INTEGER PRIMARY KEY, parcel_id INTEGER REFERENCES parcels (id));
`);
console.log("Matching types");
for (const v of ["3", "003", " 3"]) {
  console.log(`  '${v}' into a TEXT column: ${run("INSERT INTO charges_text (parcel_id) VALUES (?)", v)} and into an INTEGER column: ${run("INSERT INTO charges_int (parcel_id) VALUES (?)", v)}`);
}
const joined = one("SELECT COUNT(*) AS n FROM charges_text c JOIN parcels p ON p.id = c.parcel_id").n;
const found = one("SELECT COUNT(*) AS n FROM charges_text WHERE parcel_id = 3").n;
console.log(`  TEXT column: the join finds ${joined} and WHERE parcel_id = 3 finds ${found}`);
console.log(`  INTEGER column: WHERE parcel_id = 3 finds ${one("SELECT COUNT(*) AS n FROM charges_int WHERE parcel_id = 3").n}`);
db.exec("DROP TABLE charges_text; DROP TABLE charges_int;");
console.log("");

db.exec(`
  CREATE TABLE skus (
    id        INTEGER PRIMARY KEY,
    seller_id INTEGER NOT NULL REFERENCES sellers (id),
    code      TEXT    NOT NULL,
    UNIQUE (seller_id, id)
  ) STRICT;
  INSERT INTO skus VALUES (101, 1, 'KT-RED-M'), (201, 2, 'SP-HING-50');
  CREATE TABLE lines_one_column (
    id        INTEGER PRIMARY KEY,
    seller_id INTEGER NOT NULL REFERENCES sellers (id),
    sku_id    INTEGER NOT NULL REFERENCES skus (id)
  ) STRICT;
  CREATE TABLE order_lines (
    id        INTEGER PRIMARY KEY,
    seller_id INTEGER NOT NULL,
    sku_id    INTEGER NOT NULL,
    FOREIGN KEY (seller_id, sku_id) REFERENCES skus (seller_id, id)
  ) STRICT;
  CREATE TABLE lines_simple (
    id INTEGER PRIMARY KEY, seller_id INTEGER, sku_id INTEGER,
    FOREIGN KEY (seller_id, sku_id) REFERENCES skus (seller_id, id)
  ) STRICT;
  CREATE TABLE lines_full (
    id INTEGER PRIMARY KEY, seller_id INTEGER, sku_id INTEGER,
    FOREIGN KEY (seller_id, sku_id) REFERENCES skus (seller_id, id) MATCH FULL
  ) STRICT;
  CREATE TABLE lines_checked (
    id INTEGER PRIMARY KEY, seller_id INTEGER, sku_id INTEGER,
    CHECK ((seller_id IS NULL) = (sku_id IS NULL)),
    FOREIGN KEY (seller_id, sku_id) REFERENCES skus (seller_id, id)
  ) STRICT;
`);
console.log("Composite keys and NULL");
console.log(`  seller 1 line with sku 201 of seller 2 and a one column key: ${run("INSERT INTO lines_one_column VALUES (1, 1, 201)")}`);
console.log(`  the same line with a composite key: ${run("INSERT INTO order_lines VALUES (1, 1, 201)")}`);
console.log(`  seller 1 line with its own sku 101: ${run("INSERT INTO order_lines VALUES (2, 1, 101)")}`);
console.log(`  seller 77 and a NULL sku under MATCH SIMPLE: ${run("INSERT INTO lines_simple VALUES (1, 77, NULL)")}`);
console.log(`  seller 77 and a NULL sku under MATCH FULL: ${run("INSERT INTO lines_full VALUES (1, 77, NULL)")}`);
console.log(`  seller 77 and a NULL sku with the CHECK: ${run("INSERT INTO lines_checked VALUES (1, 77, NULL)")}`);
console.log(`  both NULL with the CHECK: ${run("INSERT INTO lines_checked VALUES (2, NULL, NULL)")}`);
console.log("");

db.exec(`
  CREATE TABLE locations_now (
    id        INTEGER PRIMARY KEY,
    code      TEXT    NOT NULL,
    parent_id INTEGER REFERENCES locations_now (id)
  ) STRICT;
  CREATE TABLE locations (
    id        INTEGER PRIMARY KEY,
    code      TEXT    NOT NULL,
    parent_id INTEGER REFERENCES locations (id) DEFERRABLE INITIALLY DEFERRED
  ) STRICT;
`);
console.log("A self referencing key");
db.exec("BEGIN");
console.log(`  bin 3 before rack 2 with an immediate key: ${run("INSERT INTO locations_now VALUES (3, 'A-R1-B1', 2)")}`);
db.exec("ROLLBACK");
console.log(`  bin 3 then rack 2 then zone 1 with a deferred key: ${exec(`
  BEGIN;
  INSERT INTO locations VALUES (3, 'A-R1-B1', 2);
  INSERT INTO locations VALUES (2, 'A-R1', 1);
  INSERT INTO locations VALUES (1, 'A', NULL);
  COMMIT;
`)} with ${count("locations")} rows at COMMIT`);
console.log(`  remove rack 2 that still holds bin 3: ${run("DELETE FROM locations WHERE id = 2")}`);
console.log(`  rack 5 under rack 6 and rack 6 under rack 5: ${exec(`
  BEGIN;
  INSERT INTO locations VALUES (5, 'A-R5', 6);
  INSERT INTO locations VALUES (6, 'A-R6', 5);
  COMMIT;
`)} as a loop no zone can reach`);
console.log("");

const keys = db.prepare(`
  SELECT m.name AS child, f."from" AS col, f."table" AS parent,
    EXISTS (
      SELECT 1 FROM pragma_index_list(m.name) il
      JOIN pragma_index_info(il.name) ii
      WHERE ii.seqno = 0 AND ii.name = f."from"
    ) AS indexed
  FROM sqlite_schema m
  JOIN pragma_foreign_key_list(m.name) f
  WHERE m.type = 'table' AND f.seq = 0
    AND m.name IN ('parcels', 'pick_charges', 'scans', 'order_lines', 'locations')
  ORDER BY indexed, child
`).all();
console.log("Foreign keys and their indexes");
for (const k of keys) console.log(`  ${k.child}.${k.col} to ${k.parent}: ${k.indexed ? "indexed" : "no index"}`);
const removeParcel = "DELETE FROM parcels WHERE id = 3";
console.log(`  plan to remove a parcel before: ${plan(removeParcel)}`);
db.exec("CREATE INDEX idx_pick_charges_parcel ON pick_charges (parcel_id)");
console.log(`  plan to remove a parcel after: ${plan(removeParcel)}`);
console.log("");

console.log("Bulk loads");
db.exec("PRAGMA foreign_keys = OFF");
db.exec("BEGIN");
const addParcel = db.prepare("INSERT INTO parcels VALUES (?, ?, 'picked')");
const addCharge = db.prepare("INSERT INTO pick_charges (parcel_id, paise) VALUES (?, 1400)");
for (let id = 1001; id <= 2000; id++) addParcel.run(id, id % 2 === 0 ? 1 : 2);
for (let id = 1001; id <= 2000; id++) addCharge.run(id);
for (const id of [2101, 2102, 2350]) addCharge.run(id);
db.exec("COMMIT");
console.log(`  loaded ${fmt(1000)} parcels and ${fmt(1003)} charges with foreign_keys OFF: no error`);
db.exec("PRAGMA foreign_keys = ON");
console.log(`  foreign_keys back ON: still no error and ${fmt(count("pick_charges"))} charges stored`);
const orphans = db.prepare(`
  SELECT c.id, c.parcel_id
  FROM pragma_foreign_key_check('pick_charges') k
  JOIN pick_charges c ON c.id = k.rowid
  ORDER BY c.id
`).all();
console.log(`  foreign_key_check: ${orphans.length} charges point at missing parcels ${orphans.map((o) => o.parcel_id).join(" and ")}`);
db.exec(`
  CREATE TABLE charges_hold AS SELECT * FROM pick_charges WHERE id IN (SELECT rowid FROM pragma_foreign_key_check('pick_charges'));
  DELETE FROM pick_charges WHERE id IN (SELECT id FROM charges_hold);
`);
console.log(`  moved to charges_hold: ${count("charges_hold")} and left to check: ${one("SELECT COUNT(*) AS n FROM pragma_foreign_key_check('pick_charges')").n}`);
const parcelsBefore = count("parcels");
db.exec("BEGIN");
db.exec("PRAGMA defer_foreign_keys = ON");
addCharge.run(2001);
addCharge.run(2002);
addParcel.run(2001, 1);
console.log(`  deferred load with charges first and parcel 2002 missing: COMMIT ${exec("COMMIT")}`);
db.exec("ROLLBACK");
console.log(`  after ROLLBACK parcels stay at ${fmt(count("parcels"))} (was ${fmt(parcelsBefore)})`);
db.exec("BEGIN");
db.exec("PRAGMA defer_foreign_keys = ON");
addCharge.run(2001);
addCharge.run(2002);
addParcel.run(2001, 1);
addParcel.run(2002, 2);
console.log(`  the same load with both parcels: COMMIT ${exec("COMMIT")} and parcels now ${fmt(count("parcels"))}`);
console.log("");

db.exec("ATTACH ':memory:' AS billing");
console.log("Across two databases");
console.log(`  billing key naming main.pick_charges: ${exec("CREATE TABLE billing.lines_keyed (id INTEGER PRIMARY KEY, charge_id INTEGER REFERENCES main.pick_charges (id))")}`);
db.exec("CREATE TABLE billing.lines_keyed (id INTEGER PRIMARY KEY, charge_id INTEGER REFERENCES pick_charges (id))");
console.log(`  billing key naming pick_charges: created but insert ${run("INSERT INTO billing.lines_keyed VALUES (1, 5)")}`);
db.exec(`
  CREATE TABLE billing.invoice_lines (id INTEGER PRIMARY KEY, charge_id INTEGER NOT NULL, paise INTEGER NOT NULL);
  INSERT INTO billing.invoice_lines (charge_id, paise)
    SELECT id, paise FROM main.pick_charges WHERE parcel_id BETWEEN 1001 AND 1990;
  INSERT INTO billing.invoice_lines (charge_id, paise)
    SELECT id, paise FROM main.charges_hold WHERE parcel_id IN (2101, 2102);
`);
const lost = one(`
  SELECT COUNT(*) AS n, COALESCE(SUM(l.paise), 0) AS paise
  FROM billing.invoice_lines l
  LEFT JOIN main.pick_charges c ON c.id = l.charge_id
  WHERE c.id IS NULL
`);
const unbilled = one(`
  SELECT COUNT(*) AS n
  FROM main.pick_charges c
  LEFT JOIN billing.invoice_lines l ON l.charge_id = c.id
  WHERE l.id IS NULL
`);
console.log(`  billing holds ${fmt(count("billing.invoice_lines"))} lines for ${fmt(count("main.pick_charges"))} charges`);
console.log(`  reconciliation: ${lost.n} lines name no charge (₹${fmt(lost.paise / 100)}) and ${unbilled.n} charges were never billed`);
```

Save the file as foreign_keys.mjs and run `node foreign_keys.mjs` in a terminal.

```plaintext
When the foreign key is checked
  charge for parcel 9999: refused (FOREIGN KEY constraint failed)
  move charge 2 to parcel 9999: refused (FOREIGN KEY constraint failed)
  remove charge 2: saved (1 row)
  add parcel 3: saved (1 row)
  parcel 1 status to packed: saved (1 row)
  parcel 1 id to 501: refused (FOREIGN KEY constraint failed)
  remove parcel 1 that has a charge: refused (FOREIGN KEY constraint failed)
  remove scans of parcel 2 and then parcel 2: saved (1 row) and saved (1 row)

The parent column must be unique
  key to a column that is not unique: saved
  first sku for seller KT: refused (foreign key mismatch - "skus_loose" referencing "sellers_loose")
  after a UNIQUE index on code: saved (1 row)

Matching types
  '3' into a TEXT column: saved (1 row) and into an INTEGER column: saved (1 row)
  '003' into a TEXT column: saved (1 row) and into an INTEGER column: saved (1 row)
  ' 3' into a TEXT column: saved (1 row) and into an INTEGER column: saved (1 row)
  TEXT column: the join finds 3 and WHERE parcel_id = 3 finds 1
  INTEGER column: WHERE parcel_id = 3 finds 3

Composite keys and NULL
  seller 1 line with sku 201 of seller 2 and a one column key: saved (1 row)
  the same line with a composite key: refused (FOREIGN KEY constraint failed)
  seller 1 line with its own sku 101: saved (1 row)
  seller 77 and a NULL sku under MATCH SIMPLE: saved (1 row)
  seller 77 and a NULL sku under MATCH FULL: saved (1 row)
  seller 77 and a NULL sku with the CHECK: refused (CHECK constraint failed: (seller_id IS NULL) = (sku_id IS NULL))
  both NULL with the CHECK: saved (1 row)

A self referencing key
  bin 3 before rack 2 with an immediate key: refused (FOREIGN KEY constraint failed)
  bin 3 then rack 2 then zone 1 with a deferred key: saved with 3 rows at COMMIT
  remove rack 2 that still holds bin 3: refused (FOREIGN KEY constraint failed)
  rack 5 under rack 6 and rack 6 under rack 5: saved as a loop no zone can reach

Foreign keys and their indexes
  locations.parent_id to locations: no index
  order_lines.seller_id to skus: no index
  parcels.seller_id to sellers: no index
  pick_charges.parcel_id to parcels: no index
  scans.parcel_id to parcels: indexed
  plan to remove a parcel before: SEARCH scans USING COVERING INDEX idx_scans_parcel (parcel_id=?) then SCAN pick_charges
  plan to remove a parcel after: SEARCH scans USING COVERING INDEX idx_scans_parcel (parcel_id=?) then SEARCH pick_charges USING COVERING INDEX idx_pick_charges_parcel (parcel_id=?)

Bulk loads
  loaded 1,000 parcels and 1,003 charges with foreign_keys OFF: no error
  foreign_keys back ON: still no error and 1,004 charges stored
  foreign_key_check: 3 charges point at missing parcels 2101 and 2102 and 2350
  moved to charges_hold: 3 and left to check: 0
  deferred load with charges first and parcel 2002 missing: COMMIT refused (FOREIGN KEY constraint failed)
  after ROLLBACK parcels stay at 1,002 (was 1,002)
  the same load with both parcels: COMMIT saved and parcels now 1,004

Across two databases
  billing key naming main.pick_charges: refused (near ".": syntax error)
  billing key naming pick_charges: created but insert refused (no such table: billing.pick_charges)
  billing holds 992 lines for 1,003 charges
  reconciliation: 2 lines name no charge (₹28) and 13 charges were never billed
```

Here is what each part of the code does.

1. **parcels and pick_charges and scans.** One parent and two children.
2. **sellers_loose and skus_loose.** A key to a column with no UNIQUE rule.
3. **charges_text and charges_int.** One key in two column types.
4. **skus and the lines tables.** A composite key and NULL under each MATCH.
5. **locations_now and locations.** An immediate and a deferred key on parent_id.
6. **keys.** Flags each key that no index starts with.
7. **The bulk load and billing.** foreign_key_check finds orphans and a query reconciles two databases.

The non unique parent failed only on first use and a search for parcel 3 missed two TEXT rows. Turning checks back on found nothing until foreign_key_check looked.

Try these changes yourself.

1. Drop idx_scans_parcel and read the plan for removing a parcel again.
2. Load the bulk rows with checks on and children before parents.
3. Write a trigger that refuses a parent_id whose chain leads back to the row.

---

## 13. Common Mistakes

These turn up in real schemas.

- Leaving keys out because someone said they slow inserts.
- Forgetting the child column index in PostgreSQL.
- Giving the child column a different type or size from the parent key.
- Allowing NULL in one column of a composite key.
- Switching checks off for a load and never looking for orphans.
- Moving a table to another service with no reconciliation job.

---

## 14. Interview Questions

These come up in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| Which writes does a foreign key check? | Child inserts and key changes look up the parent. Parent deletes and rekeys look for children. |
| Why must the referenced column be unique? | Each child must match one parent and the check needs a unique index. |
| Does PostgreSQL index the foreign key column? | No. MySQL InnoDB does. |
| What is MATCH SIMPLE? | The default that skips a composite check when any column is NULL. |
| Can a foreign key reach another service? | No. Use events and a reconciliation job. |
| Do foreign keys hurt performance? | A little. Big slowdowns usually mean a missing child index. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Writes to a child look up the parent and deletes of a parent search the children.
- The referenced column must be unique and of the same type as the child.
- NULL means no parent and one NULL column switches off a composite check.
- Self referencing keys build trees but allow loops.
- Build the child column index yourself in PostgreSQL.
- Load parents first or use NOT VALID then VALIDATE.
- Across services the key becomes events plus a nightly reconciliation.

The next lesson **Candidate Keys** looks at every set of columns that could identify a row and how to pick the primary key from them.
