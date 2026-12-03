# Candidate Keys

*Database Design › Relational Database Design*

Source: https://algorithmxlr8.io/database-design/candidate-keys

Most tables have more than one honest way to find a row. A tea lot at an auction can be found by its sale and lot number or by its factory and invoice number. Each smallest group like that is a candidate key. Module 1 placed them among the other key types and this lesson finds every one and proves each is real.

![The lots table has six columns. A three column super key carries grade as a spare. The two candidate keys are the sale and lot pair and the factory and invoice pair. lot_id becomes the primary key and both pairs stay UNIQUE](../images/candidate-keys/overview.png)

*From a unique group down to the keys you enforce.*

It covers super keys and the minimality rule and why sample data misleads. You will list keys from the rules of the business and test them with closure. Then you will sort prime columns and pick a primary key. A story from Coonoor shows one invoice sold to two buyers.

---

## 1. Understanding the Words

These terms show up in every question about keys and normal forms.

| Term | Meaning |
|---|---|
| Super key | A group of columns whose values never repeat across rows |
| Candidate key | A super key with no spare column |
| Functional dependency | A rule that knowing some columns tells you others. Written X → Y |
| Closure | All columns you can work out from a starting group using the rules |
| Prime attribute | Any column inside some candidate key |
| Alternate key | A candidate key that was not chosen as primary |

> 💡 **Think of It Like This**
> 
> Think about a board exam centre. Every student has a roll number on the admit card. The seating plan also gives each student one room and one bench.
> 
> The invigilator can find you by either. Roll number with your name also works but the name adds nothing. Answer sheets are filed by roll number because a student can be moved to another room. The centre still checks that no bench goes to two students.
> 
> **Roll number and the room with bench pair are candidate keys. Roll number with name is a super key with a spare column. Filing by roll number is choosing the primary key. Checking that no bench is given twice is the UNIQUE constraint on the alternate key.**

---

## 2. Super Keys and the Minimality Rule

Take the lots table of a tea broker. Each row is one lot of tea in one weekly auction.

```plaintext
sale_no  lot_no  factory  invoice_no  grade  bags
44       101     F07      311         BOP    20
45       101     F07      315         BP     20
45       102     F07      316         BOP    24
45       108     F12      316         BOP    24
```

A super key is any column group that is unique in every row. The sale number with the lot number is one. Add grade and the bigger group is still unique. Any superset of a super key is also one so a six column table can have dozens.

Only the smallest ones matter. A super key is a candidate key when removing any one column makes it stop being unique.

![A three column super key loses grade and stays unique. Dropping either column of the remaining pair makes values repeat so the pair is a candidate key](../images/candidate-keys/minimal.png)

*Drop one column at a time until nothing more can go.*

- **Minimal is not minimum.** A one column key and a two column key can both be candidate keys of one table.
- **The full row may not be a key.** A SQL table with no constraint can hold two identical rows.

---

## 3. Finding Candidate Keys From Business Rules

Keys come from how the business works and not from the table. Ask the people who run it about each column.

- Can two rows ever share this value?
- Does the number restart every year or branch or sale?
- Can it be missing at first or corrected later?

The auction desk gave these answers.

| Rule From the Business | What It Means for Keys |
|---|---|
| Lot numbers start from 101 again in every sale | lot_no alone repeats but paired with sale_no it may be a key |
| Each factory numbers its own invoices | invoice_no alone repeats but paired with factory it may be a key |
| An invoice goes into exactly one lot | The invoice pair points to a single row |
| A factory may send two BOP lots to one sale | Sale and factory and grade together can repeat |

Two candidates survive. Call them the catalogue pair `(sale_no, lot_no)` and the invoice pair `(factory, invoice_no)`. Neither pair has a column that is unique on its own.

---

## 4. Why Sample Data Lies

It is tempting to count rows in an existing table and call every unique group a key.

```sql
SELECT COUNT(*)                   AS total_rows,
       COUNT(DISTINCT invoice_no) AS distinct_invoices
FROM lots;
```

When both numbers match invoice_no is unique in this data. That says nothing about tomorrow.

![Pilot rows from factory F07 hold invoices 315 and 316 once each so invoice_no looks unique. Rows from F12 and F23 bring invoice 316 two more times](../images/candidate-keys/sample.png)

*Three factories later the pilot key falls apart.*

- **Narrow data.** One factory or one season hides repeats from the others.
- **Small data.** Few rows make many groups unique by luck. The 12 pilot lots in the demo offer four keys and three are fake.
- **Young data.** Numbers that restart every April have not restarted yet.

Data still has one honest use. A single repeat proves that a group is not a key. Run this before adding a constraint because old duplicates will make it fail.

```sql
SELECT factory, invoice_no, COUNT(*) AS copies
FROM lots
GROUP BY factory, invoice_no
HAVING COUNT(*) > 1;
```

> **Golden Rule**
> 
> Data can prove that a group of columns is not a key. Only a business rule can prove that it is one.

---

## 5. The Closure Method

Seven columns give 127 possible groups. Closure tests any of them without guessing.

Write each business rule as a functional dependency. X → Y means two rows that agree on X always agree on Y. Module 4 covers dependencies properly. Here the lots relation also carries factory_name.

```plaintext
rule 1   sale_no, lot_no       →  factory, invoice_no, grade, bags
rule 2   factory, invoice_no   →  sale_no, lot_no
rule 3   factory               →  factory_name
```

1. Begin with the columns being tested.
2. Find a rule whose whole left side is known and add its right side.
3. Repeat until nothing new appears. That result is the closure.
4. If the closure holds every column the group is a super key.
5. Drop each column in turn and work it out again. If every drop loses a column the group is a candidate key.

![From the invoice pair rule 2 adds the sale and lot numbers and rules 3 and 1 add the rest until all 7 columns are known. From factory with lot_no only rule 3 fires and it stops at 3 columns](../images/candidate-keys/closure.png)

*One group reaches every column and the other gets stuck.*

Two shortcuts cut the work. A column never on the right of any rule must be in every key because nothing can produce it. A column only on the right such as grade or factory_name is in no candidate key.

---

## 6. Prime and Non Prime Attributes

With every candidate key in hand you can split the columns in two.

- **Prime Attributes**: The four columns of the two pairs. Each sits inside a candidate key.
- **Non Prime Attributes**: grade and bags and factory_name. None of them sits inside any candidate key.

Normal forms in Module 4 are written in terms of these groups. factory_name depends on factory alone which is half of the invoice pair. Module 4 calls that a partial dependency and 2NF removes it.

Prime means part of any candidate key and not only the primary key. Adding lot_id creates a third candidate key and the four columns stay prime.

---

## 7. Choosing the Primary Key and the Alternate Keys

Every candidate can find a row. The primary key is the one other tables will store so it must pass four tests.

| Candidate | Stable | Short | Never NULL | Meaning Cannot Change |
|---|---|---|---|---|
| The catalogue pair | No. Lots get renumbered before a sale | Two integers | No. Empty until catalogued | No. It follows the auction plan |
| The invoice pair | Mostly. Typos need fixing | A code and an integer | Yes | Mostly |
| lot_id | Yes | One BIGINT | Yes | Yes. It means nothing |

Neither natural pair passes every test so the broker adds lot_id. A surrogate is one more candidate key built to pass them all. When a natural candidate passes them such as a fixed state code it can be the primary key itself.

```sql
CREATE TABLE lots (
  lot_id     BIGINT  GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  factory    TEXT    NOT NULL,
  invoice_no INTEGER NOT NULL,
  sale_no    INTEGER,
  lot_no     INTEGER,
  grade      TEXT    NOT NULL,
  bags       INTEGER NOT NULL,
  CONSTRAINT lots_invoice_key   UNIQUE (factory, invoice_no),
  CONSTRAINT lots_catalogue_key UNIQUE (sale_no, lot_no)
);
```

The other candidates become alternate keys. Each needs its own UNIQUE constraint because a primary key only guards itself. A fresh lot_id is unique on every insert so it never notices the same invoice arriving twice.

The catalogue pair stays NULL until a lot is catalogued. UNIQUE allows many such rows because NULL never equals NULL. The Unique Constraints lesson goes deeper.

> **Golden Rule**
> 
> Every candidate key gets a constraint. One becomes the PRIMARY KEY and each of the others becomes UNIQUE.

---

## 8. The Interview Exercise

A favourite DBMS question gives a relation with its dependencies and asks for every candidate key.

```plaintext
R(ABCDE)
A  → B
BC → E
ED → A
```

1. C and D never appear on the right so they sit in every key.
2. CD alone fires no rule so it is not a key.
3. ACD gets B from A → B and then E from BC → E. Key found.
4. BCD gets E first and then A from ED → A. Second key.
5. CDE gets A first and then B. Third key.
6. Any bigger group with C and D contains one of these three so it is not minimal.

So the keys are ACD and BCD and CDE. All five columns are prime. Say each step aloud because interviewers grade the method more than the answer.

---

## 9. A Real Story: One Lot and Two Buyers

Coonoor in the Nilgiris is a tea town. Small factories in the hills sell their tea through a weekly auction.

A tea broking firm there catalogues about 600 lots a week from 38 factories. Owner Thangaraj Periasamy runs it and developer Jeevitha Rangan built its catalogue app on PostgreSQL. In a two month pilot with one factory invoice_no never repeated across 214 lots. So it became the primary key.

Launch week brought all 38 factories and the first import stopped on row 61. Another factory also had an invoice 316. With the catalogue due on Friday Jeevitha made a new lot_id the primary key and added no other rule.

Five weeks later factory F07 sent invoice 322 in its CSV while a clerk typed it from the paper advice. It landed in sale 46 as lots 104 and 131. Two buyers each won the same 24 bags of 30 kg for about ₹94,000.

![A one factory pilot made invoice_no look unique. After 38 factories joined lot_id became the key with no UNIQUE rule on the invoice. Invoice 322 came in twice and two buyers won the same 720 kg](../images/candidate-keys/story.png)

*A key dropped in a hurry let one invoice into two lots.*

Thangaraj had to tell one buyer that his tea did not exist. The duplicate query found 17 more invoices in two lots each that nobody had noticed.

> 💡 **Step by Step**
> 
> - Jeevitha sat with the auction desk and wrote down three rules. Lot numbers restart every sale. Each factory numbers its own invoices. An invoice goes into one lot.
> - Closures worked out on paper gave exactly two candidate keys.
> - lot_id stayed the primary key because a lot has no sale number until it is catalogued.
> - She merged the 18 duplicate pairs into the older lot after checking each with its factory.
> - Each natural pair got its own UNIQUE constraint.
> - The import now sends each refused row back to the factory with the lot that already holds it.

Over the next ten sales the import refused 29 rows and every one was a repeat. No lot has gone to two buyers since.

---

## 10. Find Candidate Keys in SQLite

This demo reads keys from a pilot sample and a bigger catalogue. It runs closure on the three rules and on the interview relation. Then it tests the lots table with and without UNIQUE on the alternates.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
const run = (sql, ...params) => {
  try {
    db.prepare(sql).run(...params);
    return "saved";
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const show = (keys) => keys.map((k) => k.join(" + ")).join("  |  ");

const COLS = ["sale_no", "lot_no", "factory", "invoice_no", "grade", "bags"];
const GRADES = ["BOP", "BP", "PD", "DUST"];
const BAGS = [18, 20, 24, 30];

const pilot = [
  [44, 101, "F07", 311, "BOP", 20],
  [44, 102, "F07", 312, "BP", 24],
  [44, 103, "F07", 313, "PD", 18],
  [44, 104, "F07", 314, "DUST", 30],
  [45, 101, "F07", 315, "BP", 20],
  [45, 102, "F07", 316, "BOP", 24],
  [45, 103, "F07", 317, "DUST", 20],
  [45, 104, "F07", 318, "PD", 18],
  [46, 101, "F07", 319, "PD", 24],
  [46, 102, "F07", 320, "BOP", 30],
  [46, 103, "F07", 321, "BP", 18],
  [46, 104, "F07", 322, "DUST", 24],
];
const others = [];
const firstInvoice = { F12: 309, F19: 298, F23: 316 };
Object.entries(firstInvoice).forEach(([factory, start], f) => {
  let invoice = start;
  [44, 45, 46].forEach((sale, s) => {
    for (let i = 0; i < 4; i++) {
      others.push([sale, 105 + f * 4 + i, factory, invoice++, GRADES[(i + s + f) % 4], BAGS[(i * 3 + s + f * 2) % 4]]);
    }
  });
});

const columns = `sale_no INTEGER, lot_no INTEGER, factory TEXT NOT NULL, invoice_no INTEGER NOT NULL, grade TEXT NOT NULL, bags INTEGER NOT NULL`;
db.exec(`CREATE TABLE pilot (${columns}) STRICT; CREATE TABLE catalogue (${columns}) STRICT;`);
const load = (table, rows) => {
  const add = db.prepare(`INSERT INTO ${table} VALUES (?, ?, ?, ?, ?, ?)`);
  for (const r of rows) add.run(...r);
};
load("pilot", pilot);
load("catalogue", [...pilot, ...others]);

const keysInData = (table) => {
  const total = db.prepare(`SELECT COUNT(*) AS n FROM ${table}`).get().n;
  const unique = [];
  for (let mask = 1; mask < 1 << COLS.length; mask++) {
    const cols = COLS.filter((_, i) => mask & (1 << i));
    const n = db.prepare(`SELECT COUNT(*) AS n FROM (SELECT DISTINCT ${cols.join(", ")} FROM ${table})`).get().n;
    if (n === total) unique.push(cols);
  }
  const minimal = unique.filter((k) => !unique.some((u) => u.length < k.length && u.every((c) => k.includes(c))));
  return { total, supers: unique.length, minimal };
};

const p = keysInData("pilot");
console.log(`Keys read from the pilot sample (${p.total} lots from one factory)`);
console.log(`  unique column sets: ${p.supers} of 63`);
console.log(`  minimal ones: ${show(p.minimal)}`);
const c = keysInData("catalogue");
console.log(`Keys read after three more factories joined (${c.total} lots)`);
console.log(`  unique column sets: ${c.supers} of 63`);
console.log(`  minimal ones: ${show(c.minimal)}`);
for (const k of p.minimal.filter((k) => !c.minimal.some((m) => m.join() === k.join()))) {
  const cols = k.join(", ");
  const dup = db.prepare(`SELECT ${cols}, COUNT(*) AS n FROM catalogue GROUP BY ${cols} HAVING COUNT(*) > 1 ORDER BY n DESC, ${cols} LIMIT 1`).get();
  console.log(`  ${k.join(" + ")} broke: ${k.map((x) => dup[x]).join(" and ")} appears ${dup.n} times`);
}
console.log("");

const closure = (start, rules, log) => {
  const have = new Set(start);
  let grew = true;
  while (grew) {
    grew = false;
    for (const [left, right] of rules) {
      const added = right.filter((a) => !have.has(a));
      if (left.every((a) => have.has(a)) && added.length) {
        added.forEach((a) => have.add(a));
        if (log) console.log(`  know ${left.join(" + ")} so add ${added.join(" and ")}`);
        grew = true;
      }
    }
  }
  return have;
};
const keysByRules = (attrs, rules) => {
  const supers = [];
  for (let mask = 1; mask < 1 << attrs.length; mask++) {
    const set = attrs.filter((_, i) => mask & (1 << i));
    if (closure(set, rules).size === attrs.length) supers.push(set);
  }
  const candidates = supers.filter((k) => k.every((col) => closure(k.filter((x) => x !== col), rules).size < attrs.length));
  const prime = attrs.filter((a) => candidates.some((k) => k.includes(a)));
  return { supers, candidates, prime, nonPrime: attrs.filter((a) => !prime.includes(a)) };
};

const ATTRS = ["sale_no", "lot_no", "factory", "factory_name", "invoice_no", "grade", "bags"];
const RULES = [
  [["sale_no", "lot_no"], ["factory", "invoice_no", "grade", "bags"]],
  [["factory", "invoice_no"], ["sale_no", "lot_no"]],
  [["factory"], ["factory_name"]],
];
for (const start of [["factory", "invoice_no"], ["factory", "lot_no"]]) {
  console.log(`Closure of ${start.join(" + ")}`);
  const got = closure(start, RULES, true);
  console.log(`  result: ${got.size} of ${ATTRS.length} columns so ${got.size === ATTRS.length ? "it is a super key" : "it is not a key"}`);
}
const lots = keysByRules(ATTRS, RULES);
console.log(`Keys from the business rules`);
console.log(`  super keys: ${lots.supers.length} of 127 column sets`);
console.log(`  candidate keys: ${show(lots.candidates)}`);
console.log(`  prime: ${lots.prime.join(", ")}`);
console.log(`  non prime: ${lots.nonPrime.join(", ")}`);
const r = keysByRules(["A", "B", "C", "D", "E"], [[["A"], ["B"]], [["B", "C"], ["E"]], [["E", "D"], ["A"]]]);
console.log(`Interview relation R(A, B, C, D, E) with A to B and BC to E and ED to A`);
console.log(`  candidate keys: ${show(r.candidates)}`);
console.log(`  non prime: ${r.nonPrime.length ? r.nonPrime.join(", ") : "none"}`);
console.log("");

db.exec(`
  CREATE TABLE lots_before (
    lot_id     INTEGER PRIMARY KEY,
    sale_no    INTEGER,
    lot_no     INTEGER,
    factory    TEXT    NOT NULL,
    invoice_no INTEGER NOT NULL,
    grade      TEXT    NOT NULL,
    bags       INTEGER NOT NULL
  ) STRICT;
  CREATE TABLE lots (
    lot_id     INTEGER PRIMARY KEY,
    sale_no    INTEGER,
    lot_no     INTEGER,
    factory    TEXT    NOT NULL,
    invoice_no INTEGER NOT NULL,
    grade      TEXT    NOT NULL,
    bags       INTEGER NOT NULL,
    UNIQUE (sale_no, lot_no),
    UNIQUE (factory, invoice_no)
  ) STRICT;
  INSERT INTO lots_before (sale_no, lot_no, factory, invoice_no, grade, bags) SELECT * FROM catalogue;
  INSERT INTO lots (sale_no, lot_no, factory, invoice_no, grade, bags) SELECT * FROM catalogue;
`);
const again = "(sale_no, lot_no, factory, invoice_no, grade, bags) VALUES (46, 131, 'F07', 322, 'DUST', 24)";
console.log("Only lot_id is a key");
console.log(`  F07 invoice 322 entered again as lot 131: ${run(`INSERT INTO lots_before ${again}`)}`);
for (const d of db.prepare("SELECT factory, invoice_no, group_concat(lot_no, ' and ') AS lots FROM lots_before GROUP BY factory, invoice_no HAVING COUNT(*) > 1").all()) {
  console.log(`  duplicate check finds ${d.factory} invoice ${d.invoice_no} in lots ${d.lots}`);
}
console.log("Both candidate keys are UNIQUE");
console.log(`  F07 invoice 322 entered again as lot 131: ${run(`INSERT INTO lots ${again}`)}`);
console.log(`  a new invoice given lot 103 of sale 46: ${run("INSERT INTO lots (sale_no, lot_no, factory, invoice_no, grade, bags) VALUES (46, 103, 'F19', 330, 'BP', 20)")}`);
console.log(`  F12 invoice 322 from another factory: ${run("INSERT INTO lots (sale_no, lot_no, factory, invoice_no, grade, bags) VALUES (47, 101, 'F12', 322, 'PD', 18)")}`);
console.log(`  F23 invoice 341 arrives with no sale yet: ${run("INSERT INTO lots (factory, invoice_no, grade, bags) VALUES ('F23', 341, 'BOP', 20)")}`);
console.log(`  F23 invoice 342 arrives with no sale yet: ${run("INSERT INTO lots (factory, invoice_no, grade, bags) VALUES ('F23', 342, 'BP', 24)")}`);
for (const ix of db.prepare("PRAGMA index_list(lots)").all().reverse()) {
  const cols = db.prepare(`PRAGMA index_info(${ix.name})`).all().map((x) => x.name).join(" + ");
  console.log(`  index ${ix.name} on ${cols}`);
}
```

Save the file as candidate_keys.mjs and run `node candidate_keys.mjs` in a terminal.

```plaintext
Keys read from the pilot sample (12 lots from one factory)
  unique column sets: 46 of 63
  minimal ones: sale_no + lot_no  |  invoice_no  |  sale_no + grade  |  lot_no + grade + bags
Keys read after three more factories joined (48 lots)
  unique column sets: 36 of 63
  minimal ones: sale_no + lot_no  |  lot_no + invoice_no  |  factory + invoice_no  |  sale_no + factory + grade  |  lot_no + grade + bags
  invoice_no broke: 316 appears 3 times
  sale_no + grade broke: 44 and BOP appears 4 times

Closure of factory + invoice_no
  know factory + invoice_no so add sale_no and lot_no
  know factory so add factory_name
  know sale_no + lot_no so add grade and bags
  result: 7 of 7 columns so it is a super key
Closure of factory + lot_no
  know factory so add factory_name
  result: 3 of 7 columns so it is not a key
Keys from the business rules
  super keys: 56 of 127 column sets
  candidate keys: sale_no + lot_no  |  factory + invoice_no
  prime: sale_no, lot_no, factory, invoice_no
  non prime: factory_name, grade, bags
Interview relation R(A, B, C, D, E) with A to B and BC to E and ED to A
  candidate keys: A + C + D  |  B + C + D  |  C + D + E
  non prime: none

Only lot_id is a key
  F07 invoice 322 entered again as lot 131: saved
  duplicate check finds F07 invoice 322 in lots 104 and 131
Both candidate keys are UNIQUE
  F07 invoice 322 entered again as lot 131: refused (UNIQUE constraint failed: lots.factory, lots.invoice_no)
  a new invoice given lot 103 of sale 46: refused (UNIQUE constraint failed: lots.sale_no, lots.lot_no)
  F12 invoice 322 from another factory: saved
  F23 invoice 341 arrives with no sale yet: saved
  F23 invoice 342 arrives with no sale yet: saved
  index sqlite_autoindex_lots_1 on sale_no + lot_no
  index sqlite_autoindex_lots_2 on factory + invoice_no
```

Here is what each part of the code does.

1. **pilot and catalogue.** 12 lots from one factory and 48 from four.
2. **keysInData.** Tries all 63 column groups with SELECT DISTINCT and keeps the minimal unique ones.
3. **closure.** Applies each rule whose left side is known until nothing new appears.
4. **keysByRules.** Keeps each super key that breaks when any column is dropped.
5. **lots_before and lots.** Only a surrogate key and then both pairs UNIQUE.

The pilot offered four keys and only one is real. Even 48 lots suggest three that no rule supports. The rules give exactly two. The UNIQUE table refused the repeat invoice and the reused lot number but took two arrivals with no sale yet.

Try these changes yourself.

1. Add a rule that a factory sends one lot per grade to a sale and find the new key.
2. Generate 200 more lots and watch the fake keys disappear.
3. Remove the rule ED → A from the interview relation and list its keys again.

---

## 11. Common Mistakes

These turn up in schema reviews and in DBMS rounds.

- Reading keys off a sample of rows and trusting them.
- Calling a super key with a spare column a candidate key.
- Assuming a table has only one candidate key.
- Adding a surrogate primary key and no UNIQUE on the natural keys.
- Choosing a primary key that stays empty for part of its row's life.
- Dropping a UNIQUE rule to push an import through.

---

## 12. Interview Questions

These come up in DBMS theory rounds and in schema design rounds.

| Question | Short Answer |
|---|---|
| How is a candidate key different from a super key? | It is minimal. Remove any column and it stops being unique. |
| Can a table have several candidate keys? | Yes. Each is a separate way to identify a row. |
| How do you find them all? | Start from business rules. Test groups by closure and then check minimality. |
| Can sample data prove a key? | No. It can only rule a group out. |
| What is a prime attribute? | One that appears in some candidate key. |
| What is an alternate key? | A candidate not picked as primary. It still needs UNIQUE. |
| R(ABCD) has only A as a candidate key. How many super keys? | 8 because every group containing A is one. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- A candidate key is a super key with no spare column.
- Take keys from business rules and use data only to rule groups out.
- A group whose closure reaches every column is a super key.
- Columns never on the right sit in every key and columns only on the right sit in none.
- Prime columns belong to some candidate key and normal forms talk about the rest.
- Pick a stable short primary key that is never NULL and make every other candidate UNIQUE.

The next lesson **Composite Keys** looks closely at keys made of two or more columns such as the catalogue pair.
