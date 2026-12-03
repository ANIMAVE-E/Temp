# Expression Index

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/expression-index

A plain index keeps column values exactly as written. Many queries ask about a computed form instead such as an email in lowercase or the day of a timestamp or one key inside a JSON document. Wrap the column in a function and the plain index cannot help. An expression index keeps the computed value as its key so the same condition becomes a quick search.

![An index on lower(buyer_email) keeps the lowered email as its key. A query that repeats it reads 25 rows and one that adds trim scans 1,00,000](../images/expression-index/overview.png)

*One computed key and the rules that come with it.*

This lesson covers sargable conditions and exact matching and the immutability rules with the PostgreSQL time zone trap. JSON fields and MySQL and generated columns and statistics and write cost follow. A story from a pomegranate packhouse in Phaltan and a SQLite demo close it.

---

## 1. Understanding the Words

Each engine has its own name for the same idea.

| Term | Meaning |
|---|---|
| Expression index | An index whose keys are computed from columns |
| Function based index | The Oracle name for it |
| Functional key part | The MySQL name since 8.0.13 |
| Sargable | A condition an index search can answer |
| IMMUTABLE | PostgreSQL label for a result that depends only on the arguments forever |
| STABLE | Fixed within one statement but may read settings such as TimeZone |
| Deterministic | The SQLite and MySQL word for same input and same output |
| Generated column | A computed column. VIRTUAL computes on read and STORED saves it |

> 💡 **Think of It Like This**
> 
> Think about the office of a big school. The admission register lists students in joining order with the full date of birth. Sports meet groups go by birth year so the sports teacher keeps asking for everyone born in 2012.
> 
> One clerk starts a card box. Each card shows a birth year and an admission number and the cards stand sorted by year. Every new admission means one more card.
> 
> Born in 2012 now takes a minute. Born in June still means the register because no card shows a month. He never files by age because ages change on birthdays and the box would go wrong within a year.
> 
> **The register is the table and the card box is the expression index. Birth year is the stored expression and born in 2012 is a query that matches it. Born in June is a near miss that needs its own index. Age is a function that is not immutable and the card for each admission is the write cost.**

---

## 2. Why a Function Hides the Column

A B tree is sorted by the stored value. A condition is sargable when it can become a search on that order.

Run `WHERE lower(buyer_email) = ?` against an index on buyer_email. Capitals sort before small letters so three spellings of one buyer sit far apart. Only calling lower on every row can find them so it scans.

![In the plain index the three spellings of buyer0417 sit thousands of keys apart. In the lowered index all 25 rows share one key](../images/expression-index/sorted.png)

*The same buyer in two sort orders.*

Index the computed value and the condition becomes an ordinary search.

```sql
CREATE INDEX crates_buyer_lower ON crates (lower(buyer_email));
CREATE INDEX growers_last4 ON growers (right(mobile, 4));

SELECT id FROM growers WHERE right(mobile, 4) = '4512';
```

PostgreSQL 17 ran the last query as a Bitmap Index Scan on growers_last4. Unique Constraints and Soft Delete indexed a lowered email and Unique Index a hash while B Tree Index promised these last four digits.

Rewrite first. When the work can move to the value side a plain index serves the query.

| Not Sargable | Sargable Rewrite |
|---|---|
| `date(graded_at) = '2026-03-10'` | `graded_at >= '2026-03-10' AND graded_at < '2026-03-11'` |
| `kg * 1000 > 4500` | `kg > 4.5` |

Lowercase matching and last digits and JSON fields have no such rewrite. For letter case alone there are other routes.

- **citext in PostgreSQL.** A type that compares without regard to capitals.
- **Nondeterministic collation in PostgreSQL.** An ICU collation with `deterministic = false` treats capitals and small letters alike but LIKE on it failed on PostgreSQL 17.
- **COLLATE NOCASE in SQLite.** It folds only the 26 English letters.

---

## 3. The Query Must Match the Expression

The planner compares the WHERE expression with the index expression as a tree. It does no algebra and never asks whether two expressions mean the same.

![Repeating lower(buyer_email) or a timezone call used the index while trim or a suffix LIKE or Asia/Calcutta or the jsonb arrow scanned](../images/expression-index/near-miss.png)

*Six queries checked on PostgreSQL 17.*

- **Same meaning is not enough.** Asia/Calcutta is an old alias of Asia/Kolkata with the same clock. The constant differs so the index was skipped.
- **Same tree is fine.** PostgreSQL turns AT TIME ZONE into a timezone call so both forms matched.
- **Operand order.** `? = lower(buyer_email)` still used the index in SQLite. MySQL docs say `1 + f1` does not match a generated column on `f1 + 1`.
- **Types must match.** `info -> 'city'` returns jsonb while the index holds text.

> **Golden Rule**
> 
> Copy the indexed expression into the query exactly. Keep it in one shared constant or view so nobody retypes it.

---

## 4. Only Immutable and Deterministic Functions

An entry is computed once at write time and trusted for years. If a row could give another result tomorrow the stored key would go stale. So engines refuse functions that are not fixed.

```sql
CREATE INDEX crates_day ON crates ((graded_at::date));
ERROR:  functions in index expression must be marked IMMUTABLE

CREATE INDEX crates_ist_day
  ON crates (((graded_at AT TIME ZONE 'Asia/Kolkata')::date));
CREATE INDEX
```

Casting a timestamptz to date is only STABLE because it reads the session TimeZone. A crate graded at 00:30 IST on 10 March gave 2026-03-10 under Asia/Kolkata and 2026-03-09 under UTC.

![A crate graded at 00:30 IST gives 10 March under Asia/Kolkata and 9 March under UTC so the cast is refused](../images/expression-index/timezone.png)

*Why PostgreSQL refuses a cast that reads TimeZone.*

Naming the zone fixes the answer for every session. `date(graded_at)` and `date_trunc('day', graded_at)` failed too while the three argument `date_trunc` with a zone passed. A local date column written by the app also works.

IMMUTABLE is a promise that PostgreSQL never checks. A test function marked IMMUTABLE read a euro rate from a table. After the rate changed an index scan found 0 rows for the new rupee value and a sequential scan found 200.

SQLite wants deterministic functions. Part 6 of the demo shows `random()` and `'now'` and the localtime modifier refused while a fixed `'+330 minutes'` passed. A JavaScript function needs the deterministic flag.

---

## 5. Fields Inside JSON

One key inside a JSON document can be indexed like any expression.

```sql
CREATE INDEX crates_city ON crates ((info->>'city'));
SELECT id FROM crates WHERE info->>'city' = 'Rotterdam';

CREATE INDEX crates_lot_json ON crates (json_extract(grading, '$.lot'));
SELECT id, kg FROM crates WHERE json_extract(grading, '$.lot') = 'L0417';
```

PostgreSQL needs the extra parentheses whenever the expression is not a plain function call. Without them it raised a syntax error at the arrow.

The index serves only that operator and key. `info -> 'city' = '"Rotterdam"'` and `info #>> '{city}'` both gave a Seq Scan on PostgreSQL 17. In SQLite `grading ->> '$.lot'` missed a json_extract index.

Searching any key of the whole document needs a GIN index and the GIN Index lesson covers it.

---

## 6. MySQL Functional Key Parts

MySQL 8.0.13 added indexes on expressions. Each one sits in its own parentheses inside the key list.

```sql
CREATE TABLE growers (
  id     BIGINT AUTO_INCREMENT PRIMARY KEY,
  mobile VARCHAR(15) NOT NULL,
  INDEX growers_last4 ((RIGHT(mobile, 4)))
);

CREATE INDEX crates_lot ON crates
  ((CAST(grading->>'$.lot' AS CHAR(8)) COLLATE utf8mb4_bin));
```

- **Hidden column.** Each functional key part is a hidden virtual generated column. Only the index takes space.
- **Limits.** Allowed in a UNIQUE index but never in a primary key or foreign key. No bare column name and no prefix length.
- **JSON needs CAST.** `->>` returns LONGTEXT which cannot be indexed. CAST picks the server collation while `->>` returns utf8mb4_bin so without COLLATE the docs say the index goes unused.

The older way is a generated column with an index and it remains a clear option.

```sql
ALTER TABLE crates
  ADD COLUMN lot VARCHAR(8)
    AS (JSON_UNQUOTE(JSON_EXTRACT(grading, '$.lot'))) VIRTUAL,
  ADD INDEX crates_lot (lot);
```

InnoDB keeps an indexed VIRTUAL value only inside the index. The optimizer uses it even when a query repeats the expression instead of the name if it is identical with the same result type. Generated columns allow only literals and operators and deterministic built in functions.

---

## 7. Generated Column or Expression Index

Both put a computed key in an index. The difference is whether the value also gets a name.

| Point | Expression Index | Generated Column With an Index |
|---|---|---|
| How queries reach it | Repeat the exact expression | Use the name. MySQL also matches the expression while SQLite and PostgreSQL 17 did not |
| Near miss risk | One different constant | A name cannot drift |
| Table storage | None | None for VIRTUAL in SQLite and MySQL. STORED adds bytes per row |
| Adding to a big table | CREATE INDEX CONCURRENTLY in PostgreSQL | PostgreSQL 17 has only STORED and the ALTER rewrote the table. SQLite adds only VIRTUAL |
| Seen by tools | Hidden | Visible to `SELECT *` and ORMs |

- **Pick an Expression Index**: One or two queries need the value and you want no schema change.
- **Pick a Generated Column**: Many queries and reports need it and a name stops near misses.

---

## 8. Statistics and Write Cost

The planner needs row estimates for a computed value too. Column statistics say nothing about a JSON key.

```plaintext
Right after CREATE INDEX crates_city
  Bitmap Heap Scan on crates  (rows=500)    city Mumbai
  Bitmap Heap Scan on crates  (rows=500)    city Rotterdam

After ANALYZE crates
  Bitmap Heap Scan on crates  (rows=39950)  city Mumbai
  Bitmap Heap Scan on crates  (rows=1023)   city Rotterdam

SELECT tablename, attname, n_distinct FROM pg_stats WHERE tablename = 'crates_city';
  crates_city | expr | 6
```

Mumbai held 40,000 of 1,00,000 rows and Rotterdam 1,000. With nothing gathered PostgreSQL guessed half a percent for both. ANALYZE gathers statistics on every expression index and pg_stats files them under the index name. CREATE INDEX does not so run ANALYZE after it. Since version 14 `CREATE STATISTICS crates_grade ON (info->>'grade') FROM crates` does this with no index. Grade C moved from 500 to 10,057 against 10,000 real rows.

Every insert computes each indexed expression. In SQLite an update recomputes one only when a column it reads changes. In part 7 of the demo a JavaScript function ran 0 times for 1,000 kg changes and 2,000 times for 1,000 email changes because SQLite works out the old key and the new key.

> **Golden Rule**
> 
> Keep index expressions cheap and built in. A slow user function slows every write and one that reads a table breaks the immutability promise.

---

## 9. A Real Story: The Zone Name Node Printed

Pomegranate orchards around Phaltan in Satara district send fruit to city markets and to the port.

Vishwas Dhaygude runs a packhouse there. A grading line weighs each crate and sends a JSON report. In season it grades about 9,000 crates a day and the crates table held 65 lakh rows by January 2026. Developer Dhanashree Sutar built the system on PostgreSQL 17 with a Node.js service.

Five shed screens show today's crates per buyer and grade every 30 seconds. Indexing a cast of graded_at to date failed as not immutable. So she indexed the IST day with AT TIME ZONE 'Asia/Kolkata' and her psql test took milliseconds. The shed saw no change.

In late January export buyers booked containers for Rotterdam. Refreshes took about 4 seconds or timed out so loaders could not count ready grade A crates. The reefer truck left two hours late and 1,400 crates missed the vessel.

![The Node service wrote Asia/Calcutta so the planner scanned 65 lakh rows and the reefer truck left late](../images/expression-index/story.png)

*Fast in testing and slow in the shed.*

Vishwas asked for a bigger server. Dhanashree asked for one evening first.

> 💡 **Step by Step**
> 
> - pg_stat_statements put the screen query on top at about 4 seconds a call.
> - EXPLAIN on the exact text from the log showed a sequential scan filtering on 'Asia/Calcutta'.
> - pg_get_indexdef showed 'Asia/Kolkata'. Same clock but the planner compares text.
> - The service read the zone from `Intl.DateTimeFormat().resolvedOptions().timeZone` and Node prints Asia/Calcutta even with TZ set to Asia/Kolkata.
> - One day is just a range. The service now sends IST midnight and the next midnight against a plain index on graded_at. She dropped the expression index so 9,000 daily inserts update one index less.
> - A release check runs EXPLAIN on every screen query and fails on a sequential scan of crates.

Refreshes fell to about 30 ms on the same server and the February containers left on time.

---

## 10. Test Expression Indexes in SQLite

This demo loads 1,00,000 crates with emails typed three ways and a JSON grading report. It prints plans and rows examined and then tries a generated column and refused functions and write cost.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");

db.exec(`CREATE TABLE crates (
  id          INTEGER PRIMARY KEY,
  buyer_email TEXT NOT NULL,
  graded_at   TEXT NOT NULL,
  kg          REAL NOT NULL,
  grading     TEXT NOT NULL CHECK (json_valid(grading))
) STRICT`);

const pad = (n, w) => String(n).padStart(w, "0");
const monthDays = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
const dayText = (d) => {
  let m = 0;
  while (d >= monthDays[m]) d -= monthDays[m++];
  return `2026-${pad(m + 1, 2)}-${pad(d + 1, 2)}`;
};
const stamp = (i) => {
  const secs = 6 * 3600 + ((i - 1) % 1000) * 45;
  return `${dayText(Math.floor((i - 1) / 1000))} ${pad(Math.floor(secs / 3600), 2)}:${pad(Math.floor((secs % 3600) / 60), 2)}:${pad(secs % 60, 2)}`;
};
const emailOf = (i) => {
  const n = pad(1 + ((i * 37) % 4000), 4);
  return [`Buyer${n}@Example.com`, `buyer${n}@example.com`, `BUYER${n}@EXAMPLE.COM`][i % 3];
};
const gradeOf = (i) => (i % 10 < 6 ? "A" : i % 10 < 9 ? "B" : "C");

const addCrate = db.prepare("INSERT INTO crates (buyer_email, graded_at, kg, grading) VALUES (?, ?, ?, ?)");
const load = (from, to) => {
  db.exec("BEGIN");
  for (let i = from; i <= to; i++) {
    addCrate.run(emailOf(i), stamp(i), 3 + (i % 5) * 0.5, JSON.stringify({ lot: `L${pad(Math.floor((i - 1) / 40) + 1, 4)}`, grade: gradeOf(i) }));
  }
  db.exec("COMMIT");
};
load(1, 100000);

let seen = 0;
db.function("seen", () => {
  seen++;
  return 1;
});
const check = (label, where, ...args) => {
  const sql = `SELECT id, kg FROM crates WHERE ${where}`;
  const detail = db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all(...args).map((r) => r.detail).join(" then ");
  seen = 0;
  const rows = db.prepare(`SELECT id, kg FROM crates WHERE seen() AND ${where}`).all(...args).length;
  console.log(`  ${label}\n    ${detail}\n    rows examined ${seen} and rows returned ${rows}`);
};
const attempt = (label, sql) => {
  try {
    db.exec(sql);
    console.log(`  ${label}: ok`);
  } catch (err) {
    console.log(`  ${label}: ${err.message}`);
  }
};
const pages = (name) => db.prepare("SELECT count(*) AS n FROM dbstat WHERE name = ?").get(name).n;

const total = db.prepare("SELECT count(*) AS n, count(DISTINCT lower(buyer_email)) AS buyers, count(DISTINCT buyer_email) AS spellings FROM crates").get();
console.log(`${total.n} crates from ${total.buyers} buyers typed in ${total.spellings} spellings`);

db.exec("CREATE INDEX crates_buyer ON crates (buyer_email)");
console.log("\n1. A plain index on buyer_email");
check("buyer_email = 'buyer0417@example.com'", "buyer_email = ?", "buyer0417@example.com");
check("lower(buyer_email) = 'buyer0417@example.com'", "lower(buyer_email) = ?", "buyer0417@example.com");

db.exec("CREATE INDEX crates_buyer_lower ON crates (lower(buyer_email))");
console.log("\n2. After CREATE INDEX crates_buyer_lower ON crates (lower(buyer_email))");
check("lower(buyer_email) = 'buyer0417@example.com'", "lower(buyer_email) = ?", "buyer0417@example.com");
check("'buyer0417@example.com' = lower(buyer_email)", "? = lower(buyer_email)", "buyer0417@example.com");
check("near miss lower(trim(buyer_email))", "lower(trim(buyer_email)) = ?", "buyer0417@example.com");
check("near miss upper(buyer_email)", "upper(buyer_email) = ?", "BUYER0417@EXAMPLE.COM");

db.exec("CREATE INDEX crates_graded ON crates (graded_at)");
db.exec("CREATE INDEX crates_day ON crates (date(graded_at))");
console.log("\n3. One day of grading from a text timestamp");
check("date(graded_at) = one day", "date(graded_at) = ?", "2026-03-10");
check("near miss substr(graded_at, 1, 10) = one day", "substr(graded_at, 1, 10) = ?", "2026-03-10");
check("range on the plain index", "graded_at >= ? AND graded_at < ?", "2026-03-10", "2026-03-11");

db.exec("CREATE INDEX crates_lot_json ON crates (json_extract(grading, '$.lot'))");
console.log("\n4. A field inside the JSON grading report");
check("json_extract(grading, '$.lot') = 'L0417'", "json_extract(grading, '$.lot') = ?", "L0417");
check("near miss grading ->> '$.lot'", "grading ->> '$.lot' = ?", "L0417");

db.exec("DROP INDEX crates_lot_json");
console.log("\n5. A generated column with a plain index");
const before = pages("crates");
attempt("ADD COLUMN lot ... STORED", "ALTER TABLE crates ADD COLUMN lot TEXT GENERATED ALWAYS AS (json_extract(grading, '$.lot')) STORED");
attempt("ADD COLUMN lot ... VIRTUAL", "ALTER TABLE crates ADD COLUMN lot TEXT GENERATED ALWAYS AS (json_extract(grading, '$.lot')) VIRTUAL");
console.log(`  table pages before ${before} and after ${pages("crates")}`);
db.exec("CREATE INDEX crates_lot ON crates (lot)");
console.log(`  index crates_lot: ${pages("crates_lot")} pages`);
check("lot = 'L0417'", "lot = ?", "L0417");
check("json_extract(grading, '$.lot') = 'L0417'", "json_extract(grading, '$.lot') = ?", "L0417");

console.log("\n6. Functions SQLite refuses in an index");
db.function("buyer_key_plain", (x) => String(x).trim().toLowerCase());
attempt("abs(random()) % 100", "CREATE INDEX crates_shuffle ON crates (abs(random()) % 100)");
attempt("julianday('now') - julianday(graded_at)", "CREATE INDEX crates_age ON crates (julianday('now') - julianday(graded_at))");
attempt("date(graded_at, 'localtime')", "CREATE INDEX crates_local ON crates (date(graded_at, 'localtime'))");
attempt("JS buyer_key_plain(buyer_email)", "CREATE INDEX crates_key_plain ON crates (buyer_key_plain(buyer_email))");

let computed = 0;
db.function("buyer_key", { deterministic: true }, (x) => {
  computed++;
  return String(x).trim().toLowerCase();
});
const cost = (label, work) => {
  computed = 0;
  work();
  console.log(`  ${label}: buyer_key ran ${computed} times`);
};
console.log("\n7. What a deterministic JS function costs on writes");
cost("CREATE INDEX on buyer_key(buyer_email)", () => db.exec("CREATE INDEX crates_buyer_key ON crates (buyer_key(buyer_email))"));
cost("insert 500 crates", () => load(100001, 100500));
cost("change kg on 1000 crates", () => db.exec("UPDATE crates SET kg = kg + 0.5 WHERE id <= 1000"));
cost("change buyer_email on 1000 crates", () => db.exec("UPDATE crates SET buyer_email = lower(buyer_email) WHERE id <= 1000"));
```

Save the file as expression_index.mjs and run `node expression_index.mjs` in a terminal.

```plaintext
100000 crates from 4000 buyers typed in 12000 spellings

1. A plain index on buyer_email
  buyer_email = 'buyer0417@example.com'
    SEARCH crates USING INDEX crates_buyer (buyer_email=?)
    rows examined 8 and rows returned 8
  lower(buyer_email) = 'buyer0417@example.com'
    SCAN crates
    rows examined 100000 and rows returned 25

2. After CREATE INDEX crates_buyer_lower ON crates (lower(buyer_email))
  lower(buyer_email) = 'buyer0417@example.com'
    SEARCH crates USING INDEX crates_buyer_lower (<expr>=?)
    rows examined 25 and rows returned 25
  'buyer0417@example.com' = lower(buyer_email)
    SEARCH crates USING INDEX crates_buyer_lower (<expr>=?)
    rows examined 25 and rows returned 25
  near miss lower(trim(buyer_email))
    SCAN crates
    rows examined 100000 and rows returned 25
  near miss upper(buyer_email)
    SCAN crates
    rows examined 100000 and rows returned 25

3. One day of grading from a text timestamp
  date(graded_at) = one day
    SEARCH crates USING INDEX crates_day (<expr>=?)
    rows examined 1000 and rows returned 1000
  near miss substr(graded_at, 1, 10) = one day
    SCAN crates
    rows examined 100000 and rows returned 1000
  range on the plain index
    SEARCH crates USING INDEX crates_graded (graded_at>? AND graded_at<?)
    rows examined 1000 and rows returned 1000

4. A field inside the JSON grading report
  json_extract(grading, '$.lot') = 'L0417'
    SEARCH crates USING INDEX crates_lot_json (<expr>=?)
    rows examined 40 and rows returned 40
  near miss grading ->> '$.lot'
    SCAN crates
    rows examined 100000 and rows returned 40

5. A generated column with a plain index
  ADD COLUMN lot ... STORED: cannot add a STORED column
  ADD COLUMN lot ... VIRTUAL: ok
  table pages before 2047 and after 2047
  index crates_lot: 337 pages
  lot = 'L0417'
    SEARCH crates USING INDEX crates_lot (lot=?)
    rows examined 40 and rows returned 40
  json_extract(grading, '$.lot') = 'L0417'
    SCAN crates
    rows examined 100000 and rows returned 40

6. Functions SQLite refuses in an index
  abs(random()) % 100: non-deterministic functions prohibited in index expressions
  julianday('now') - julianday(graded_at): non-deterministic use of julianday() in an index
  date(graded_at, 'localtime'): non-deterministic use of date() in an index
  JS buyer_key_plain(buyer_email): non-deterministic functions prohibited in index expressions

7. What a deterministic JS function costs on writes
  CREATE INDEX on buyer_key(buyer_email): buyer_key ran 100000 times
  insert 500 crates: buyer_key ran 500 times
  change kg on 1000 crates: buyer_key ran 0 times
  change buyer_email on 1000 crates: buyer_key ran 2000 times
```

Here is what each part of the code does.

1. **crates and load.** Each buyer appears 25 times in three spellings and each day has 1,000 crates.
2. **seen.** A JavaScript function placed first in WHERE that counts every row SQLite reads.
3. **check.** Prints the plan and rows examined and returned for one condition.
4. **Part 5.** Adds lot as a VIRTUAL generated column and indexes it.
5. **buyer_key.** A deterministic JavaScript function that counts its own calls.

Notice that the plain index found 8 of 25 rows for one exact spelling. The date index and the range read the same 1,000 rows. The VIRTUAL column left the table at 2,047 pages and its index ignored a query that spelled out json_extract.

Try these changes yourself.

1. Query a week with `date(graded_at) BETWEEN ? AND ?` and compare it with the range on crates_graded.
2. Index `buyer_email COLLATE NOCASE` and query with `buyer_email = ? COLLATE NOCASE`.
3. Index `kg * 1000` and query `1000 * kg` to see whether operand order matters.

---

## 11. Common Mistakes

These turn up in code reviews and slow query logs.

- Wrapping an indexed column in a function and expecting the plain index to help.
- Typing the expression one way in the index and another way in the app.
- Building an expression index where a range on the bare column works.
- Marking a function IMMUTABLE when it reads a table or a setting.
- Skipping ANALYZE after building one.

---

## 12. Interview Questions

Expect these in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| What is an expression index? | An index whose keys are computed from columns. |
| Why can `WHERE lower(email) = ?` not use an index on email? | The index is sorted by raw values so lower must run on every row. |
| Why is an index on `created_at::date` refused? | The cast reads TimeZone so it is only STABLE. Use AT TIME ZONE with a fixed zone. |
| How do you index a JSON field? | `((data->>'city'))` in PostgreSQL and json_extract in SQLite. MySQL needs CAST with COLLATE. |
| Expression index or generated column? | A generated column when many queries need it by name. An expression index for a few. |
| What follows CREATE INDEX on an expression? | ANALYZE so the planner gets statistics on the computed values. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- The index keeps a computed value such as a lowered email or an IST day or a JSON field.
- A function on the column makes a condition non sargable. Rewrite to a range first.
- The query must repeat the indexed expression exactly.
- PostgreSQL wants IMMUTABLE and SQLite deterministic functions. Name the zone with AT TIME ZONE.
- MySQL writes functional key parts in double parentheses and generated columns still work.
- Run ANALYZE after building one and keep it cheap because writes compute it.

The next lesson **Covering Index** answers a query from the index alone without visiting the table.
