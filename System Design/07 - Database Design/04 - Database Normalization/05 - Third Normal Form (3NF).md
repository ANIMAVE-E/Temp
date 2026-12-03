# Third Normal Form (3NF)

*Database Design › Database Normalization*

Source: https://algorithmxlr8.io/database-design/third-normal-form-3nf

Second normal form made every non prime column need the whole key. A column can still depend on something other than the key. An employees table that stores each worker's department often stores the department head too. The head depends on the department and reaches the worker only through it. Change the head and every row of that department must change together.

![emp_name stays with emp_id while the department and district facts move to their own tables](../images/third-normal-form-3nf/overview.png)

*Each column goes to the table whose key it describes.*

This lesson covers the plain and formal 3NF rules. You will spot transitive chains and their anomalies and decompose a table step by step. Then you will build 3NF tables from a minimal cover and see why most schemas stop at 3NF. A tablet plant in Baddi shows what one copied column cost.

---

## 1. Understanding the Words

These words build on the functional dependencies and 2NF lessons.

| Term | Meaning |
|---|---|
| Third normal form | 2NF and no non prime attribute depends transitively on a candidate key |
| Transitive dependency | `key → X → A` where X is not a key and A is not inside X |
| Prime attribute | A column inside some candidate key |
| 3NF synthesis | Building 3NF tables straight from a minimal cover |

> 💡 **Think of It Like This**
> 
> Think about a home tiffin service that feeds about 80 office workers in your colony. The owner's notebook has one line per customer with the name and flat and meal plan and route.
> 
> She also writes the route's delivery boy and his phone on every line. When the boy on route 3 quits she must fix twenty lines and misses a few. A new route has nowhere to note its boy until someone signs up. When the last customer on route 5 stops the notebook forgets who rides it.
> 
> A tidy notebook has customer pages that name only the route and one page per route that names the boy.
> 
> **The customer is the key and the meal plan depends on it directly. The delivery boy hangs off the route which is not a key. That is a transitive dependency and the route page is the 3NF split.**

---

## 2. The 3NF Rule in Two Forms

Textbooks state the rule in two ways. Both give the same answer.

**The plain form.** A table is in 3NF when it is in 2NF and no non prime column depends on a candidate key through another column. The chain `emp_id → dept_id → dept_head` breaks it because dept_id is not a key.

**The formal form.** For every non trivial dependency `X → A` on the table at least one of these holds.

1. X is a super key of the table.
2. A is a prime attribute.

Suppose X is not a super key and A is non prime. If X is part of a key the dependency is partial and 2NF forbids it. Otherwise the key decides X and X decides A but not the reverse. That is the transitive chain.

The formal form is quicker in an exam because you list the keys once and test each rule. Two details catch people out.

- **The middle must not be a key.** In `emp_id → aadhaar_no → emp_name` the Aadhaar number is a candidate key so nothing is wrong.
- **The prime clause.** In `tutoring(student, subject, tutor)` each tutor teaches one subject. So `tutor → subject` holds and the keys are student with subject and student with tutor. The tutor is no super key but subject is prime so the table passes 3NF.

That tutoring table still repeats each tutor's subject on many rows. BCNF closes this gap by dropping the prime clause.

---

## 3. Spotting Transitive Chains

Take the staff table of a tablet plant. One row is one worker.

```plaintext
employees_wide  (key: emp_id)
emp_id  emp_name       dept_id  dept_name    dept_head         pincode  district
E101    Ajay Paswan    D1       Compression  Ravinder Kanwar   173205   Solan
E102    Poonam Dogra   D3       Packing      Bhupinder Jaswal  177001   Hamirpur
E103    Tarsem Lal     D1       Compression  Ravinder Kanwar   174303   Una
E104    Rajni Verma    D3       Packing      Bhupinder Jaswal  173205   Solan
E105    Pinky Devi     D2       Coating      Lalit Sankhyan    174101   Solan
E106    Manoj Chandel  D3       Packing      Bhupinder Jaswal  175001   Mandi
```

The business rules are short. Each worker has one department and one home pincode. A department has one name and one head and a pincode lies in one district. So `emp_id` is the only candidate key and the table is in 2NF because that key is one column.

Follow every arrow out of the key. An arrow that lands on a column that is not a key and carries on is a chain.

![emp_id decides dept_id and pincode directly and each of them goes on to decide more columns](../images/third-normal-form-3nf/chain.png)

*Two chains leave the key through columns that are not keys.*

| Column | Decided By | Kind |
|---|---|---|
| `emp_name` | `emp_id` | Direct |
| `dept_id` and `pincode` | `emp_id` | Direct |
| `dept_name` and `dept_head` | `dept_id` | Transitive |
| `district` | `pincode` | Transitive |

The same shape is everywhere. `order_id → customer_id → customer_city` copies a city onto every order and `pincode → city → state` repeats a state on every address.

Check each middle link against real facts. Hamirpur is a district in both Himachal Pradesh and Uttar Pradesh so a district name alone does not decide the state.

---

## 4. The Anomalies Transitive Chains Cause

The data redundancy lesson named three anomalies. Here each one comes from the head hanging off dept_id.

**Update anomaly.** Packing gets a new head and the HR screen edits one row.

```sql
UPDATE employees_wide
SET dept_head = 'Geeta Guleria'
WHERE emp_id = 'E102';
```

Packing now has two heads. A leave request from E104 still goes to Bhupinder Jaswal.

![Packing rows disagree on the head while Coating lives on one row and Softgel has none](../images/third-normal-form-3nf/anomalies.png)

*One chain sits behind all three anomalies.*

**Insert anomaly.** A new Softgel department has a head but no worker yet. It cannot be saved because `emp_id` is the primary key and may not be NULL.

**Delete anomaly.** Pinky Devi is the only Coating worker. When she leaves the company the database forgets that Coating exists and that Lalit Sankhyan heads it.

---

## 5. Decomposing Into 3NF Step by Step

Move the tail of each chain into a table keyed by the column in the middle.

1. **List the candidate keys.** Here it is only `emp_id`.
2. **Name the transitive dependencies.** `dept_id → dept_name, dept_head` and `pincode → district`.
3. **Create one table per middle column.** That column is its primary key and the tail columns go with it.
4. **Keep the middle column behind.** It becomes a foreign key in the original table.
5. **Copy with SELECT DISTINCT.** A key error means old rows disagree and must be fixed first.

Here is the same data after the split.

```plaintext
employees
emp_id  emp_name       dept_id  pincode
E101    Ajay Paswan    D1       173205
E102    Poonam Dogra   D3       177001
E103    Tarsem Lal     D1       174303
E104    Rajni Verma    D3       173205
E105    Pinky Devi     D2       174101
E106    Manoj Chandel  D3       175001

departments                              pincodes
dept_id  dept_name    dept_head          pincode  district
D1       Compression  Ravinder Kanwar    173205   Solan
D2       Coating      Lalit Sankhyan     174101   Solan
D3       Packing      Bhupinder Jaswal   174303   Una
                                         175001   Mandi
                                         177001   Hamirpur
```

![Three Packing rows repeat one head before the split and departments holds it once after](../images/third-normal-form-3nf/before-after.png)

*The Packing rows before and after the split.*

```sql
CREATE TABLE departments (
  dept_id   TEXT PRIMARY KEY,
  dept_name TEXT NOT NULL,
  dept_head TEXT NOT NULL
);

CREATE TABLE pincodes (
  pincode  CHAR(6) PRIMARY KEY,
  district TEXT    NOT NULL
);

CREATE TABLE employees (
  emp_id   TEXT    PRIMARY KEY,
  emp_name TEXT    NOT NULL,
  dept_id  TEXT    NOT NULL REFERENCES departments (dept_id),
  pincode  CHAR(6) NOT NULL REFERENCES pincodes (pincode)
);
```

A head change is now one UPDATE on departments. Softgel is one INSERT. Pinky Devi can leave and Coating stays.

Each join uses the key of departments or pincodes so the split is lossless. Every rule sits whole in one table so dependencies are preserved.

---

## 6. Building 3NF From a Minimal Cover

For a long rule list use the synthesis algorithm instead of splitting by hand. It always gives 3NF tables that join back without loss and keep every rule.

1. **Find a minimal cover.** The functional dependencies lesson showed the three passes.
2. **Make one table per left side.** It holds the left side and every column that left side decides.
3. **Add a key table if needed.** When no table contains a candidate key of the original add one that does.
4. **Drop subset tables.** Remove any table whose columns all sit inside another table.

![Rules become a minimal cover and grouping by left side gives employees and departments and pincodes](../images/third-normal-form-3nf/synthesis.png)

*Synthesis reaches the same three tables without guessing.*

Each rule lands whole in one table so dependencies are kept. Closure from the key table reaches every column through the other tables so the join is lossless. The minimal cover has no spare left columns and no redundant rules and that stops any rule inside a table from breaking 3NF.

Step 3 matters for junction data. `enrolments_wide(student_id, course_id, student_name, course_title)` gives a students table and a courses table from its two rules. Neither holds the key so synthesis adds `(student_id, course_id)` to record who took which course.

---

## 7. Why 3NF Is the Usual Target

Most production schemas aim for 3NF and stop there. A classic line sums it up.

**Every non key column depends on the key, the whole key and nothing but the key.** 1NF gives you a key and 2NF asks for the whole key. 3NF adds nothing but the key.

- **It removes the common anomalies.** Partial and transitive chains cause most of the duplicate facts teams meet.
- **It never gives up a rule.** Synthesis always reaches 3NF with every dependency checkable inside one table. BCNF cannot promise that.

> **Golden Rule**
> 
> Ask what each column describes. If the answer is anything other than the key of its row then the column belongs in another table.

---

## 8. When Teams Stop Below 3NF

Normal forms are a default and not a law. Teams break them on purpose for a few reasons.

- **Read Heavy Screens**: A report table may copy dept_name onto each row to skip a join. A job or trigger keeps the copy in step.
- **Analytics Tables**: Warehouse dimension tables stay wide because they are loaded in batches and then only read.

Snapshots are different. An invoice keeps the customer address as it was on the invoice date. That is a fact about the invoice and not a transitive copy.

Record each break with the job that keeps the copy correct. The Denormalization lesson weighs these trade offs later in this module.

---

## 9. An Interview Exercise

Try it before reading the answer.

**Question.** `students_wide(roll_no, student_name, course_code, course_fee, hostel_id, warden_id, warden_phone)` has the rules `roll_no → student_name, course_code, hostel_id` and `course_code → course_fee` and `hostel_id → warden_id` and `warden_id → warden_phone`. Is it in 3NF? If not then decompose it.

**Answer.**

1. No rule produces `roll_no` and its closure reaches all seven columns. So it is the only key and the table is in 2NF.
2. `course_code → course_fee` breaks 3NF because course_code is no super key and the fee is not prime.
3. `hostel_id → warden_id` breaks it too and `warden_id → warden_phone` stretches that chain to three links.
4. Group by left side to get `students(roll_no, student_name, course_code, hostel_id)` and `courses(course_code, course_fee)` and `hostels(hostel_id, warden_id)` and `wardens(warden_id, warden_phone)`.
5. The students table holds the key so no extra table is needed.

A common wrong answer keeps `hostels(hostel_id, warden_id, warden_phone)`. The warden chain is still inside it.

**Follow up.** What if each warden runs exactly one hostel? Then `warden_id → hostel_id` holds as well and warden_id becomes a key of hostels. The phone may stay there and the three column table passes 3NF.

---

## 10. A Real Story: The Approvals That Went to Another Plant

Baddi in Solan district of Himachal Pradesh is a pharma town where hundreds of plants make tablets and syrups.

A tablet plant there has about 640 workers in 9 departments. Owner Sudesh Pathania's HR app kept one employees table and every row carried the department head. Leave and overtime requests went to the head on the worker's row.

In August Packing head Bhupinder Jaswal moved to the company's plant in Kala Amb and Geeta Guleria took over. A clerk changed the head on the rows shown first and 47 of 162 Packing rows kept the old name.

For three weeks their requests went to a man at another plant. Their 1,410 overtime hours missed the payroll cutoff and ₹1.55 lakh was paid a month late. A dummy worker named Vacant held the head of a new Softgel line and showed up as absent in every attendance report.

![A partial edit of the head left 47 Packing rows pointing at the old head](../images/third-normal-form-3nf/story.png)

*One copied column sent approvals to the wrong plant.*

Sudesh asked developer Sapna Katoch to find the cause.

> 💡 **Step by Step**
> 
> - She wrote the rules down with Sudesh such as one head per department.
> - Those rules left `emp_id` as the only key with the head and district hanging off other columns.
> - A GROUP BY on dept_id counting distinct heads flagged Packing at once.
> - She fixed the 47 rows and copied departments and pincodes out with SELECT DISTINCT and no key errors.
> - EXCEPT both ways against the joined tables returned 0 rows.
> - Approvals now read the head from departments and the dummy worker was deleted.

When the Coating head retired in October one UPDATE moved every request to the new head.

---

## 11. Split a Table Into 3NF in SQLite

This demo finds the chains and runs each anomaly before and after the split. It also tests the formal rule and runs synthesis on three rule sets.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");

const run = (sql, ...params) => {
  try {
    const r = db.prepare(sql).run(...params);
    return `saved (${r.changes} row${r.changes === 1 ? "" : "s"})`;
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const value = (sql, ...params) => {
  const row = db.prepare(sql).get(...params);
  return row ? Object.values(row)[0] : "nothing";
};
const list = (sql, ...params) => db.prepare(sql).all(...params).map((r) => Object.values(r).join(" ")).join(" and ") || "none";

const DEPTS = { D1: ["Compression", "Ravinder Kanwar"], D2: ["Coating", "Lalit Sankhyan"], D3: ["Packing", "Bhupinder Jaswal"] };
const PINCODES = { 173205: "Solan", 174101: "Solan", 174303: "Una", 175001: "Mandi", 177001: "Hamirpur" };
const STAFF = [
  ["E101", "Ajay Paswan", "D1", "173205"],
  ["E102", "Poonam Dogra", "D3", "177001"],
  ["E103", "Tarsem Lal", "D1", "174303"],
  ["E104", "Rajni Verma", "D3", "173205"],
  ["E105", "Pinky Devi", "D2", "174101"],
  ["E106", "Manoj Chandel", "D3", "175001"],
];

db.exec(`
  CREATE TABLE employees_wide (
    emp_id    TEXT PRIMARY KEY,
    emp_name  TEXT NOT NULL,
    dept_id   TEXT NOT NULL,
    dept_name TEXT NOT NULL,
    dept_head TEXT NOT NULL,
    pincode   TEXT NOT NULL,
    district  TEXT NOT NULL
  ) STRICT;

  CREATE TABLE departments (
    dept_id   TEXT PRIMARY KEY,
    dept_name TEXT NOT NULL,
    dept_head TEXT NOT NULL
  ) STRICT;

  CREATE TABLE pincodes (
    pincode  TEXT PRIMARY KEY CHECK (length(pincode) = 6),
    district TEXT NOT NULL
  ) STRICT;

  CREATE TABLE employees (
    emp_id   TEXT PRIMARY KEY,
    emp_name TEXT NOT NULL,
    dept_id  TEXT NOT NULL REFERENCES departments (dept_id),
    pincode  TEXT NOT NULL REFERENCES pincodes (pincode)
  ) STRICT;
`);

const addWide = db.prepare("INSERT INTO employees_wide VALUES (?, ?, ?, ?, ?, ?, ?)");
for (const [id, name, dept, pin] of STAFF) addWide.run(id, name, dept, ...DEPTS[dept], pin, PINCODES[pin]);

const isKey = (col) => value(`SELECT count(DISTINCT ${col}) = count(*) FROM employees_wide`) === 1;
const decides = (left, right) =>
  value(`SELECT count(*) FROM (SELECT ${left} FROM employees_wide GROUP BY ${left} HAVING count(DISTINCT ${right}) > 1)`) === 0;

console.log("1. Spotting the transitive chains");
console.log(`  employees_wide holds ${value("SELECT count(*) FROM employees_wide")} rows keyed by emp_id`);
for (const [mid, dep] of [["dept_id", "dept_name"], ["dept_id", "dept_head"], ["pincode", "district"]]) {
  console.log(`  emp_id → ${mid} → ${dep}  ${mid} decides it: ${decides(mid, dep) ? "yes" : "no"}  ${mid} is a key: ${isKey(mid) ? "yes" : "no"}  so ${dep} is ${decides(mid, dep) && !isKey(mid) ? "transitive" : "direct"}`);
}
console.log(`  times Bhupinder Jaswal is stored: ${value("SELECT count(*) FROM employees_wide WHERE dept_head = 'Bhupinder Jaswal'")}`);

db.exec("SAVEPOINT anomalies");
console.log("\n2. Anomalies in the wide table");
console.log(`  Packing gets a new head on one row: ${run("UPDATE employees_wide SET dept_head = 'Geeta Guleria' WHERE emp_id = 'E102'")}`);
console.log(`  heads for D3 now: ${list("SELECT DISTINCT dept_head FROM employees_wide WHERE dept_id = 'D3' ORDER BY dept_head")}`);
console.log(`  new department D4 with no worker yet: ${run("INSERT INTO employees_wide VALUES (NULL, '', 'D4', 'Softgel', 'Sushil Rathour', '', '')")}`);
console.log(`  E105 leaves the company: ${run("DELETE FROM employees_wide WHERE emp_id = 'E105'")}`);
console.log(`  head of D2 Coating after that: ${value("SELECT dept_head FROM employees_wide WHERE dept_id = 'D2'")}`);
console.log(`  departments copied out while D3 has two heads: ${run("INSERT INTO departments SELECT DISTINCT dept_id, dept_name, dept_head FROM employees_wide")}`);
db.exec("ROLLBACK TO anomalies; RELEASE anomalies");

console.log("\n3. Splitting into 3NF");
console.log(`  departments: ${run("INSERT INTO departments SELECT DISTINCT dept_id, dept_name, dept_head FROM employees_wide")}`);
console.log(`  pincodes: ${run("INSERT INTO pincodes SELECT DISTINCT pincode, district FROM employees_wide")}`);
console.log(`  employees: ${run("INSERT INTO employees SELECT emp_id, emp_name, dept_id, pincode FROM employees_wide")}`);

db.exec(`
  CREATE VIEW rejoined AS
  SELECT e.emp_id, e.emp_name, e.dept_id, d.dept_name, d.dept_head, e.pincode, p.district
  FROM employees e
  JOIN departments d ON d.dept_id = e.dept_id
  JOIN pincodes p ON p.pincode = e.pincode;
`);
console.log("\n4. Joining the pieces back");
console.log(`  ${value("SELECT count(*) FROM rejoined")} rows with ${value("SELECT count(*) FROM (SELECT * FROM employees_wide EXCEPT SELECT * FROM rejoined)")} missing and ${value("SELECT count(*) FROM (SELECT * FROM rejoined EXCEPT SELECT * FROM employees_wide)")} invented`);

console.log("\n5. Each rule now lives in one table");
console.log(`  departments takes a second head for D3: ${run("INSERT INTO departments VALUES ('D3', 'Packing', 'Geeta Guleria')")}`);
console.log(`  pincodes takes a second district for 173205: ${run("INSERT INTO pincodes VALUES ('173205', 'Una')")}`);
console.log(`  employees takes a department that does not exist: ${run("INSERT INTO employees VALUES ('E107', 'Kusum Lata', 'D9', '173205')")}`);

console.log("\n6. The same jobs after 3NF");
console.log(`  Packing gets a new head: ${run("UPDATE departments SET dept_head = 'Geeta Guleria' WHERE dept_id = 'D3'")}`);
console.log(`  heads seen by Packing workers: ${list("SELECT DISTINCT dept_head FROM rejoined WHERE dept_id = 'D3'")}`);
console.log(`  new department D4 with no worker yet: ${run("INSERT INTO departments VALUES ('D4', 'Softgel', 'Sushil Rathour')")}`);
console.log(`  E105 leaves the company: ${run("DELETE FROM employees WHERE emp_id = 'E105'")}`);
console.log(`  head of D2 Coating after that: ${value("SELECT dept_head FROM departments WHERE dept_id = 'D2'")}`);

const closure = (start, fds) => {
  const out = new Set(start);
  let grew = true;
  while (grew) {
    grew = false;
    for (const [l, r] of fds) {
      if (l.every((a) => out.has(a)) && r.some((a) => !out.has(a))) {
        r.forEach((a) => out.add(a));
        grew = true;
      }
    }
  }
  return out;
};
const combos = (xs, k) => (k === 0 ? [[]] : xs.flatMap((x, i) => combos(xs.slice(i + 1), k - 1).map((c) => [x, ...c])));
const keysOf = (attrs, fds) => {
  const keys = [];
  for (let k = 1; k <= attrs.length; k++) {
    for (const c of combos(attrs, k)) {
      if (keys.some((key) => key.every((a) => c.includes(a)))) continue;
      if (closure(c, fds).size === attrs.length) keys.push(c);
    }
  }
  return keys;
};
const show = (xs) => xs.join(" + ");

const check3nf = (name, attrs, fds) => {
  const keys = keysOf(attrs, fds);
  const prime = new Set(keys.flat());
  const notes = [];
  for (const [l, r] of fds) {
    for (const a of r.filter((x) => !l.includes(x))) {
      if (closure(l, fds).size === attrs.length) continue;
      notes.push(prime.has(a) ? `${show(l)} → ${a} allowed because ${a} is prime` : `${show(l)} → ${a} breaks 3NF`);
    }
  }
  const ok = notes.every((n) => n.includes("allowed"));
  console.log(`  ${name}: keys ${keys.map((k) => `(${show(k)})`).join(" ")}  ${ok ? "in 3NF" : "not in 3NF"}`);
  for (const n of notes) console.log(`    ${n}`);
};

const WIDE = ["emp_id", "emp_name", "dept_id", "dept_name", "dept_head", "pincode", "district"];
const WIDE_FDS = [
  [["emp_id"], ["emp_name", "dept_id", "pincode"]],
  [["dept_id"], ["dept_name", "dept_head"]],
  [["pincode"], ["district"]],
];

console.log("\n7. The formal test: X is a super key or A is prime");
check3nf("employees_wide", WIDE, WIDE_FDS);
check3nf("employees", ["emp_id", "emp_name", "dept_id", "pincode"], [WIDE_FDS[0]]);
check3nf("departments", ["dept_id", "dept_name", "dept_head"], [WIDE_FDS[1]]);
check3nf("pincodes", ["pincode", "district"], [WIDE_FDS[2]]);
check3nf("tutoring", ["student", "subject", "tutor"], [[["student", "subject"], ["tutor"]], [["tutor"], ["subject"]]]);

const synthesize = (name, attrs, cover) => {
  const groups = new Map();
  for (const [l, r] of cover) groups.set(show(l), [...new Set([...(groups.get(show(l)) ?? l), ...r])]);
  let tables = [...groups.values()];
  const keys = keysOf(attrs, cover);
  const hasKey = tables.some((t) => keys.some((k) => k.every((a) => t.includes(a))));
  if (!hasKey) tables.push(keys[0]);
  tables = tables.filter((t, i) => !tables.some((o, j) => j !== i && o.length > t.length && t.every((a) => o.includes(a))));
  console.log(`  ${name}: ${tables.length} tables${hasKey ? "" : " (key table added)"}`);
  for (const t of tables) console.log(`    (${t.join(", ")})`);
};

console.log("\n8. Synthesis from a minimal cover");
synthesize("employees_wide", WIDE, WIDE_FDS);
synthesize("students_wide", ["roll_no", "student_name", "course_code", "course_fee", "hostel_id", "warden_id", "warden_phone"], [
  [["roll_no"], ["student_name", "course_code", "hostel_id"]],
  [["course_code"], ["course_fee"]],
  [["hostel_id"], ["warden_id"]],
  [["warden_id"], ["warden_phone"]],
]);
synthesize("enrolments_wide", ["student_id", "course_id", "student_name", "course_title"], [
  [["student_id"], ["student_name"]],
  [["course_id"], ["course_title"]],
]);
```

Save the file as third_normal_form.mjs and run `node third_normal_form.mjs` in a terminal.

```plaintext
1. Spotting the transitive chains
  employees_wide holds 6 rows keyed by emp_id
  emp_id → dept_id → dept_name  dept_id decides it: yes  dept_id is a key: no  so dept_name is transitive
  emp_id → dept_id → dept_head  dept_id decides it: yes  dept_id is a key: no  so dept_head is transitive
  emp_id → pincode → district  pincode decides it: yes  pincode is a key: no  so district is transitive
  times Bhupinder Jaswal is stored: 3

2. Anomalies in the wide table
  Packing gets a new head on one row: saved (1 row)
  heads for D3 now: Bhupinder Jaswal and Geeta Guleria
  new department D4 with no worker yet: refused (NOT NULL constraint failed: employees_wide.emp_id)
  E105 leaves the company: saved (1 row)
  head of D2 Coating after that: nothing
  departments copied out while D3 has two heads: refused (UNIQUE constraint failed: departments.dept_id)

3. Splitting into 3NF
  departments: saved (3 rows)
  pincodes: saved (5 rows)
  employees: saved (6 rows)

4. Joining the pieces back
  6 rows with 0 missing and 0 invented

5. Each rule now lives in one table
  departments takes a second head for D3: refused (UNIQUE constraint failed: departments.dept_id)
  pincodes takes a second district for 173205: refused (UNIQUE constraint failed: pincodes.pincode)
  employees takes a department that does not exist: refused (FOREIGN KEY constraint failed)

6. The same jobs after 3NF
  Packing gets a new head: saved (1 row)
  heads seen by Packing workers: Geeta Guleria
  new department D4 with no worker yet: saved (1 row)
  E105 leaves the company: saved (1 row)
  head of D2 Coating after that: Lalit Sankhyan

7. The formal test: X is a super key or A is prime
  employees_wide: keys (emp_id)  not in 3NF
    dept_id → dept_name breaks 3NF
    dept_id → dept_head breaks 3NF
    pincode → district breaks 3NF
  employees: keys (emp_id)  in 3NF
  departments: keys (dept_id)  in 3NF
  pincodes: keys (pincode)  in 3NF
  tutoring: keys (student + subject) (student + tutor)  in 3NF
    tutor → subject allowed because subject is prime

8. Synthesis from a minimal cover
  employees_wide: 3 tables
    (emp_id, emp_name, dept_id, pincode)
    (dept_id, dept_name, dept_head)
    (pincode, district)
  students_wide: 4 tables
    (roll_no, student_name, course_code, hostel_id)
    (course_code, course_fee)
    (hostel_id, warden_id)
    (warden_id, warden_phone)
  enrolments_wide: 3 tables (key table added)
    (student_id, student_name)
    (course_id, course_title)
    (student_id, course_id)
```

Here is what each part of the code does.

1. **employees_wide.** Six workers with department and pincode facts on every row.
2. **decides and isKey.** Check that a middle column decides a tail and is not itself a key.
3. **The savepoint.** Runs each anomaly and then rolls it back.
4. **The 3NF tables.** Filled with SELECT DISTINCT and linked by foreign keys.
5. **check3nf.** Finds the keys by closure and tests every rule for a super key or a prime column.
6. **synthesize.** Groups a cover by left side and adds a key table when none holds a key.

Copying departments fails while Packing has two heads. The split rebuilds all 6 rows with nothing invented. The tutoring table passes only through the prime clause.

Try these changes yourself.

1. Add a head_phone column to employees_wide and decide where it belongs.
2. Store the state next to the district and test district to state with Hamirpur rows from two states.
3. Remove the key table step from synthesize and try to rebuild the enrolments.

---

## 12. Common Mistakes

These show up in schema reviews and DBMS rounds.

- Calling a table 3NF because it is 2NF and has a surrogate id.
- Treating a chain through a candidate key such as Aadhaar as transitive.
- Moving the warden into hostels and leaving the warden phone there too.
- Reading a rule like district to state from sample rows.
- Normalizing away snapshot columns like the address printed on an invoice.

---

## 13. Interview Questions

Interviewers ask these right after any 2NF question.

| Question | Short Answer |
|---|---|
| What is third normal form? | 2NF with no non prime column depending on a key through another column. |
| State the formal 3NF test. | For every non trivial X → A either X is a super key or A is prime. |
| What is a transitive dependency? | key → X → A where X is not a key. |
| Why is 3NF the usual target? | It removes most anomalies and can always keep every dependency. |
| Can a 3NF table still repeat data? | Yes when a rule points into a prime column. BCNF removes that. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- 3NF means 2NF and no transitive dependency of a non prime column on a key.
- Formally every X → A needs X to be a super key or A to be prime.
- Find chains by following arrows from the key through columns that are not keys.
- Move each tail into a table keyed by the middle column.
- Synthesis from a minimal cover always gives lossless and dependency preserving 3NF.
- Stop below 3NF only on purpose and record who keeps the copy correct.

The next lesson **BCNF** drops the prime clause so every determinant must be a super key.
