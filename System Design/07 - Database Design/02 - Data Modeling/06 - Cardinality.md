# Cardinality

*Database Design › Data Modeling*

Source: https://algorithmxlr8.io/database-design/cardinality

Every relationship line answers two questions at each end. How many related rows can there be at most? Must there be at least one? The first answer is cardinality and the second is modality or participation. This lesson puts both numbers on both ends of a line and turns each pair into SQL.

![An order has zero or one doctor and exactly one patient and one or more rows in order_tests](../images/cardinality/overview.png)

*Two numbers at each end of every line tell the schema what to allow.*

You will read pairs like (0,1) and (1,N) as sentences and turn each into SQL. You will see why no plain constraint can force a child to exist and how to find the right pair by asking the business. A story from a diagnostic lab in Jharsuguda shows what one wrong minimum did to patient privacy.

---

## 1. Understanding the Words

Two numbers sit at each end of a line and each has more than one name.

| Term | Meaning |
|---|---|
| Cardinality | The maximum at one end. Usually one or many |
| Modality or optionality | The minimum at one end. Zero is optional and one is mandatory |
| Participation | The ER name for the minimum. Total or partial |
| (min,max) pair | Both numbers together such as (0,1) or (1,N) |

The Relational Database Concepts lesson used cardinality to mean a row count. Section 7 shows how both meanings fit together.

> 💡 **Think of It Like This**
> 
> Think about the library of a government college. Each student gets three borrower tickets and hands one over for every book taken home. With all three out the counter cannot lend a fourth book. Plenty of students never borrow anything all year.
> 
> Each copy is on the shelf or with one student and never in two bags at once. Over a year it passes through many hands. A new title enters the catalogue only when its first copy arrives and the clerk writes both on the same day.
> 
> **Students and copies are two entities with a pair at each end. Zero to three loans per student is (0,3) and the three tickets are numbered seats that make a fourth loan impossible. Zero or one borrower per copy is (0,1) while past borrowers belong in a history table. A title with at least one copy is (1,N) and writing the title with its first copy is one transaction.**

---

## 2. Two Numbers at Each End

Pick one row and look across the line. Ask how many related rows it can have at most and how many it must have at least.

![(0,1) is zero or one like the doctor on an order. (1,1) is exactly one like its patient. (0,N) is zero or many like the orders of a doctor. (1,N) is one or many like the tests on an order](../images/cardinality/pairs.png)

*Every end is one of these four pairs and only the red one needs extra work.*

The minimum is 0 or 1 and the maximum is 1 or N where N has no fixed limit. Crow's foot draws the same pair with the circle and bar and foot from the ER Diagrams lesson. Some rules need other numbers. A home collection slot takes at most four visits so its pair is (0,4).

---

## 3. Reading Both Ends of a Line

Read each end of a line as a sentence that a business person can confirm or correct.

```plaintext
Each <row here> <verb> at least <min> and at most <max> <rows there>.

Each order      is for         at least 1 and at most 1 patient    (1,1)
Each patient    places         at least 0 and at most N orders     (0,N)
Each order      is referred by at least 0 and at most 1 doctor     (0,1)
Each order      contains       at least 1 and at most N tests      (1,N)
Each test line  belongs to     at least 1 and at most 1 order      (1,1)
```

Show the owner these sentences and not the diagram. Anyone at the front desk can say the third line is wrong because walk ins have no doctor.

Notations also disagree about which end a pair belongs to.

| Notation | Where the Pair Sits | Patients and Orders |
|---|---|---|
| Crow's foot and UML | At the far end so you look across | Zero or many next to orders and exactly one next to patients |
| Chen with (min,max) | Next to the entity it describes so you look here | (0,N) next to patients and (1,1) next to orders |

Ask which style a diagram uses before you trust its pairs. Reading one with the habits of the other swaps optional and mandatory.

---

## 4. Turning Each Pair Into SQL

Start with the end on the child table because the foreign key lives there.

| Pair | In SQL |
|---|---|
| (1,1) parent per child | A NOT NULL foreign key |
| (0,1) parent per child | A nullable foreign key |
| At most 1 child per parent | UNIQUE on the foreign key |
| (0,N) children per parent | Nothing extra |
| (1,N) children per parent | A transaction or trigger or app check |
| Many on both ends | A junction with a key on the pair |
| Fixed maximum such as four | Numbered seats with CHECK and a key |

```sql
CREATE TABLE orders (
  id         INTEGER PRIMARY KEY,
  patient_id INTEGER NOT NULL REFERENCES patients(id),
  doctor_id  INTEGER REFERENCES doctors(id),
  barcode    TEXT NOT NULL UNIQUE
);

CREATE TABLE order_tests (
  order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  test     TEXT    NOT NULL,
  PRIMARY KEY (order_id, test)
);
```

Every order has exactly one patient so patient_id is NOT NULL. Walk ins come with no doctor so doctor_id allows NULL. The (0,N) end needs no code at all.

A fixed maximum seems to need counting. Give each slot numbered seats instead and let the keys do the work.

```sql
CREATE TABLE home_visits (
  slot_id  INTEGER NOT NULL,
  seat     INTEGER NOT NULL CHECK (seat BETWEEN 1 AND 4),
  order_id INTEGER NOT NULL UNIQUE REFERENCES orders(id),
  PRIMARY KEY (slot_id, seat)
);
```

![Slot 7 takes seats 1 to 4. Seat 5 fails the CHECK and a second booking for seat 2 fails the primary key](../images/cardinality/seats.png)

*Numbered seats turn a limit of four into plain constraints.*

UNIQUE on order_id gives each order at most one visit. Two clerks racing for the last seat cannot both win. An app that counts first and inserts later can let both through.

---

## 5. Why a Mandatory Child Needs More Than a Constraint

A mandatory parent is one keyword. A mandatory child is the hardest pair to enforce.

The foreign key needs the order row first so every new order has zero tests for a moment. A rule refusing orders with no tests would refuse every order at birth. CHECK cannot help because it sees only its own row.

![Begin and insert order 401 which has zero tests for a moment. Insert CBC and Thyroid and then count before COMMIT or ROLLBACK](../images/cardinality/first-child.png)

*The safe moment to count children is the end of the transaction.*

So the rule moves to one of these places.

- **One transaction.** Insert the order with its tests and count before COMMIT.
- **A trigger.** Refuse removing the last test of a live order.
- **A deferred trigger.** PostgreSQL can count at COMMIT with a DEFERRABLE constraint trigger.
- **A check at the step.** Allow empty drafts and block sending a sample to the lab until a test exists.

```sql
CREATE TRIGGER keep_one_test BEFORE DELETE ON order_tests
WHEN EXISTS (SELECT 1 FROM orders WHERE id = OLD.order_id)
 AND (SELECT COUNT(*) FROM order_tests WHERE order_id = OLD.order_id) = 1
BEGIN
  SELECT RAISE(ABORT, 'an order needs at least one test');
END;
```

The EXISTS part lets a whole order go because the cascade reaches the tests after the order row is gone.

> **Golden Rule**
> 
> A NOT NULL foreign key makes the parent mandatory. A mandatory child always needs a transaction or a trigger or an app check. Pick one and write it next to the diagram.

---

## 6. Finding the Right Cardinality

Cardinality is a business fact. Find it by asking the people who do the work and then pushing on the rare cases.

| Question | Edge Case to Ask About | What It Decides |
|---|---|---|
| Can it ever have none? | A walk in with no doctor | Nullable or NOT NULL |
| Can this exist before any of that? | An online sign up who never booked | The minimum on the parent side |
| Can it ever have two? | A family package for four patients | One or many |
| Two at once or two over time? | A collector who changes vans each day | A current link or a history table |
| Is the limit a law or a habit? | A van that holds four kits | A fixed number or N |

Ask for stories rather than yes or no such as the last three people who came without a prescription. Write each answer as a sentence from Section 3 and get it signed off before anyone writes DDL.

> **Golden Rule**
> 
> Take cardinality from the business and never from the rows you happen to have. Ask about the rare cases before you write NOT NULL or UNIQUE.

---

## 7. The Other Meaning: Rows and Distinct Values

Open a query plan and the same word means a count.

| Meaning | What It Counts | Who Uses It |
|---|---|---|
| Relationship cardinality | The maximum at one end of a line | Data modellers |
| Row cardinality | Rows in a table or rows leaving a plan step | The query optimizer |
| Column cardinality | Distinct values in a column | Index design and statistics |

A barcode column has high cardinality because every value differs. A status column with three values has low cardinality. The share of rows a filter keeps is its selectivity. A barcode lookup keeps one row in 300 so its index pays off. A status filter keeping 86 percent reads nearly the whole table so the planner may scan.

The meanings meet in joins. A one to many join multiplies rows and in the demo 300 orders become 600 rows. The planner guesses that growth from ANALYZE statistics. Module 7 covers indexes and selectivity in depth.

---

## 8. When Cardinality Is Guessed Wrong

Each number can be guessed too high or too low and each wrong guess fails in its own way.

![Max too low loses a second phone and max too high lets duplicates in. Min too high breeds fake values and min too low leaves orphans](../images/cardinality/wrong.png)

*Four wrong guesses and the damage each one does.*

A forced NOT NULL is the sneakiest because the table looks full. Nobody can tell a made up value from a real one.

- **Cheap to Fix**: A minimum that was too strict. Drop NOT NULL and set made up values back to NULL.
- **Costly to Fix**: A maximum of one that should be many. Move the column to its own table and rewrite every query that reads it.

---

## 9. A Real Story: The Doctor Who Got Everyone's Reports

Jharsuguda in western Odisha grew around coal mines and big aluminium and power plants. Contract workers there need a medical test before they join.

A diagnostic lab in the town sees about 380 patients a day and 40 percent walk in without a doctor. Pathologist Dr Lipsa Jena owns it and developer Satyabrata Sahoo built its reporting app. Each report goes to the patient with a copy to the clinic phone of the referring doctor.

Lipsa wanted referral numbers for every doctor. So a release made the doctor field required and the pair moved from (0,1) to (1,1). The list was sorted by name and Dr Abani Acharya came first.

At 7 AM the queue of plant workers ran out the door. For each walk in the desk picked the first name to get past the screen. In 16 days 2,280 reports of strangers reached his clinic phone. They held sugar and thyroid results and a few pregnancy tests.

![The doctor field became NOT NULL. For walk ins the desk chose the top name and 2,280 reports reached one clinic phone in 16 days](../images/cardinality/story.png)

*One wrong minimum sent private results to the wrong doctor.*

The referral report ranked him above the next nine doctors put together. He called Lipsa that evening.

> 💡 **Step by Step**
> 
> - Satyabrata made doctor_id nullable again so the pair went back to (0,1).
> - The list opened empty with a No doctor choice that saved NULL.
> - Copies went only to orders with a doctor_id.
> - Orders under Dr Acharya with no scanned prescription went back to NULL. That cleared all 2,280.
> - He also found 41 orders with no tests left by edited packages. He added the trigger and saved each order with its tests in one transaction.

The clinic erased the reports and confirmed it in writing. The lab wrote to every patient involved and walk ins now get their own line in the referral report.

---

## 10. Build the Lab Schema in SQLite

This demo loads 300 orders into a table with a required doctor and one with an optional doctor. Then it tests the mandatory child and the four seat slot and both meanings of cardinality.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
  PRAGMA foreign_keys = ON;
  CREATE TABLE doctors (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL
  );
  CREATE TABLE patients (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL
  );
  CREATE TABLE orders_old (
    id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL REFERENCES patients(id),
    doctor_id INTEGER NOT NULL REFERENCES doctors(id)
  );
  CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL REFERENCES patients(id),
    doctor_id INTEGER REFERENCES doctors(id),
    barcode TEXT NOT NULL UNIQUE,
    status TEXT NOT NULL CHECK (status IN ('collected', 'testing', 'reported'))
  );
  CREATE INDEX idx_orders_status ON orders(status);
  CREATE TABLE order_tests (
    order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    test TEXT NOT NULL,
    PRIMARY KEY (order_id, test)
  );
  CREATE TRIGGER keep_one_test BEFORE DELETE ON order_tests
  WHEN EXISTS (SELECT 1 FROM orders WHERE id = OLD.order_id)
   AND (SELECT COUNT(*) FROM order_tests WHERE order_id = OLD.order_id) = 1
  BEGIN
    SELECT RAISE(ABORT, 'an order needs at least one test');
  END;
  CREATE TABLE home_visits (
    slot_id INTEGER NOT NULL,
    seat INTEGER NOT NULL CHECK (seat BETWEEN 1 AND 4),
    order_id INTEGER NOT NULL UNIQUE REFERENCES orders(id),
    PRIMARY KEY (slot_id, seat)
  );

  INSERT INTO doctors (id, name) VALUES
    (1, 'Dr Abani Acharya'), (2, 'Dr Bhagyashree Rath'), (3, 'Dr Chittaranjan Hota'), (4, 'Dr Debendra Majhi'),
    (5, 'Dr Gitanjali Bisoi'), (6, 'Dr Kalpana Tudu'), (7, 'Dr Manoranjan Dash'), (8, 'Dr Prativa Barik');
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

const TESTS = ["CBC", "HbA1c", "Lipid profile", "Thyroid", "Urine routine"];
const addPatient = db.prepare("INSERT INTO patients (id, name) VALUES (?, ?)");
const addOld = db.prepare("INSERT INTO orders_old (id, patient_id, doctor_id) VALUES (?, ?, ?)");
const addOrder = db.prepare("INSERT INTO orders (id, patient_id, doctor_id, barcode, status) VALUES (?, ?, ?, ?, ?)");
const addTest = db.prepare("INSERT INTO order_tests (order_id, test) VALUES (?, ?)");

db.exec("BEGIN");
for (let i = 1; i <= 300; i++) {
  addPatient.run(i, `Patient ${String(i).padStart(3, "0")}`);
  const walkIn = i % 5 < 2;
  const doctor = walkIn ? null : 1 + ((i * 3) % 8);
  const status = i % 25 === 0 ? "collected" : i % 10 === 3 ? "testing" : "reported";
  addOld.run(i, i, doctor ?? 1);
  addOrder.run(i, i, doctor, `JSG${String(i).padStart(4, "0")}`, status);
  const count = 1 + (i % 3);
  for (let k = 0; k < count; k++) addTest.run(i, TESTS[(i + k) % TESTS.length]);
}
db.exec("COMMIT");

const reportsOld = one("SELECT COUNT(*) AS n FROM orders_old WHERE doctor_id = 1").n;
const reportsNew = one("SELECT COUNT(*) AS n FROM orders WHERE doctor_id = 1").n;
const walkIns = one("SELECT COUNT(*) AS n FROM orders WHERE doctor_id IS NULL").n;

console.log("Referring doctor as (1,1) in orders_old");
console.log(`  walk in with no doctor: ${run("INSERT INTO orders_old (id, patient_id, doctor_id) VALUES (301, 1, NULL)")}`);
console.log(`  reports sent to Dr Abani Acharya: ${reportsOld} of 300`);
console.log("Referring doctor as (0,1) in orders");
console.log(`  walk in with no doctor: ${run("INSERT INTO orders (id, patient_id, doctor_id, barcode, status) VALUES (301, 1, NULL, 'JSG0301', 'collected')")}`);
console.log(`  reports sent to Dr Abani Acharya: ${reportsNew} of 300`);
console.log(`  walk in orders that send no copy: ${walkIns}`);
db.exec("DELETE FROM orders WHERE id = 301");
console.log("");

const saveOrder = (id, patientId, tests) => {
  db.exec("BEGIN");
  try {
    addOrder.run(id, patientId, null, `JSG${String(id).padStart(4, "0")}`, "collected");
    for (const t of tests) addTest.run(id, t);
    const n = one("SELECT COUNT(*) AS n FROM order_tests WHERE order_id = ?", id).n;
    if (n === 0) throw new Error("an order needs at least one test");
    db.exec("COMMIT");
    return "saved";
  } catch (err) {
    db.exec("ROLLBACK");
    return `refused (${err.message})`;
  }
};

console.log("Each order has (1,1) patient and (1,N) tests");
console.log(`  order with no patient: ${run("INSERT INTO orders (id, patient_id, barcode, status) VALUES (400, NULL, 'JSG0400', 'collected')")}`);
console.log(`  order 401 with CBC and Thyroid: ${saveOrder(401, 7, ["CBC", "Thyroid"])}`);
console.log(`  order 402 with no tests: ${saveOrder(402, 8, [])}`);
console.log(`  order 402 left behind: ${one("SELECT COUNT(*) AS n FROM orders WHERE id = 402").n} rows`);
console.log(`  remove Thyroid from order 401: ${run("DELETE FROM order_tests WHERE order_id = 401 AND test = 'Thyroid'")}`);
console.log(`  remove CBC from order 401: ${run("DELETE FROM order_tests WHERE order_id = 401 AND test = 'CBC'")}`);
console.log(`  remove the whole order 401: ${run("DELETE FROM orders WHERE id = 401")}`);
const empty = one("SELECT COUNT(*) AS n FROM orders o WHERE NOT EXISTS (SELECT 1 FROM order_tests t WHERE t.order_id = o.id)").n;
console.log(`  audit for orders with no tests: ${empty}`);
console.log("");

console.log("Home visit slot 7 holds (0,4) orders and each order has (0,1) visit");
const seats = [1, 2, 3, 4].map((s) => run("INSERT INTO home_visits (slot_id, seat, order_id) VALUES (7, ?, ?)", s, 10 + s));
console.log(`  seats 1 to 4: ${seats.join(" and ")}`);
console.log(`  seat 5: ${run("INSERT INTO home_visits (slot_id, seat, order_id) VALUES (7, 5, 15)")}`);
console.log(`  seat 2 again: ${run("INSERT INTO home_visits (slot_id, seat, order_id) VALUES (7, 2, 16)")}`);
console.log(`  order 11 in slot 8 as well: ${run("INSERT INTO home_visits (slot_id, seat, order_id) VALUES (8, 1, 11)")}`);
console.log("");

db.exec("ANALYZE");
const stat = (idx) => one("SELECT stat FROM sqlite_stat1 WHERE idx = ?", idx).stat;
const distinct = one("SELECT COUNT(DISTINCT barcode) AS b, COUNT(DISTINCT doctor_id) AS d, COUNT(DISTINCT status) AS s FROM orders");
console.log("The other meaning of cardinality");
console.log(`  rows in orders: ${one("SELECT COUNT(*) AS n FROM orders").n}`);
console.log(`  rows after joining order_tests: ${one("SELECT COUNT(*) AS n FROM orders o JOIN order_tests t ON t.order_id = o.id").n}`);
console.log(`  distinct values: barcode ${distinct.b} and doctor_id ${distinct.d} and status ${distinct.s}`);
console.log(`  barcode = 'JSG0042' keeps ${one("SELECT COUNT(*) AS n FROM orders WHERE barcode = 'JSG0042'").n} of 300 rows`);
console.log(`  status = 'reported' keeps ${one("SELECT COUNT(*) AS n FROM orders WHERE status = 'reported'").n} of 300 rows`);
console.log(`  sqlite_stat1 for the barcode index: ${stat("sqlite_autoindex_orders_1")}`);
console.log(`  sqlite_stat1 for the status index: ${stat("idx_orders_status")}`);
```

Save the file as cardinality.mjs and run `node cardinality.mjs` in a terminal.

```plaintext
Referring doctor as (1,1) in orders_old
  walk in with no doctor: refused (NOT NULL constraint failed: orders_old.doctor_id)
  reports sent to Dr Abani Acharya: 142 of 300
Referring doctor as (0,1) in orders
  walk in with no doctor: saved
  reports sent to Dr Abani Acharya: 22 of 300
  walk in orders that send no copy: 120

Each order has (1,1) patient and (1,N) tests
  order with no patient: refused (NOT NULL constraint failed: orders.patient_id)
  order 401 with CBC and Thyroid: saved
  order 402 with no tests: refused (an order needs at least one test)
  order 402 left behind: 0 rows
  remove Thyroid from order 401: saved
  remove CBC from order 401: refused (an order needs at least one test)
  remove the whole order 401: saved
  audit for orders with no tests: 0

Home visit slot 7 holds (0,4) orders and each order has (0,1) visit
  seats 1 to 4: saved and saved and saved and saved
  seat 5: refused (CHECK constraint failed: seat BETWEEN 1 AND 4)
  seat 2 again: refused (UNIQUE constraint failed: home_visits.slot_id, home_visits.seat)
  order 11 in slot 8 as well: refused (UNIQUE constraint failed: home_visits.order_id)

The other meaning of cardinality
  rows in orders: 300
  rows after joining order_tests: 600
  distinct values: barcode 300 and doctor_id 8 and status 3
  barcode = 'JSG0042' keeps 1 of 300 rows
  status = 'reported' keeps 258 of 300 rows
  sqlite_stat1 for the barcode index: 300 1
  sqlite_stat1 for the status index: 300 100
```

Here is what each part of the code does.

1. **orders_old.** Files every walk in under doctor 1 as the desk did.
2. **orders.** A NOT NULL patient_id and a nullable doctor_id.
3. **keep_one_test.** Guards the last test of an order.
4. **saveOrder.** Writes an order and its tests in one transaction and rolls back when there are none.
5. **home_visits.** Numbered seats so a slot holds at most four.
6. **sqlite_stat1.** Planner statistics with the row count and the average rows per value.

Dr Abani Acharya gets 142 copies from the old table and 22 from the fixed one. Order 402 left no row because the transaction rolled back. The barcode index shows 1 row per value and the status index about 100. COUNT DISTINCT skips NULL so doctor_id shows 8 values.

Try these changes yourself.

1. Change the walk in share from two in five to one in five and compare the copy counts.
2. Drop the trigger and remove CBC from order 401 again.
3. Raise the seat CHECK to 6 and book seats 5 and 6 in slot 7.

---

## 11. Common Mistakes

These mistakes come from guessing the numbers or reading them wrong.

- Writing only the maximum and leaving the minimum to chance.
- Making a foreign key NOT NULL because the field felt important.
- Reading a Chen pair with crow's foot habits.
- Trusting the current rows as proof that a second value will never come.
- Counting children in app code before inserting while two users save at once.

---

## 12. Interview Questions

These come up in DBMS rounds and schema design rounds.

| Question | Short Answer |
|---|---|
| How do cardinality and modality differ? | Cardinality is the maximum at an end and modality is the minimum. |
| How do you enforce at least one child? | Count inside the transaction or use a trigger or an app check. |
| How do you cap a link at four rows? | Numbered seats with a CHECK and a key on parent and seat. |
| What is column cardinality? | The number of distinct values in a column. |
| What is look across versus look here? | Crow's foot puts the pair at the far end and Chen puts it next to its own entity. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- Each end of a line has a minimum and a maximum written as (min,max).
- The maximum is cardinality and the minimum is modality or participation.
- Read every end as a sentence the business can confirm.
- NOT NULL or a nullable key sets the child side and UNIQUE caps it at one.
- A mandatory child needs a transaction or a trigger or an app check.
- Row and column cardinality are counts the planner uses to choose plans.

The next lesson **Database Constraints** lists every rule a database can enforce and shows where each one belongs.
