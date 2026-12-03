# Database Constraints

*Database Design › Data Modeling*

Source: https://algorithmxlr8.io/database-design/database-constraints

A schema is a promise about what the data will never contain. Constraints write that promise into the database so it holds. They refuse a weight of 936 kg and a lot sent twice and a farmer who does not exist. They refuse it from every app and script and SQL console.

![Data type and NOT NULL and DEFAULT look at one value. CHECK looks at one row. PRIMARY KEY and UNIQUE and EXCLUDE look at other rows. FOREIGN KEY looks at another table. Wider rules need a trigger or a transaction or app code](../images/database-constraints/overview.png)

*How far a constraint can see decides what it can promise.*

This lesson covers every constraint type at a design level and what each one can see. It explains column and table level syntax and naming. It adds rules to a table that already holds bad rows and explains deferrable checks. A story from Ramanagara shows rules that lived only in app code.

---

## 1. Understanding the Words

These words come up whenever people talk about rules in a schema.

| Term | Meaning |
|---|---|
| Constraint | A rule the database checks on every insert and update |
| Column level | A rule written next to one column |
| Table level | A rule written after the columns that can cover several |
| NOT VALID | A PostgreSQL option that checks new rows now and old rows later |
| Deferrable | A rule that can wait until COMMIT to be checked |

> 💡 **Think of It Like This**
> 
> Think about the voter list. The form has one box per letter and fixed boxes for your date of birth. Name and address must be filled or the form comes back. Nationality is printed as Indian and you must be 18. You are also linked to a polling station that really exists.
> 
> Each voter gets an EPIC number that no other card shares and a person may appear only once on the whole roll. The booth level officer checks forms from his own area. He cannot see an applicant still listed in the city she left.
> 
> **Letter boxes are data types and required fields are NOT NULL. Printed nationality is a DEFAULT and the age rule is a CHECK. A link to a real polling station is a FOREIGN KEY. The EPIC number is the PRIMARY KEY and one entry per person is UNIQUE. Your app code is the booth officer and the database is the check across the whole roll.**

---

## 2. Every Constraint in One Place

Module 1 put keys and the integrity rules in one table. Here is the whole toolbox with the question each rule asks about a new row.

| Constraint | Question It Answers | Example |
|---|---|---|
| Data type | Is this the right kind of value? | weight_kg NUMERIC(6,1) |
| NOT NULL | Is a value present? | grade NOT NULL |
| DEFAULT | What goes in when nothing is sent? | status DEFAULT 'unpaid' |
| CHECK | Does this row make sense on its own? | weight_kg <= 500 |
| UNIQUE | Has another row used this value? | One lot number per point per day |
| PRIMARY KEY | Which value names this row for good? | id |
| FOREIGN KEY | Does the row it points to exist? | farmer_id REFERENCES farmers |
| EXCLUDE | Does this row clash with another row? | Van bookings that overlap |

DEFAULT never refuses anything but it lives in CREATE TABLE so it is listed here. This is the lots table from the story with every rule named.

```sql
CREATE TABLE lots (
  id        BIGINT       GENERATED ALWAYS AS IDENTITY,
  point     TEXT         NOT NULL,
  lot_no    INTEGER      NOT NULL,
  lot_date  DATE         NOT NULL,
  farmer_id BIGINT       NOT NULL,
  weight_kg NUMERIC(6,1) NOT NULL,
  grade     CHAR(1)      NOT NULL,
  status    TEXT         NOT NULL DEFAULT 'unpaid',
  CONSTRAINT lots_pk            PRIMARY KEY (id),
  CONSTRAINT lot_once_per_point UNIQUE (point, lot_date, lot_no),
  CONSTRAINT lot_farmer_fk      FOREIGN KEY (farmer_id) REFERENCES farmers (id),
  CONSTRAINT lot_weight_range   CHECK (weight_kg > 0 AND weight_kg <= 500),
  CONSTRAINT lot_grade_valid    CHECK (grade IN ('A', 'B', 'C'))
);
```

Module 3 gives keys and UNIQUE and CHECK and referential integrity a lesson each. Here you only need what each one guarantees.

---

## 3. Data Types Are the First Constraint

Before any other rule runs the column type has already refused most garbage.

- A DATE column refuses 31 June while TEXT stores it happily.
- NUMERIC(6,1) keeps weights and money exact where FLOAT may turn 0.1 plus 0.2 into 0.30000000000000004.
- INTEGER refuses the word twelve and SMALLINT stops at 32767.

SQLite is the exception. Its type affinity lets a REAL column in a normal table store the text '93,6' and SUM later reads it as 93. Add STRICT to CREATE TABLE and SQLite refuses it.

---

## 4. Rules on One Row: NOT NULL and DEFAULT and CHECK

These three look only at the row being written so they are cheap.

- **NOT NULL** says a value must be present. Make it your starting point and allow NULL only when unknown is a real state.
- **DEFAULT** fills a column the INSERT leaves out. It does not replace an explicit NULL so pair it with NOT NULL.
- **CHECK** tests a condition on the row and may compare two of its columns. It cannot read other rows or tables.

A CHECK passes when its condition is true or unknown and any comparison with NULL is unknown. So the first line below accepts a missing grade and the second refuses it.

```sql
grade TEXT CHECK (grade IN ('A', 'B', 'C'))
grade TEXT NOT NULL CHECK (grade IN ('A', 'B', 'C'))
```

MySQL before 8.0.16 parsed CHECK and ignored it. Old schemas there may hold rules that never ran.

> **Golden Rule**
> 
> A CHECK lets NULL pass. Put NOT NULL next to every CHECK unless unknown is a valid answer.

---

## 5. Rules Across Rows: Keys and UNIQUE and EXCLUDE

These rules look beyond the new row. Each leans on an index so the lookup stays fast.

| Rule | What It Guarantees | Essentials |
|---|---|---|
| UNIQUE | No other row has the same value or combination | Most databases allow many NULLs. PostgreSQL 15 added NULLS NOT DISTINCT |
| PRIMARY KEY | UNIQUE plus NOT NULL | One per table and the permanent name of the row |
| FOREIGN KEY | The parent row exists | Pick an ON DELETE action and index the child column yourself in PostgreSQL |
| EXCLUDE | No other row clashes under an operator | PostgreSQL only and common for time ranges |

`EXCLUDE USING gist (van_id WITH =, slot WITH &&)` stops two bookings of one van from overlapping once the btree_gist extension is installed.

---

## 6. Column Level or Table Level and Why Names Matter

A rule can be written in two places. The place changes what it can cover but not how it behaves.

- **Column Level**: Written right after one column such as grade TEXT NOT NULL. Short and clear but it covers only that column.
- **Table Level**: Written on its own line after the columns. Needed for a key or UNIQUE over several columns and for a CHECK that compares columns.

Every constraint has a name even if you skip it. PostgreSQL makes up names like lots_weight_kg_check that are long and tied to columns. A chosen name shows in every error.

```plaintext
ERROR:  new row for relation "lots" violates check constraint "lot_weight_range"
```

A good name tells the developer which rule failed. The app maps it to a friendly message and migrations drop or replace the rule by name.

---

## 7. Rules in the Database or Only in the App

Teams often ask why the database should repeat checks the app already does. The app is never the only writer.

![The web app and the tablet sync and an admin fixing rows by hand all pass through named constraints. Passing rows reach the lots table and failing rows get an error naming the rule](../images/database-constraints/writers.png)

*Every writer goes through the same gate.*

- **Checks in App Code**: Fast feedback and friendly messages. Can call outside services. Every app and script must repeat them and one will forget.
- **Constraints in the Database**: Run on every write from every path including imports and manual fixes. Safe when two sessions write at once.

Uniqueness shows the gap best. Two sessions can each look for lot 9 and find nothing and then both insert. Only a UNIQUE constraint makes the second one fail.

PostgreSQL returns a SQLSTATE code with the constraint name such as 23505 for UNIQUE and 23514 for CHECK. The app turns that pair into a clear message.

> **Golden Rule**
> 
> Put every rule the data must never break inside the database. Keep app checks for speed and friendly messages.

---

## 8. Adding a Constraint to a Table That Already Has Bad Data

On a live table the database checks every existing row before accepting a new rule and one bad row gets it refused. So work in this order.

1. Write the rule as a SELECT that returns the rows breaking it.
2. Fix each row or move it to a hold table for a person to check.
3. Add the constraint and let its scan pass.

On a big PostgreSQL table that scan blocks writes until it ends. NOT VALID splits the work.

```sql
ALTER TABLE lots
  ADD CONSTRAINT lot_weight_range
  CHECK (weight_kg > 0 AND weight_kg <= 500) NOT VALID;

SELECT id, weight_kg FROM lots
WHERE NOT (weight_kg > 0 AND weight_kg <= 500);

UPDATE lots SET weight_kg = weight_kg / 10
WHERE weight_kg > 500;

ALTER TABLE lots VALIDATE CONSTRAINT lot_weight_range;
```

![Clean first means fixing bad rows and then adding the rule while writes wait for its scan. NOT VALID checks new rows at once while old rows are cleaned and VALIDATE then scans with a lighter lock](../images/database-constraints/routes.png)

*Both routes end with every row checked but only one keeps writes flowing.*

NOT VALID covers CHECK and FOREIGN KEY. For UNIQUE build the index with `CREATE UNIQUE INDEX CONCURRENTLY` and attach it with `USING INDEX`. SQLite cannot add a constraint to an existing table so you copy clean rows into a new one as the demo does.

---

## 9. Deferrable Constraints

Normally a rule is checked at the end of each statement. A deferrable rule can wait until COMMIT.

It helps when rows break a rule for a moment such as a van route swapping its first two stops.

```sql
CREATE TABLE stops (
  point       TEXT PRIMARY KEY,
  route_order INTEGER NOT NULL,
  CONSTRAINT stop_order_unique UNIQUE (route_order) DEFERRABLE INITIALLY IMMEDIATE
);

BEGIN;
SET CONSTRAINTS stop_order_unique DEFERRED;
UPDATE stops SET route_order = 2 WHERE point = 'Bidadi';
UPDATE stops SET route_order = 1 WHERE point = 'Magadi';
COMMIT;
```

| Database | What Can Be Deferred |
|---|---|
| PostgreSQL | Keys and UNIQUE and EXCLUDE but never CHECK or NOT NULL |
| SQLite | FOREIGN KEY only |
| MySQL | Nothing |

Defer only where needed because the error then appears at COMMIT far from its cause.

---

## 10. A Real Story: The Lot That Weighed 936 kg

Ramanagara near Bengaluru is known as Silk City and its cocoon market is the biggest in Asia.

A farmer producer company there buys cocoon lots from about 1,100 member farmers and pays them every Friday. CEO Chandrashekar Shivanna runs it and developer Bhavya Narasimhamurthy built its office web app. Every rule lived in the form code. The PostgreSQL tables had types and primary keys and nothing more.

In June the company put tablets with digital scales at six village collection points. A vendor's sync service wrote their lots straight into the database. Some tablets had no decimal key on the weight field.

Six weeks later the payout sent ₹5,99,040 to one farmer for one lot. The scale had shown 93.6 kg but the tablet sent 936 when ₹59,904 was right at ₹640 a kg. That farmer called the same evening and returned the money.

![Sample lots. Lot 17 at P3 shows 936 with its decimal point missing. Lot 9 at P5 appears twice and lot 4 at P2 points to farmer F9104 who does not exist](../images/database-constraints/story.png)

*A few of the rows Bhavya found once she looked.*

Bhavya turned each form rule into a SELECT over the 2,300 lots synced since June. Eight more weights were above 500 kg and 41 lots were stored twice after tablets resent them. Six had unknown farmer codes and 17 had no grade. Chandrashekar held the next payout.

> 💡 **Step by Step**
> 
> - Every rule got a name such as lot_weight_range and lot_farmer_fk.
> - She added the CHECK and foreign key rules as NOT VALID so new syncs were checked at once.
> - Nine heavy weights were divided by ten after matching the scale printouts.
> - Duplicates were merged and codes and grades were fixed from paper slips.
> - She ran VALIDATE CONSTRAINT and then added the unique key and NOT NULL on grade.
> - The tablet now turns each constraint name into a line such as Weight must be 500 kg or less.

The payout went out on Monday. Over the next two months the database refused 23 bad lots from the tablets while the web app kept its own quick checks.

---

## 11. Build the Lots Table in SQLite

This demo puts every constraint on one lots table and tries a bad insert against each. It then cleans 304 old rows before copying them in and ends with a deferred foreign key.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
  PRAGMA foreign_keys = ON;
  CREATE TABLE lots_loose (weight_kg REAL);
  CREATE TABLE lots_strict (weight_kg REAL) STRICT;

  CREATE TABLE farmers (
    id   INTEGER PRIMARY KEY,
    code TEXT NOT NULL CONSTRAINT farmer_code_unique UNIQUE,
    name TEXT NOT NULL
  ) STRICT;

  CREATE TABLE lots (
    id        INTEGER PRIMARY KEY,
    point     TEXT    NOT NULL,
    lot_no    INTEGER NOT NULL,
    lot_date  TEXT    NOT NULL,
    farmer_id INTEGER NOT NULL CONSTRAINT lot_farmer_fk REFERENCES farmers(id),
    weight_kg REAL    NOT NULL CONSTRAINT lot_weight_range CHECK (weight_kg > 0 AND weight_kg <= 500),
    grade     TEXT    NOT NULL CONSTRAINT lot_grade_valid CHECK (grade IN ('A', 'B', 'C')),
    status    TEXT    NOT NULL DEFAULT 'unpaid',
    CONSTRAINT lot_once_per_point UNIQUE (point, lot_date, lot_no)
  ) STRICT;

  CREATE TABLE lots_draft (
    id    INTEGER PRIMARY KEY,
    grade TEXT CHECK (grade IN ('A', 'B', 'C'))
  ) STRICT;

  CREATE TABLE lots_old (
    id        INTEGER PRIMARY KEY,
    point     TEXT,
    lot_no    INTEGER,
    lot_date  TEXT,
    farmer_id INTEGER,
    weight_kg REAL,
    grade     TEXT
  );
  CREATE TABLE lots_hold AS SELECT * FROM lots_old WHERE 0;

  CREATE TABLE sync_lots (
    id        INTEGER PRIMARY KEY,
    farmer_id INTEGER NOT NULL REFERENCES farmers(id) DEFERRABLE INITIALLY DEFERRED,
    weight_kg REAL    NOT NULL
  ) STRICT;
`);

const one = (sql, ...params) => db.prepare(sql).get(...params);
const run = (sql, ...params) => {
  try {
    db.prepare(sql).run(...params);
    return "saved";
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const inr = (n) => new Intl.NumberFormat("en-IN").format(Math.round(n));

console.log("Data type as the first rule");
console.log(`  loose table takes '93,6': ${run("INSERT INTO lots_loose VALUES ('93,6')")} as ${one("SELECT typeof(weight_kg) AS t FROM lots_loose").t}`);
run("INSERT INTO lots_loose VALUES (12.5)");
console.log(`  SUM of '93,6' and 12.5 in the loose table: ${one("SELECT SUM(weight_kg) AS s FROM lots_loose").s}`);
console.log(`  STRICT table takes '93,6': ${run("INSERT INTO lots_strict VALUES ('93,6')")}`);
console.log("");

const addFarmer = db.prepare("INSERT INTO farmers (id, code, name) VALUES (?, ?, ?)");
for (let i = 1; i <= 40; i++) addFarmer.run(i, `F${String(i).padStart(4, "0")}`, `Farmer ${String(i).padStart(2, "0")}`);

const lot = (point, lotNo, farmer, weight, grade) =>
  run("INSERT INTO lots (point, lot_no, lot_date, farmer_id, weight_kg, grade) VALUES (?, ?, '2026-07-01', ?, ?, ?)", point, lotNo, farmer, weight, grade);

console.log("Every constraint on the lots table");
console.log(`  good lot from point P1: ${lot("P1", 1, 7, 93.6, "A")} with status ${one("SELECT status FROM lots WHERE lot_no = 1").status}`);
console.log(`  weight 936 kg: ${lot("P1", 2, 7, 936, "A")}`);
console.log(`  grade D: ${lot("P1", 3, 7, 70.5, "D")}`);
console.log(`  grade left NULL: ${lot("P1", 4, 7, 70.5, null)}`);
console.log(`  status sent as NULL: ${run("INSERT INTO lots (point, lot_no, lot_date, farmer_id, weight_kg, grade, status) VALUES ('P1', 5, '2026-07-01', 7, 70.5, 'B', NULL)")}`);
console.log(`  same lot sent again: ${lot("P1", 1, 7, 93.6, "A")}`);
console.log(`  farmer 9104 who does not exist: ${lot("P1", 6, 9104, 58.5, "B")}`);
console.log(`  farmer code F0007 added twice: ${run("INSERT INTO farmers (id, code, name) VALUES (99, 'F0007', 'Copy')")}`);
console.log("The same grade rule with no name and no NOT NULL in lots_draft");
console.log(`  grade D: ${run("INSERT INTO lots_draft (grade) VALUES ('D')")}`);
console.log(`  grade left NULL: ${run("INSERT INTO lots_draft (grade) VALUES (NULL)")}`);
console.log("");

const SLIPS = { 17: 936, 128: 712, 264: 845 };
const NO_FARMER = { 75: 9104, 212: 8312 };
const NO_GRADE = [33, 186, 290];
const RESENT = [41, 97, 150, 233];
const addOld = db.prepare("INSERT INTO lots_old (point, lot_no, lot_date, farmer_id, weight_kg, grade) VALUES (?, ?, ?, ?, ?, ?)");
const oldRow = (i) => [
  `P${1 + (i % 6)}`,
  i,
  `2026-06-${String(1 + (i % 28)).padStart(2, "0")}`,
  NO_FARMER[i] ?? 1 + ((i * 7) % 40),
  SLIPS[i] ?? 40 + ((i * 37) % 90) + (i % 10) / 10,
  NO_GRADE.includes(i) ? null : ["A", "B", "C"][i % 3],
];
db.exec("BEGIN");
for (let i = 1; i <= 300; i++) addOld.run(...oldRow(i));
for (const i of RESENT) addOld.run(...oldRow(i));
db.exec("COMMIT");

const COPY = "INSERT INTO lots (point, lot_no, lot_date, farmer_id, weight_kg, grade) SELECT point, lot_no, lot_date, farmer_id, weight_kg, grade FROM lots_old ORDER BY id";
const count = (sql) => one(sql).n;

console.log("Adding the rules to six weeks of old lots");
console.log(`  copy ${count("SELECT COUNT(*) AS n FROM lots_old")} old rows into lots: ${run(COPY)}`);
console.log(`  rows in lots after the failed copy: ${count("SELECT COUNT(*) AS n FROM lots")}`);
console.log(`  weights above 500 kg: ${count("SELECT COUNT(*) AS n FROM lots_old WHERE weight_kg > 500")}`);
console.log(`  lots sent twice: ${count("SELECT COUNT(*) AS n FROM (SELECT 1 FROM lots_old GROUP BY point, lot_date, lot_no HAVING COUNT(*) > 1)")}`);
console.log(`  farmer ids with no farmer: ${count("SELECT COUNT(*) AS n FROM lots_old WHERE farmer_id NOT IN (SELECT id FROM farmers)")}`);
console.log(`  lots with no grade: ${count("SELECT COUNT(*) AS n FROM lots_old WHERE grade IS NULL")}`);

const before = one("SELECT weight_kg FROM lots_old WHERE lot_no = 17").weight_kg;
const fixed = db.prepare("UPDATE lots_old SET weight_kg = weight_kg / 10 WHERE weight_kg > 500").run().changes;
const after = one("SELECT weight_kg FROM lots_old WHERE lot_no = 17").weight_kg;
console.log(`  weights divided by 10: ${fixed}`);
console.log(`  lot 17 payout at ₹640 a kg: ${inr(before * 640)} before and ${inr(after * 640)} after`);
const removed = db.prepare("DELETE FROM lots_old WHERE id NOT IN (SELECT MIN(id) FROM lots_old GROUP BY point, lot_date, lot_no)").run().changes;
console.log(`  extra copies deleted: ${removed}`);
const HOLD = "FROM lots_old WHERE grade IS NULL OR farmer_id NOT IN (SELECT id FROM farmers)";
const held = db.prepare(`INSERT INTO lots_hold SELECT * ${HOLD}`).run().changes;
db.exec(`DELETE ${HOLD}`);
console.log(`  rows moved to lots_hold for a person to check: ${held}`);
const copied = db.prepare(COPY).run().changes;
console.log(`  copy again: saved ${copied} rows`);
console.log("");

const tx = (steps) => {
  db.exec("BEGIN");
  try {
    for (const s of steps) db.exec(s);
    db.exec("COMMIT");
    return "saved";
  } catch (err) {
    if (db.isTransaction) db.exec("ROLLBACK");
    return `refused (${err.message})`;
  }
};

console.log("Checking the farmer key now or at COMMIT");
console.log(`  lots gets a lot for new farmer 41 before the farmer row: ${tx([
  "INSERT INTO lots (point, lot_no, lot_date, farmer_id, weight_kg, grade) VALUES ('P2', 1, '2026-07-02', 41, 66.0, 'B')",
  "INSERT INTO farmers (id, code, name) VALUES (41, 'F0041', 'Farmer 41')",
])}`);
console.log(`  sync_lots gets the lot first and then farmer 41: ${tx([
  "INSERT INTO sync_lots (farmer_id, weight_kg) VALUES (41, 66.0)",
  "INSERT INTO farmers (id, code, name) VALUES (41, 'F0041', 'Farmer 41')",
])}`);
console.log(`  sync_lots gets a lot for farmer 42 who never arrives: ${tx([
  "INSERT INTO sync_lots (farmer_id, weight_kg) VALUES (42, 71.0)",
])}`);
```

Save the file as database_constraints.mjs and run `node database_constraints.mjs` in a terminal.

```plaintext
Data type as the first rule
  loose table takes '93,6': saved as text
  SUM of '93,6' and 12.5 in the loose table: 105.5
  STRICT table takes '93,6': refused (cannot store TEXT value in REAL column lots_strict.weight_kg)

Every constraint on the lots table
  good lot from point P1: saved with status unpaid
  weight 936 kg: refused (CHECK constraint failed: lot_weight_range)
  grade D: refused (CHECK constraint failed: lot_grade_valid)
  grade left NULL: refused (NOT NULL constraint failed: lots.grade)
  status sent as NULL: refused (NOT NULL constraint failed: lots.status)
  same lot sent again: refused (UNIQUE constraint failed: lots.point, lots.lot_date, lots.lot_no)
  farmer 9104 who does not exist: refused (FOREIGN KEY constraint failed)
  farmer code F0007 added twice: refused (UNIQUE constraint failed: farmers.code)
The same grade rule with no name and no NOT NULL in lots_draft
  grade D: refused (CHECK constraint failed: grade IN ('A', 'B', 'C'))
  grade left NULL: saved

Adding the rules to six weeks of old lots
  copy 304 old rows into lots: refused (CHECK constraint failed: lot_weight_range)
  rows in lots after the failed copy: 1
  weights above 500 kg: 3
  lots sent twice: 4
  farmer ids with no farmer: 2
  lots with no grade: 3
  weights divided by 10: 3
  lot 17 payout at ₹640 a kg: 5,99,040 before and 59,904 after
  extra copies deleted: 4
  rows moved to lots_hold for a person to check: 5
  copy again: saved 295 rows

Checking the farmer key now or at COMMIT
  lots gets a lot for new farmer 41 before the farmer row: refused (FOREIGN KEY constraint failed)
  sync_lots gets the lot first and then farmer 41: saved
  sync_lots gets a lot for farmer 42 who never arrives: refused (FOREIGN KEY constraint failed)
```

Here is what each part of the code does.

1. **lots_loose and lots_strict.** One REAL column with and without STRICT.
2. **lots.** Every rule named with a DEFAULT on status and a table level UNIQUE.
3. **lots_draft.** The grade rule with no name and no NOT NULL.
4. **lots_old.** Synced rows with three slips and four resends and five rows for a person.
5. **The cleanup.** Finds each kind of bad row and fixes or deletes or moves it.
6. **sync_lots.** A foreign key checked at COMMIT.

SUM read the text '93,6' as 93. The named CHECK reports lot_weight_range and the unnamed one prints its expression. A NULL grade got into lots_draft. The first copy failed on lot 17 and saved nothing because a failed statement is undone in full. After cleanup 295 rows went in.

Try these changes yourself.

1. Take NOT NULL off status in lots and send a NULL status again.
2. Move slipped weights to lots_hold instead of dividing them.
3. Make the sync_lots key immediate and run the last section again.

---

## 12. Common Mistakes

These mistakes turn up in real schemas and in interview answers.

- Keeping rules only in app code while imports and scripts also write.
- Writing a CHECK without NOT NULL on a column that must be filled.
- Expecting DEFAULT to replace an explicit NULL.
- Leaving constraints unnamed so errors show generated names.
- Adding a constraint to a big live table without NOT VALID.
- Forgetting PRAGMA foreign_keys = ON in SQLite where keys start switched off.

---

## 13. Interview Questions

These come up in DBMS rounds and schema design rounds.

| Question | Short Answer |
|---|---|
| Which constraints does SQL offer? | NOT NULL and UNIQUE and CHECK and the primary and foreign keys. PostgreSQL adds EXCLUDE. |
| How do column and table level constraints differ? | Column level covers one column. Table level can cover several. |
| Does a CHECK constraint refuse NULL? | No. NULL makes the condition unknown and unknown passes. |
| How do you add a constraint to a table with bad rows? | Clean them first or use NOT VALID and then VALIDATE in PostgreSQL. |
| What is a deferrable constraint? | One checked at COMMIT instead of after each statement. |
| Why enforce rules in the database if the app validates? | Every writer passes through the database and its checks cannot race or be skipped. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- The data type is the first rule and STRICT brings it to SQLite.
- NOT NULL and CHECK look at one row while DEFAULT fills missing columns.
- Keys and UNIQUE and EXCLUDE look past the new row.
- A CHECK lets NULL pass so pair it with NOT NULL.
- Name every constraint so errors and migrations stay readable.
- Clean old rows before adding a rule or use NOT VALID and then VALIDATE.
- The app checks for speed and the database checks for truth.

This completes Module 2. The next lesson **Tables and Columns** starts Module 3 and turns these rules into real table definitions.
