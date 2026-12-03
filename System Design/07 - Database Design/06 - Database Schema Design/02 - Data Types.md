# Data Types

*Database Design › Database Schema Design*

Source: https://algorithmxlr8.io/database-design/data-types

Every column type is a promise about which values can exist and what each one costs. Tables and Columns chose safe defaults like BIGINT ids and paise for money. This lesson opens those types up to show where integers run out and what PostgreSQL really stores for a timestamp. It also shows how a mismatched type quietly turns an index search into a full scan.

![Six type families from whole numbers to files with one rule for each](../images/data-types/overview.png)

*One rule for each family of types.*

This lesson runs from integer limits and rounding to time zones and JSONB and casts. A story from Pandharpur shows a phone number sent as a number stalling a booking app. The demo runs SQLite affinity and STRICT tables and overflow and the cast trap.

---

## 1. Understanding the Words

These terms come up whenever a team argues about a column type.

| Term | Meaning |
|---|---|
| Overflow | A value too large for its type |
| Rounding mode | The rule for a tie such as half away from zero or half to even |
| Alignment padding | Empty bytes that let an 8 byte value start at a multiple of 8 |
| Implicit cast | A type change the database adds on its own before comparing |

> 💡 **Think of It Like This**
> 
> Think about the dashboard of an old scooter. Its five digit odometer shows 00000 again after 99,999 km. Its trip meter shows one decimal so 12.35 km must round one way or the other.
> 
> A fuel needle gives only a rough idea and the gear display shows 1 to 4 and N.
> 
> **The odometer is an integer column that overflows. A trip meter is NUMERIC with a scale of one and a rounding rule. The needle is a FLOAT that is close but never exact. Gear positions form an ENUM.**

---

## 2. Integer Sizes and Overflow

Every integer type has a hard ceiling. A database refuses the next value instead of rolling over.

![SMALLINT lasts about 16 minutes and INTEGER about 2 years at 30 lakh rows a day while BIGINT lasts billions of years](../images/data-types/int-limits.png)

*Size the type for the busiest day ahead.*

| Engine | At the Limit |
|---|---|
| PostgreSQL | `integer out of range` or a sequence that reached its maximum |
| MySQL | A full AUTO_INCREMENT reports `Duplicate entry '2147483647'` which looks like a key bug |
| SQLite | Arithmetic past 8 bytes silently becomes REAL and SUM raises `integer overflow` |

The real cost is widening later. In PostgreSQL `ALTER COLUMN id TYPE bigint` rewrites the table and its indexes under a lock that blocks reads and writes. Every foreign key column must grow too. The online route takes days and the Schema Evolution lesson covers it.

BIGINT costs less than it looks. A PostgreSQL B tree entry is 16 bytes for either type because of alignment. Watch the browser too since JavaScript numbers stay exact only up to 2 to the power 53.

---

## 3. NUMERIC Precision and Rounding

`NUMERIC(p,s)` keeps p significant digits with s after the point. Extra decimals and extra whole digits get very different treatment.

```sql
CREATE TABLE gst_lines (rate NUMERIC(5,2), tax NUMERIC(10,2));
INSERT INTO gst_lines VALUES (18.005, 1.125);
SELECT rate, tax FROM gst_lines;

INSERT INTO gst_lines VALUES (1234.5, 0);
```

```plaintext
 rate  | tax
-------+------
 18.01 | 1.13

ERROR:  numeric field overflow
DETAIL:  A field with precision 5, scale 2 must round to an absolute value less than 10^3.
```

- **Extra decimals round quietly.** PostgreSQL and MySQL round a tie away from zero so 1.125 becomes 1.13.
- **Extra whole digits fail.** NUMERIC(5,2) stops at 999.99.
- **Floats break ties to even.** `round(2.5::float8)` usually gives 2 in PostgreSQL.
- **Exact digits cost speed.** NUMERIC math runs in software and sums slower than BIGINT paise.

Where you round matters too. Three lines of ₹2.50 at 5 percent GST owe ₹0.125 each. Rounded per line the tax is ₹0.39 and rounded on the total it is ₹0.38. Pick one place and write it down.

---

## 4. Bytes per Value and Rows per Page

Narrow types decide how many rows fit in each 8 KB page and how much of a table stays in memory.

| PostgreSQL Type | Bytes |
|---|---|
| BOOLEAN and SMALLINT | 1 and 2 |
| INTEGER and DATE | 4 |
| BIGINT and TIMESTAMPTZ | 8 |
| INTERVAL | 16 |
| TEXT and NUMERIC and JSONB | A 1 or 4 byte header plus the data |
| Row header | 24 plus a 4 byte slot in the page |

An 8 byte value must start at a multiple of 8 so a BOOLEAN before a BIGINT wastes 7 bytes. Here are the same columns in two orders.

```sql
CREATE TABLE bookings_by_habit (
  is_paid BOOLEAN, id BIGINT, is_vip BOOLEAN,
  created_at TIMESTAMPTZ, nights SMALLINT, amount_paise BIGINT
);

CREATE TABLE bookings_by_size (
  id BIGINT, created_at TIMESTAMPTZ, amount_paise BIGINT,
  nights SMALLINT, is_paid BOOLEAN, is_vip BOOLEAN
);
```

![Habit order needs 48 bytes and fits 107 rows a page while size order needs 28 and fits 136](../images/data-types/padding.png)

*Column order alone saved a fifth.*

Order columns from 8 bytes down with variable length ones last. Reordering later is a rewrite so decide when you create the table. Values over about 2 KB move out to TOAST so a wide JSONB column does not slow other scans.

---

## 5. Time Zones and Intervals in PostgreSQL

Here is what TIMESTAMPTZ actually writes to disk.

![06:00 at +05:30 is kept as UTC microseconds and shown per session while TIMESTAMP drops the offset](../images/data-types/timestamptz.png)

*No zone is stored and the session decides.*

- **TIMESTAMPTZ stores no zone.** An offset in the input is used to reach UTC. Input without one is read in the session TimeZone.
- **TIMESTAMP keeps typed digits.** A literal with +05:30 loses its offset without a word.
- **AT TIME ZONE converts.** It turns a TIMESTAMPTZ into local clock digits and back.

```sql
SET TimeZone = 'UTC';
SELECT '2026-07-20 06:00+05:30'::timestamptz AS stored_instant,
       '2026-07-20 06:00+05:30'::timestamp   AS digits_only,
       '2026-07-20 06:00+05:30'::timestamptz AT TIME ZONE 'Asia/Kolkata' AS local_clock;
```

```plaintext
     stored_instant     |     digits_only     |     local_clock
------------------------+---------------------+---------------------
 2026-07-20 00:30:00+00 | 2026-07-20 06:00:00 | 2026-07-20 06:00:00
```

Converting an old TIMESTAMP column to TIMESTAMPTZ reads each value in the session zone. From a UTC session IST data moves by five and a half hours so add `USING created_at AT TIME ZONE 'Asia/Kolkata'`.

INTERVAL takes 16 bytes because months and days and microseconds are kept apart. A month has no fixed length.

```sql
SELECT DATE '2026-01-31' + INTERVAL '1 month' AS next_due,
       justify_hours(INTERVAL '36 hours')   AS as_days;
```

```plaintext
      next_due       |    as_days
---------------------+----------------
 2026-02-28 00:00:00 | 1 day 12:00:00
```

MySQL and SQLite have no interval column so store whole seconds or months in an integer.

---

## 6. ENUM or CHECK or a Lookup Table

A closed list of values has three homes. Status Management later covers how values move and this section covers what changing the list costs.

| Option | Add a Value | Remove a Value |
|---|---|---|
| PostgreSQL ENUM | Quick with `ADD VALUE` but unusable until the transaction commits | Not supported so build a new type and rewrite |
| MySQL ENUM | Instant at the end and a table copy in the middle | A table copy |
| CHECK on TEXT | Swap the CHECK which scans unless added NOT VALID | The same after fixing old rows |
| Lookup table | One INSERT | Mark it inactive |

Both ENUM kinds sort by declared position and not by name. Use ENUM for short lists that never shrink and CHECK for portability. A lookup table suits values that keep coming or need labels.

---

## 7. JSON and JSONB and Arrays

PostgreSQL has two document types that behave very differently.

- **JSON**: Keeps the exact text with spaces and key order and duplicate keys and parses it on every read. Use it only when the original bytes matter.
- **JSONB**: Keeps a parsed binary form where the last duplicate key wins. Faster to query and the only one that takes a GIN index.

```sql
CREATE INDEX idx_stays_amenities ON stays USING GIN (amenities jsonb_path_ops);

SELECT id FROM stays WHERE amenities @> '{"ac": true, "parking": true}';

SELECT id FROM stays WHERE amenities ->> 'beds' = '4';
```

A GIN index maps what sits inside each document to its rows. The jsonb_path_ops kind is smaller and serves `@>` which asks whether a document contains a fragment. It does nothing for `->>` on one key which needs a B tree on that expression. Changing one key rewrites the whole document.

Arrays such as `tags text[]` suit a short list that is read whole and never joined. GIN serves them too. Use a child table once elements need a foreign key or their own columns. First Normal Form showed why packed lists hurt.

---

## 8. Files and Special Types

BYTEA and BLOB can hold a file but every backup and replica then copies it again. Large values also churn the buffer cache and the write ahead log and each download passes through the database.

```sql
CREATE TABLE id_proofs (
  id            BIGINT      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  devotee_id    BIGINT      NOT NULL REFERENCES devotees (id),
  storage_key   TEXT        NOT NULL UNIQUE,
  content_type  TEXT        NOT NULL,
  size_bytes    BIGINT      NOT NULL CHECK (size_bytes > 0),
  sha256        BYTEA       NOT NULL CHECK (length(sha256) = 32),
  uploaded_from INET,
  uploaded_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
```

> **Golden Rule**
> 
> Keep files in object storage and only the key and checksum in the row.

Two special types are worth knowing. INET stores an IPv4 or IPv6 address and CIDR stores a network so `uploaded_from << '10.20.0.0/16'` finds an office range. PostGIS adds geography where `ST_DWithin` finds stays within 2 km of the temple.

---

## 9. Implicit Casts That Skip an Index

An index is sorted by the column's own type. If the column must be converted before comparing then every row gets read.

![MySQL converts every stored mobile and skips the index while PostgreSQL refuses and SQLite turns the number into text](../images/data-types/cast-trap.png)

*The quiet engine is the dangerous one.*

| Engine | Trap | Result |
|---|---|---|
| MySQL | VARCHAR column against a number | Every row converted and `'9822012345abc'` matches too |
| PostgreSQL | `id = 42.0` on BIGINT | Column cast to NUMERIC and a Seq Scan |
| PostgreSQL | `paid_at::date = '2026-07-20'` | Index hidden so use a range on paid_at |
| SQL Server | NVARCHAR parameter on VARCHAR | CONVERT_IMPLICIT and an index scan |

Store codes like mobile numbers and PIN codes as text since nobody adds them. Send parameters in the column's type and read EXPLAIN with the types the app really sends.

> **Golden Rule**
> 
> Compare a column only with a value of its own type. A cast on the column side turns a search into a scan.

---

## 10. SQLite Affinity and STRICT Tables

SQLite stores a type with each value. A declared type only gives the column an affinity which is a preference.

| Declared Type Contains | Affinity | Surprise |
|---|---|---|
| INT | INTEGER | 'two' is kept as text |
| CHAR or CLOB or TEXT | TEXT | VARCHAR(4) never checks length |
| BLOB or nothing | BLOB | Values stay as given |
| REAL or FLOA or DOUB | REAL | Whole numbers become floats |
| Anything else | NUMERIC | STRING and DATETIME land here so '02186' becomes 2186 |

The first matching rule wins. A STRICT table from SQLite 3.37 allows only INT and INTEGER and REAL and TEXT and BLOB and ANY. It refuses values that would lose information yet still turns the text '2' into 2.

---

## 11. One Type in Three Engines

Use this map when a schema moves between engines or tests run on SQLite.

| Need | PostgreSQL | MySQL | SQLite |
|---|---|---|---|
| Id or counter | BIGINT | BIGINT | INTEGER |
| Exact decimal | `NUMERIC(p,s)` | `DECIMAL(p,s)` | INTEGER paise |
| Yes or no | BOOLEAN | TINYINT(1) | INTEGER 0 or 1 |
| Calendar day | DATE | DATE | TEXT like `2026-07-20` |
| Moment | TIMESTAMPTZ | DATETIME(6) in UTC | TEXT in ISO 8601 UTC |
| Document | JSONB | JSON | TEXT with JSON functions |
| List | `text[]` | JSON | TEXT holding JSON |
| Closed list | ENUM or CHECK | ENUM | TEXT with CHECK |

---

## 12. A Real Story: The Phone Number That Stalled the Ashadhi Bookings

Pandharpur in Solapur district fills with pilgrims every Ashadhi Ekadashi. Many walk for weeks to reach it.

A startup there lists about 7,800 rooms in guest houses around the town. Owner Sudam Lokhande opens Ashadhi bookings at 10 AM a month ahead and rooms usually go within 20 minutes. Developer Pournima Dhavale built the API on MySQL 8 where 26 lakh devotees sat in a users table with a unique index on `mobile VARCHAR(10)`.

In June 2026 a new Android release moved login to a number pad and sent mobile as a JSON number. The API passed it straight into the OTP lookup. Tests used strings and two quiet days hid the slow logins.

At 10 AM on opening day 120 OTP requests arrived each second. Each read every row for about 0.8 seconds of CPU on a 16 vCPU database. Bookings queued behind them and by 10:40 only 1,100 rooms were sold.

![Each OTP lookup read 26 lakh rows and 120 a second swamped 16 vCPUs so only 1,100 of 7,800 rooms sold by 10:40](../images/data-types/story.png)

*Two missing quotes cost the busiest hour of the year.*

Pournima found `Rows_examined: 2604118` for one login in the slow log. EXPLAIN showed type ALL and key NULL with a warning that a type conversion blocked the index.

> 💡 **Step by Step**
> 
> - She made the API turn mobile into a string and logins fell to about 1 ms by 10:47.
> - The login schema now refuses anything but a 10 digit string.
> - A CHECK with `REGEXP_LIKE` guards the column itself.
> - CI now fails any busy query whose EXPLAIN shows type ALL.
> - An alert fires when a query examines more than 10,000 rows.

In October the Kartiki Ekadashi window opened at 140 lookups a second and the database stayed under 20 percent CPU.

---

## 13. See Affinity and Overflow and the Cast Trap in SQLite

This demo stores bad values in a loose table and a STRICT one. It runs an INT sized id past its limit and then compares query plans for 2 lakh devotees.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
const one = (sql, ...params) => db.prepare(sql).get(...params);
const plan = (sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).join(" then ");
const run = (sql, ...params) => {
  try {
    db.prepare(sql).run(...params);
    return "saved";
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const indian = (n) => new Intl.NumberFormat("en-IN").format(n);

console.log("1. A loose table where declared types are only hints");
db.exec(`
  CREATE TABLE bookings_loose (
    room_code VARCHAR(4),
    std_code  STRING,
    nights    INTEGER,
    check_in  DATETIME,
    is_paid   BOOLEAN
  );
`);
const addLoose = db.prepare("INSERT INTO bookings_loose VALUES (?, ?, ?, ?, ?)");
addLoose.run("DN-1204", "02186", "two", "next Monday", "maybe");
addLoose.run("DN-1205", "02186", 3, "2026-07-20", 1);
const loose = one(`SELECT room_code, typeof(room_code) AS t1, std_code, typeof(std_code) AS t2,
  nights, typeof(nights) AS t3, check_in, typeof(check_in) AS t4, is_paid, typeof(is_paid) AS t5
  FROM bookings_loose WHERE rowid = 1`);
console.log(`  room_code VARCHAR(4) kept '${loose.room_code}' as ${loose.t1}`);
console.log(`  std_code STRING turned '02186' into ${loose.std_code} as ${loose.t2}`);
console.log(`  nights INTEGER kept '${loose.nights}' as ${loose.t3}`);
console.log(`  check_in DATETIME kept '${loose.check_in}' as ${loose.t4}`);
console.log(`  is_paid BOOLEAN kept '${loose.is_paid}' as ${loose.t5}`);
console.log(`  SUM(nights) over both rows: ${one("SELECT SUM(nights) AS n FROM bookings_loose").n}`);
console.log("");

console.log("2. A STRICT table checks every value");
console.log(`  VARCHAR(4) in a STRICT table: ${run("CREATE TABLE t (room_code VARCHAR(4)) STRICT")}`);
db.exec(`
  CREATE TABLE bookings (
    id        INTEGER PRIMARY KEY,
    room_code TEXT    NOT NULL CHECK (length(room_code) <= 7),
    std_code  TEXT    NOT NULL,
    nights    INTEGER NOT NULL CHECK (nights BETWEEN 1 AND 7),
    check_in  TEXT    NOT NULL CHECK (date(check_in) IS check_in),
    is_paid   INTEGER NOT NULL CHECK (is_paid IN (0, 1))
  ) STRICT;
`);
const add = "INSERT INTO bookings (room_code, std_code, nights, check_in, is_paid) VALUES (?, ?, ?, ?, ?)";
console.log(`  good row: ${run(add, "DN-1205", "02186", 3, "2026-07-20", 1)}`);
console.log(`  nights given 'two': ${run(add, "DN-1206", "02186", "two", "2026-07-20", 0)}`);
console.log(`  nights given '2' as text: ${run(add, "DN-1207", "02186", "2", "2026-07-20", 0)}`);
console.log(`  nights given 2.5: ${run(add, "DN-1208", "02186", 2.5, "2026-07-20", 0)}`);
console.log(`  check_in given 'next Monday': ${run(add, "DN-1209", "02186", 1, "next Monday", 0)}`);
console.log(`  is_paid given 2: ${run(add, "DN-1210", "02186", 1, "2026-07-20", 2)}`);
const strict = one("SELECT std_code, typeof(std_code) AS t1, nights, typeof(nights) AS t2 FROM bookings WHERE room_code = 'DN-1207'");
console.log(`  stored std_code '${strict.std_code}' as ${strict.t1} and nights ${strict.nights} as ${strict.t2}`);
console.log("");

console.log("3. Integers that run out");
db.exec(`
  CREATE TABLE otp_requests (
    id     INTEGER PRIMARY KEY CHECK (id <= 2147483647),
    mobile TEXT    NOT NULL
  ) STRICT;
  INSERT INTO otp_requests (id, mobile) VALUES (2147483645, '9822000001');
`);
for (let i = 2; i <= 4; i++) {
  const next = one("SELECT MAX(id) + 1 AS n FROM otp_requests").n;
  console.log(`  request ${i} would get id ${next}: ${run("INSERT INTO otp_requests (mobile) VALUES (?)", `982200000${i}`)}`);
}
const days = Math.floor(2147483647 / 3000000);
const years = (9223372036854775807n / 3000000n / 365n / 100000000n).toString();
console.log(`  at 30 lakh rows a day a 4 byte INT lasts ${days} days`);
console.log(`  at 30 lakh rows a day an 8 byte BIGINT lasts about ${years.slice(0, -1)}.${years.slice(-1)} billion years`);
const sum = one("SELECT 9223372036854775807 + 1 AS v, typeof(9223372036854775807 + 1) AS t");
console.log(`  largest INTEGER plus 1 becomes ${sum.t} ${sum.v}`);
console.log(`  SUM over the same two values: ${run("SELECT SUM(x) FROM (SELECT 9223372036854775807 AS x UNION ALL SELECT 1)")}`);
const big = db.prepare("SELECT 9007199254740993 AS id");
const readId = () => {
  try {
    return big.get().id;
  } catch (err) {
    return `refused (${err.message})`;
  }
};
console.log(`  reading id 9007199254740993 as a JavaScript number: ${readId()}`);
big.setReadBigInts(true);
console.log(`  reading the same id as a BigInt: ${readId()}`);
console.log("");

console.log("4. The cast that skips an index");
db.exec(`
  CREATE TABLE devotees (
    id     INTEGER PRIMARY KEY,
    mobile TEXT    NOT NULL UNIQUE,
    city   TEXT    NOT NULL
  ) STRICT;
  CREATE TABLE otp_log_int (id INTEGER PRIMARY KEY, mobile INTEGER NOT NULL) STRICT;
  CREATE TABLE otp_log_text (id INTEGER PRIMARY KEY, mobile TEXT NOT NULL) STRICT;
`);
const addDevotee = db.prepare("INSERT INTO devotees (mobile, city) VALUES (?, ?)");
const cities = ["Pune", "Solapur", "Latur", "Nanded", "Satara"];
db.exec("BEGIN");
for (let i = 0; i < 200000; i++) addDevotee.run(String(9822000000 + i), cities[i % cities.length]);
db.exec("COMMIT");
console.log(`  devotees loaded: ${indian(one("SELECT COUNT(*) AS n FROM devotees").n)}`);
console.log(`  mobile = '9822012345': ${plan("SELECT id FROM devotees WHERE mobile = '9822012345'")}`);
console.log(`  mobile = 9822012345: ${plan("SELECT id FROM devotees WHERE mobile = 9822012345")}`);
console.log(`  mobile = CAST(? AS INTEGER): ${plan("SELECT id FROM devotees WHERE mobile = CAST(? AS INTEGER)")}`);
console.log(`  join to an INTEGER mobile column: ${plan("SELECT d.id FROM otp_log_int o JOIN devotees d ON d.mobile = o.mobile")}`);
console.log(`  join to a TEXT mobile column: ${plan("SELECT d.id FROM otp_log_text o JOIN devotees d ON d.mobile = o.mobile")}`);
let converted = 0;
db.function("as_number", (v) => {
  converted++;
  return Number(v);
});
const byCast = db.prepare("SELECT id FROM devotees WHERE as_number(mobile) = 9822012345").all();
console.log(`  converting every stored mobile to a number found id ${byCast[0].id} after ${indian(converted)} conversions`);
converted = 0;
const byText = db.prepare("SELECT id FROM devotees WHERE mobile = ?").all("9822012345");
console.log(`  comparing text with text found id ${byText[0].id} after ${indian(converted)} conversions`);
```

Save the file as data_types.mjs and run `node data_types.mjs` in a terminal.

```plaintext
1. A loose table where declared types are only hints
  room_code VARCHAR(4) kept 'DN-1204' as text
  std_code STRING turned '02186' into 2186 as integer
  nights INTEGER kept 'two' as text
  check_in DATETIME kept 'next Monday' as text
  is_paid BOOLEAN kept 'maybe' as text
  SUM(nights) over both rows: 3

2. A STRICT table checks every value
  VARCHAR(4) in a STRICT table: refused (unknown datatype for t.room_code: "VARCHAR(4)")
  good row: saved
  nights given 'two': refused (cannot store TEXT value in INTEGER column bookings.nights)
  nights given '2' as text: saved
  nights given 2.5: refused (cannot store REAL value in INTEGER column bookings.nights)
  check_in given 'next Monday': refused (CHECK constraint failed: date(check_in) IS check_in)
  is_paid given 2: refused (CHECK constraint failed: is_paid IN (0, 1))
  stored std_code '02186' as text and nights 2 as integer

3. Integers that run out
  request 2 would get id 2147483646: saved
  request 3 would get id 2147483647: saved
  request 4 would get id 2147483648: refused (CHECK constraint failed: id <= 2147483647)
  at 30 lakh rows a day a 4 byte INT lasts 715 days
  at 30 lakh rows a day an 8 byte BIGINT lasts about 8.4 billion years
  largest INTEGER plus 1 becomes real 9223372036854776000
  SUM over the same two values: refused (integer overflow)
  reading id 9007199254740993 as a JavaScript number: refused (Value is too large to be represented as a JavaScript number: 9007199254740993)
  reading the same id as a BigInt: 9007199254740993

4. The cast that skips an index
  devotees loaded: 2,00,000
  mobile = '9822012345': SEARCH devotees USING COVERING INDEX sqlite_autoindex_devotees_1 (mobile=?)
  mobile = 9822012345: SEARCH devotees USING COVERING INDEX sqlite_autoindex_devotees_1 (mobile=?)
  mobile = CAST(? AS INTEGER): SCAN devotees USING COVERING INDEX sqlite_autoindex_devotees_1
  join to an INTEGER mobile column: SCAN d USING COVERING INDEX sqlite_autoindex_devotees_1 then BLOOM FILTER ON o (mobile=?) then SEARCH o USING AUTOMATIC COVERING INDEX (mobile=?)
  join to a TEXT mobile column: SCAN o then SEARCH d USING COVERING INDEX sqlite_autoindex_devotees_1 (mobile=?)
  converting every stored mobile to a number found id 12346 after 2,00,000 conversions
  comparing text with text found id 12346 after 0 conversions
```

Here is what each part of the code does.

1. **bookings_loose.** Types are only hints so bad values stay and SUM counts two as zero.
2. **bookings.** STRICT and CHECK refuse text and fractions and a fake date.
3. **otp_requests.** A CHECK caps the id at the INT limit.
4. **big.** Reads an id above 2 to the power 53 as a number and as a BigInt.
5. **plan and as_number.** Print each query plan and count conversions the way MySQL converts.

A bare number still uses the index because SQLite turns it into text. A CAST to INTEGER flips the rule and converts the column. The INTEGER join reads every devotee and the counted lookup needed 2,00,000 conversions to find one.

Try these changes yourself.

1. Declare std_code as TEXT in the loose table and check the leading zero.
2. Change otp_log_int to TEXT and watch the join plan turn into SEARCH.
3. Add a FLOATING POINT column and insert '3.0' to see which affinity it gets.

---

## 14. Common Mistakes

These show up in schema reviews and outage reports.

- INT ids on tables that grow with traffic.
- Widening a key and forgetting the foreign keys.
- Rounding in one place while the bill rounds in another.
- Converting TIMESTAMP to TIMESTAMPTZ from the wrong session zone.
- Comparing a text column with a number.
- Uploaded files in BYTEA or BLOB columns.

---

## 15. Interview Questions

These come up in DBMS and schema design rounds.

| Question | Short Answer |
|---|---|
| What happens when an INT id runs out? | Inserts fail and widening rewrites the table and every referencing column. |
| What does TIMESTAMPTZ store? | UTC microseconds since 2000 and no zone. |
| ENUM or a lookup table? | ENUM for short fixed lists. A lookup table when values change. |
| Why is an index on VARCHAR skipped? | A comparison with a number casts the column on every row. |
| What is a STRICT table in SQLite? | One that refuses values that do not fit the declared type. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- INT runs out near 2.1 billion so default to BIGINT.
- NUMERIC rounds extra decimals and refuses extra whole digits.
- Order columns from 8 bytes down.
- TIMESTAMPTZ stores a UTC instant with no zone.
- ENUM is quick to grow and hard to shrink while JSONB pairs with GIN.
- Files go to object storage and comparisons stay within one type.

The next lesson **Schema Organization** groups these tables into schemas so each part of the business gets its own space.
