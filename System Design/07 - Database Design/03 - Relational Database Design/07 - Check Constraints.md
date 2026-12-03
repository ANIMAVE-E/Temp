# Check Constraints

*Database Design › Relational Database Design*

Source: https://algorithmxlr8.io/database-design/check-constraints

A CHECK constraint is a yes or no question the database asks about a row before saving it. Is the deposit above zero? Does the return come after the start? Is the PAN in the right shape? Module 2 listed CHECK as one rule among many. This lesson treats it as a design tool with real limits.

![A CHECK sees its own row with constants and fixed functions and can compare two columns. Other rows and other tables and the clock are out of sight](../images/check-constraints/overview.png)

*Everything a CHECK knows sits inside one row.*

It covers what a CHECK can see and where to write it and the patterns worth knowing. Then come the NULL trap and names that explain errors and a comparison with ENUM types and lookup tables. A scooter rental in Gokarna shows refunds bigger than the deposit.

---

## 1. Understanding the Words

These words come up whenever a rule lives inside one row.

| Term | Meaning |
|---|---|
| CHECK constraint | A condition no row may make false |
| Column level check | Written beside one column and meant for it alone |
| Table level check | Written after the columns and free to compare several |
| Unknown | The third answer SQL gives when a NULL takes part |
| ENUM type | A column type holding one value from a fixed list |
| Lookup table | A small table of allowed values that others point to |
| Trigger | Code the database runs before or after a write |

> 💡 **Think of It Like This**
> 
> Think about filing your income tax return with the offline utility. Before upload you press Validate and it checks only the form in front of it. The PAN needs five letters and four digits and a letter. The 80C claim cannot cross ₹1.5 lakh. If you tick foreign assets then Schedule FA must be filled. An empty box is simply skipped.
> 
> Offline it cannot tell if your TDS matches your employer's report or if you already filed this year.
> 
> **The form is one row and Validate is the CHECK. The PAN rule is a format check and the 80C limit is a range. Foreign assets needing Schedule FA is an if then rule. The skipped box is NULL passing. TDS needs another table and a second filing needs other rows so no CHECK can do either.**

---

## 2. What a CHECK Can See

A CHECK is an expression over the new version of one row. It runs on every INSERT and on every UPDATE of that row.

- **Allowed:** its own columns and constants and functions that always give the same answer such as length and substr.
- **Refused:** a subquery so no other row and no other table.
- **Unwise:** the clock or random values.

| Database | What It Refuses Inside a CHECK |
|---|---|
| PostgreSQL | Subqueries. Functions are trusted to always give the same answer |
| MySQL 8.0.16 and later | Subqueries and NOW() and stored functions and variables |
| SQLite | Subqueries. Clock functions fail at insert time |
| SQL Server | Subqueries. A user function is allowed and is a known trap |

Why the limit? A CHECK runs only when its own row is written. Any rule on another table would go stale the moment that table changed. Something like `booked_for >= CURRENT_DATE` passes today and fails next month when a backup is restored because old rows are now in the past. Hiding a query inside a function only hides the problem.

---

## 3. Column Level or Table Level

Module 2 showed both places. Here is what changes in real schemas.

```sql
CREATE TABLE rentals (
  id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  status      TEXT NOT NULL
              CONSTRAINT rentals_status_valid CHECK (status IN ('open', 'closed', 'cancelled')),
  rented_at   TIMESTAMPTZ NOT NULL,
  returned_at TIMESTAMPTZ,
  rent        INTEGER,
  deposit     INTEGER NOT NULL,
  refund      INTEGER,
  CONSTRAINT rentals_return_after_start CHECK (returned_at > rented_at),
  CONSTRAINT rentals_refund_within_deposit CHECK (refund BETWEEN 0 AND deposit)
);
```

- A column level check should name only its own column. MySQL refuses one that names another with error 3813 while PostgreSQL and SQLite accept it.
- Write every rule that compares two columns at table level.
- Prefer several small checks to one long chain of AND so each failure names one rule.
- Only one failing check is reported per row. PostgreSQL tests them in alphabetical order of name and SQLite in written order.

---

## 4. Patterns Worth Knowing

Most real checks follow a handful of shapes. Here they are on the rentals table.

```sql
CONSTRAINT rentals_deposit_range      CHECK (deposit BETWEEN 500 AND 5000),
CONSTRAINT rentals_rent_not_negative  CHECK (rent >= 0),
CONSTRAINT rentals_discount_range     CHECK (discount_pct BETWEEN 0 AND 100),
CONSTRAINT rentals_return_after_start CHECK (returned_at > rented_at),
CONSTRAINT rentals_closed_has_return  CHECK (status <> 'closed' OR returned_at IS NOT NULL),
CONSTRAINT rentals_open_has_no_return CHECK (status <> 'open' OR returned_at IS NULL),
CONSTRAINT rentals_one_deposit_mode   CHECK (num_nonnulls(upi_ref, cash_receipt_no) = 1)
```

| Pattern | Shape |
|---|---|
| Range | BETWEEN or a comparison |
| Allowed values | An IN list |
| Order of two columns | One column above another |
| If A then B | NOT A OR B |
| Exactly one | Count of filled columns equals 1 |

The if then shape trips people up. Read `status <> 'closed' OR returned_at IS NOT NULL` as either the rental is not closed or it has a return time. Exactly one of two works everywhere as `(upi_ref IS NULL) <> (cash_receipt_no IS NULL)` and num_nonnulls in PostgreSQL covers three or more columns.

Format checks guard identity numbers on a partners table for homestays that send tourists.

```sql
CREATE TABLE partners (
  id      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pan     TEXT NOT NULL,
  gstin   TEXT,
  pincode TEXT NOT NULL,
  ifsc    TEXT NOT NULL,
  CONSTRAINT partners_pan_format     CHECK (pan ~ '^[A-Z]{5}[0-9]{4}[A-Z]$'),
  CONSTRAINT partners_gstin_format   CHECK (gstin ~ '^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$'),
  CONSTRAINT partners_gstin_has_pan  CHECK (substr(gstin, 3, 10) = pan),
  CONSTRAINT partners_pincode_format CHECK (pincode ~ '^[1-9][0-9]{5}$'),
  CONSTRAINT partners_ifsc_format    CHECK (ifsc ~ '^[A-Z]{4}0[A-Z0-9]{6}$')
);
```

- **The fifth IFSC character is always zero.** The check catches a letter O typed in its place.
- **A GSTIN carries the PAN.** Characters 3 to 12 are the PAN so one check ties the two columns.
- **MySQL needs the c flag.** Pass `'c'` to REGEXP_LIKE or the usual collation ignores capitals.
- **SQLite has no REGEXP.** GLOB with character classes works as the demo shows.

A format check proves shape and not truth. A PAN of the right shape may belong to nobody so verify it with the tax portal in app code. PostgreSQL can wrap a format in a domain like `CREATE DOMAIN pan_no AS TEXT CHECK (...)` and reuse it in every table.

---

## 5. The NULL Trap Up Close

Module 2 gave the rule. A CHECK refuses a row only when the condition is false and unknown passes. Here is where it bites.

![True saves the row and false refuses it with the name. Unknown from a NULL also saves the row with no warning](../images/check-constraints/null-logic.png)

*Only false stops a row.*

- **Comparisons.** `returned_at > rented_at` passes when returned_at is NULL. Right for an open rental and wrong for a closed one.
- **If then rules.** A NULL status makes `status <> 'closed' OR ...` unknown so the row passes.
- **An IN list holding NULL.** `status IN ('open', 'closed', NULL)` meant to allow a blank lets lost pass too. It matches nothing and the NULL makes the answer unknown.
- **Optional money.** A NULL discount passes its range and the bill total turns NULL.

If unknown is never a real state add NOT NULL. If it is real only for some rows write that as an if then rule.

> **Golden Rule**
> 
> Read every CHECK twice. Once with real values and once with each column as NULL. If the second reading lets a bad row in then add NOT NULL or an IS NOT NULL.

---

## 6. Names That Explain the Error

A good name turns a refusal into a message a counter clerk understands.

| Database | Error for a Failed Check |
|---|---|
| PostgreSQL | SQLSTATE 23514 with the name in the constraint field |
| MySQL 8 | Error 3819 saying the named check is violated |
| SQL Server | Error 547 naming the CHECK constraint |
| SQLite | Extended code 275 with CHECK constraint failed and the name |

```js
const MESSAGES = {
  rentals_return_after_start: "Return time is before the start time. Check AM or PM.",
  rentals_refund_within_deposit: "Refund cannot be more than the deposit.",
  rentals_one_deposit_mode: "Record the deposit as UPI or cash and not both.",
};

try {
  await db.query(sql, values);
} catch (err) {
  if (err.code !== "23514") throw err;
  return res.status(422).json({ error: MESSAGES[err.constraint] ?? "Please check the rental details." });
}
```

- Prefix the table as in rentals_return_after_start. MySQL wants check names unique across the schema.
- Name the rule and not the column. rentals_refund_check says nothing.
- Unnamed checks get names like rentals_check in PostgreSQL and rentals_chk_1 in MySQL. SQLite prints the expression.
- Keep form checks in the app too so a form can show every field error at once.

---

## 7. CHECK or ENUM or a Lookup Table

A status column with a short list can be guarded three ways.

```sql
status TEXT NOT NULL CHECK (status IN ('open', 'closed', 'cancelled'))

CREATE TYPE rental_status AS ENUM ('open', 'closed', 'cancelled');
status rental_status NOT NULL

CREATE TABLE rental_statuses (code TEXT PRIMARY KEY, label TEXT NOT NULL, active BOOLEAN NOT NULL);
status TEXT NOT NULL REFERENCES rental_statuses (code)
```

| Question | CHECK With IN | ENUM Type | Lookup Table |
|---|---|---|---|
| Add a value | Drop and add the check | ALTER TYPE ADD VALUE in PostgreSQL | One INSERT |
| Remove a value | Drop and add the check | Needs a new type in PostgreSQL | Mark it inactive |
| Labels and extra data | No | No | Yes |
| Sort order | Text order | Declared order | A sort column |

MySQL ENUM has traps too. Outside strict mode a bad value becomes an empty string and ORDER BY follows list position.

![If users add values or values need labels use a lookup table. If it is PostgreSQL and the list only grows use an ENUM. Otherwise use a CHECK with an IN list](../images/check-constraints/choose.png)

*Who changes the list decides the tool.*

- **CHECK With an IN List**: Fits states your code handles one by one. A new state needs new code anyway.
- **Lookup Table**: Fits values users manage such as cancel reasons with an invoice label.

---

## 8. Adding a Check to a Live Table

Module 2 showed NOT VALID and VALIDATE. Three more points matter on a real table.

1. Find violators with the expression wrapped in NOT. `WHERE NOT (returned_at > rented_at)` returns exactly the rows the check would refuse.
2. Fix those rows and then add the check. MySQL fails with error 3819 on the first bad row. SQLite cannot add a check so you build a new table and copy rows across.
3. Change a rule by dropping and adding it in one transaction so the table is never unguarded.

```sql
BEGIN;
ALTER TABLE rentals DROP CONSTRAINT rentals_status_valid;
ALTER TABLE rentals ADD CONSTRAINT rentals_status_valid
  CHECK (status IN ('open', 'closed', 'cancelled', 'disputed')) NOT VALID;
COMMIT;
ALTER TABLE rentals VALIDATE CONSTRAINT rentals_status_valid;

ALTER TABLE rentals ADD CONSTRAINT rentals_rent_present CHECK (rent IS NOT NULL) NOT VALID;
ALTER TABLE rentals VALIDATE CONSTRAINT rentals_rent_present;
ALTER TABLE rentals ALTER COLUMN rent SET NOT NULL;
ALTER TABLE rentals DROP CONSTRAINT rentals_rent_present;
```

The last four lines are a PostgreSQL 12 trick. A validated check proving no NULLs lets SET NOT NULL skip its full scan under a heavy lock.

---

## 9. When a CHECK Is Not Enough

Some rules look like checks but read more than one row.

![A CHECK fits rules on this row. Other rows need UNIQUE or EXCLUDE. Another table needs a FOREIGN KEY. Old values need a BEFORE UPDATE trigger. The clock needs app code](../images/check-constraints/beyond.png)

*Match each rule to what it has to read.*

| Rule | Why a CHECK Cannot Hold It | Better Tool |
|---|---|---|
| A scooter in the workshop cannot be rented | Reads the scooters table | Trigger that locks the scooter row |
| One open rental per scooter | Reads other rows | Partial unique index |
| A closed rental never reopens | Needs the old value | BEFORE UPDATE trigger |
| Return time is not in the future | Needs the clock | Trigger or app code |
| The PAN is real | Needs the tax portal | App code |

A trigger reads the clock once at write time so it never goes stale. One that reads another table can race like app code unless it locks that row with `SELECT ... FOR UPDATE`.

---

## 10. A Real Story: Refunds Bigger Than the Deposit

Gokarna on the Karnataka coast is a temple town with a string of beaches to its south. Tourists ride scooters between them all winter.

A rental firm there runs 120 scooters at ₹50 an hour with a ₹2,000 deposit. Owner Mahabaleshwar Gunaga wanted refunds sent the moment a scooter came back. Developer Prajna Shanbhag built a tablet app that works out the rent and refunds the rest by UPI. The main counter form refused a return before the start but the table had no CHECK.

On 15 December a second counter opened near Kudle beach. Its quick close screen was built in two days and its time field had no AM or PM. A scooter out at 10:00 and back at 7:30 in the evening was saved as 07:30.

![An evening return saved as 07:30 made rent minus ₹100 and the refund ₹2,100 on a ₹2,000 deposit](../images/check-constraints/story.png)

*One missing AM or PM and no rule in the table.*

On 2 January the December report showed minus ₹32,950 in rent at the beach counter. Of 203 beach rentals 182 had a return before the start and their refunds came to ₹1,09,200 too much.

> 💡 **Step by Step**
> 
> - Each rule became a `WHERE NOT (...)` query that listed the rows it caught.
> - The 182 return times moved forward 12 hours and the rent was worked out again.
> - Named checks went on for return order and rent and refund and deposit mode.
> - Her first test closed a rental with no return time and it passed. She added rentals_closed_has_return.
> - Both tablets now turn each check name into a line such as Check AM or PM.
> - Staff phoned tourists with the largest refunds and 53 of them sent back ₹31,800.

In January the database refused 64 bad closes from the beach tablet and each clerk fixed the time on the spot.

---

## 11. Build the Rentals Table in SQLite

This demo builds the story's rentals table with named checks and two triggers. It tests the NULL trap and formats and a lookup table and then cleans 2,600 December rentals.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");

const run = (sql, ...params) => {
  try {
    db.prepare(sql).run(...params);
    return "saved";
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const make = (sql) => {
  try {
    db.exec(sql);
    return "created";
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const one = (sql, ...params) => Object.values(db.prepare(sql).get(...params))[0];
const rupees = (n) => `${n < 0 ? "minus " : ""}₹${Math.abs(n).toLocaleString("en-IN")}`;

db.exec("CREATE TABLE scooters (id INTEGER PRIMARY KEY, state TEXT NOT NULL CHECK (state IN ('ready', 'repair'))) STRICT");
db.exec("INSERT INTO scooters (id, state) VALUES (7, 'ready'), (14, 'repair')");
console.log("1. What a CHECK can see");
console.log(`  a subquery on scooters: ${make("CREATE TABLE r1 (scooter_id INTEGER CHECK (scooter_id IN (SELECT id FROM scooters)))")}`);
console.log(`  a column of another table: ${make("CREATE TABLE r2 (scooter_id INTEGER CHECK (scooters.state = 'ready'))")}`);
console.log(`  the clock at create time: ${make("CREATE TABLE r3 (returned_at TEXT CHECK (returned_at <= datetime('now')))")}`);
console.log(`  the clock at insert time: ${run("INSERT INTO r3 (returned_at) VALUES ('2026-12-27 19:30')")}`);
console.log("");

const rentalsTable = (name, checks) => `
  CREATE TABLE ${name} (
    id              INTEGER PRIMARY KEY,
    scooter_id      INTEGER NOT NULL,
    counter         TEXT    NOT NULL,
    status          TEXT    NOT NULL,
    rented_at       TEXT    NOT NULL,
    returned_at     TEXT,
    rent            INTEGER,
    deposit         INTEGER NOT NULL,
    refund          INTEGER,
    upi_ref         TEXT,
    cash_receipt_no TEXT${checks ? `,
    CONSTRAINT ${name}_status_valid CHECK (status IN ('open', 'closed', 'cancelled')),
    CONSTRAINT ${name}_deposit_range CHECK (deposit BETWEEN 500 AND 5000),
    CONSTRAINT ${name}_return_after_start CHECK (returned_at > rented_at),
    CONSTRAINT ${name}_rent_not_negative CHECK (rent >= 0),
    CONSTRAINT ${name}_refund_within_deposit CHECK (refund BETWEEN 0 AND deposit),
    CONSTRAINT ${name}_closed_has_return CHECK (status <> 'closed' OR (returned_at IS NOT NULL AND rent IS NOT NULL AND refund IS NOT NULL)),
    CONSTRAINT ${name}_one_deposit_mode CHECK ((upi_ref IS NULL) <> (cash_receipt_no IS NULL))` : ""}
  ) STRICT;`;

db.exec(rentalsTable("rentals", true));
db.exec(`
  CREATE TRIGGER rentals_scooter_ready BEFORE INSERT ON rentals
  WHEN (SELECT state FROM scooters WHERE id = NEW.scooter_id) = 'repair'
  BEGIN SELECT RAISE(ABORT, 'rentals_scooter_in_repair'); END;
  CREATE TRIGGER rentals_closed_is_final BEFORE UPDATE OF status ON rentals
  WHEN OLD.status = 'closed' AND NEW.status <> 'closed'
  BEGIN SELECT RAISE(ABORT, 'rentals_closed_is_final'); END;
`);

const MESSAGES = {
  rentals_status_valid: "Pick open or closed or cancelled.",
  rentals_deposit_range: "Deposit must be from ₹500 to ₹5,000.",
  rentals_return_after_start: "Return time is before the start time. Check AM or PM.",
  rentals_rent_not_negative: "Rent cannot be below zero.",
  rentals_refund_within_deposit: "Refund cannot be more than the deposit.",
  rentals_closed_has_return: "Enter the return time and rent before closing.",
  rentals_one_deposit_mode: "Record the deposit as UPI or cash and not both.",
  rentals_scooter_in_repair: "This scooter is in the workshop.",
  rentals_closed_is_final: "A closed rental cannot be opened again.",
};
const BASE = { scooter_id: 7, counter: "beach", status: "closed", rented_at: "2026-12-27 10:00", returned_at: "2026-12-27 19:30", rent: 500, deposit: 2000, refund: 1500, upi_ref: "UPI604112", cash_receipt_no: null };
const save = (change) => {
  const r = { ...BASE, ...change };
  try {
    const row = db.prepare("INSERT INTO rentals (scooter_id, counter, status, rented_at, returned_at, rent, deposit, refund, upi_ref, cash_receipt_no) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING id").get(r.scooter_id, r.counter, r.status, r.rented_at, r.returned_at, r.rent, r.deposit, r.refund, r.upi_ref, r.cash_receipt_no);
    return `saved as rental ${row.id}`;
  } catch (err) {
    if (err.errcode !== 275 && err.errcode !== 1811) throw err;
    const name = err.message.replace("CHECK constraint failed: ", "");
    return `${name} says "${MESSAGES[name]}"`;
  }
};
console.log("2. Named checks on the rentals table");
console.log(`  a normal day rental: ${save({})}`);
console.log(`  return typed as 07:30: ${save({ returned_at: "2026-12-27 07:30", rent: -100, refund: 2100 })}`);
console.log(`  rent of -100: ${save({ rent: -100, refund: 2100 })}`);
console.log(`  refund of 2100: ${save({ refund: 2100 })}`);
console.log(`  closed with no return time: ${save({ returned_at: null })}`);
console.log(`  deposit by UPI and cash: ${save({ cash_receipt_no: "C1187" })}`);
console.log(`  deposit with no mode: ${save({ upi_ref: null })}`);
console.log(`  status returned: ${save({ status: "returned" })}`);
console.log(`  scooter 14 from the workshop: ${save({ scooter_id: 14 })}`);
const reopen = run("UPDATE rentals SET status = 'open' WHERE id = 1");
console.log(`  reopening rental 1: ${reopen.replace(/\((.+)\)/, (_, n) => `("${MESSAGES[n]}")`)}`);
console.log("");

db.exec(`
  CREATE TABLE rentals_draft (
    id          INTEGER PRIMARY KEY,
    status      TEXT CHECK (status IN ('open', 'closed')),
    rented_at   TEXT NOT NULL,
    returned_at TEXT CHECK (returned_at > rented_at)
  ) STRICT;
  CREATE TABLE rentals_or_null (
    id     INTEGER PRIMARY KEY,
    status TEXT CHECK (status IN ('open', 'closed', NULL))
  ) STRICT;
`);
console.log("3. The NULL trap");
console.log(`  closed with no return time: ${run("INSERT INTO rentals_draft (status, rented_at, returned_at) VALUES ('closed', '2026-12-27 10:00', NULL)")}`);
console.log(`  status left NULL: ${run("INSERT INTO rentals_draft (status, rented_at) VALUES (NULL, '2026-12-27 10:00')")}`);
console.log(`  status lost under IN with NULL: ${run("INSERT INTO rentals_or_null (status) VALUES ('lost')")}`);
console.log(`  status lost under IN without NULL: ${run("INSERT INTO rentals_draft (status, rented_at) VALUES ('lost', '2026-12-27 10:00')")}`);
console.log(`  rows the draft let in: ${one("SELECT COUNT(*) FROM rentals_draft")} and the IN with NULL table: ${one("SELECT COUNT(*) FROM rentals_or_null")}`);
console.log("");

const A = "[A-Z]";
const D = "[0-9]";
const AD = "[A-Z0-9]";
const PAN = `${A.repeat(5)}${D.repeat(4)}${A}`;
db.exec(`
  CREATE TABLE partners (
    id      INTEGER PRIMARY KEY,
    name    TEXT NOT NULL,
    pan     TEXT NOT NULL,
    gstin   TEXT,
    pincode TEXT NOT NULL,
    ifsc    TEXT NOT NULL,
    CONSTRAINT partners_pan_format CHECK (pan GLOB '${PAN}'),
    CONSTRAINT partners_gstin_format CHECK (gstin GLOB '${D}${D}${PAN}[1-9A-Z]Z${AD}'),
    CONSTRAINT partners_gstin_has_pan CHECK (substr(gstin, 3, 10) = pan),
    CONSTRAINT partners_pincode_format CHECK (pincode GLOB '[1-9]${D.repeat(5)}'),
    CONSTRAINT partners_ifsc_format CHECK (ifsc GLOB '${A.repeat(4)}0${AD.repeat(6)}')
  ) STRICT;
`);
const partner = (label, pan, gstin, pincode, ifsc) => console.log(`  ${label}: ${run("INSERT INTO partners (name, pan, gstin, pincode, ifsc) VALUES ('Kudle Homestay', ?, ?, ?, ?)", pan, gstin, pincode, ifsc)}`);
console.log("4. Format checks on homestay partners");
partner("all fields right", "AQTPG4821M", "29AQTPG4821M1Z5", "581326", "SKDB0004127");
partner("no GSTIN for a small homestay", "BRMPH7310K", null, "581326", "SKDB0004127");
partner("PAN in lowercase", "aqtpg4821m", null, "581326", "SKDB0004127");
partner("IFSC with the letter O", "AQTPG4821M", null, "581326", "SKDBO004127");
partner("pincode of five digits", "AQTPG4821M", null, "58132", "SKDB0004127");
partner("GSTIN of another PAN", "AQTPG4821M", "29BRMPH7310K1Z2", "581326", "SKDB0004127");
console.log("");

db.exec(`
  CREATE TABLE rental_statuses (code TEXT PRIMARY KEY, label TEXT NOT NULL) STRICT;
  INSERT INTO rental_statuses (code, label) VALUES ('open', 'On the road'), ('closed', 'Returned'), ('cancelled', 'Cancelled');
  CREATE TABLE rentals_lookup (id INTEGER PRIMARY KEY, status TEXT NOT NULL REFERENCES rental_statuses (code)) STRICT;
`);
console.log("5. A new status called disputed");
console.log(`  CHECK with an IN list: ${save({ status: "disputed" })}`);
console.log(`  lookup table before the new row: ${run("INSERT INTO rentals_lookup (status) VALUES ('disputed')")}`);
db.exec("INSERT INTO rental_statuses (code, label) VALUES ('disputed', 'Damage in dispute')");
console.log(`  lookup table after one INSERT: ${run("INSERT INTO rentals_lookup (status) VALUES ('disputed')")}`);
console.log("");

db.exec(rentalsTable("rentals_dec", false));
db.exec(rentalsTable("rentals_checked", true));
const at = (day, minute) => `2026-12-${String(day).padStart(2, "0")} ${String(Math.floor(minute / 60)).padStart(2, "0")}:${String(minute % 60).padStart(2, "0")}`;
const addOld = db.prepare("INSERT INTO rentals_dec (scooter_id, counter, status, rented_at, returned_at, rent, deposit, refund, upi_ref, cash_receipt_no) VALUES (?, ?, 'closed', ?, ?, ?, 2000, ?, ?, ?)");
db.exec("BEGIN");
for (let i = 0; i < 2600; i++) {
  const day = 1 + Math.floor(i / 84);
  const start = 480 + ((i * 25) % 240);
  const back = start + 180 + ((i * 37) % 480);
  const beach = day >= 15 && i % 7 === 3;
  const typed = beach && back >= 780 ? back - 720 : back;
  const rent = Math.ceil((typed - start) / 60) * 50;
  const cash = i % 9 === 0;
  addOld.run(1 + (i % 120), beach ? "beach" : "main", at(day, start), at(day, typed), rent, 2000 - rent, cash ? null : `UPI${600000 + i}`, cash ? `C${1000 + i}` : null);
}
db.exec("COMMIT");
console.log("6. Adding the checks to December rentals");
console.log(`  rentals ${one("SELECT COUNT(*) FROM rentals_dec")} and at the beach counter ${one("SELECT COUNT(*) FROM rentals_dec WHERE counter = 'beach'")}`);
console.log(`  rent booked at the beach counter: ${rupees(one("SELECT SUM(rent) FROM rentals_dec WHERE counter = 'beach'"))}`);
console.log(`  rows where NOT (returned_at > rented_at): ${one("SELECT COUNT(*) FROM rentals_dec WHERE NOT (returned_at > rented_at)")}`);
console.log(`  rows where NOT (refund BETWEEN 0 AND deposit): ${one("SELECT COUNT(*) FROM rentals_dec WHERE NOT (refund BETWEEN 0 AND deposit)")}`);
console.log(`  copy into the checked table: ${run("INSERT INTO rentals_checked SELECT * FROM rentals_dec")}`);
console.log(`  rows in the checked table: ${one("SELECT COUNT(*) FROM rentals_checked")}`);
db.exec(`
  CREATE TEMP TABLE slipped AS SELECT id, refund AS paid FROM rentals_dec WHERE returned_at < rented_at;
  UPDATE rentals_dec SET returned_at = strftime('%Y-%m-%d %H:%M', returned_at, '+12 hours') WHERE id IN (SELECT id FROM slipped);
  UPDATE rentals_dec SET rent = 50 * ((CAST(round((julianday(returned_at) - julianday(rented_at)) * 1440) AS INTEGER) + 59) / 60) WHERE id IN (SELECT id FROM slipped);
  UPDATE rentals_dec SET refund = deposit - rent WHERE id IN (SELECT id FROM slipped);
`);
console.log(`  return times moved forward by 12 hours: ${one("SELECT COUNT(*) FROM slipped")}`);
console.log(`  refunds paid above the right amount: ${rupees(one("SELECT SUM(s.paid - r.refund) FROM slipped s JOIN rentals_dec r ON r.id = s.id"))}`);
console.log(`  rent at the beach counter after the fix: ${rupees(one("SELECT SUM(rent) FROM rentals_dec WHERE counter = 'beach'"))}`);
console.log(`  copy into the checked table again: ${run("INSERT INTO rentals_checked SELECT * FROM rentals_dec")}`);
console.log(`  rows in the checked table: ${one("SELECT COUNT(*) FROM rentals_checked")}`);
```

Save the file as check_constraints.mjs and run `node check_constraints.mjs` in a terminal.

```plaintext
1. What a CHECK can see
  a subquery on scooters: refused (subqueries prohibited in CHECK constraints)
  a column of another table: refused (no such column: scooters.state)
  the clock at create time: created
  the clock at insert time: refused (non-deterministic use of datetime() in a CHECK constraint)

2. Named checks on the rentals table
  a normal day rental: saved as rental 1
  return typed as 07:30: rentals_return_after_start says "Return time is before the start time. Check AM or PM."
  rent of -100: rentals_rent_not_negative says "Rent cannot be below zero."
  refund of 2100: rentals_refund_within_deposit says "Refund cannot be more than the deposit."
  closed with no return time: rentals_closed_has_return says "Enter the return time and rent before closing."
  deposit by UPI and cash: rentals_one_deposit_mode says "Record the deposit as UPI or cash and not both."
  deposit with no mode: rentals_one_deposit_mode says "Record the deposit as UPI or cash and not both."
  status returned: rentals_status_valid says "Pick open or closed or cancelled."
  scooter 14 from the workshop: rentals_scooter_in_repair says "This scooter is in the workshop."
  reopening rental 1: refused ("A closed rental cannot be opened again.")

3. The NULL trap
  closed with no return time: saved
  status left NULL: saved
  status lost under IN with NULL: saved
  status lost under IN without NULL: refused (CHECK constraint failed: status IN ('open', 'closed'))
  rows the draft let in: 2 and the IN with NULL table: 1

4. Format checks on homestay partners
  all fields right: saved
  no GSTIN for a small homestay: saved
  PAN in lowercase: refused (CHECK constraint failed: partners_pan_format)
  IFSC with the letter O: refused (CHECK constraint failed: partners_ifsc_format)
  pincode of five digits: refused (CHECK constraint failed: partners_pincode_format)
  GSTIN of another PAN: refused (CHECK constraint failed: partners_gstin_has_pan)

5. A new status called disputed
  CHECK with an IN list: rentals_status_valid says "Pick open or closed or cancelled."
  lookup table before the new row: refused (FOREIGN KEY constraint failed)
  lookup table after one INSERT: saved

6. Adding the checks to December rentals
  rentals 2600 and at the beach counter 203
  rent booked at the beach counter: minus ₹32,950
  rows where NOT (returned_at > rented_at): 182
  rows where NOT (refund BETWEEN 0 AND deposit): 182
  copy into the checked table: refused (CHECK constraint failed: rentals_checked_return_after_start)
  rows in the checked table: 0
  return times moved forward by 12 hours: 182
  refunds paid above the right amount: ₹1,09,200
  rent at the beach counter after the fix: ₹76,250
  copy into the checked table again: saved
  rows in the checked table: 2600
```

Here is what each part of the code does.

1. **r1 and r2 and r3.** A subquery and another table and the clock inside a CHECK.
2. **rentalsTable.** One definition with checks for rentals and without them for December.
3. **save.** Turns the name from code 275 or 1811 into a tablet message.
4. **The triggers.** One reads scooters and one compares OLD with NEW.
5. **partners.** GLOB patterns for four Indian formats.
6. **rentals_dec.** December with the 12 hour slip at the beach counter.

The 07:30 return broke three checks and only the first was named. Lost got in because NULL sits in the IN list. The first copy saved nothing because one failed row undoes the whole statement.

Try these changes yourself.

1. Move rentals_refund_within_deposit to the top and send the 07:30 return again.
2. Add a discount_pct column with a range check and insert a NULL discount.
3. Drop the rentals_closed_is_final trigger and reopen rental 1.

---

## 12. Common Mistakes

These turn up in schema reviews again and again.

- Writing a CHECK and forgetting NOT NULL.
- Putting NULL inside an IN list to allow blanks.
- Calling now() or a function that reads another table inside a check.
- One huge check with many ANDs so the error cannot say which rule failed.
- Keeping a CHECK list for values business users change every month.

---

## 13. Interview Questions

These come up in DBMS rounds and schema design rounds.

| Question | Short Answer |
|---|---|
| Can a CHECK constraint use a subquery? | No. It sees only the row being written. |
| Does a CHECK refuse NULL? | No. Unknown passes so pair it with NOT NULL. |
| How do you write if A then B as a check? | NOT A OR B such as `status <> 'closed' OR returned_at IS NOT NULL`. |
| How do you require exactly one of two columns? | `(a IS NULL) <> (b IS NULL)` or num_nonnulls in PostgreSQL. |
| CHECK or ENUM or lookup table for a status? | CHECK for states the code drives and a lookup table for values users manage. |
| How do you stop a status moving backwards? | A BEFORE UPDATE trigger because a check cannot see the old value. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- A CHECK sees one row with no subqueries or other tables or clock.
- Ranges and IN lists and formats and if then and exactly one cover most needs.
- Unknown passes so add NOT NULL or IS NOT NULL.
- Keep each check small and named and map its name to a message.
- Pick CHECK or ENUM or a lookup table by who changes the list.
- Rules on other rows or old values or the clock need indexes or triggers or app code.

The next lesson **Referential Integrity** moves from rules inside one row to rules that keep two tables in step.
