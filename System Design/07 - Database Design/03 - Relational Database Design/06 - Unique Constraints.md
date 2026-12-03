# Unique Constraints

*Database Design › Relational Database Design*

Source: https://algorithmxlr8.io/database-design/unique-constraints

A UNIQUE rule says a value may sit in only one row. One account per GSTIN and one login per email are UNIQUE rules. Most teams first write the rule in app code. It breaks the day two requests arrive together or someone types the value in lowercase. Earlier lessons used UNIQUE for alternate keys and composite pairs. This lesson makes the rule actually hold.

![Plain values and case and format and live rows each get a unique index checked on every write](../images/unique-constraints/overview.png)

*Four shapes of one promise.*

It covers the constraint and the index behind it and why app checks race. Then come clean error handling and case and formatting and rules for some rows only. NULL and old duplicates close the theory. A story from a potato firm in Deesa shows one GSTIN holding three credit lines.

---

## 1. Understanding the Words

These words come up whenever a value must not repeat.

| Term | Meaning |
|---|---|
| UNIQUE constraint | A named rule in the table definition that no two rows share a value |
| Unique index | An index that refuses a second entry with the same key |
| Expression index | An index on a computed value |
| Partial index | An index holding only rows that match its WHERE |
| Normalising | Turning every typed form of a value into one stored form |
| Upsert | An insert that changes the existing row when the key is taken |

> 💡 **Think of It Like This**
> 
> Think about LPG gas connections. The rule is one active connection per household. Years ago a family could hold two because each distributor searched only his own register. One shop wrote Ramesh Kumar and another wrote R KUMAR.
> 
> Today one central record linked to Aadhaar refuses a second active connection whichever shop asks and however the name is spelt. A family that surrenders its connection can open a fresh one later.
> 
> **Each register is the app check that cannot see other sessions. The central record is the unique index. Reading every spelling as one person is normalising. One active connection per household is a partial unique rule and a surrendered connection is a closed row the rule ignores.**

---

## 2. UNIQUE Constraint or Unique Index

Both stop repeats with the same machinery. A constraint is a rule stored in the catalog and the database builds a unique index to enforce it.

```sql
CREATE TABLE buyers (
  id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  gstin  TEXT,
  mobile TEXT NOT NULL,
  email  TEXT NOT NULL,
  CONSTRAINT buyers_gstin_key UNIQUE (gstin)
);

CREATE UNIQUE INDEX buyers_mobile_key ON buyers (mobile);
CREATE UNIQUE INDEX buyers_email_key ON buyers (lower(email));
```

| Question | UNIQUE Constraint | Unique Index |
|---|---|---|
| Works on an expression | No | Yes |
| Covers only rows matching WHERE | No | Yes in PostgreSQL and SQLite and SQL Server |
| Named in ON CONFLICT ON CONSTRAINT | Yes | No. List its columns instead |
| Foreign key target in PostgreSQL | Yes | Only a plain one with no WHERE |

Use a constraint for a plain column rule because every tool understands it. Use a unique index when the rule needs an expression or a WHERE. PostgreSQL can promote a plain unique index with `ADD CONSTRAINT ... UNIQUE USING INDEX` but never one with an expression or a WHERE.

Every write to a key column searches the index for the new value. The hard part is a value from a transaction still open.

![An insert searches the unique index and fails on a committed entry or waits on an open one](../images/unique-constraints/enforce.png)

*How PostgreSQL settles a clash.*

MySQL InnoDB locks the clashing index entry and returns error 1062. SQLite allows one writer at a time so the clash shows at once. No database lets two sessions both pass.

---

## 3. UNIQUE or PRIMARY KEY

A primary key is a UNIQUE rule with extra promises. Here is what changes when a value is only UNIQUE.

| Point | PRIMARY KEY | UNIQUE |
|---|---|---|
| How many per table | One | As many as the rules need |
| NULL | Never | Allowed unless the column is NOT NULL |
| May the value change | Should never | Yes such as a new email |
| Expression or WHERE | No | Yes as a unique index |
| In MySQL InnoDB | Stores the table in key order | A separate index that carries the primary key |

---

## 4. Why a Check in App Code Races

Most sign up code reads first and writes only when the read finds nothing.

```js
const found = await db.query("SELECT id FROM buyers WHERE gstin = $1", [gstin]);
if (found.rows.length) return res.status(409).json({ error: "GSTIN already registered" });
await verifyWithGstPortal(gstin);
await db.query("INSERT INTO buyers (gstin, mobile, email) VALUES ($1, $2, $3)", [gstin, mobile, email]);
```

A second request for the same GSTIN can run its SELECT between the first one's SELECT and INSERT. It finds nothing too. The slow portal call makes that gap seconds wide.

![Tap 1 and a retried tap 2 both find no GSTIN while the lookup runs and both insert](../images/unique-constraints/race.png)

*Two requests for one buyer.*

A transaction does not help. Under READ COMMITTED neither SELECT sees the other row because neither has committed. SERIALIZABLE in PostgreSQL may catch it by failing one transaction you must retry. Locking the whole table works and blocks every other sign up.

> **Golden Rule**
> 
> Only a UNIQUE rule inside the database makes a repeat impossible. App checks exist for friendly messages and are allowed to be wrong.

---

## 5. Handling the Violation Cleanly

Once the database owns the rule the app simply tries the write and reacts to the answer.

| Database | Error for a Clash |
|---|---|
| PostgreSQL | SQLSTATE 23505 with the constraint name |
| MySQL | Error 1062 with SQLSTATE 23000 |
| SQL Server | 2627 for a constraint and 2601 for a unique index |
| SQLite | SQLITE_CONSTRAINT_UNIQUE with extended code 2067 |

```js
const MESSAGES = {
  buyers_gstin_key: "This GSTIN is already registered. Please log in.",
  buyers_mobile_key: "This mobile number is already registered.",
};

try {
  const { rows } = await db.query(
    "INSERT INTO buyers (gstin, mobile, email) VALUES ($1, $2, $3) RETURNING id",
    [gstin, mobile, email],
  );
  return res.status(201).json({ id: rows[0].id });
} catch (err) {
  if (err.code !== "23505") throw err;
  return res.status(409).json({ error: MESSAGES[err.constraint] ?? "Already registered." });
}
```

Map the constraint name to a message and never show the raw error. In PostgreSQL any error aborts the rest of its transaction so put a SAVEPOINT before the insert when more work follows.

`INSERT ... ON CONFLICT` avoids the error because the database decides inside one statement.

```sql
INSERT INTO buyers (gstin, mobile, email) VALUES ($1, $2, $3)
ON CONFLICT (gstin) DO NOTHING
RETURNING id;

INSERT INTO buyers (gstin, mobile, email, trade_name) VALUES ($1, $2, $3, $4)
ON CONFLICT (gstin) DO UPDATE SET trade_name = EXCLUDED.trade_name
RETURNING id;
```

- **DO NOTHING returns no row.** Follow it with a SELECT for the existing id.
- **Only the named target is handled.** A clash on mobile still raises 23505.
- **Sequences still move.** A skipped insert uses up an id so gaps appear.
- **MySQL differs.** `ON DUPLICATE KEY UPDATE` fires on any unique key and can change the wrong row. `INSERT IGNORE` also hides bad data errors.

- **Catch the Error**: Fits a sign up where a repeat is a mistake the person must see.
- **ON CONFLICT**: Fits retries and imports and sync jobs where repeats are expected.

---

## 6. Case Insensitive Emails and Usernames

A plain UNIQUE compares exact characters. So `Orders@AhilyaTraders.in` and `orders@ahilyatraders.in` both pass and one buyer gets two logins.

```sql
CREATE UNIQUE INDEX users_email_lower_key ON users (lower(email));

SELECT id FROM users WHERE lower(email) = lower($1);

CREATE EXTENSION IF NOT EXISTS citext;
CREATE TABLE users (
  id    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email CITEXT NOT NULL UNIQUE
);
```

| Database | How Uniqueness Ignores Case |
|---|---|
| PostgreSQL | An expression index on `lower(email)` or the citext type |
| MySQL 8 | Already on because the default utf8mb4_0900_ai_ci collation ignores case and accents |
| SQLite | `COLLATE NOCASE` for English letters only or a lowered index |
| SQL Server | Already on with the usual collation |

Queries must use the same expression or the index sits unused as the demo plans show. Keep the address as typed for display and compare it in lowercase. Never strip dots or plus tags because most providers treat those as different mailboxes.

Under that MySQL default José and Jose also clash. Usernames need the lowercase rule plus a short CHECK that allows only plain letters and digits so lookalike letters cannot pass.

---

## 7. Ignoring Spaces and Formatting

People also type spaces and dashes and country codes. A GSTIN typed as `23 AAKFD 4821 M1ZQ` passes a UNIQUE on the raw column.

![GSTINs typed in lowercase or with spaces and mobiles typed with +91 or a leading zero each map to one stored form](../images/unique-constraints/clean.png)

*Many typed forms and one stored form.*

Pick one stored form and convert every input to it before the insert and before every lookup.

```js
const cleanGstin = (typed) => typed.toUpperCase().replace(/[^0-9A-Z]/g, "");
const cleanMobile = (typed) => `+91${typed.replace(/\D/g, "").slice(-10)}`;
```

App code is only one writer. To cover imports and scripts let the database compute the key.

```sql
ALTER TABLE buyers
  ADD COLUMN gstin_key TEXT
  GENERATED ALWAYS AS (upper(regexp_replace(gstin, '[^0-9A-Za-z]', '', 'g'))) STORED;

CREATE UNIQUE INDEX buyers_gstin_clean_key ON buyers (gstin_key);
```

- **Mobile numbers.** Store the international form such as +919826012345 and never a local form.
- **GSTIN.** It is unique but the PAN inside it is not because one business holds a GSTIN in each state.

> **Golden Rule**
> 
> Decide the stored form of every unique value. Clean it on the way in and put the rule on the clean form.

---

## 8. Unique Only for Some Rows

Many rules apply to live rows only. A buyer may have many old credit lines but one active line. A deleted account should not block a fresh sign up with its email.

```sql
CREATE UNIQUE INDEX credit_one_active
  ON credit_lines (buyer_id) WHERE status = 'active';

CREATE UNIQUE INDEX users_live_email
  ON users (lower(email)) WHERE deleted_at IS NULL;
```

![Closed credit lines of buyer 41 stay out of the partial index and a second active line is refused](../images/unique-constraints/partial.png)

*Closed rows never reach the index.*

A partial index holds only rows that match its WHERE so closed lines and soft deleted users never clash. An upsert must repeat the predicate as in `ON CONFLICT (buyer_id) WHERE status = 'active'`.

MySQL has no partial indexes. Index an expression that is NULL for the rows the rule ignores. NULLs never clash so only active rows compete.

```sql
CREATE UNIQUE INDEX credit_one_active
  ON credit_lines ((CASE WHEN status = 'active' THEN buyer_id END));
```

---

## 9. NULL in a UNIQUE Column

The composite keys lesson showed NULL slipping through a pair. Databases disagree on a single column too.

| Database | Many NULLs Allowed | How to Change It |
|---|---|---|
| PostgreSQL | Yes | `UNIQUE NULLS NOT DISTINCT` from version 15 |
| MySQL | Yes | Declare the column NOT NULL |
| SQLite | Yes | A partial index or NOT NULL |
| SQL Server | No. Only one NULL | A filtered index with `WHERE gstin IS NOT NULL` |
| Oracle | Yes when every key column is NULL | Add NOT NULL |

For buyers many NULLs is correct. Small traders below the GST limit have no GSTIN and still need accounts.

---

## 10. Adding UNIQUE to a Table With Duplicates

On a live table the index build fails at the first repeat. Clean first in this order.

1. Ship the cleaning code so no fresh duplicates arrive.
2. Group rows by the cleaned value and list groups with more than one row.
3. Keep a survivor per group such as the oldest id. Move child rows to it and merge the rest.
4. Rewrite the column in its clean form.
5. Build the index without blocking writes and attach it as a constraint.

```sql
WITH ranked AS (
  SELECT id, MIN(id) OVER (PARTITION BY upper(replace(gstin, ' ', ''))) AS survivor
  FROM buyers
)
UPDATE orders o SET buyer_id = r.survivor
FROM ranked r
WHERE o.buyer_id = r.id AND r.id <> r.survivor;

CREATE UNIQUE INDEX CONCURRENTLY buyers_gstin_key ON buyers (gstin);
ALTER TABLE buyers ADD CONSTRAINT buyers_gstin_key UNIQUE USING INDEX buyers_gstin_key;
```

If a duplicate sneaks in during the concurrent build it fails and leaves an INVALID index that still slows writes. Drop it and build again. Also beware a unique index on the raw column because on messy data it builds fine and protects nothing.

---

## 11. A Real Story: One GSTIN and Three Credit Lines

Deesa in Banaskantha district is the potato town of north Gujarat. Potatoes dug in February sit in its cold stores and are sold month by month.

A cold storage and trading firm there sells to about 1,300 vegetable traders and chip makers. Owner Jayantibhai Mali gives each approved buyer a credit line of ₹2 lakh. Developer Dhruvi Sanghvi built the buyer app. Sign up checked the GSTIN with a SELECT and called a GST lookup service before the INSERT. The table had no UNIQUE rule because the app already checked.

On busy mornings the lookup took 12 seconds and the app retried after 10. The retry ran its SELECT while the first request still waited so both inserted. Field staff also typed GSTINs in lowercase or with spaces.

In September the accountant filing the GST return saw one Indore GSTIN on three buyer accounts. Each had its own ₹2 lakh line. The trader had lifted ₹5.6 lakh of potatoes and stopped answering calls.

![A slow lookup and retyped GSTINs let one Indore trader hold three accounts](../images/unique-constraints/story.png)

*One buyer let in three times.*

Dhruvi grouped the 1,412 buyer rows by the cleaned GSTIN and found only 1,330 businesses. That meant 82 extra accounts and 31 of them owed money.

> 💡 **Step by Step**
> 
> - The API cleaned every GSTIN and mobile number before any query.
> - Each group kept its oldest account. The orders and dues of the extras moved into it and their credit lines closed.
> - A unique index on gstin was built concurrently and attached as a constraint.
> - Credit lines got a partial unique index for one active line per buyer.
> - Sign up switched to ON CONFLICT DO NOTHING and an empty result sends the buyer to login.

The next season the index turned away 61 repeat sign ups that buyers never noticed. Jayantibhai's lawyer recovered ₹3.4 lakh of the Indore dues.

---

## 12. Build the Buyers Table in SQLite

This demo replays the two taps and handles the clash. It tests case and formatting and partial rules and NULL and then cleans 1,412 old sign ups.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
const run = (sql, ...params) => {
  try {
    return db.prepare(sql).run(...params).changes ? "saved" : "skipped";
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
const plan = (sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).join(" then ");

const GSTIN = "23AAKFD4821M1ZQ";
const MOBILE = "+919826012345";

db.exec(`
  CREATE TABLE buyers (
    id     INTEGER PRIMARY KEY,
    gstin  TEXT,
    mobile TEXT NOT NULL UNIQUE,
    name   TEXT NOT NULL
  ) STRICT;
  CREATE UNIQUE INDEX buyers_gstin_key ON buyers (gstin);
  CREATE TABLE buyers_loose (
    id     INTEGER PRIMARY KEY,
    gstin  TEXT,
    mobile TEXT NOT NULL,
    name   TEXT NOT NULL
  ) STRICT;
`);
console.log("1. A UNIQUE constraint and a unique index on buyers");
for (const ix of db.prepare("PRAGMA index_list(buyers)").all().sort((a, b) => b.origin.localeCompare(a.origin))) {
  console.log(`  ${ix.name}: unique ${ix.unique} from ${ix.origin === "u" ? "the UNIQUE constraint" : "CREATE UNIQUE INDEX"}`);
}
console.log("");

const twoTaps = (table) => {
  const check = () => (db.prepare(`SELECT id FROM ${table} WHERE gstin = ?`).get(GSTIN) ? "taken" : "free");
  const insert = () => run(`INSERT INTO ${table} (gstin, mobile, name) VALUES (?, ?, 'Ahilya Traders')`, GSTIN, MOBILE);
  const steps = [`tap 1 check ${check()}`, `tap 2 check ${check()}`, `tap 1 insert ${insert()}`, `tap 2 insert ${insert()}`];
  steps.forEach((s) => console.log(`  ${s}`));
  console.log(`  rows for ${GSTIN}: ${one(`SELECT COUNT(*) FROM ${table} WHERE gstin = ?`, GSTIN)}`);
};
console.log("2. Two taps of one sign up that check first and then insert");
console.log(" without UNIQUE");
twoTaps("buyers_loose");
console.log(" with UNIQUE");
twoTaps("buyers");
console.log("");

const MESSAGES = {
  "buyers.gstin": "This GSTIN is already registered. Please log in.",
  "buyers.mobile": "This mobile number is already registered.",
};
const signUp = (gstin, mobile, name) => {
  try {
    const row = db.prepare("INSERT INTO buyers (gstin, mobile, name) VALUES (?, ?, ?) RETURNING id").get(gstin, mobile, name);
    return `buyer ${row.id} created`;
  } catch (err) {
    if (err.errcode !== 2067) throw err;
    return MESSAGES[err.message.split(": ")[1]] ?? "This account already exists.";
  }
};
const signUpQuiet = (gstin, mobile, name) => {
  const row = db.prepare("INSERT INTO buyers (gstin, mobile, name) VALUES (?, ?, ?) ON CONFLICT (gstin) DO NOTHING RETURNING id").get(gstin, mobile, name);
  return row ? `buyer ${row.id} created` : `nothing inserted so log in buyer ${one("SELECT id FROM buyers WHERE gstin = ?", gstin)}`;
};
console.log("3. Handling the clash");
console.log(`  catch on a repeat GSTIN: ${signUp(GSTIN, "+919826099999", "Ahilya Traders")}`);
console.log(`  catch on a repeat mobile: ${signUp("23AAPCK7710L1ZB", MOBILE, "Kshipra Foods")}`);
console.log(`  catch on a new buyer: ${signUp("23AAPCK7710L1ZB", "+919826077777", "Kshipra Foods")}`);
console.log(`  DO NOTHING on a new buyer: ${signUpQuiet("27AACFP3305R1ZK", "+919822044444", "Pune Wafers")}`);
console.log(`  DO NOTHING on a repeat: ${signUpQuiet(GSTIN, "+919826088888", "Ahilya Traders")}`);
const up = db.prepare("INSERT INTO buyers (gstin, mobile, name) VALUES (?, ?, ?) ON CONFLICT (gstin) DO UPDATE SET name = excluded.name RETURNING id, name").get(GSTIN, MOBILE, "Ahilya Snacks");
console.log(`  upsert with a new trade name: buyer ${up.id} is now ${up.name}`);
console.log("");

db.exec(`
  CREATE TABLE users_plain (id INTEGER PRIMARY KEY, email TEXT NOT NULL UNIQUE) STRICT;
  CREATE TABLE users (id INTEGER PRIMARY KEY, email TEXT NOT NULL) STRICT;
  CREATE UNIQUE INDEX users_email_lower_key ON users (lower(email));
`);
console.log("4. Emails that differ only in case");
for (const t of ["users_plain", "users"]) {
  console.log(` ${t === "users" ? "unique index on lower(email)" : "plain UNIQUE on email"}`);
  console.log(`  Orders@AhilyaTraders.in: ${run(`INSERT INTO ${t} (email) VALUES ('Orders@AhilyaTraders.in')`)}`);
  console.log(`  orders@ahilyatraders.in: ${run(`INSERT INTO ${t} (email) VALUES ('orders@ahilyatraders.in')`)}`);
}
console.log(`  plan for WHERE email = ?: ${plan("SELECT id FROM users WHERE email = 'orders@ahilyatraders.in'")}`);
console.log(`  plan for WHERE lower(email) = ?: ${plan("SELECT id FROM users WHERE lower(email) = 'orders@ahilyatraders.in'")}`);
console.log("");

const CLEAN = "upper(replace(replace(gstin, ' ', ''), '-', ''))";
db.exec(`
  CREATE TABLE gstin_typed (id INTEGER PRIMARY KEY, gstin TEXT NOT NULL UNIQUE) STRICT;
  CREATE TABLE gstin_clean (
    id        INTEGER PRIMARY KEY,
    gstin     TEXT NOT NULL,
    gstin_key TEXT GENERATED ALWAYS AS (${CLEAN}) STORED UNIQUE
  ) STRICT;
`);
const TYPED = ["23AAKFD4821M1ZQ", "23aakfd4821m1zq", "23 AAKFD 4821 M1ZQ", "23-AAKFD-4821-M1ZQ"];
console.log("5. One GSTIN typed four ways");
for (const g of TYPED) {
  console.log(`  "${g}" as typed: ${run("INSERT INTO gstin_typed (gstin) VALUES (?)", g)}`);
  console.log(`  "${g}" with a cleaned key: ${run("INSERT INTO gstin_clean (gstin) VALUES (?)", g)}`);
}
const cleanMobile = (typed) => `+91${typed.replace(/\D/g, "").slice(-10)}`;
for (const m of ["+91 98260 12345", "098260 12345", "98260-12345"]) console.log(`  mobile "${m}" is stored as ${cleanMobile(m)}`);
console.log("");

db.exec(`
  CREATE TABLE credit_lines (
    id           INTEGER PRIMARY KEY,
    buyer_id     INTEGER NOT NULL,
    status       TEXT    NOT NULL CHECK (status IN ('active', 'closed')),
    limit_rupees INTEGER NOT NULL
  ) STRICT;
  CREATE UNIQUE INDEX credit_one_active ON credit_lines (buyer_id) WHERE status = 'active';
  CREATE TABLE logins (
    id         INTEGER PRIMARY KEY,
    email      TEXT NOT NULL,
    deleted_at TEXT
  ) STRICT;
  CREATE UNIQUE INDEX logins_live_email ON logins (lower(email)) WHERE deleted_at IS NULL;
`);
console.log("6. Unique only for some rows");
console.log(`  active line of 200000 for buyer 1: ${run("INSERT INTO credit_lines (buyer_id, status, limit_rupees) VALUES (1, 'active', 200000)")}`);
console.log(`  second active line for buyer 1: ${run("INSERT INTO credit_lines (buyer_id, status, limit_rupees) VALUES (1, 'active', 200000)")}`);
db.exec("UPDATE credit_lines SET status = 'closed' WHERE buyer_id = 1");
console.log(`  after closing it a line of 300000: ${run("INSERT INTO credit_lines (buyer_id, status, limit_rupees) VALUES (1, 'active', 300000)")}`);
console.log(`  lines for buyer 1: ${one("SELECT COUNT(*) FROM credit_lines WHERE buyer_id = 1")} with ${one("SELECT COUNT(*) FROM credit_lines WHERE buyer_id = 1 AND status = 'active'")} active`);
console.log(`  login for orders@ahilyatraders.in: ${run("INSERT INTO logins (email) VALUES ('orders@ahilyatraders.in')")}`);
db.exec("UPDATE logins SET deleted_at = '2026-03-02' WHERE id = 1");
console.log(`  same email after a soft delete: ${run("INSERT INTO logins (email) VALUES ('Orders@AhilyaTraders.in')")}`);
console.log(`  same email once more: ${run("INSERT INTO logins (email) VALUES ('ORDERS@ahilyatraders.in')")}`);
console.log("");

console.log("7. Buyers with no GSTIN");
console.log(`  small trader 1 with NULL: ${run("INSERT INTO buyers (gstin, mobile, name) VALUES (NULL, '+919428011111', 'Deesa Farm Fresh')")}`);
console.log(`  small trader 2 with NULL: ${run("INSERT INTO buyers (gstin, mobile, name) VALUES (NULL, '+919428022222', 'Palanpur Veg Mart')")}`);
console.log(`  rows with a NULL gstin: ${one("SELECT COUNT(*) FROM buyers WHERE gstin IS NULL")}`);
console.log("");

db.exec(`
  CREATE TABLE buyers_old (id INTEGER PRIMARY KEY, gstin TEXT NOT NULL) STRICT;
  CREATE TABLE orders_old (id INTEGER PRIMARY KEY, buyer_id INTEGER NOT NULL) STRICT;
`);
const letter = (n) => String.fromCharCode(65 + (n % 26));
const gstinOf = (i) => `${["24", "27", "23", "08", "29", "33"][i % 6]}AA${"CFP"[i % 3]}${letter(i)}${letter(Math.floor(i / 26))}${1000 + i}${"KMR"[i % 3]}1Z${letter(i * 7)}`;
const spaced = (g) => `${g.slice(0, 2)} ${g.slice(2, 7)} ${g.slice(7, 11)} ${g.slice(11)}`;
const addBuyer = db.prepare("INSERT INTO buyers_old (gstin) VALUES (?)");
const addOrder = db.prepare("INSERT INTO orders_old (buyer_id) VALUES (?)");
db.exec("BEGIN");
for (let i = 1; i <= 1330; i++) addBuyer.run(gstinOf(i));
for (let k = 0; k < 82; k++) {
  const g = gstinOf(((k * 16) % 1330) + 1);
  addBuyer.run([g.toLowerCase(), spaced(g), `${g} `][k % 3]);
}
for (let id = 1; id <= 1412; id++) for (let n = 0; n < 3; n++) addOrder.run(id);
db.exec("COMMIT");
console.log("8. Adding UNIQUE to 14 months of old sign ups");
console.log(`  rows ${one("SELECT COUNT(*) FROM buyers_old")} and distinct as typed ${one("SELECT COUNT(DISTINCT gstin) FROM buyers_old")} and distinct once cleaned ${one(`SELECT COUNT(DISTINCT ${CLEAN}) FROM buyers_old`)}`);
console.log(`  unique index on gstin as typed: ${make("CREATE UNIQUE INDEX buyers_old_typed ON buyers_old (gstin)")}`);
db.exec("DROP INDEX buyers_old_typed");
console.log(`  unique index on the cleaned gstin: ${make(`CREATE UNIQUE INDEX buyers_old_clean ON buyers_old (${CLEAN})`)}`);
db.exec(`CREATE TEMP TABLE keep AS SELECT id, MIN(id) OVER (PARTITION BY ${CLEAN}) AS survivor FROM buyers_old`);
const moved = db.prepare("UPDATE orders_old SET buyer_id = (SELECT survivor FROM keep WHERE keep.id = orders_old.buyer_id) WHERE buyer_id IN (SELECT id FROM keep WHERE id <> survivor)").run().changes;
const removed = db.prepare("DELETE FROM buyers_old WHERE id IN (SELECT id FROM keep WHERE id <> survivor)").run().changes;
db.exec(`UPDATE buyers_old SET gstin = ${CLEAN}`);
console.log(`  orders moved to the oldest account: ${moved}`);
console.log(`  extra accounts removed: ${removed}`);
console.log(`  unique index after cleanup: ${make("CREATE UNIQUE INDEX buyers_old_gstin_key ON buyers_old (gstin)")}`);
console.log(`  buyers now ${one("SELECT COUNT(*) FROM buyers_old")} and orders still ${one("SELECT COUNT(*) FROM orders_old")}`);
```

Save the file as unique_constraints.mjs and run `node unique_constraints.mjs` in a terminal.

```plaintext
1. A UNIQUE constraint and a unique index on buyers
  sqlite_autoindex_buyers_1: unique 1 from the UNIQUE constraint
  buyers_gstin_key: unique 1 from CREATE UNIQUE INDEX

2. Two taps of one sign up that check first and then insert
 without UNIQUE
  tap 1 check free
  tap 2 check free
  tap 1 insert saved
  tap 2 insert saved
  rows for 23AAKFD4821M1ZQ: 2
 with UNIQUE
  tap 1 check free
  tap 2 check free
  tap 1 insert saved
  tap 2 insert refused (UNIQUE constraint failed: buyers.gstin)
  rows for 23AAKFD4821M1ZQ: 1

3. Handling the clash
  catch on a repeat GSTIN: This GSTIN is already registered. Please log in.
  catch on a repeat mobile: This mobile number is already registered.
  catch on a new buyer: buyer 2 created
  DO NOTHING on a new buyer: buyer 3 created
  DO NOTHING on a repeat: nothing inserted so log in buyer 1
  upsert with a new trade name: buyer 1 is now Ahilya Snacks

4. Emails that differ only in case
 plain UNIQUE on email
  Orders@AhilyaTraders.in: saved
  orders@ahilyatraders.in: saved
 unique index on lower(email)
  Orders@AhilyaTraders.in: saved
  orders@ahilyatraders.in: refused (UNIQUE constraint failed: index 'users_email_lower_key')
  plan for WHERE email = ?: SCAN users
  plan for WHERE lower(email) = ?: SEARCH users USING INDEX users_email_lower_key (<expr>=?)

5. One GSTIN typed four ways
  "23AAKFD4821M1ZQ" as typed: saved
  "23AAKFD4821M1ZQ" with a cleaned key: saved
  "23aakfd4821m1zq" as typed: saved
  "23aakfd4821m1zq" with a cleaned key: refused (UNIQUE constraint failed: gstin_clean.gstin_key)
  "23 AAKFD 4821 M1ZQ" as typed: saved
  "23 AAKFD 4821 M1ZQ" with a cleaned key: refused (UNIQUE constraint failed: gstin_clean.gstin_key)
  "23-AAKFD-4821-M1ZQ" as typed: saved
  "23-AAKFD-4821-M1ZQ" with a cleaned key: refused (UNIQUE constraint failed: gstin_clean.gstin_key)
  mobile "+91 98260 12345" is stored as +919826012345
  mobile "098260 12345" is stored as +919826012345
  mobile "98260-12345" is stored as +919826012345

6. Unique only for some rows
  active line of 200000 for buyer 1: saved
  second active line for buyer 1: refused (UNIQUE constraint failed: credit_lines.buyer_id)
  after closing it a line of 300000: saved
  lines for buyer 1: 2 with 1 active
  login for orders@ahilyatraders.in: saved
  same email after a soft delete: saved
  same email once more: refused (UNIQUE constraint failed: index 'logins_live_email')

7. Buyers with no GSTIN
  small trader 1 with NULL: saved
  small trader 2 with NULL: saved
  rows with a NULL gstin: 2

8. Adding UNIQUE to 14 months of old sign ups
  rows 1412 and distinct as typed 1412 and distinct once cleaned 1330
  unique index on gstin as typed: created
  unique index on the cleaned gstin: refused (UNIQUE constraint failed: index 'buyers_old_clean')
  orders moved to the oldest account: 246
  extra accounts removed: 82
  unique index after cleanup: created
  buyers now 1330 and orders still 4236
```

Here is what each part of the code does.

1. **buyers.** A constraint on mobile and an index on gstin that PRAGMA index_list both shows as unique.
2. **twoTaps.** Runs both checks before either insert as a slow network does.
3. **signUp and signUpQuiet.** Map code 2067 to a message or use DO NOTHING.
4. **users_plain and users.** A plain UNIQUE beside a lowered index.
5. **gstin_clean.** A generated key column that strips spaces and dashes.
6. **credit_lines and logins.** Partial indexes for one active line and for live emails.
7. **buyers_old.** 82 retyped copies merged with a window function.

Both taps found the GSTIN free and only the UNIQUE table refused the second. The raw index on old GSTINs built without error while the cleaned one failed until 246 orders moved.

Try these changes yourself.

1. Index `lower(email)` in users_plain and read the error.
2. Remove the WHERE from credit_one_active and try the 300000 line again.
3. Skip the orders UPDATE and count orders whose buyer no longer exists.

---

## 13. Common Mistakes

These turn up in code reviews and incidents.

- Running a SELECT before the INSERT and trusting its answer.
- Showing the raw database error to users.
- Adding a plain index beside a unique one on the same column.
- Assuming email uniqueness ignores case when the collation does not.
- Storing phone numbers and GSTINs exactly as typed.
- A plain UNIQUE on a soft deleted table.
- Treating every caught error as a duplicate.

---

## 14. Interview Questions

These come up in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| UNIQUE constraint or unique index? | The constraint is a catalog rule enforced by a unique index. A bare index can add expressions and WHERE. |
| How does UNIQUE differ from a primary key? | Many per table and NULL allowed. |
| Why is check then insert unsafe? | Two requests can both pass the check before either inserts. |
| What happens to two concurrent inserts of one value in PostgreSQL? | The second waits for the first and fails with 23505 if it commits. |
| How do you make email unique without regard to case? | Index `lower(email)` or use citext. |
| How do you allow one active subscription per user? | A partial unique index on user_id where status is active. |
| How many NULLs can a UNIQUE column hold? | Many in most databases and one in SQL Server. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- A unique index enforces every UNIQUE rule and a bare index can add expressions and WHERE.
- Only the database can stop repeats from requests that run together.
- Catch 23505 and map its constraint name or use ON CONFLICT.
- Compare emails in lowercase and clean phones and GSTINs before storing.
- Partial unique indexes give one active row per owner and suit soft deletes.
- Merge duplicates before adding the rule.

The next lesson **Check Constraints** moves from rules across rows to rules inside a single row.
