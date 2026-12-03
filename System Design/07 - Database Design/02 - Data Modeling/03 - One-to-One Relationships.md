# One-to-One Relationships

*Database Design › Data Modeling*

Source: https://algorithmxlr8.io/database-design/one-to-one-relationships

A one to one relationship links two tables so that each row on one side matches at most one row on the other. It is the rarest line on an ERD. Usually it is one thing split into two tables on purpose such as a user and the profile or an order and its invoice. The idea looks simple. Yet one missing keyword turns it into one to many and nobody notices until the money is wrong.

![members links 1 to 0 or 1 with member_kyc keyed by member_id. A second KYC row for one member is refused](../images/one-to-one-relationships/overview.png)

*Each member has at most one KYC row and the key enforces it.*

This lesson covers real examples and the mandatory or optional choice on each side. It shows three ways to build the link and why a plain foreign key drifts into one to many. It covers splitting a wide table and keeping both tables in step. A story from a milk cooperative near Navsari shows what one missing UNIQUE cost.

---

## 1. Understanding the Words

These words come up whenever two tables share one row each.

| Term | Meaning |
|---|---|
| One to one | Every row on either side has at most one partner row |
| Mandatory side | Every row here must have a partner |
| Optional side | A row here may have no partner |
| Extension table | A split off table that adds columns to a main table |
| Shared primary key | The child's primary key is also its foreign key |
| UNIQUE foreign key | A foreign key whose values may not repeat |
| Upsert | Insert a row or change it when the key already exists |

The previous lesson drew this line in crow's foot. This one turns it into tables that cannot drift.

> 💡 **Think of It Like This**
> 
> Think about a school. Teachers open the class register many times a day. The school also keeps one sealed health card per child with blood group and allergies. Those cards sit in the principal's cupboard and come out twice a year.
> 
> Every card has the child's GR number on top. It may arrive a week after the child joins but a card with no child makes no sense. If the clerk writes a second card for one GR number nobody on the school trip knows which allergy list to trust. When a child leaves the card leaves too.
> 
> **The register is the main table and the health card is the extension table. The GR number on the card is a primary key that is also a foreign key. A late card is the optional side and a card needing a child is the mandatory side. One card per GR number is the UNIQUE rule. The card leaving with the child is ON DELETE CASCADE and the cupboard is a tighter permission on sensitive data.**

---

## 2. What One to One Really Means

Read the line in both directions. If both say at most one then it is one to one. If either can say many then it is not.

| Pair | Each Way | Shape |
|---|---|---|
| User and profile | One profile per user and one user per profile | Mandatory on both sides |
| Employee and parking spot | Zero or one spot per employee and zero or one employee per spot | Optional on both sides |
| Order and invoice | Zero or one invoice per order and exactly one order per invoice | Optional for the order and mandatory for the invoice |

Watch for rules that hold only for now. A spot may pass to three people in a year. If you need that history the allotments become a one to many table with dates. An order that ships in two parcels may need two invoices. Ask the owner whether one will ever become two.

---

## 3. Mandatory or Optional on Each Side

The maximum is one at both ends. The minimum at each end can be zero or one and that gives four shapes.

![USER and PROFILE are exactly one at each end. EMPLOYEE and PARKING_SPOT are optional at both ends. An ORDER has zero or one INVOICE](../images/one-to-one-relationships/ends.png)

*Every maximum is one but the minimums differ.*

Each end mark turns into something concrete in SQL.

| End Mark | In SQL |
|---|---|
| Child must have a parent | A NOT NULL foreign key |
| Child may have no parent | A nullable foreign key |
| Parent may have no child | Nothing because the child row is simply absent |
| Parent must have a child | Only one table or a transaction with a check can force it |

PostgreSQL can delay a foreign key check until COMMIT with DEFERRABLE INITIALLY DEFERRED but most teams avoid that. Mandatory on both sides is also a hint. If both rows are always written together ask why they are two tables. The answer is usually security or speed.

---

## 4. Three Ways to Build It in SQL

Every one to one design is one of these three. They differ in where the link lives and in what stops a second row.

![One table or a shared primary key in member_kyc or its own id plus a UNIQUE employee_id in parking_spots with the case each one fits](../images/one-to-one-relationships/three-ways.png)

*Pick the design by how the child lives.*

One table means no join and no drift. It fits when both parts are always present and read together. When the second part is optional its columns sit empty in many rows.

```sql
CREATE TABLE members (
  id            INTEGER PRIMARY KEY,
  full_name     TEXT NOT NULL,
  centre        TEXT NOT NULL,
  aadhaar_last4 TEXT,
  bank_account  TEXT
);
```

A shared primary key gives the extension table no id of its own. A primary key cannot repeat so a second row for the same member is impossible. The trade off is that the child can never move to another parent.

```sql
CREATE TABLE member_kyc (
  member_id     INTEGER PRIMARY KEY
                REFERENCES members(id) ON DELETE CASCADE,
  aadhaar_last4 TEXT NOT NULL CHECK (length(aadhaar_last4) = 4),
  bank_account  TEXT NOT NULL
);
```

Its own id plus UNIQUE suits a child that exists on its own or moves between parents. A parking spot exists before anyone gets it and passes to someone else later.

```sql
CREATE TABLE parking_spots (
  id          INTEGER PRIMARY KEY,
  spot_no     TEXT NOT NULL UNIQUE,
  employee_id INTEGER UNIQUE
              REFERENCES employees(id) ON DELETE SET NULL
);
```

Put the foreign key on the side that cannot exist alone so invoices point at orders. Never put a key on both sides because two pointers can disagree. UNIQUE allows many NULL values in PostgreSQL and MySQL and SQLite so several spots can stay empty. SQL Server allows one NULL so use a filtered unique index there.

---

## 5. Why a Plain Foreign Key Drifts Into One to Many

A foreign key only says the parent exists. It says nothing about how many children point at it.

```sql
CREATE TABLE member_kyc (
  id           INTEGER PRIMARY KEY,
  member_id    INTEGER NOT NULL REFERENCES members(id),
  bank_account TEXT    NOT NULL
);
```

Nothing here stops a second row for member 2. The ERD says one to one but the schema says one to many and the schema wins. A retry or a careless form adds the second row sooner or later.

![A member_kyc table where rows 2 and 4 both hold member_id 2 with accounts ending 7731 and 2208](../images/one-to-one-relationships/drift.png)

*The plain design let member 2 get a second row.*

Every join from members now returns two rows for that member so counts and sums grow. A query with LIMIT 1 gets whichever row comes first and that may be the old account.

Find the damage and then add the missing rule.

```sql
SELECT member_id, COUNT(*) AS rows_found
FROM member_kyc
GROUP BY member_id
HAVING COUNT(*) > 1;

CREATE UNIQUE INDEX uq_member_kyc_member ON member_kyc(member_id);
```

The index refuses to build while duplicates exist. Clean them first and the database guards the rule from then on.

> **Golden Rule**
> 
> One to one is a foreign key plus UNIQUE. Without UNIQUE it is one to many that merely looks like one to one.

---

## 6. Splitting a Wide Table

The most common reason for this link is a table that grew too wide. Moving some columns into a second table with the same key is vertical partitioning.

![A 31 column members row is split into everyday members columns for tablets and member_kyc for the office role](../images/one-to-one-relationships/split.png)

*Hot columns stay small and sensitive ones sit behind a stricter grant.*

- **Security.** Aadhaar numbers and bank accounts can sit in a table only the office role may read. One GRANT on a table beats hiding columns in every query.
- **Performance.** Databases read whole pages. Narrow rows fit more per page and large images inside a row slow every SELECT star.
- **Rarely used columns.** Columns read monthly should not slow screens used every minute.
- **Optional groups.** Ten columns that stay NULL until KYC is done sit better as one missing row.

```sql
GRANT SELECT ON members TO centre_app;
GRANT SELECT, INSERT, UPDATE ON member_kyc TO office_app;
```

PostgreSQL moves very large values out of the row on its own through TOAST. That helps with size but never with permissions.

- **Keep One Table**: Columns are small and read together and every role may see them.
- **Split Into Two**: Some columns are sensitive or large or rarely read. One join buys a safer and faster main table.

---

## 7. Keeping Both Sides in Sync

Two tables for one thing means two writes for one change.

1. **Insert both in one transaction.** If the KYC row fails a check the member row rolls back too.
2. **Change with an upsert.** A new bank account replaces the old value in the same row. The screen should offer Edit and never Add.
3. **Delete from the parent.** ON DELETE CASCADE removes the child too. For an optional link like a parking spot ON DELETE SET NULL frees the spot.
4. **Guard the mandatory side.** Block the step that needs the partner. Hold the payment until KYC exists and list the held members.

```sql
BEGIN;
INSERT INTO members (id, full_name, centre) VALUES (6, 'Ramila Gavit', 'C22');
INSERT INTO member_kyc (member_id, aadhaar_last4, bank_account)
VALUES (6, '6120', '30410006120');
COMMIT;

INSERT INTO member_kyc (member_id, aadhaar_last4, bank_account)
VALUES (2, '7731', '52200012208')
ON CONFLICT (member_id) DO UPDATE SET bank_account = excluded.bank_account;
```

SQLite and PostgreSQL write the upsert with ON CONFLICT while MySQL uses ON DUPLICATE KEY UPDATE. Both rely on the UNIQUE rule to detect the conflict.

---

## 8. A Real Story: Two Bank Accounts for One Farmer

Navsari in south Gujarat is mango and sugarcane country where small farmers keep a few buffaloes.

A milk cooperative there collects milk at 41 village centres from about 3,600 farmers. It pays each farmer every ten days straight into a bank account. Chairman Ishwarbhai Gamit insisted that every rupee match the milk ledger.

The members table had grown to 31 columns including Aadhaar and bank account and passbook scans. Every centre tablet synced the whole table each morning. That was 1.1 GB over village 4G and any operator could open any farmer's bank details.

Developer Dhwani Tandel moved the sensitive columns into member_kyc. Tablet sync fell under 4 MB and only the office role could read KYC. She gave the new table its own id and a member_id foreign key but left out UNIQUE.

The office screen listed KYC rows with an Add button. When a farmer changed banks the staff pressed Add. In four months 86 farmers had two rows. The payment file listed all 86 twice with one line for each account. Its total stood ₹3,44,000 above the milk ledger.

![A bank change became a new row and 86 farmers appeared twice in a payment file ₹3,44,000 above the ledger](../images/one-to-one-relationships/story.png)

*One missing keyword put real money at risk.*

Ishwarbhai refused to upload the file until the totals matched. Dhwani traced the gap in one evening.

> 💡 **Step by Step**
> 
> - She grouped member_kyc by member_id with HAVING COUNT above 1 and found the 86 farmers.
> - The office called each farmer and kept only the account in use now.
> - She rebuilt member_kyc with member_id as the primary key and the foreign key with ON DELETE CASCADE.
> - The Add button became Edit and every save became an upsert.
> - New farmers were registered with their KYC in one transaction and farmers with no KYC went on a held list.
> - The payment script compared its total with the milk ledger before every upload.

The next file matched the ledger to the rupee. Later 140 farmers moved to a new rural branch and not one appeared twice.

---

## 9. Build Member KYC in SQLite

This demo compares payment files from the plain and fixed designs. It tests parking spots and registers a farmer in one transaction. Then it checks the held list and both delete rules.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
  PRAGMA foreign_keys = ON;
  CREATE TABLE members (
    id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    centre TEXT NOT NULL
  );
  CREATE TABLE milk_ledger (
    member_id INTEGER PRIMARY KEY REFERENCES members(id),
    amount INTEGER NOT NULL
  );
  CREATE TABLE kyc_plain (
    id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL REFERENCES members(id),
    bank_account TEXT NOT NULL
  );
  CREATE TABLE member_kyc (
    member_id INTEGER PRIMARY KEY REFERENCES members(id) ON DELETE CASCADE,
    aadhaar_last4 TEXT NOT NULL CHECK (length(aadhaar_last4) = 4),
    bank_account TEXT NOT NULL
  );
  CREATE TABLE employees (
    id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL
  );
  CREATE TABLE parking_spots (
    id INTEGER PRIMARY KEY,
    spot_no TEXT NOT NULL UNIQUE,
    employee_id INTEGER UNIQUE REFERENCES employees(id) ON DELETE SET NULL
  );

  INSERT INTO members VALUES
    (1, 'Manjula Halpati', 'C17'), (2, 'Kantilal Dhodia', 'C17'),
    (3, 'Bhagubhai Kokni', 'C22'), (4, 'Kokila Bhil', 'C22'),
    (5, 'Kantilal Dhodia', 'C17');
  INSERT INTO milk_ledger VALUES (1, 4200), (2, 3800), (3, 5100), (4, 2900);
  INSERT INTO kyc_plain (member_id, bank_account) VALUES
    (1, '30410004418'), (2, '30410007731'), (3, '30410005590'), (2, '52200012208');
  INSERT INTO employees VALUES (1, 'Hiral Mistry'), (2, 'Bharat Solanki');
`);

const run = (label, sql, params = []) => {
  try {
    db.prepare(sql).run(...params);
    console.log(`  ${label}: saved`);
  } catch (err) {
    console.log(`  ${label}: refused (${err.message})`);
  }
};
const one = (sql, params = []) => db.prepare(sql).get(...params);
const ledgerTotal = one("SELECT SUM(l.amount) AS t FROM milk_ledger l WHERE l.member_id IN (1, 2, 3)").t;

console.log("plain member_id foreign key with no UNIQUE");
for (const r of db.prepare(`SELECT m.full_name, COUNT(k.id) AS n FROM members m
  JOIN kyc_plain k ON k.member_id = m.id GROUP BY m.id ORDER BY m.id`).all()) {
  console.log(`  ${r.full_name}: ${r.n} KYC row${r.n > 1 ? "s" : ""}`);
}
const plain = one(`SELECT COUNT(*) AS lines, COUNT(DISTINCT m.id) AS people, SUM(l.amount) AS total
  FROM members m JOIN kyc_plain k ON k.member_id = m.id JOIN milk_ledger l ON l.member_id = m.id`);
console.log(`  payment file: ${plain.lines} lines for ${plain.people} members`);
console.log(`  file total ${plain.total} against ledger ${ledgerTotal}`);
console.log("");

console.log("member_kyc with member_id as the primary key");
db.exec(`INSERT INTO member_kyc VALUES (1, '4418', '30410004418'), (3, '5590', '30410005590')`);
run("first KYC for Kantilal", "INSERT INTO member_kyc VALUES (2, '7731', '30410007731')");
run("second KYC for Kantilal", "INSERT INTO member_kyc VALUES (2, '7731', '52200012208')");
run("KYC for member 99", "INSERT INTO member_kyc VALUES (99, '1234', '30410000099')");
const shared = one(`SELECT COUNT(*) AS lines, SUM(l.amount) AS total
  FROM members m JOIN member_kyc k ON k.member_id = m.id JOIN milk_ledger l ON l.member_id = m.id`);
console.log(`  payment file: ${shared.lines} lines and total ${shared.total} against ledger ${ledgerTotal}`);
console.log("");

console.log("bank change saved as an upsert");
const before = one("SELECT bank_account FROM member_kyc WHERE member_id = 2").bank_account;
db.prepare(`INSERT INTO member_kyc VALUES (?, ?, ?)
  ON CONFLICT(member_id) DO UPDATE SET bank_account = excluded.bank_account`).run(2, "7731", "52200012208");
const after = one("SELECT bank_account FROM member_kyc WHERE member_id = 2").bank_account;
const rows = one("SELECT COUNT(*) AS n FROM member_kyc WHERE member_id = 2").n;
console.log(`  Kantilal account ending ${before.slice(-4)} is now ${after.slice(-4)} with ${rows} row`);
console.log("");

console.log("parking_spots with its own id and a UNIQUE employee_id");
run("spot P1 for Hiral", "INSERT INTO parking_spots (spot_no, employee_id) VALUES ('P1', 1)");
run("spot P2 for Bharat", "INSERT INTO parking_spots (spot_no, employee_id) VALUES ('P2', 2)");
run("spot P3 for Hiral", "INSERT INTO parking_spots (spot_no, employee_id) VALUES ('P3', 1)");
run("spots P4 and P5 empty", "INSERT INTO parking_spots (spot_no, employee_id) VALUES ('P4', NULL), ('P5', NULL)");
console.log("");

console.log("new member and KYC in one transaction");
const register = (label, last4) => {
  db.exec("BEGIN");
  try {
    db.prepare("INSERT INTO members VALUES (6, 'Ramila Gavit', 'C22')").run();
    db.prepare("INSERT INTO member_kyc VALUES (6, ?, '30410006120')").run(last4);
    db.exec("COMMIT");
    console.log(`  ${label}: committed`);
  } catch (err) {
    db.exec("ROLLBACK");
    console.log(`  ${label}: rolled back (${err.message})`);
  }
  const m = one("SELECT COUNT(*) AS n FROM members WHERE id = 6").n;
  const k = one("SELECT COUNT(*) AS n FROM member_kyc WHERE member_id = 6").n;
  console.log(`  Ramila Gavit rows: member ${m} and KYC ${k}`);
};
register("Aadhaar typed as 612", "612");
register("Aadhaar typed as 6120", "6120");
console.log("");

console.log("optional side: members held for missing KYC");
for (const r of db.prepare(`SELECT m.full_name, l.amount FROM members m
  JOIN milk_ledger l ON l.member_id = m.id
  LEFT JOIN member_kyc k ON k.member_id = m.id
  WHERE k.member_id IS NULL ORDER BY m.id`).all()) {
  console.log(`  ${r.full_name} ${r.amount}`);
}
console.log("");

console.log("deletes on both designs");
db.exec("INSERT INTO member_kyc VALUES (5, '7731', '30410007731')");
const dupBefore = one("SELECT COUNT(*) AS n FROM member_kyc WHERE member_id = 5").n;
db.exec("DELETE FROM members WHERE id = 5");
const dupAfter = one("SELECT COUNT(*) AS n FROM member_kyc WHERE member_id = 5").n;
console.log(`  duplicate member 5 removed: KYC rows ${dupBefore} before and ${dupAfter} after`);
db.exec("DELETE FROM employees WHERE id = 2");
const p2 = one("SELECT employee_id FROM parking_spots WHERE spot_no = 'P2'").employee_id;
console.log(`  Bharat removed: spot P2 now has employee ${p2 ?? "none"}`);
```

Save the file as one_to_one.mjs and run `node one_to_one.mjs` in a terminal.

```plaintext
plain member_id foreign key with no UNIQUE
  Manjula Halpati: 1 KYC row
  Kantilal Dhodia: 2 KYC rows
  Bhagubhai Kokni: 1 KYC row
  payment file: 4 lines for 3 members
  file total 16900 against ledger 13100

member_kyc with member_id as the primary key
  first KYC for Kantilal: saved
  second KYC for Kantilal: refused (UNIQUE constraint failed: member_kyc.member_id)
  KYC for member 99: refused (FOREIGN KEY constraint failed)
  payment file: 3 lines and total 13100 against ledger 13100

bank change saved as an upsert
  Kantilal account ending 7731 is now 2208 with 1 row

parking_spots with its own id and a UNIQUE employee_id
  spot P1 for Hiral: saved
  spot P2 for Bharat: saved
  spot P3 for Hiral: refused (UNIQUE constraint failed: parking_spots.employee_id)
  spots P4 and P5 empty: saved

new member and KYC in one transaction
  Aadhaar typed as 612: rolled back (CHECK constraint failed: length(aadhaar_last4) = 4)
  Ramila Gavit rows: member 0 and KYC 0
  Aadhaar typed as 6120: committed
  Ramila Gavit rows: member 1 and KYC 1

optional side: members held for missing KYC
  Kokila Bhil 2900

deletes on both designs
  duplicate member 5 removed: KYC rows 1 before and 0 after
  Bharat removed: spot P2 now has employee none
```

Here is what each part of the code does.

1. **kyc_plain.** The first design where member_id may repeat.
2. **member_kyc.** The fixed design where member_id is both the primary key and the foreign key.
3. **parking_spots.** The third design with its own id and a nullable UNIQUE employee_id.
4. **run.** Tries one statement and prints the result.
5. **register.** Writes both rows between BEGIN and COMMIT and rolls both back on any error.
6. **The held list.** A LEFT JOIN that finds members with a ledger amount but no KYC row.

The plain design pays Kantilal twice while the fixed design refuses the second row. Two empty spots are allowed because UNIQUE ignores NULL. The bad Aadhaar left neither row behind. Removing the duplicate member took its KYC row along while removing Bharat only freed his spot.

Try these changes yourself.

1. Drop UNIQUE from employee_id and give Hiral a second spot.
2. Remove ON DELETE CASCADE from member_kyc and delete member 5 again.
3. Change the payment query to a LEFT JOIN and look at the line for Kokila Bhil.

---

## 10. Common Mistakes

These mistakes turn a clean design into a slow leak.

- Adding a foreign key for a one to one link and forgetting UNIQUE.
- Putting foreign keys on both tables that point at each other.
- Building the edit screen as a list with an Add button.
- Writing the two rows in separate requests with no transaction.
- Reading the extension table with LIMIT 1 to hide duplicates.

---

## 11. Interview Questions

These come up in DBMS rounds and in schema design rounds.

| Question | Short Answer |
|---|---|
| What is a one to one relationship? | Each row on either side matches at most one row on the other. |
| How do you build one in SQL? | One table or a shared key or a separate id with a UNIQUE foreign key. |
| Which table holds the foreign key? | The one whose rows cannot exist without the other. |
| What if that foreign key is not UNIQUE? | The schema allows one to many and joins return duplicates. |
| Why split one table into two with the same key? | To protect sensitive columns and keep hot rows narrow. |
| How do you force a parent to have a child? | A foreign key cannot. Use one table or a transaction with a check. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- One to one allows at most one partner row in each direction.
- Each side is mandatory or optional and only a mandatory parent needs extra work.
- Build it as one table or a shared key or an own id plus UNIQUE.
- A foreign key without UNIQUE is one to many in disguise.
- Split wide tables for security and speed and for rarely used or optional columns.
- Write both rows in one transaction and change them with an upsert.

The next lesson **One to Many Relationships** covers the line you will draw most often where one parent row owns many child rows.
