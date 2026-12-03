# Naming Conventions

*Database Design › Database Schema Design*

Source: https://algorithmxlr8.io/database-design/naming-conventions

A database outlives the people who designed it. Several teams write to the same tables and every new hire reads names someone else chose years ago. When each team names things its own way a reader must open old code to learn what `amt` holds. A naming convention is a written agreement that ends those questions. Tables and Columns gave four quick rules and this lesson grows them into a full standard that a script can enforce.

![Six parts of a naming standard covering tables and keys and flags and time and money and constraints. A catalog check runs on every pull request](../images/naming-conventions/overview.png)

*One standard for every name in the database.*

This lesson covers letter case and table and key and column names. It names constraints and indexes and views and checks all of it in CI. A story from Bhiwadi shows a rebate paid on returned goods because two columns hid their units. The demo flags bad names from the SQLite catalog.

---

## 1. Understanding the Words

These terms come up whenever a team writes its naming standard.

| Term | Meaning |
|---|---|
| Identifier | The name of a table or column or constraint or index |
| Case folding | Changing an unquoted name to one letter case before looking it up |
| Quoted identifier | A name in double quotes that keeps its exact letters |
| Reserved word | A word the SQL grammar owns such as ORDER or GROUP |
| System catalog | Tables that describe every object such as information_schema |
| Schema linter | A script that reports names that break the rules |

> 💡 **Think of It Like This**
> 
> Think about the strip of tablets you buy at any chemist. Every strip prints the salt name first and the strength with its unit like 500 mg. Batch number and MFG and EXP dates sit in fixed places with fixed labels.
> 
> A chemist in one state reads a strip packed in another in seconds. Labelling rules are written down and an inspector checks them.
> 
> **The salt name is a clear column name and the strength with its unit is amount_paise. MFG and EXP are fixed suffixes like _at and _on. A batch number is a constraint name that points to the source of a problem. Printed rules are your written standard and the inspector is the linter.**

---

## 2. Why One Written Standard Matters

A name is cheap to choose and very costly to change.

- **Names are copied everywhere.** Queries and ORM models and dashboards and pipelines all hold them so a rename means finding every copy.
- **Teams read each other's tables.** A name only its author understands slows every reader.
- **Mixed styles cause bugs.** When the dealer key is dlr in one table and dealer_code in another people join on the wrong column.
- **Reviews get shorter.** A reviewer points to a rule instead of arguing about taste.

Keep the standard as one or two pages next to the migrations. List each rule with a good and a bad example plus a short list of approved abbreviations.

---

## 3. Letter Case and snake_case

Databases treat capital letters in names differently and most quoting pain starts here.

| Database | Unquoted Names |
|---|---|
| PostgreSQL | Folded to lower case letters |
| Oracle | Folded to capital letters |
| MySQL | Table names follow the file system so Linux treats Orders and orders as two tables |
| SQL Server and SQLite | Matched without regard to letter case on a default setup |

Some ORMs create tables from class names and quote them. In PostgreSQL that choice follows the table forever.

```sql
CREATE TABLE "DealerOrders" ("OrderId" BIGINT PRIMARY KEY);

SELECT OrderId FROM DealerOrders;
```

```plaintext
ERROR:  relation "dealerorders" does not exist
```

![DealerOrders made in quotes fails when queried bare and needs quotes forever while dealer_orders works either way](../images/naming-conventions/quoting.png)

*Capital letters turn into a quoting tax.*

So the first rule is lower case letters and digits joined by _ with a letter at the start. Watch length too. PostgreSQL cuts names past 63 bytes with only a NOTICE so two long constraint names can clash. MySQL stops at 64 characters.

---

## 4. Singular or Plural Tables

Both styles have strong supporters. The only wrong choice is a mix.

- **Plural Names**: A table holds many rows so FROM orders reads like English. It also dodges reserved words since order and user are taken while orders and users are free.
- **Singular Names**: A table names one kind of thing so it matches the Order class in code. It avoids odd pairs like person and people.

This course picks plural for the reserved word reason. Columns stay singular because each holds one value.

- Pluralise only the last word so order_lines and never orders_lines.
- No tbl_ prefix because the catalog already knows it is a table.
- Write irregular plurals into the standard so nobody types categorys.

---

## 5. Primary Keys and Foreign Key Columns

Key names decide how every join reads.

- **id in Every Table**: Short and the default in most ORMs. Joins read `orders.dealer_id = dealers.id`. The risk is `orders.id = dealers.id` which runs and returns nonsense.
- **table_id in Every Table**: dealers.dealer_id matches orders.dealer_id so joins can say `USING (dealer_id)`. One name means one thing everywhere but most ORMs need a setting.

Pick one for the whole database. This standard uses id because most frameworks expect it. The foreign key rule must never vary.

- A foreign key column is the singular of the table it points to plus _id.
- When two columns point to one table put a role in front as below.
- A self reference names its role too such as parent_category_id.
- A dealer_code that is really an id misleads every reader.

```sql
CREATE TABLE stock_transfers (
  id                  BIGINT GENERATED ALWAYS AS IDENTITY,
  from_warehouse_id   BIGINT NOT NULL,
  to_warehouse_id     BIGINT NOT NULL,
  approved_by_user_id BIGINT,
  quantity            INTEGER NOT NULL,
  transferred_at      TIMESTAMPTZ NOT NULL
);
```

---

## 6. Columns That Say What They Hold

A good column name answers two questions without a comment. What is it and in what unit?

| Kind | Pattern | Examples |
|---|---|---|
| Yes or no flag | is_ or has_ or can_ | `is_active` and `has_gstin` |
| Moment in time | ends in _at | `created_at` and `dispatched_at` |
| Calendar day | ends in _on | `ordered_on` and `due_on` |
| Money | the unit at the end | `total_paise` and `fee_usd_cents` |
| Other measures | the unit at the end | `weight_g` and `timeout_ms` |

- **Flags ask a positive question.** `is_hidden = false` is a double negative in every WHERE clause.
- **_at means a moment and _on means a day.** A reader knows dispatched_at needs a time zone while due_on does not.
- **Spell words out.** amt and qty and cust are private to whoever typed them. Keep an approved list such as id and gstin and sku.
- **No reserved words or type names.** order and desc fail or need quotes. date works in PostgreSQL yet reads badly in `WHERE date > DATE '2026-07-01'` so say ordered_on.

Reserved lists grow with new versions. MySQL 8.0 reserved rank and groups and window so tables and columns with those names broke on upgrade.

---

## 7. Naming Constraints and Indexes

Constraint names appear in error messages and in migrations. Leave them to the database and both get hard to read.

| Database | Default Names |
|---|---|
| PostgreSQL | `orders_pkey` and `orders_dealer_id_fkey` |
| MySQL | `orders_ibfk_1` and `orders_chk_1` |
| SQL Server | `PK__orders__3213E83F` with a tail that differs per database |

PostgreSQL defaults keep the old table name after a rename. MySQL numbers say nothing. SQL Server tails differ so a migration that drops a constraint by name works in staging and fails in production.

| Object | Pattern | Example |
|---|---|---|
| Primary key | pk_{table} | `pk_orders` |
| Foreign key | fk_{table}_{column} | `fk_orders_dealer_id` |
| Unique | uq_{table}_{columns} | `uq_dealers_gstin` |
| Check | ck_{table}_{rule} | `ck_orders_total_paise_positive` |
| Index | idx_{table}_{columns} | `idx_orders_dealer_id_ordered_on` |

![A constraint name split into the kind of rule and the table it guards and the columns it covers. A default like orders_ibfk_1 tells you none of this](../images/naming-conventions/anatomy.png)

*Each part of the name answers one question.*

```sql
CREATE TABLE orders (
  id          BIGINT GENERATED ALWAYS AS IDENTITY,
  dealer_id   BIGINT NOT NULL,
  total_paise BIGINT NOT NULL,
  ordered_on  DATE   NOT NULL,
  CONSTRAINT pk_orders PRIMARY KEY (id),
  CONSTRAINT fk_orders_dealer_id FOREIGN KEY (dealer_id) REFERENCES dealers (id),
  CONSTRAINT ck_orders_total_paise_positive CHECK (total_paise > 0)
);

CREATE INDEX idx_orders_dealer_id_ordered_on ON orders (dealer_id, ordered_on);
```

```plaintext
ERROR:  insert or update on table "orders" violates foreign key constraint "fk_orders_dealer_id"
DETAIL:  Key (dealer_id)=(9041) is not present in table "dealers".
```

The app can map each constraint name to a sentence a user understands. A clash on `uq_dealers_gstin` becomes a message that the GSTIN is already registered.

Put the table in index names too. PostgreSQL shares one namespace for tables and indexes in a schema so two tables cannot both own idx_created_at.

> **Golden Rule**
> 
> Name every constraint and index yourself with a fixed prefix and the table name. The error then says what failed and where.

---

## 8. Junction Tables and Views and Schemas

A few objects need their own small rules.

- **Junction tables.** Join both names with the first one singular such as dealer_rebate_schemes. A real business name like enrolments is better when one exists.
- **Views.** Name a view for what it returns such as active_dealers. Some teams add v_ so nobody writes to it. A view standing in for a renamed table keeps the old name.
- **Materialized views.** An mv_ prefix warns that the rows may be stale.
- **Schemas.** One short word per business area such as billing. Schema Organization later in this module goes further.

---

## 9. Enforcing the Standard

A rule nobody checks fades within a quarter. Put the check where every change already passes.

1. Add names to the review checklist for every migration.
2. Run a catalog check in CI after applying all migrations to an empty database.
3. Keep a baseline of old problems so only new names fail. Shrink it as tables get renamed.
4. A PostgreSQL event trigger on ddl_command_end can even reject a bad name at once.

```sql
SELECT table_name, column_name
FROM information_schema.columns
WHERE table_schema = 'billing'
  AND (column_name !~ '^[a-z][a-z0-9_]*$'
    OR (data_type = 'boolean' AND column_name !~ '^(is|has|can)_')
    OR (data_type = 'timestamp with time zone' AND column_name !~ '_at$'));

SELECT conrelid::regclass AS table_name, conname
FROM pg_constraint
WHERE connamespace = 'billing'::regnamespace
  AND contype IN ('p', 'f', 'u', 'c')
  AND conname !~ '^(pk|fk|uq|ck)_';
```

![CI applies the migrations to an empty database and a script reads the catalog. Problems missing from the baseline block the merge with the exact name](../images/naming-conventions/ci-check.png)

*The catalog is the truth after every migration.*

> **Golden Rule**
> 
> Write the standard down and let a script check it on every pull request. A rule that lives in one senior engineer's head leaves with that engineer.

---

## 10. A Real Story: The Rebate Paid on Returned Goods

Bhiwadi in Alwar district of Rajasthan sits on the Haryana border and is packed with factories that serve the Delhi market.

An appliance maker there sells mixer grinders through 1,150 dealers across north India. Owner Bhupendra Pareek pays each dealer a 2 percent quarterly rebate on orders minus returns. Three teams share one PostgreSQL database. The app team kept order value in paise in a column called total. The warehouse team stored returns as amt in rupees.

In April 2026 a new analyst wrote the rebate query. The app code showed that total held paise and nothing said amt held rupees so she divided both by 100. Returns of ₹1.42 crore for the quarter counted as ₹1.42 lakh. Returns were only 3 percent of sales so nobody noticed.

![orders.total held paise and returns.amt held rupees. Dividing both by 100 read ₹1.42 crore of returns as ₹1.42 lakh and paid ₹2.81 lakh of extra rebate](../images/naming-conventions/story.png)

*Two columns that hid their units.*

In July the accounts head found rebates ₹2.81 lakh too high and one dealer alone ₹9,400 over. Bhupendra asked developer Surbhi Jangid how a column could hide its unit. She found 41 money columns across 64 tables and nine stored rupees with no hint in the name.

> 💡 **Step by Step**
> 
> - She fixed the query that day and the extra was adjusted against the next quarter.
> - She wrote a two page naming standard and the three team leads signed it in one meeting.
> - Each rupee column got a paise twin filled with the value times 100 and the old columns were dropped a month later.
> - Constraints and indexes were renamed to the prefix patterns.
> - A CI job ran catalog queries after every migration against a baseline of 212 old problems.
> - Any new name that broke the standard now blocked the merge.

The next quarter's rebate matched the ledger to the rupee. By October the baseline was down to 74.

---

## 11. Check a Schema Against the Standard in SQLite

This demo checks the old dealer schema from the story through the SQLite catalog. A new column is checked against a baseline. Then the clean schema passes and a named CHECK becomes a message for a clerk.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const RESERVED = new Set(["order", "group", "user", "table", "desc", "key", "limit", "rank", "window", "date", "time", "timestamp", "text"]);
const ABBREVIATIONS = new Set(["amt", "qty", "dt", "dlr", "cust", "nm", "no", "ret", "txn"]);
const VAGUE = new Set(["rate", "value", "data", "info", "flag", "misc"]);
const SNAKE = /^[a-z][a-z0-9]*(_[a-z0-9]+)*$/;
const PREFIX = { "PRIMARY KEY": "pk", "FOREIGN KEY": "fk", REFERENCES: "fk", UNIQUE: "uq", CHECK: "ck" };
const singular = (name) => name.toLowerCase().replace(/ies$/, "y").replace(/s$/, "");
const count = (text, re) => (text.match(re) ?? []).length;

const lint = (db) => {
  const found = [];
  const flag = (where, rule) => found.push(`${where}|${rule}`);
  const tables = db.prepare("SELECT name, sql FROM sqlite_schema WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY name").all();
  for (const t of tables) {
    if (!SNAKE.test(t.name)) flag(t.name, "table is not snake_case");
    else if (!t.name.endsWith("s")) flag(t.name, "table is not plural");
    const cols = db.prepare("SELECT name, type, pk FROM pragma_table_info(?) ORDER BY cid").all(t.name);
    const keyCols = cols.filter((c) => c.pk > 0);
    for (const c of cols) {
      const where = `${t.name}.${c.name}`;
      const words = c.name.toLowerCase().split("_");
      if (!SNAKE.test(c.name)) flag(where, "column is not snake_case");
      if (RESERVED.has(c.name.toLowerCase())) flag(where, "reserved word or type name");
      for (const w of words) if (ABBREVIATIONS.has(w)) flag(where, `private abbreviation ${w}`);
      for (const w of words) if (VAGUE.has(w)) flag(where, `vague word ${w} with no unit`);
      if (keyCols.length === 1 && c.pk && c.name !== "id") flag(where, "primary key is not id");
      if (c.type === "BOOLEAN" && !/^(is|has|can)_/.test(c.name)) flag(where, "flag needs is_ or has_ or can_");
      if (c.type === "TIMESTAMP" && !c.name.endsWith("_at")) flag(where, "moment needs _at");
      if (c.type === "DATE" && !/_(on|date)$/.test(c.name)) flag(where, "day needs _on");
      if (/amount|total|price|amt/.test(c.name.toLowerCase()) && !c.name.endsWith("_paise")) flag(where, "money needs _paise");
    }
    for (const fk of db.prepare(`SELECT "from" AS col, "table" AS ref FROM pragma_foreign_key_list(?) ORDER BY id`).all(t.name)) {
      const want = `${singular(fk.ref)}_id`;
      if (!fk.col.endsWith(want)) flag(`${t.name}.${fk.col}`, `key to ${fk.ref} needs ${want}`);
    }
    const sql = t.sql.replace(/FOREIGN KEY\s*\([^)]*\)\s*REFERENCES/gi, "REFERENCES");
    const named = [...sql.matchAll(/CONSTRAINT\s+(\w+)\s+(PRIMARY KEY|REFERENCES|UNIQUE|CHECK)/gi)];
    const total = count(sql, /\bPRIMARY KEY\b/gi) + count(sql, /\bREFERENCES\b/gi) + count(sql, /\bUNIQUE\b/gi) + count(sql, /\bCHECK\s*\(/gi);
    if (total > named.length) flag(t.name, `unnamed constraints ${total - named.length}`);
    for (const [, name, kind] of named) {
      const want = `${PREFIX[kind.toUpperCase()]}_${t.name}`;
      if (!name.startsWith(want)) flag(name, `constraint needs ${want}`);
    }
  }
  const indexes = db.prepare("SELECT name, tbl_name, sql FROM sqlite_schema WHERE type = 'index' AND sql IS NOT NULL ORDER BY name").all();
  for (const i of indexes) {
    const want = `${/^CREATE UNIQUE/i.test(i.sql) ? "uq" : "idx"}_${i.tbl_name}_`;
    if (!i.name.startsWith(want)) flag(i.name, `index needs ${want}`);
  }
  return found;
};

const show = (lines, indent) => {
  const byName = new Map();
  for (const line of lines) {
    const [where, rule] = line.split("|");
    byName.set(where, [...(byName.get(where) ?? []), rule]);
  }
  for (const [where, rules] of byName) console.log(`${indent}${where.padEnd(18)} ${rules.join("; ")}`);
};

const tryInsert = (db, sql) => {
  try {
    db.exec(sql);
    return "saved";
  } catch (err) {
    return err.message;
  }
};

const legacy = new DatabaseSync(":memory:");
legacy.exec("PRAGMA foreign_keys = ON");
legacy.exec(`
  CREATE TABLE Dealer (
    DealerID   INTEGER PRIMARY KEY,
    DealerName TEXT    NOT NULL,
    gstin      TEXT    NOT NULL,
    active     BOOLEAN NOT NULL DEFAULT 1
  );
  CREATE TABLE orders (
    id    INTEGER PRIMARY KEY,
    dlr   INTEGER NOT NULL REFERENCES Dealer (DealerID),
    total INTEGER NOT NULL CHECK (total > 0),
    date  DATE    NOT NULL
  );
  CREATE TABLE returns (
    id       INTEGER PRIMARY KEY,
    order_no INTEGER NOT NULL REFERENCES orders (id),
    amt      INTEGER NOT NULL CHECK (amt > 0),
    ret_on   DATE    NOT NULL
  );
  CREATE TABLE scheme (
    id     INTEGER PRIMARY KEY,
    "desc" TEXT    NOT NULL,
    rate   NUMERIC NOT NULL
  );
  CREATE UNIQUE INDEX dealer_gst ON Dealer (gstin);
  CREATE INDEX orders_idx1 ON orders (dlr, date);
`);

const baseline = lint(legacy);
console.log("Part 1: the old schema checked against the standard");
show(baseline, "  ");
console.log(`  ${baseline.length} problems`);
console.log("");

console.log("Part 2: a pull request on the old schema");
console.log(`  baseline file holds ${baseline.length} known problems`);
legacy.exec("ALTER TABLE orders ADD COLUMN Paid BOOLEAN NOT NULL DEFAULT 0");
let fresh = lint(legacy).filter((line) => !baseline.includes(line));
console.log("  first try adds the column Paid");
show(fresh, "    new ");
console.log(`  check result: ${fresh.length ? "blocked" : "passed"}`);
legacy.exec("ALTER TABLE orders DROP COLUMN Paid");
legacy.exec("ALTER TABLE orders ADD COLUMN is_paid BOOLEAN NOT NULL DEFAULT 0");
fresh = lint(legacy).filter((line) => !baseline.includes(line));
console.log("  second try adds the column is_paid");
console.log(`  new problems: ${fresh.length}`);
console.log(`  check result: ${fresh.length ? "blocked" : "passed"}`);
console.log("");

const clean = new DatabaseSync(":memory:");
clean.exec("PRAGMA foreign_keys = ON");
clean.exec(`
  CREATE TABLE dealers (
    id        INTEGER CONSTRAINT pk_dealers PRIMARY KEY,
    firm_name TEXT    NOT NULL,
    gstin     TEXT    NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT 1
  );
  CREATE TABLE orders (
    id          INTEGER CONSTRAINT pk_orders PRIMARY KEY,
    dealer_id   INTEGER NOT NULL CONSTRAINT fk_orders_dealer_id REFERENCES dealers (id),
    total_paise INTEGER NOT NULL CONSTRAINT ck_orders_total_paise_positive CHECK (total_paise > 0),
    ordered_on  DATE    NOT NULL,
    is_paid     BOOLEAN NOT NULL DEFAULT 0
  );
  CREATE TABLE sales_returns (
    id           INTEGER CONSTRAINT pk_sales_returns PRIMARY KEY,
    order_id     INTEGER NOT NULL CONSTRAINT fk_sales_returns_order_id REFERENCES orders (id),
    amount_paise INTEGER NOT NULL CONSTRAINT ck_sales_returns_amount_paise_positive CHECK (amount_paise > 0),
    returned_on  DATE    NOT NULL
  );
  CREATE TABLE rebate_schemes (
    id             INTEGER CONSTRAINT pk_rebate_schemes PRIMARY KEY,
    title          TEXT    NOT NULL,
    rebate_percent NUMERIC NOT NULL CONSTRAINT ck_rebate_schemes_rebate_percent_range CHECK (rebate_percent BETWEEN 0 AND 10)
  );
  CREATE TABLE dealer_rebate_schemes (
    dealer_id        INTEGER NOT NULL CONSTRAINT fk_dealer_rebate_schemes_dealer_id REFERENCES dealers (id),
    rebate_scheme_id INTEGER NOT NULL CONSTRAINT fk_dealer_rebate_schemes_rebate_scheme_id REFERENCES rebate_schemes (id),
    CONSTRAINT pk_dealer_rebate_schemes PRIMARY KEY (dealer_id, rebate_scheme_id)
  );
  CREATE UNIQUE INDEX uq_dealers_gstin ON dealers (gstin);
  CREATE INDEX idx_orders_dealer_id_ordered_on ON orders (dealer_id, ordered_on);
`);

const after = lint(clean);
console.log("Part 3: the same tables under the standard");
for (const t of clean.prepare("SELECT name FROM sqlite_schema WHERE type = 'table' ORDER BY name").all()) {
  const cols = clean.prepare("SELECT name FROM pragma_table_info(?) ORDER BY cid").all(t.name).map((c) => c.name);
  console.log(`  ${t.name.padEnd(22)} ${cols.join(" ")}`);
}
console.log(`  ${after.length} problems`);
console.log("");

const MESSAGES = {
  ck_sales_returns_amount_paise_positive: "A return must be worth more than zero",
  ck_orders_total_paise_positive: "An order total must be more than zero",
};
legacy.exec("INSERT INTO Dealer VALUES (1, 'Pareek Electricals Rewari', '06ABCDE1234F1Z5', 1)");
legacy.exec("INSERT INTO orders (id, dlr, total, date) VALUES (1, 1, 4560000, '2026-07-04')");
clean.exec("INSERT INTO dealers VALUES (1, 'Pareek Electricals Rewari', '06ABCDE1234F1Z5', 1)");
clean.exec("INSERT INTO orders VALUES (1, 1, 4560000, '2026-07-04', 1)");
const oldError = tryInsert(legacy, "INSERT INTO returns VALUES (1, 1, 0, '2026-07-20')");
const newError = tryInsert(clean, "INSERT INTO sales_returns VALUES (1, 1, 0, '2026-07-20')");
const name = newError.match(/failed: (\w+)$/)?.[1];
console.log("Part 4: a return of zero rupees");
console.log(`  old schema error: ${oldError}`);
console.log(`  new schema error: ${newError}`);
console.log(`  constraint name read from the error: ${name}`);
console.log(`  message shown to the clerk: ${MESSAGES[name]}`);
console.log(`  unknown order on the new schema: ${tryInsert(clean, "INSERT INTO sales_returns VALUES (2, 99, 5000, '2026-07-20')")}`);
```

Save the file as naming_check.mjs and run `node naming_check.mjs` in a terminal.

```plaintext
Part 1: the old schema checked against the standard
  Dealer             table is not snake_case; unnamed constraints 1
  Dealer.DealerID    column is not snake_case; primary key is not id
  Dealer.DealerName  column is not snake_case
  Dealer.active      flag needs is_ or has_ or can_
  orders.dlr         private abbreviation dlr; key to Dealer needs dealer_id
  orders.total       money needs _paise
  orders.date        reserved word or type name; day needs _on
  orders             unnamed constraints 3
  returns.order_no   private abbreviation no; key to orders needs order_id
  returns.amt        private abbreviation amt; money needs _paise
  returns.ret_on     private abbreviation ret
  returns            unnamed constraints 3
  scheme             table is not plural; unnamed constraints 1
  scheme.desc        reserved word or type name
  scheme.rate        vague word rate with no unit
  dealer_gst         index needs uq_Dealer_
  orders_idx1        index needs idx_orders_
  24 problems

Part 2: a pull request on the old schema
  baseline file holds 24 known problems
  first try adds the column Paid
    new orders.Paid        column is not snake_case; flag needs is_ or has_ or can_
  check result: blocked
  second try adds the column is_paid
  new problems: 0
  check result: passed

Part 3: the same tables under the standard
  dealer_rebate_schemes  dealer_id rebate_scheme_id
  dealers                id firm_name gstin is_active
  orders                 id dealer_id total_paise ordered_on is_paid
  rebate_schemes         id title rebate_percent
  sales_returns          id order_id amount_paise returned_on
  0 problems

Part 4: a return of zero rupees
  old schema error: CHECK constraint failed: amt > 0
  new schema error: CHECK constraint failed: ck_sales_returns_amount_paise_positive
  constraint name read from the error: ck_sales_returns_amount_paise_positive
  message shown to the clerk: A return must be worth more than zero
  unknown order on the new schema: FOREIGN KEY constraint failed
```

Here is what each part of the code does.

1. **lint.** Reads sqlite_schema and pragma_table_info and tests each name and suffix.
2. **pragma_foreign_key_list.** Gives each key column and the table it points to.
3. **The constraint count.** SQLite has no constraint catalog so names come from the CREATE TABLE text.
4. **baseline.** Stores old problems so only new ones block a change.
5. **MESSAGES.** Maps a constraint name to a sentence a clerk can act on.

A check that failed on all 24 old problems would never be switched on. The baseline blocks Paid and passes is_paid. SQLite names nothing in a foreign key error where PostgreSQL would print fk_sales_returns_order_id.

Try these changes yourself.

1. Add a column called rank to rebate_schemes and see which rule fires.
2. Rename the orders index to orders_by_day and run the check again.
3. Add a rule that flags any name longer than 63 characters as PostgreSQL would cut it.

---

## 12. Common Mistakes

These show up in schemas that grew without a standard.

- Mixing plural and singular table names in one schema.
- Creating tables with capital letters inside quotes.
- Leaving constraint and index names to the database.
- Money and time columns with no unit or suffix.
- Abbreviations that only their author can read.
- A standard that lives in someone's head instead of a CI check.

---

## 13. Interview Questions

These come up in schema design rounds and code review discussions.

| Question | Short Answer |
|---|---|
| Why use snake_case in PostgreSQL? | Unquoted names fold to lower case so capital letters force quotes forever. |
| Singular or plural table names? | Either works if it is enforced. Plural avoids reserved words like order and user. |
| How should a foreign key column be named? | Singular of the referenced table plus _id with a role in front when needed. |
| Why name constraints yourself? | Errors and migrations use the name so a pattern says what failed. |
| How do you name flags and time columns? | Flags start with is_ or has_. Moments end in _at and days in _on. |
| How do you enforce a naming standard? | Query the catalog in CI after migrations and fail on anything not in the baseline. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Keep one written standard beside the migrations.
- Use lower case snake_case and plural tables with no reserved words.
- Primary keys are id and foreign keys are the singular table plus _id.
- Flags are questions and _at marks moments and _on marks days and money carries its unit.
- Name constraints and indexes with pk_ and fk_ and uq_ and ck_ and idx_.
- Check names from the catalog in CI against a baseline.

The next lesson **Data Types** picks the right type behind each of these names so every _at and _paise column holds exactly what it promises.
