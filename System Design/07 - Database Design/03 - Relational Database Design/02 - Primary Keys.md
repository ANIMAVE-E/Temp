# Primary Keys

*Database Design › Relational Database Design*

Source: https://algorithmxlr8.io/database-design/primary-keys

Every row needs a name that never changes. The primary key is that name. Child tables store it and links carry it and logs repeat it for years. Module 1 listed every kind of key in one table and this lesson goes deep on the one you choose.

![Unique and never NULL and one per table with an index behind it. Natural keys can change while surrogate keys do not and links get a public id](../images/primary-keys/overview.png)

*Three promises and three kinds of id.*

This lesson covers how the key is enforced and why surrogate keys win. It explains gaps in ids and compares BIGINT with UUID v4 and v7. A story from Proddatur shows a recycled mobile number opening a stranger's gold savings.

---

## 1. Understanding the Words

These terms come up whenever a team picks a key.

| Term | Meaning |
|---|---|
| Natural key | A real world value such as a mobile number or GSTIN |
| Surrogate key | A value the database makes up that means nothing outside it |
| Identity column | A column filled on every insert from a counter called a sequence |
| Clustered index | An index that holds the rows themselves in key order |

> 💡 **Think of It Like This**
> 
> Think about a big government hospital. Your first visit gets you a UHID number printed on an OPD card. Every visit and test and bill is filed under it.
> 
> Your phone may change and a misspelt name may be corrected. The UHID stays. Two patients named Lakshmi get two numbers. A number is never given to another patient even if its owner never returns. Files sit in number order so a clerk finds yours in seconds. The report counter still checks your face before it hands over a report.
> 
> **The UHID is a surrogate primary key and phone and name are ordinary columns. A number never given out again is an id that is never reused. Files in number order are the index behind the key. Checking your face is the ownership check behind every id in a link.**

---

## 2. What a Primary Key Guarantees

A primary key makes three promises and the database checks them on every write.

- **Unique.** No two rows share the key value.
- **Never NULL.** Every row can be found. This is the entity integrity rule.
- **One per table.** UNIQUE constraints can be many but the primary key is one. It may span columns as the Composite Keys lesson shows.

To check uniqueness fast the database builds a unique index on the key. PostgreSQL calls it members_pkey here. MySQL InnoDB stores the whole table inside that index. Either way a lookup by key reads a handful of pages even across crores of rows.

```sql
CREATE TABLE members (
  id        BIGINT GENERATED ALWAYS AS IDENTITY,
  mobile    TEXT   NOT NULL,
  full_name TEXT   NOT NULL,
  CONSTRAINT members_pkey       PRIMARY KEY (id),
  CONSTRAINT members_mobile_key UNIQUE (mobile)
);
```

SQLite has one old quirk. A primary key on any column other than INTEGER PRIMARY KEY accepts NULL unless the table is STRICT or the column says NOT NULL.

---

## 3. Natural Keys and Surrogate Keys

A natural key already exists in the real world. Surrogate keys are numbers or UUIDs the database invents. A primary key must never change and real world values change all the time.

| Natural Key | How It Fails |
|---|---|
| Mobile number | Changed by its owner and given to a new customer about 90 days after it closes |
| Email | Changed with a job and sometimes shared by a whole family |
| PAN | Typed wrong at signup and missing for some customers |
| GSTIN | Different in each state for one business and a typo spreads into every invoice |

![With mobile as the key a new number must reach every instalment and receipt so staff open a second member. With id as the key one row changes and instalments still point at id 4107](../images/primary-keys/change-cost.png)

*A surrogate key turns a new number into a one row change.*

- **Natural Key**: Readable and needs no extra column. Every change must reach each child table.
- **Surrogate Key**: Never changes because it means nothing. Needs a UNIQUE rule on the natural value to stop duplicates.

So use both. Make a surrogate id the primary key and keep the natural value as a UNIQUE NOT NULL column. Natural keys still suit fixed lookup tables such as currency codes like INR.

> **Golden Rule**
> 
> A primary key must never change. If a value can be corrected or reissued or shared then it belongs in a UNIQUE column and not in the key.

---

## 4. Identity Columns and Sequences

Most surrogate keys come from a counter that the database owns.

| Database | Syntax | Notes |
|---|---|---|
| PostgreSQL | BIGINT GENERATED ALWAYS AS IDENTITY | Backed by a sequence. Older code uses BIGSERIAL |
| MySQL | BIGINT AUTO_INCREMENT | The counter survives a restart only from 8.0 |
| SQLite | INTEGER PRIMARY KEY | Reuses the largest deleted id unless you add AUTOINCREMENT |

Gaps are normal. A sequence hands out a number before the commit and never takes it back. So a rollback or a failed insert or a crash leaves a hole.

```sql
BEGIN;
INSERT INTO receipts (member_id, amount_paise) VALUES (17, 500000);
ROLLBACK;

INSERT INTO receipts (member_id, amount_paise) VALUES (17, 500000)
RETURNING id;
```

If the first insert took 41 the second gets 42 and 41 never appears. Never fill gaps. GST wants invoice numbers in a consecutive series unique to each financial year so keep a separate invoice_no filled under a lock.

Never reuse an id either because old SMS links and logs and backups still name it. Before MySQL 8.0 a restart set the counter to the largest id plus one and handed deleted ids to new rows. Prefer GENERATED ALWAYS too. BY DEFAULT accepts typed ids that the sequence never sees so the next normal insert collides after a bulk import.

---

## 5. BIGINT or UUID v4 or UUID v7

An offline phone app or several services writing at once cannot share one counter. They make UUIDs instead.

| Key Type | Size | New Values Arrive | Fits |
|---|---|---|---|
| BIGINT identity | 8 bytes | In order | Most tables |
| UUID v4 | 16 bytes | In random order | Ids made anywhere |
| UUID v7 | 16 bytes | Roughly in time order | Ids made anywhere with fast inserts |
| UUID as text | 36 bytes plus overhead | Same as its version | Nothing. Use a UUID or BINARY(16) column |

UUID v7 comes from RFC 9562 of 2024. Its first 48 bits are Unix time in milliseconds and the rest is random. PostgreSQL 18 has a uuidv7 function and older setups make the value in the app.

![Ordered keys land on the last page while random v4 keys land anywhere and split pages. In the demo 1,000 ordered inserts changed 7 to 11 pages and random ones 341 of 343](../images/primary-keys/inserts.png)

*Where a new key lands decides how many pages each insert touches.*

Ordered keys keep hitting one page in memory. Random keys pull an old page into memory on every insert. PostgreSQL and InnoDB split full pages in the middle so random key indexes sit near 70 percent full against about 90 for ordered keys. PostgreSQL also logs a full copy of every page first touched after a checkpoint so scattered keys mean more log. One catch with v7 is that its id reveals when the row was made.

---

## 6. Clustered Keys in InnoDB and Heaps in PostgreSQL

Where the rows live decides how much the key type matters.

![InnoDB keeps rows inside the key tree and secondary indexes store the key. PostgreSQL keeps rows in a heap and indexes store row addresses. Random keys scatter the InnoDB table but only one PostgreSQL index](../images/primary-keys/clustered.png)

*The same random key costs more on a clustered table.*

InnoDB always clusters on the primary key. With no primary key it uses the first UNIQUE NOT NULL index or a hidden 6 byte row id. Every secondary index entry carries the primary key so a 16 byte key makes every index bigger.

In PostgreSQL the key index is just one more index on the heap. SQLite clusters on the rowid which an INTEGER PRIMARY KEY becomes and WITHOUT ROWID tables cluster on their declared key.

---

## 7. Ids in Links

A key in a link is not a secret. Anyone can change `/passbook/240` to 241 and see what comes back.

- **Enumeration.** A script walks every id and saves each record that lacks an ownership check.
- **Business leaks.** Two orders placed a week apart reveal how many orders you took that week.

The real fix is an ownership check on every request. A v4 public id in links adds a second layer because it reveals nothing. The BIGINT stays inside for joins.

```sql
CREATE TABLE passbooks (
  id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  public_id UUID   NOT NULL UNIQUE DEFAULT gen_random_uuid(),
  member_id BIGINT NOT NULL REFERENCES members (id)
);

SELECT *
FROM passbooks
WHERE public_id = $1 AND member_id = $2;
```

> **Golden Rule**
> 
> An id in a link is a name and not a password. Check that the row belongs to the caller on every request even when the id is random.

---

## 8. Changing a Primary Key Later

Every child table and old link depends on the key. Changing it follows the expand and contract steps from the Tables and Columns lesson.

1. Add the new id and build unique indexes on it and on the old key without blocking writes.
2. Add the new column to each child table and fill it in batches by joining on the old key.
3. Swap the primary key in one short transaction using the index already built.
4. Validate the new foreign keys and drop the old columns weeks later.

```sql
ALTER TABLE members ADD COLUMN id BIGINT GENERATED BY DEFAULT AS IDENTITY;
CREATE UNIQUE INDEX CONCURRENTLY members_id_key ON members (id);
CREATE UNIQUE INDEX CONCURRENTLY members_mobile_key ON members (mobile);

ALTER TABLE instalments ADD COLUMN member_id BIGINT;
UPDATE instalments i SET member_id = m.id
FROM members m
WHERE m.mobile = i.mobile AND i.id BETWEEN 1 AND 10000;

BEGIN;
ALTER TABLE instalments DROP CONSTRAINT instalments_mobile_fkey;
ALTER TABLE members DROP CONSTRAINT members_pkey;
ALTER TABLE members ADD CONSTRAINT members_pkey PRIMARY KEY USING INDEX members_id_key;
ALTER TABLE members ADD CONSTRAINT members_mobile_key UNIQUE USING INDEX members_mobile_key;
ALTER TABLE instalments ADD CONSTRAINT instalments_member_fkey
  FOREIGN KEY (member_id) REFERENCES members (id) NOT VALID;
COMMIT;

ALTER TABLE instalments VALIDATE CONSTRAINT instalments_member_fkey;
```

Adding an identity column rewrites the table once which is fine for thousands of rows. On crores fill a plain column from a sequence in batches. In MySQL any primary key change rebuilds the table because the rows live inside the key.

---

## 9. A Real Story: The Number That Came Back

Proddatur in Kadapa district of Andhra Pradesh is famous for its gold and silver trade. People call it the second Bombay.

A jewellery shop there runs an 11 month gold savings scheme where the shop pays the twelfth instalment. Owner Sudhakar Mukkamala has about 9,100 members and developer Bhargavi Gajjala built the scheme app. Members log in with an OTP. Their mobile number was the primary key of members and every instalment row stored it.

The app refused to change a member's number because instalments pointed at it. So staff opened a second membership instead. Over two years 212 members got split passbooks with no membership showing all 11 instalments.

Then in early August a college student in Kadapa bought a new SIM and installed the app to join the scheme. Her number had belonged to a member who stopped using it a year earlier. The OTP login showed her that member's name and address and ₹66,000 of savings. She called the shop and Sudhakar asked Bhargavi for a fix before the Varalakshmi Vratam rush.

![A number dropped by a member goes to a student a year later. Its OTP login shows her a stranger's name and address and ₹66,000 one tap from redemption](../images/primary-keys/story.png)

*A recycled number walked into someone else's savings.*

Bhargavi moved the key in a week while the counters stayed open.

> 💡 **Step by Step**
> 
> - That day she turned off redemption in the app until the counter met the member.
> - She added a BIGINT member id with unique indexes on it and on mobile.
> - She filled member_id in 1.9 lakh instalment rows in batches of 10,000.
> - One short transaction made id the primary key and left mobile UNIQUE.
> - She merged the 212 split passbooks into the older membership.
> - A number silent for over 90 days now opens an empty account until the counter confirms the person.
> - Passbook links in SMS now carry a random token and not the number.

A new number is now a one row change at the counter. In the festival month 37 members changed numbers and no passbook split.

---

## 10. Test Primary Keys in SQLite

This demo tests the three promises and lets a mobile key fail. It moves the key to a surrogate id and deletes an id. Then it compares four key types on 50,000 inserts and guesses ids in links.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { createHash } from "node:crypto";
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");
const one = (sql, ...params) => db.prepare(sql).get(...params);
const run = (sql, ...params) => {
  try {
    const { changes } = db.prepare(sql).run(...params);
    return `saved (${changes} row${changes === 1 ? "" : "s"} changed)`;
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const plan = (sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).join(" then ");
const inr = (paise) => new Intl.NumberFormat("en-IN").format(paise / 100);

db.exec(`
  CREATE TABLE loose_members (mobile TEXT PRIMARY KEY, name TEXT NOT NULL);
  CREATE TABLE strict_members (mobile TEXT PRIMARY KEY, name TEXT NOT NULL) STRICT;
`);
console.log("What a primary key promises");
console.log(`  first member 9000000101: ${run("INSERT INTO strict_members VALUES ('9000000101', 'Padma')")}`);
console.log(`  the same number again: ${run("INSERT INTO strict_members VALUES ('9000000101', 'Saritha')")}`);
console.log(`  NULL key in a STRICT table: ${run("INSERT INTO strict_members VALUES (NULL, 'Saritha')")}`);
console.log(`  NULL key in a plain table: ${run("INSERT INTO loose_members VALUES (NULL, 'Saritha')")}`);
console.log(`  a second NULL key in a plain table: ${run("INSERT INTO loose_members VALUES (NULL, 'Anusha')")}`);
const idx = db.prepare("PRAGMA index_list(strict_members)").all()[0];
console.log(`  index made for the key: ${idx.name} (unique ${idx.unique} and origin ${idx.origin})`);
console.log(`  lookup by mobile: ${plan("SELECT name FROM strict_members WHERE mobile = '9000000101'")}`);
console.log("");

db.exec(`
  CREATE TABLE members (
    mobile TEXT PRIMARY KEY,
    name   TEXT NOT NULL
  ) STRICT;
  CREATE TABLE instalments (
    id           INTEGER PRIMARY KEY,
    mobile       TEXT    NOT NULL REFERENCES members (mobile),
    month_no     INTEGER NOT NULL,
    amount_paise INTEGER NOT NULL
  ) STRICT;
  INSERT INTO members VALUES ('9000000101', 'Padma'), ('9000000102', 'Saritha'), ('9000000103', 'Anusha');
`);
const pay = db.prepare("INSERT INTO instalments (mobile, month_no, amount_paise) VALUES (?, ?, ?)");
for (let m = 1; m <= 7; m++) {
  pay.run("9000000101", m, 300000);
  pay.run("9000000102", m, 500000);
  pay.run("9000000103", m, 600000);
}
console.log("Mobile number as the primary key");
console.log(`  Saritha changes her number: ${run("UPDATE members SET mobile = '9000000999' WHERE mobile = '9000000102'")}`);
console.log(`  staff add her again with the new number: ${run("INSERT INTO members VALUES ('9000000999', 'Saritha')")}`);
for (let m = 8; m <= 11; m++) pay.run("9000000999", m, 500000);
const count = (sql, v) => one(sql, v).n;
const byMobile = "SELECT COUNT(*) AS n FROM instalments WHERE mobile = ?";
console.log(`  instalments under the old number ${count(byMobile, "9000000102")} and under the new number ${count(byMobile, "9000000999")}`);
console.log(`  members with all 11 instalments for the bonus: ${one("SELECT COUNT(*) AS n FROM (SELECT mobile FROM instalments GROUP BY mobile HAVING COUNT(*) = 11)").n}`);
const seen = one("SELECT m.name, SUM(i.amount_paise) AS paid FROM members m JOIN instalments i ON i.mobile = m.mobile WHERE m.mobile = ?", "9000000103");
console.log(`  a stranger gets recycled number 9000000103 and logs in: sees ${seen.name} with ₹${inr(seen.paid)} paid`);
console.log("");

db.exec(`
  BEGIN;
  CREATE TABLE members_new (
    id     INTEGER PRIMARY KEY AUTOINCREMENT,
    mobile TEXT    NOT NULL UNIQUE,
    name   TEXT    NOT NULL
  ) STRICT;
  INSERT INTO members_new (mobile, name) SELECT mobile, name FROM members ORDER BY rowid;
  CREATE TABLE instalments_new (
    id           INTEGER PRIMARY KEY,
    member_id    INTEGER NOT NULL REFERENCES members_new (id),
    month_no     INTEGER NOT NULL,
    amount_paise INTEGER NOT NULL
  ) STRICT;
  INSERT INTO instalments_new (id, member_id, month_no, amount_paise)
    SELECT i.id, m.id, i.month_no, i.amount_paise
    FROM instalments i JOIN members_new m ON m.mobile = i.mobile;
  DROP TABLE instalments;
  DROP TABLE members;
  ALTER TABLE members_new RENAME TO members;
  ALTER TABLE instalments_new RENAME TO instalments;
  COMMIT;
`);
console.log("Moving the key to a surrogate id");
for (const m of db.prepare("SELECT id, mobile, name FROM members ORDER BY id").all()) console.log(`  id ${m.id}  ${m.mobile}  ${m.name}`);
console.log(`  instalments carried over: ${one("SELECT COUNT(*) AS n FROM instalments").n}`);
console.log(`  merge the split passbook into id 2: ${run("UPDATE instalments SET member_id = 2 WHERE member_id = 4")}`);
console.log(`  remove the extra member id 4: ${run("DELETE FROM members WHERE id = 4")}`);
console.log(`  Saritha changes her number now: ${run("UPDATE members SET mobile = '9000000999' WHERE id = 2")}`);
console.log(`  Padma changes her number now: ${run("UPDATE members SET mobile = '9000000555' WHERE id = 1")}`);
console.log(`  instalments for id 2: ${count("SELECT COUNT(*) AS n FROM instalments WHERE member_id = ?", 2)} and for id 1: ${count("SELECT COUNT(*) AS n FROM instalments WHERE member_id = ?", 1)}`);
console.log(`  next new member gets id: ${db.prepare("INSERT INTO members (mobile, name) VALUES ('9000000777', 'Rekha')").run().lastInsertRowid}`);
console.log(`  lookup by id: ${plan("SELECT name FROM members WHERE id = 2")}`);
console.log("");

db.exec(`
  CREATE TABLE receipts_plain (id INTEGER PRIMARY KEY, note TEXT NOT NULL) STRICT;
  CREATE TABLE receipts_auto (id INTEGER PRIMARY KEY AUTOINCREMENT, note TEXT NOT NULL) STRICT;
`);
console.log("Deleting receipt 5 and adding a new one");
for (const table of ["receipts_plain", "receipts_auto"]) {
  for (let i = 1; i <= 5; i++) db.prepare(`INSERT INTO ${table} (note) VALUES (?)`).run(`receipt ${i}`);
  db.prepare(`DELETE FROM ${table} WHERE id = 5`).run();
  const id = db.prepare(`INSERT INTO ${table} (note) VALUES ('a new receipt')`).run().lastInsertRowid;
  console.log(`  ${table === "receipts_plain" ? "INTEGER PRIMARY KEY" : "AUTOINCREMENT"} gives the new receipt id ${id}`);
}
console.log("");

const ROWS = 50000;
const LAST = 1000;
const bytes = (tag, i) => createHash("sha256").update(`${tag}-${i}`).digest().subarray(0, 16);
const uuidV4 = (i) => {
  const b = Buffer.from(bytes("v4", i));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  return b;
};
const uuidV7 = (i) => {
  const b = Buffer.from(bytes("v7", i));
  b.writeUIntBE(1767225600000 + Math.floor(i / 4), 0, 6);
  b.writeUInt16BE(0x7000 | (i % 4), 6);
  b[8] = (b[8] & 0x3f) | 0x80;
  return b;
};
const asText = (b) => b.toString("hex").replace(/^(.{8})(.{4})(.{4})(.{4})(.{12})$/, "$1-$2-$3-$4-$5");
const keyTypes = [
  ["BIGINT in order", "INTEGER", (i) => i + 1],
  ["UUID v7 as 16 bytes", "BLOB", uuidV7],
  ["UUID v4 as 16 bytes", "BLOB", uuidV4],
  ["UUID v4 as 36 characters", "TEXT", (i) => asText(uuidV4(i))],
];
console.log(`${new Intl.NumberFormat("en-IN").format(ROWS)} receipts in a table clustered on its key`);
console.log(`  ${"key type".padEnd(25)} ${"pages".padStart(5)}   pages changed by the last ${new Intl.NumberFormat("en-IN").format(LAST)} inserts`);
for (const [label, type, make] of keyTypes) {
  const t = new DatabaseSync(":memory:");
  t.exec(`CREATE TABLE receipts (id ${type} PRIMARY KEY, amount_paise INTEGER NOT NULL) STRICT, WITHOUT ROWID`);
  const add = t.prepare("INSERT INTO receipts VALUES (?, ?)");
  const load = (from, to) => {
    t.exec("BEGIN");
    for (let i = from; i < to; i++) add.run(make(i), 500000);
    t.exec("COMMIT");
  };
  const pageState = () => new Map(t.prepare("SELECT pageno, ncell, unused, path FROM dbstat WHERE name = 'receipts'").all().map((r) => [r.pageno, `${r.ncell} ${r.unused} ${r.path}`]));
  load(0, ROWS - LAST);
  const before = pageState();
  load(ROWS - LAST, ROWS);
  const changed = [...pageState()].filter(([page, state]) => before.get(page) !== state).length;
  const pages = t.prepare("PRAGMA page_count").get().page_count;
  console.log(`  ${label.padEnd(25)} ${String(pages).padStart(5)}   ${changed}`);
}
console.log(`  sample UUID v7: ${asText(uuidV7(0))}`);
console.log(`  sample UUID v4: ${asText(uuidV4(0))}`);
console.log("");

db.exec("CREATE TABLE passbooks (id INTEGER PRIMARY KEY, public_id TEXT NOT NULL UNIQUE, owner TEXT NOT NULL) STRICT");
const addBook = db.prepare("INSERT INTO passbooks VALUES (?, ?, ?)");
for (let i = 1; i <= 500; i++) addBook.run(i, createHash("sha256").update(`passbook-${i}`).digest("base64url").slice(0, 22), `member ${i}`);
const byId = db.prepare("SELECT owner FROM passbooks WHERE id = ?");
const byPublic = db.prepare("SELECT owner FROM passbooks WHERE public_id = ?");
let idHits = 0;
let publicHits = 0;
for (let i = 1; i <= 500; i++) {
  if (byId.get(i)) idHits++;
  if (byPublic.get(createHash("sha256").update(`guess-${i}`).digest("base64url").slice(0, 22))) publicHits++;
}
console.log("Ids in a passbook link");
console.log(`  link with the id: /passbook/240`);
console.log(`  trying ids 1 to 500 opens ${idHits} passbooks`);
console.log(`  link with the public id: /passbook/${one("SELECT public_id FROM passbooks WHERE id = 240").public_id}`);
console.log(`  trying 500 made up public ids opens ${publicHits} passbooks`);
```

Save the file as primary_keys.mjs and run `node primary_keys.mjs` in a terminal.

```plaintext
What a primary key promises
  first member 9000000101: saved (1 row changed)
  the same number again: refused (UNIQUE constraint failed: strict_members.mobile)
  NULL key in a STRICT table: refused (NOT NULL constraint failed: strict_members.mobile)
  NULL key in a plain table: saved (1 row changed)
  a second NULL key in a plain table: saved (1 row changed)
  index made for the key: sqlite_autoindex_strict_members_1 (unique 1 and origin pk)
  lookup by mobile: SEARCH strict_members USING INDEX sqlite_autoindex_strict_members_1 (mobile=?)

Mobile number as the primary key
  Saritha changes her number: refused (FOREIGN KEY constraint failed)
  staff add her again with the new number: saved (1 row changed)
  instalments under the old number 7 and under the new number 4
  members with all 11 instalments for the bonus: 0
  a stranger gets recycled number 9000000103 and logs in: sees Anusha with ₹42,000 paid

Moving the key to a surrogate id
  id 1  9000000101  Padma
  id 2  9000000102  Saritha
  id 3  9000000103  Anusha
  id 4  9000000999  Saritha
  instalments carried over: 25
  merge the split passbook into id 2: saved (4 rows changed)
  remove the extra member id 4: saved (1 row changed)
  Saritha changes her number now: saved (1 row changed)
  Padma changes her number now: saved (1 row changed)
  instalments for id 2: 11 and for id 1: 7
  next new member gets id: 5
  lookup by id: SEARCH members USING INTEGER PRIMARY KEY (rowid=?)

Deleting receipt 5 and adding a new one
  INTEGER PRIMARY KEY gives the new receipt id 5
  AUTOINCREMENT gives the new receipt id 6

50,000 receipts in a table clustered on its key
  key type                  pages   pages changed by the last 1,000 inserts
  BIGINT in order             160   7
  UUID v7 as 16 bytes         352   11
  UUID v4 as 16 bytes         343   341
  UUID v4 as 36 characters    616   598
  sample UUID v7: 019b76da-a800-7000-b9f7-fd2d121b2040
  sample UUID v4: 61982afe-660e-4fa3-88b1-83d8dc9dae44

Ids in a passbook link
  link with the id: /passbook/240
  trying ids 1 to 500 opens 500 passbooks
  link with the public id: /passbook/D7A4gHhUz4IoPCYv5U4XuR
  trying 500 made up public ids opens 0 passbooks
```

Here is what each part of the code does.

1. **loose_members and strict_members.** One key in a plain table and in a STRICT table.
2. **members and instalments.** The mobile number as both key and foreign key.
3. **members_new.** The rebuild with a surrogate id and mobile kept UNIQUE.
4. **receipts_plain and receipts_auto.** A deleted id with and without AUTOINCREMENT.
5. **keyTypes.** Four key types in tables clustered on the key with dbstat finding changed pages.
6. **passbooks.** A counting id next to a public token.

The plain table saved two NULL keys and STRICT refused one. The mobile key could not change so the passbook split. After the move each new number changed one row. Random v4 keys changed 341 of 343 pages in the last 1,000 inserts. SQLite rebalances neighbouring pages on a split so its page counts follow key width instead.

Try these changes yourself.

1. Build UUID v7 keys with random bytes 6 and 7 and count the changed pages again.
2. Remove AUTOINCREMENT from members_new and delete the newest member before Rekha joins.
3. Add an owner check so that only member 240 can open passbook 240.

---

## 11. Common Mistakes

These show up in first schemas and in code reviews.

- Using a mobile number or email or GSTIN as the primary key.
- Filling gaps in ids or reusing the id of a deleted row.
- Storing UUIDs as 36 character text.
- Using random UUID v4 keys on a large InnoDB table.
- Trusting a hard to guess id instead of checking ownership.
- Changing a live primary key in one big ALTER.

---

## 12. Interview Questions

These come up in DBMS rounds and schema design rounds.

| Question | Short Answer |
|---|---|
| What does a primary key guarantee? | Unique values and no NULL and only one per table. |
| Natural or surrogate key? | A surrogate as the key with the natural value in a UNIQUE column. |
| Why are there gaps in identity values? | Sequences never take a number back after a rollback or a failed insert. |
| Why is UUID v4 slow as a primary key? | Random keys land on random pages so inserts miss the cache and split pages. |
| How is UUID v7 different? | It starts with a millisecond timestamp so new keys arrive in order. |
| What is a clustered primary key? | Rows stored inside the key index in key order as in InnoDB. |
| Are counting ids in links a security bug? | Only without an ownership check. A public token adds a second layer. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- A primary key is unique and never NULL and a table has one.
- Make a surrogate the key and keep natural values in UNIQUE columns.
- Gaps in ids are normal and ids are never reused.
- Prefer ordered keys and avoid v4 keys on big clustered tables.
- Check ownership for every id in a link and show a public token.
- Change a primary key by expand and contract.

The next lesson **Foreign Keys** shows how other tables point at this key and what happens when that row changes or goes away.
