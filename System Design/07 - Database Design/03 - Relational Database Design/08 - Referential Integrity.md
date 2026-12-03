# Referential Integrity

*Database Design › Relational Database Design*

Source: https://algorithmxlr8.io/database-design/referential-integrity

Referential integrity is the promise that every reference in a database points at something real. Module 1 named it as an integrity rule and the Foreign Keys lesson showed how a key checks each write. This lesson answers the harder question. When a parent row is deleted or its key changes what should happen to the rows that point at it?

![NO ACTION refuses at the check and can wait for COMMIT. RESTRICT refuses at once. CASCADE removes the children too. SET NULL and SET DEFAULT keep them. A soft delete keeps the parent marked as closed](../images/referential-integrity/overview.png)

*Five answers to one question and a sixth that avoids it.*

It covers the five actions and the quiet gap between RESTRICT and NO ACTION. Then come cascade chains and choosing actions and soft deletes and orphan reports and services and cost. A seed company in Jalna shows three clicks removing three seasons of history.

---

## 1. Understanding the Words

These terms come up whenever a parent row goes away.

| Term | Meaning |
|---|---|
| Referential action | What the database does to children when a parent is deleted or rekeyed |
| Cascade chain | A cascade that sets off more cascades in the tables below |
| Owned child | A row with no meaning without its parent such as an order line |
| Soft delete | Marking a row closed with a column instead of removing it |
| Tombstone event | A message saying a record is gone so other services can react |

> 💡 **Think of It Like This**
> 
> Think about the exit process when an engineer leaves a company. Payroll will not close the record while a salary advance is unpaid. IT cancels the access card and email along with the person. Projects they led show a blank lead until someone is named. Their reports move to the department head for now.
> 
> One desk refuses at once if a laptop is still issued. Another lets you return it any time and checks the form only on the last day. HR never throws the file away and just marks it exited.
> 
> **The engineer is the parent row and the unpaid advance is a refusing action. Card and email going too is CASCADE. A blank lead is SET NULL and moving reports to the department head is SET DEFAULT. RESTRICT is the desk that refuses at once while the last day check is deferred NO ACTION. HR marking the file exited is a soft delete in action.**

---

## 2. The Five Actions

Each foreign key can name one action for deletes and another for key changes. Leave them out and you get NO ACTION.

| Action | When the Parent Is Deleted | When the Parent Key Changes |
|---|---|---|
| NO ACTION | Refused if children remain when the check runs | Refused if children hold the old value |
| RESTRICT | Refused at once if any child exists | Refused at once |
| CASCADE | Children are deleted too | Children take the new value |
| SET NULL | Children stay and the key column becomes NULL | Same as on delete |
| SET DEFAULT | Children stay and the key column takes its default | Same as on delete |

```sql
CREATE TABLE dealers (
  id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name      TEXT   NOT NULL,
  rep_id    BIGINT REFERENCES reps (id) ON DELETE SET NULL,
  depot_id  BIGINT NOT NULL DEFAULT 1 REFERENCES depots (id) ON DELETE SET DEFAULT,
  closed_at TIMESTAMPTZ
);

CREATE TABLE orders (
  id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  dealer_id BIGINT NOT NULL REFERENCES dealers (id) ON DELETE RESTRICT
);

CREATE TABLE order_lines (
  id       BIGINT  GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id BIGINT  NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
  sku      TEXT    NOT NULL REFERENCES products (sku) ON UPDATE CASCADE,
  bags     INTEGER NOT NULL CHECK (bags > 0)
);
```

Each line is a business rule. A dealer survives a rep leaving and falls back to the main depot when its depot shuts. Orders block removing a dealer. Lines go with their order and follow a renamed SKU.

- **SET NULL needs a nullable column.** Otherwise the action itself fails and the parent stays.
- **SET DEFAULT needs the default parent to exist.** Remove that fallback row and every later SET DEFAULT fails its key check.
- **Composite keys.** PostgreSQL 15 accepts `ON DELETE SET NULL (manager_id)` so a tenant column in the same key keeps its value.
- **Support differs.** MySQL InnoDB rejects SET DEFAULT. Oracle offers only CASCADE and SET NULL for deletes. SQL Server has no RESTRICT keyword.

Surrogate ids never change so key change actions rarely matter. A SKU code used as a key may be renamed and ON UPDATE CASCADE then rewrites every child row and its index entries. On crores of lines that is a long heavy write so most teams key lines by product id instead.

---

## 3. RESTRICT Versus NO ACTION

Both refuse to leave a child without its parent. They differ only in when they look.

- **NO ACTION** checks at the end of the statement. If the key is DEFERRABLE the check can wait until COMMIT so children may move later in the same transaction.
- **RESTRICT** checks the moment the parent row changes and ignores DEFERRABLE. PostgreSQL and SQLite both work this way.
- **MySQL** treats NO ACTION as RESTRICT because InnoDB checks each row at once and cannot defer keys.

![Copy dealer 9 is deleted and then its 2 orders move to dealer 4. RESTRICT refuses the first step so nothing commits. Deferred NO ACTION allows it and checks the key at COMMIT](../images/referential-integrity/restrict-noaction.png)

*Same steps in the same order with two outcomes.*

```sql
ALTER TABLE orders
  ADD CONSTRAINT orders_dealer_fk FOREIGN KEY (dealer_id)
  REFERENCES dealers (id) ON DELETE NO ACTION
  DEFERRABLE INITIALLY IMMEDIATE;

BEGIN;
SET CONSTRAINTS orders_dealer_fk DEFERRED;
DELETE FROM dealers WHERE id = 9;
UPDATE orders SET dealer_id = 4 WHERE dealer_id = 9;
COMMIT;
```

INITIALLY IMMEDIATE keeps normal writes strict and only the merge defers. Deferral helps when steps come from different code paths or a parent is removed and inserted again with the same key. Pick RESTRICT when no transaction should ever pass through a gap.

---

## 4. Cascade Chains Reach Further Than You Think

A cascade fires again in every table below it. One click can walk down four levels and nothing warns you.

- **The count misleads.** PostgreSQL prints DELETE 1 and drivers report one changed row. Cascaded rows are never counted.
- **TRUNCATE CASCADE is wider still.** In PostgreSQL `TRUNCATE dealers CASCADE` empties every table that references dealers and not just matching rows.
- **Engines draw limits.** SQL Server refuses two cascade paths into one table. MySQL stops at 15 levels and in MySQL 8 cascaded rows skip child triggers so audit triggers miss them.

This PostgreSQL query lists every cascade path that starts at dealers.

```sql
WITH RECURSIVE chain AS (
  SELECT conrelid, 1 AS depth, 'dealers > ' || conrelid::regclass::text AS path
  FROM pg_constraint
  WHERE contype = 'f' AND confdeltype = 'c' AND confrelid = 'dealers'::regclass
  UNION ALL
  SELECT c.conrelid, chain.depth + 1, chain.path || ' > ' || c.conrelid::regclass::text
  FROM pg_constraint c
  JOIN chain ON c.confrelid = chain.conrelid
  WHERE c.contype = 'f' AND c.confdeltype = 'c' AND chain.depth < 10
)
SELECT depth, path FROM chain ORDER BY depth, path;
```

Run it for every table an admin screen can delete from. A path ending in invoices or payments is a bug waiting for a click.

> **Golden Rule**
> 
> Let CASCADE flow only from a parent to rows it owns. It must never reach money or legal records.

---

## 5. Pick the Action From the Business Rule

One question decides it. Should the child exist after its parent is gone?

| Relationship | Business Rule | Action |
|---|---|---|
| customers to orders | Orders are tax records and must never vanish | RESTRICT and close the customer |
| orders to order_lines | A line means nothing without its order | CASCADE |
| posts to comments | Comments belong to the post | CASCADE |
| reps to dealers | A dealer outlives a rep who leaves | SET NULL |
| depots to dealers | Every dealer needs some depot | SET DEFAULT to the main depot |
| products to order_lines | Sold items keep their product | RESTRICT and mark it discontinued |

![Money or legal records get RESTRICT and a closed parent. Owned children get CASCADE. Children that can live alone get SET NULL and the rest get SET DEFAULT](../images/referential-integrity/choose.png)

*Three questions settle most keys.*

- **Owned Rows**: Order lines and post comments and user sessions live and die with the parent so CASCADE fits.
- **Independent Records**: Orders and payments carry their own history. RESTRICT fits and the parent is closed instead.

---

## 6. Soft Deletes and Archiving

Most business parents are never deleted at all. They are closed.

```sql
ALTER TABLE dealers ADD COLUMN closed_at TIMESTAMPTZ;

CREATE VIEW active_dealers AS
  SELECT * FROM dealers WHERE closed_at IS NULL;

CREATE UNIQUE INDEX dealers_licence_active
  ON dealers (licence_no) WHERE closed_at IS NULL;

UPDATE dealers SET closed_at = now() WHERE id = 7;
```

- **History stays whole.** Orders still point at a real row. The key cannot see closed_at though so a trigger must refuse new orders for a closed dealer.
- **Every read must filter.** Point screens at the view or use row level security so nobody forgets the WHERE.
- **UNIQUE needs a partial index** as the Unique Constraints lesson showed.
- **Erasure requests.** When someone asks for erasure under the DPDP Act blank the personal fields and keep the row.

Archiving moves old rows out of hot tables. Move a whole tree together such as a closed dealer with its orders and invoices into archive tables with their own keys. For logs use monthly partitions and drop old ones instead of deleting rows.

---

## 7. Finding Orphans Without Foreign Keys

Legacy schemas and imported files and polymorphic columns cannot always carry a key. An orphan report does the work of the key after the fact.

```sql
SELECT r.dealer_id, count(*) AS receipts, sum(r.amount) AS total
FROM tally_receipts r
WHERE NOT EXISTS (SELECT 1 FROM dealers d WHERE d.id = r.dealer_id)
GROUP BY r.dealer_id
ORDER BY total DESC;

SELECT n.id, n.entity_type, n.entity_id
FROM notes n
LEFT JOIN orders o  ON n.entity_type = 'order'  AND o.id = n.entity_id
LEFT JOIN dealers d ON n.entity_type = 'dealer' AND d.id = n.entity_id
WHERE o.id IS NULL AND d.id IS NULL;
```

- Use NOT EXISTS or a LEFT JOIN with IS NULL. NOT IN returns nothing once its subquery yields a NULL.
- Instead of entity_type and entity_id prefer one nullable key per parent table and a CHECK that exactly one is filled.
- Schedule the report and store each count. A growing count means some code path skips the rule.

---

## 8. Integrity Across Services

No foreign key crosses databases. The Foreign Keys lesson showed the outbox and a nightly comparison so here each action gets its event driven form.

| Database Action | Across Services |
|---|---|
| RESTRICT | Never hard delete shared records or ask other services first |
| CASCADE | Each consumer removes its own rows on the tombstone event |
| SET NULL | Each consumer blanks its copy of the id or personal fields |
| SET DEFAULT | A consumer moves rows to a holding id |
| Deferred NO ACTION | A saga lets services disagree briefly and reconciliation proves they agree later |

![The dealer service closes dealer 7 through an outbox event. Orders are kept and new ones blocked while carts are deleted and the SMS service blanks the phone. A nightly job finds what the events never fixed](../images/referential-integrity/services.png)

*One event and a different action in each service.*

- **Make consumers idempotent.** A tombstone may arrive twice or before the create event so store the closed id and ignore late creates.
- **Keep a local copy of reference ids.** The order service can refuse a closed dealer without a network call.
- **Reconcile anyway.** Events get lost and code has bugs.

---

## 9. What Cascades Cost on Large Tables

A cascade is one statement and one transaction however many rows it reaches.

- **Row by row work.** PostgreSQL runs a cascade as an internal trigger per parent row. Removing 10,000 parents runs 10,000 child deletes and each needs an index on the child column.
- **Locks and logs.** Every removed child stays locked until COMMIT. The write ahead log grows and replicas fall behind.
- **Slow failure.** In MySQL a failure near the end must undo every row. In PostgreSQL a long transaction holds back vacuum across the database.

```sql
DELETE FROM sms_log
WHERE id IN (
  SELECT id FROM sms_log
  WHERE campaign_id = 5
  ORDER BY id
  LIMIT 5000
);
```

Run this in a loop with a commit after each batch until it removes zero rows. Then the campaign itself goes and its cascade finds nothing left.

---

## 10. A Real Story: Three Seasons Gone in Three Clicks

Jalna in Marathwada is known across India for its seed companies. Dealers buy before the monsoon and pay after harvest.

A seed company there sells to about 1,100 agro dealers. Owner Govind Kharat had a dealer portal built by a freelancer who put CASCADE on all 23 foreign keys so delete buttons never showed an error. Developer Vrushali Mhaske took over the code last year.

In June a sales coordinator cleaned up 14 dealers that a CRM import had added twice. After each click the screen said 1 dealer deleted. For three pairs she removed the old account and kept the empty copy.

![Each click showed 1 dealer deleted while the cascade reached 6 child tables and took orders and lines and invoices and payments with ₹11.4 lakh of dues](../images/referential-integrity/story.png)

*The screen never mentioned the rest.*

In September the collection team found three dealers missing from the dues list. Unpaid seed bills worth ₹11.4 lakh were gone.

> 💡 **Step by Step**
> 
> - She restored a copy of the database to the minute before the first click and copied 3,302 rows back.
> - The pg_constraint query showed nine cascade paths ending in invoices or payments.
> - With Govind she set each key from its business rule. Orders and invoices and payments became RESTRICT. Lines and licence scans kept CASCADE and the rep link became SET NULL.
> - Dealers got a closed_at column and the Delete button became Close dealer.
> - A merge screen now moves orders from the copy to the keeper and closes the copy in one transaction.
> - A weekly orphan report covers receipts imported from the accounts software.

Next season the merge screen cleaned 61 duplicates. The database refused 9 removals from an old script and every dealer kept its history.

---

## 11. Run Every Action in SQLite

This demo tries all five actions and a deferred merge. It replays the old schema and closes a dealer and then runs orphan reports and a batched purge.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");

const run = (sql, ...params) => {
  try {
    const r = db.prepare(sql).run(...params);
    return `saved (${r.changes} row${r.changes === 1 ? "" : "s"} reported)`;
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const exec = (sql) => {
  try {
    db.exec(sql);
    return "allowed";
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const count = (table, where = "1") => db.prepare(`SELECT count(*) AS n FROM ${table} WHERE ${where}`).get().n;
const list = (sql) => db.prepare(sql).all().map((r) => Object.values(r).join(" ")).join(" and ");
const n = (x) => x.toLocaleString("en-IN");
const rupees = (x) => `₹${x.toLocaleString("en-IN")}`;

db.exec(`
  CREATE TABLE depots (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
  CREATE TABLE reps (id INTEGER PRIMARY KEY, area TEXT NOT NULL);
  CREATE TABLE products (sku TEXT PRIMARY KEY, name TEXT NOT NULL);
  CREATE TABLE dealers (
    id        INTEGER PRIMARY KEY,
    name      TEXT    NOT NULL,
    rep_id    INTEGER REFERENCES reps (id) ON DELETE SET NULL,
    depot_id  INTEGER NOT NULL DEFAULT 1 REFERENCES depots (id) ON DELETE SET DEFAULT,
    closed_at TEXT
  );
  CREATE TABLE orders (
    id        INTEGER PRIMARY KEY,
    dealer_id INTEGER NOT NULL REFERENCES dealers (id) ON DELETE RESTRICT,
    status    TEXT    NOT NULL
  );
  CREATE TABLE order_lines (
    id       INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
    sku      TEXT    NOT NULL REFERENCES products (sku) ON UPDATE CASCADE,
    bags     INTEGER NOT NULL
  );
  CREATE TABLE visits (
    id     INTEGER PRIMARY KEY,
    rep_id INTEGER NOT NULL REFERENCES reps (id) ON DELETE SET NULL
  );
  CREATE INDEX dealers_rep ON dealers (rep_id);
  CREATE INDEX dealers_depot ON dealers (depot_id);
  CREATE INDEX orders_dealer ON orders (dealer_id);
  CREATE INDEX lines_order ON order_lines (order_id);
  CREATE INDEX lines_sku ON order_lines (sku);

  INSERT INTO depots VALUES (1, 'Jalna main depot'), (2, 'Ambad depot'), (3, 'Bhokardan depot');
  INSERT INTO reps VALUES (1, 'Ambad area'), (2, 'Bhokardan area'), (3, 'Partur area');
  INSERT INTO products VALUES ('SOY335', 'Soybean 30 kg bag'), ('TUR101', 'Tur 5 kg bag'), ('COT450', 'Cotton 450 g packet');
  INSERT INTO dealers (id, name, rep_id, depot_id) VALUES
    (1, 'Ambad Agro Store', 1, 2), (2, 'Bhokardan Farm Supplies', 2, 3), (3, 'Partur Seeds Corner', 2, 3);
  INSERT INTO orders VALUES (101, 1, 'billed'), (102, 2, 'billed'), (103, 2, 'draft');
  INSERT INTO order_lines (order_id, sku, bags) VALUES
    (101, 'SOY335', 40), (101, 'TUR101', 12), (102, 'SOY335', 25), (103, 'COT450', 60), (103, 'SOY335', 10), (103, 'TUR101', 8);
  INSERT INTO visits VALUES (1, 3), (2, 3);
`);

console.log("1. The five actions on one schema");
console.log(`  remove rep 2 with SET NULL: ${run("DELETE FROM reps WHERE id = 2")}`);
console.log(`    now ${list("SELECT 'dealer ' || id || ' has rep ' || coalesce(rep_id, 'NULL') FROM dealers ORDER BY id")}`);
console.log(`  remove the Bhokardan depot with SET DEFAULT: ${run("DELETE FROM depots WHERE id = 3")}`);
console.log(`    now ${list("SELECT 'dealer ' || id || ' uses depot ' || depot_id FROM dealers ORDER BY id")}`);
console.log(`  remove the main depot that is the default: ${run("DELETE FROM depots WHERE id = 1")}`);
console.log(`  remove draft order 103 with CASCADE: ${run("DELETE FROM orders WHERE id = 103")}`);
console.log(`    lines left for order 103: ${count("order_lines", "order_id = 103")} of 3`);
console.log(`  remove dealer 1 who has an order with RESTRICT: ${run("DELETE FROM dealers WHERE id = 1")}`);
console.log(`  rename SKU SOY335 to SOY335N with ON UPDATE CASCADE: ${run("UPDATE products SET sku = 'SOY335N' WHERE sku = 'SOY335'")}`);
console.log(`    lines now naming SOY335N: ${count("order_lines", "sku = 'SOY335N'")}`);
console.log(`  remove rep 3 whose visits are NOT NULL with SET NULL: ${run("DELETE FROM reps WHERE id = 3")}`);
console.log("");

const merge = (action, steps) => {
  db.exec(`
    DROP TABLE IF EXISTS m_orders;
    DROP TABLE IF EXISTS m_dealers;
    CREATE TABLE m_dealers (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
    CREATE TABLE m_orders (
      id        INTEGER PRIMARY KEY,
      dealer_id INTEGER NOT NULL REFERENCES m_dealers (id) ON DELETE ${action} DEFERRABLE INITIALLY DEFERRED
    );
    INSERT INTO m_dealers VALUES (4, 'Ambad Agro Store'), (9, 'Ambad Agro Store copy');
    INSERT INTO m_orders VALUES (1, 9), (2, 9), (3, 4);
  `);
  db.exec("BEGIN");
  const out = [];
  for (const [label, sql] of steps) {
    const r = exec(sql);
    if (r !== "allowed") {
      db.exec("ROLLBACK");
      out.push(`${label}: ${r} so the merge rolls back`);
      return out;
    }
    out.push(`${label}: allowed for now`);
  }
  const done = exec("COMMIT");
  if (done !== "allowed") {
    db.exec("ROLLBACK");
    out.push(`COMMIT: ${done} and ROLLBACK keeps dealer 9 with ${count("m_orders", "dealer_id = 9")} orders`);
  } else out.push(`COMMIT: saved and dealer 4 now has ${count("m_orders", "dealer_id = 4")} orders`);
  return out;
};
const DELETE_9 = ["delete dealer 9 first", "DELETE FROM m_dealers WHERE id = 9"];
const MOVE_9 = ["move its 2 orders to dealer 4", "UPDATE m_orders SET dealer_id = 4 WHERE dealer_id = 9"];

console.log("2. RESTRICT and NO ACTION when the key is deferred");
for (const line of merge("RESTRICT", [DELETE_9, MOVE_9])) console.log(`  RESTRICT: ${line}`);
for (const line of merge("NO ACTION", [DELETE_9, MOVE_9])) console.log(`  NO ACTION: ${line}`);
for (const line of merge("NO ACTION", [DELETE_9])) console.log(`  NO ACTION and no move: ${line}`);
console.log("");

db.exec(`
  CREATE TABLE o_dealers (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
  CREATE TABLE o_documents (id INTEGER PRIMARY KEY, dealer_id INTEGER NOT NULL REFERENCES o_dealers (id) ON DELETE CASCADE);
  CREATE TABLE o_orders (id INTEGER PRIMARY KEY, dealer_id INTEGER NOT NULL REFERENCES o_dealers (id) ON DELETE CASCADE);
  CREATE TABLE o_lines (id INTEGER PRIMARY KEY, order_id INTEGER NOT NULL REFERENCES o_orders (id) ON DELETE CASCADE);
  CREATE TABLE o_invoices (id INTEGER PRIMARY KEY, order_id INTEGER NOT NULL REFERENCES o_orders (id) ON DELETE CASCADE, paise INTEGER NOT NULL);
  CREATE TABLE o_payments (id INTEGER PRIMARY KEY, invoice_id INTEGER NOT NULL REFERENCES o_invoices (id) ON DELETE CASCADE, paise INTEGER NOT NULL);
  CREATE TABLE o_credit_notes (id INTEGER PRIMARY KEY, invoice_id INTEGER NOT NULL REFERENCES o_invoices (id) ON DELETE CASCADE);
  CREATE INDEX o_documents_dealer ON o_documents (dealer_id);
  CREATE INDEX o_orders_dealer ON o_orders (dealer_id);
  CREATE INDEX o_lines_order ON o_lines (order_id);
  CREATE INDEX o_invoices_order ON o_invoices (order_id);
  CREATE INDEX o_payments_invoice ON o_payments (invoice_id);
  CREATE INDEX o_credit_notes_invoice ON o_credit_notes (invoice_id);
`);
db.exec("BEGIN");
const addDoc = db.prepare("INSERT INTO o_documents (dealer_id) VALUES (?)");
const addOrder = db.prepare("INSERT INTO o_orders (id, dealer_id) VALUES (?, ?)");
const addLine = db.prepare("INSERT INTO o_lines (order_id) VALUES (?)");
const addInvoice = db.prepare("INSERT INTO o_invoices (id, order_id, paise) VALUES (?, ?, ?)");
const addPayment = db.prepare("INSERT INTO o_payments (invoice_id, paise) VALUES (?, ?)");
const addCredit = db.prepare("INSERT INTO o_credit_notes (invoice_id) VALUES (?)");
let orderId = 0;
for (const [dealer, orders] of [[7, 140], [8, 95], [9, 120]]) {
  db.prepare("INSERT INTO o_dealers VALUES (?, ?)").run(dealer, `Dealer ${dealer}`);
  for (let d = 0; d < 4; d++) addDoc.run(dealer);
  for (let k = 0; k < orders; k++) {
    orderId++;
    addOrder.run(orderId, dealer);
    for (let l = 0; l < 3 + (orderId % 5); l++) addLine.run(orderId);
    const paise = (20000 + (orderId % 9) * 4000) * 100;
    addInvoice.run(orderId, orderId, paise);
    if (k < orders - 12) addPayment.run(orderId, paise);
    if (orderId % 15 === 0) addCredit.run(orderId);
  }
}
db.exec("COMMIT");
const OLD = ["o_documents", "o_orders", "o_lines", "o_invoices", "o_payments", "o_credit_notes"];
const before = Object.fromEntries(OLD.map((t) => [t, count(t)]));
const dues = db.prepare(`
  SELECT sum(i.paise) / 100 AS rupees FROM o_invoices i JOIN o_orders o ON o.id = i.order_id
  WHERE o.dealer_id = 7 AND NOT EXISTS (SELECT 1 FROM o_payments p WHERE p.invoice_id = i.id)
`).get().rupees;
console.log("3. One delete in the old schema where every key cascades");
console.log(`  DELETE FROM o_dealers WHERE id = 7: ${run("DELETE FROM o_dealers WHERE id = 7")}`);
let total = 0;
for (const t of OLD) {
  const gone = before[t] - count(t);
  total += gone;
  console.log(`    ${t.padEnd(15)} lost ${String(gone).padStart(3)} rows`);
}
console.log(`  rows removed for one dealer row: ${n(total + 1)}`);
console.log(`  unpaid dues that left the books with them: ${rupees(dues)}`);
console.log("");

db.exec(`
  CREATE VIEW active_dealers AS SELECT * FROM dealers WHERE closed_at IS NULL;
  CREATE TRIGGER orders_dealer_open BEFORE INSERT ON orders
  WHEN (SELECT closed_at FROM dealers WHERE id = NEW.dealer_id) IS NOT NULL
  BEGIN SELECT RAISE(ABORT, 'dealer is closed'); END;
`);
console.log("4. Close a dealer instead of deleting it");
console.log(`  close dealer 2: ${run("UPDATE dealers SET closed_at = '2026-06-14 11:20' WHERE id = 2")}`);
console.log(`  active dealers: ${count("active_dealers")} of ${count("dealers")} and dealer 2 still owns ${count("orders", "dealer_id = 2")} order`);
console.log(`  new order for closed dealer 2: ${run("INSERT INTO orders VALUES (104, 2, 'draft')")}`);
console.log(`  new order for open dealer 3: ${run("INSERT INTO orders VALUES (105, 3, 'draft')")}`);
console.log("");

db.exec(`
  CREATE TABLE tally_receipts (id INTEGER PRIMARY KEY, dealer_id INTEGER NOT NULL, rupees INTEGER NOT NULL);
  INSERT INTO tally_receipts (dealer_id, rupees) VALUES
    (1, 42000), (2, 18500), (3, 27000), (7, 31000), (1, 12500), (7, 33000), (88, 9500), (3, 15000), (2, 21000), (1, 8000);
  CREATE TABLE notes (id INTEGER PRIMARY KEY, entity_type TEXT NOT NULL, entity_id INTEGER NOT NULL, body TEXT NOT NULL);
  INSERT INTO notes (entity_type, entity_id, body) VALUES
    ('dealer', 1, 'Pays after harvest'), ('order', 101, 'Deliver by tractor'), ('order', 103, 'Hold till rain'), ('dealer', 7, 'Old licence');
`);
console.log("5. Orphan reports for tables with no foreign key");
console.log(`  tally_receipts holds ${count("tally_receipts")} rows`);
for (const r of db.prepare(`
  SELECT t.dealer_id, count(*) AS receipts, sum(t.rupees) AS rupees
  FROM tally_receipts t
  WHERE NOT EXISTS (SELECT 1 FROM dealers d WHERE d.id = t.dealer_id)
  GROUP BY t.dealer_id ORDER BY t.dealer_id
`).all()) console.log(`    dealer ${r.dealer_id} is missing: ${r.receipts} receipt${r.receipts === 1 ? "" : "s"} worth ${rupees(r.rupees)}`);
const orphanNotes = db.prepare(`
  SELECT n.entity_type, n.entity_id FROM notes n
  WHERE n.entity_type = 'dealer' AND NOT EXISTS (SELECT 1 FROM dealers d WHERE d.id = n.entity_id)
  UNION ALL
  SELECT n.entity_type, n.entity_id FROM notes n
  WHERE n.entity_type = 'order' AND NOT EXISTS (SELECT 1 FROM orders o WHERE o.id = n.entity_id)
  ORDER BY 1, 2
`).all();
console.log(`  notes with no owner: ${orphanNotes.map((r) => `${r.entity_type} ${r.entity_id}`).join(" and ")}`);
console.log("");

db.exec(`
  CREATE TABLE campaigns (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
  CREATE TABLE sms_log (id INTEGER PRIMARY KEY, campaign_id INTEGER NOT NULL REFERENCES campaigns (id) ON DELETE CASCADE);
  CREATE INDEX sms_log_campaign ON sms_log (campaign_id);
  INSERT INTO campaigns VALUES (5, 'Monsoon soybean offer');
`);
db.exec("BEGIN");
const addSms = db.prepare("INSERT INTO sms_log (campaign_id) VALUES (5)");
for (let i = 0; i < 12000; i++) addSms.run();
db.exec("COMMIT");
console.log("6. Purge the children in batches before removing the parent");
console.log(`  one DELETE of campaign 5 would remove ${n(count("sms_log") + 1)} rows in one transaction`);
const batch = db.prepare("DELETE FROM sms_log WHERE id IN (SELECT id FROM sms_log WHERE campaign_id = 5 ORDER BY id LIMIT 5000)");
for (let b = 1; ; b++) {
  const gone = Number(batch.run().changes);
  console.log(`    batch ${b} removed ${n(gone)}${gone === 0 ? " so the loop stops" : ""}`);
  if (gone === 0) break;
}
console.log(`  then campaign 5: ${run("DELETE FROM campaigns WHERE id = 5")}`);
```

Save the file as referential_integrity.mjs and run `node referential_integrity.mjs` in a terminal.

```plaintext
1. The five actions on one schema
  remove rep 2 with SET NULL: saved (1 row reported)
    now dealer 1 has rep 1 and dealer 2 has rep NULL and dealer 3 has rep NULL
  remove the Bhokardan depot with SET DEFAULT: saved (1 row reported)
    now dealer 1 uses depot 2 and dealer 2 uses depot 1 and dealer 3 uses depot 1
  remove the main depot that is the default: refused (FOREIGN KEY constraint failed)
  remove draft order 103 with CASCADE: saved (1 row reported)
    lines left for order 103: 0 of 3
  remove dealer 1 who has an order with RESTRICT: refused (FOREIGN KEY constraint failed)
  rename SKU SOY335 to SOY335N with ON UPDATE CASCADE: saved (1 row reported)
    lines now naming SOY335N: 2
  remove rep 3 whose visits are NOT NULL with SET NULL: refused (NOT NULL constraint failed: visits.rep_id)

2. RESTRICT and NO ACTION when the key is deferred
  RESTRICT: delete dealer 9 first: refused (FOREIGN KEY constraint failed) so the merge rolls back
  NO ACTION: delete dealer 9 first: allowed for now
  NO ACTION: move its 2 orders to dealer 4: allowed for now
  NO ACTION: COMMIT: saved and dealer 4 now has 3 orders
  NO ACTION and no move: delete dealer 9 first: allowed for now
  NO ACTION and no move: COMMIT: refused (FOREIGN KEY constraint failed) and ROLLBACK keeps dealer 9 with 2 orders

3. One delete in the old schema where every key cascades
  DELETE FROM o_dealers WHERE id = 7: saved (1 row reported)
    o_documents     lost   4 rows
    o_orders        lost 140 rows
    o_lines         lost 700 rows
    o_invoices      lost 140 rows
    o_payments      lost 128 rows
    o_credit_notes  lost   9 rows
  rows removed for one dealer row: 1,122
  unpaid dues that left the books with them: ₹4,32,000

4. Close a dealer instead of deleting it
  close dealer 2: saved (1 row reported)
  active dealers: 2 of 3 and dealer 2 still owns 1 order
  new order for closed dealer 2: refused (dealer is closed)
  new order for open dealer 3: saved (1 row reported)

5. Orphan reports for tables with no foreign key
  tally_receipts holds 10 rows
    dealer 7 is missing: 2 receipts worth ₹64,000
    dealer 88 is missing: 1 receipt worth ₹9,500
  notes with no owner: dealer 7 and order 103

6. Purge the children in batches before removing the parent
  one DELETE of campaign 5 would remove 12,001 rows in one transaction
    batch 1 removed 5,000
    batch 2 removed 5,000
    batch 3 removed 2,000
    batch 4 removed 0 so the loop stops
  then campaign 5: saved (1 row reported)
```

Here is what each part of the code does.

1. **dealers and orders and order_lines.** Every action plus visits pairing SET NULL with NOT NULL.
2. **merge.** Fresh tables with a deferred key and the merge steps in one transaction.
3. **The o_ tables.** The old schema where every key cascades.
4. **active_dealers and orders_dealer_open.** A soft delete with a view and a trigger for closed dealers.
5. **tally_receipts and notes.** Tables with no key and their orphan reports.
6. **batch.** Removes 5,000 log rows at a time before the campaign goes.

Every cascading statement reported one row. Dealer 7 took 1,122 rows and ₹4,32,000 of dues with it. Deferred NO ACTION let the merge finish and still caught the version that forgot to move orders.

Try these changes yourself.

1. Change orders to CASCADE and remove dealer 1 again.
2. Give the main depot another id and see what SET DEFAULT does now.
3. Make o_payments RESTRICT and run the dealer 7 removal again.

---

## 12. Common Mistakes

These turn up in schema reviews and incident reports.

- Writing CASCADE on every key so delete buttons never fail.
- Letting a cascade path reach invoices or audit logs.
- Removing the fallback row that SET DEFAULT relies on.
- Trusting the affected row count after a cascade.
- Deleting a million children in one statement during business hours.

---

## 13. Interview Questions

These come up in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| What is referential integrity? | Every non NULL foreign key value matches an existing parent row. |
| How do RESTRICT and NO ACTION differ? | RESTRICT refuses at once. NO ACTION checks at statement end and can be deferred to COMMIT. |
| When is CASCADE right? | When the parent owns the child such as order lines. |
| Why soft delete customers? | Orders and invoices must keep pointing at a real customer for tax and audit. |
| How do you keep integrity across microservices? | Ids and outbox events and idempotent consumers and a reconciliation job. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Referential integrity means every reference points at a real row.
- RESTRICT checks at once and NO ACTION can wait until COMMIT.
- Cascade only into rows the parent owns and list every chain.
- Close customers and products instead of deleting them.
- Orphan reports and events stand in for keys you cannot declare.
- Purge big children in batches before the parent.

This completes Module 3. The next lesson **Data Redundancy** starts Module 4 on normalization by showing what goes wrong when one fact is stored in many places.
