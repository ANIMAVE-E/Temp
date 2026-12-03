# BCNF

*Database Design › Database Normalization*

Source: https://algorithmxlr8.io/database-design/bcnf

Third normal form lets one kind of repeat through. A rule may start outside a key if it points into a key column. At a music academy each teacher teaches one instrument and each student learns an instrument from one teacher. That enrolment table passes 3NF yet writes each teacher's instrument again and again. Boyce Codd normal form closes the gap.

![3NF lets teacher_id decide instrument because instrument is prime. BCNF refuses and splits the table but leaves one rule in no table](../images/bcnf/overview.png)

*One strict test and the price it can carry.*

This lesson covers the BCNF rule and how it differs from 3NF. You will split a table that passes 3NF and fails BCNF and meet the catch where the split loses a rule. A short look at 4NF and 5NF follows. A music academy in Bishnupur shows what the lost rule cost.

---

## 1. Understanding the Words

These words build on the functional dependencies and 3NF lessons.

| Term | Meaning |
|---|---|
| BCNF | Every non trivial `X → Y` has X as a super key |
| Determinant | The left side of a dependency |
| Overlapping keys | Composite candidate keys that share a column |
| Lossless join | Joining the parts gives back exactly the original rows |
| Dependency preservation | Every rule can still be checked inside one table |

> 💡 **Think of It Like This**
> 
> Think about the gym near your home. Each trainer takes one kind of session such as yoga or weights. A member may join several kinds with one trainer for each.
> 
> The desk register writes member and kind and trainer on every line. When the yoga trainer moves to cardio forty lines need fixing. A tidy desk keeps one card per trainer naming the kind. Then nothing stops a member getting two yoga trainers unless the desk reads the cards.
> 
> **Member and kind decide the trainer and member with trainer also picks one line. Those are overlapping keys. The trainer decides the kind without being a key and that breaks BCNF. The cards are the split and reading them before each booking is the lost rule.**

---

## 2. The BCNF Rule

Raymond Boyce and Edgar Codd stated this rule in 1974.

**BCNF.** For every non trivial dependency `X → Y` on a table X is a super key of that table. Many textbooks say every determinant must be a candidate key.

The 3NF test had two ways to pass and BCNF keeps only the first.

- **The 3NF Test**: Every X → A needs X to be a super key or A to be prime. A rule pointing into a key column passes.
- **The BCNF Test**: Every X → Y needs X to be a super key. Where the arrow points does not matter.

So every BCNF table is in 3NF. They differ only on a rule that starts outside a key and points into one. That needs two composite candidate keys sharing a column. A 3NF table whose keys do not overlap is already in BCNF.

> **Golden Rule**
> 
> Every arrow must start at a key. If a column decides another column and is not a key of its table then it needs a table of its own.

---

## 3. A Table in 3NF but Not BCNF

The 3NF lesson ended with a tutoring table that passed only through the prime clause. A music academy has the same shape.

```plaintext
enrolments
student_id  instrument  teacher_id
S01         sitar       T1
S01         tabla       T3
S02         sitar       T1
S02         esraj       T5
S03         tabla       T3
S04         sitar       T2
S04         tabla       T3
S05         tabla       T4
```

Each teacher teaches one instrument. A student may learn several instruments but each from one teacher. So `student_id, instrument → teacher_id` and `teacher_id → instrument` both hold.

![Key 1 is instrument with student_id and Key 2 is student_id with teacher_id. teacher_id decides instrument from outside both keys](../images/bcnf/keys.png)

*Two keys share student_id and a rule points into one.*

student_id is on no right side so it is in every key. With instrument it reaches teacher_id and with teacher_id it reaches instrument. Both pairs are keys and all three columns are prime.

| Rule | 3NF Test | BCNF Test |
|---|---|---|
| `student_id, instrument → teacher_id` | Passes because the left side is a key | Passes |
| `teacher_id → instrument` | Passes because instrument is prime | Fails because teacher_id is not a super key |

So the table is in 3NF and not in BCNF. Area and city deciding a pincode while the pincode decides the city is the same shape.

---

## 4. The Repeats That 3NF Allows

The instrument is a fact about the teacher yet it is written once per student.

**Conflicting rows.** Nothing stops a row that files T3 under a second instrument.

```sql
INSERT INTO enrolments (student_id, instrument, teacher_id)
VALUES ('S06', 'esraj', 'T3');
```

S06 has no esraj row yet so the primary key accepts it. T3 now teaches two instruments as far as the data knows. A teacher who really changes instrument needs every row fixed together.

![Rows file T3 under tabla three times and under esraj once. S05 is the only row for T4 and a sarod teacher has none](../images/bcnf/anomalies.png)

*Copied per student the instrument can drift and vanish.*

**Insert anomaly.** A sarod teacher who joins in June has no students. Both keys need student_id so his instrument has nowhere to go.

**Delete anomaly.** When S05 leaves the table forgets that T4 teaches tabla.

---

## 5. Decomposing Into BCNF

Give the breaking rule a table of its own and repeat.

1. **Find a breaking rule.** `X → Y` where X is not a super key.
2. **Move it out.** A new table holds X and what X decides with X as its key.
3. **Shrink the old table.** Drop the decided columns and keep X as a foreign key.
4. **Repeat.** Test each new table until no rule breaks BCNF.

Here `teacher_id → instrument` splits the rows from section 3 into two tables.

```plaintext
teachers                  student_teachers
teacher_id  instrument    student_id  teacher_id
T1          sitar         S01         T1
T2          sitar         S01         T3
T3          tabla         S02         T1
T4          tabla         S02         T5
T5          esraj         S03         T3
                          S04         T2
                          S04         T3
                          S05         T4
```

![Three enrolment rows repeat tabla next to T3. After the split teachers holds that fact once and student_teachers keeps three pairs](../images/bcnf/before-after.png)

*The tabla rows of T3 before and after.*

```sql
CREATE TABLE teachers (
  teacher_id TEXT PRIMARY KEY,
  instrument TEXT NOT NULL
);

CREATE TABLE student_teachers (
  student_id TEXT NOT NULL,
  teacher_id TEXT NOT NULL REFERENCES teachers (teacher_id),
  PRIMARY KEY (student_id, teacher_id)
);
```

The split is lossless because the shared column teacher_id is the key of teachers. Each pair finds exactly one instrument and the join returns the 8 rows.

A split into `(student_id, instrument)` and `(instrument, teacher_id)` shares only the instrument which keys neither part. Its join pairs every sitar student with every sitar teacher and returns 15 rows for 8 real ones.

---

## 6. The Catch: A Rule With No Home

Splitting on a breaking rule is always lossless. It does not always keep every rule.

A split preserves dependencies when each rule can be checked inside one table. `teacher_id → instrument` sits in teachers under its primary key. `student_id, instrument → teacher_id` needs three columns that no table holds now.

```sql
INSERT INTO student_teachers (student_id, teacher_id)
VALUES ('S01', 'T4');
```

S01 and T4 were never paired so the key accepts it. T4 teaches tabla and S01 already has T3 for tabla.

![The desk adds S01 with T4 and the pair is saved. Since T4 teaches tabla S01 now has two tabla teachers](../images/bcnf/lost-rule.png)

*The split takes a second tabla teacher without complaint.*

No better BCNF split exists. A table with all three columns breaks BCNF and a smaller one cannot check a rule over three columns. 3NF synthesis always keeps every rule and BCNF gives up that promise.

---

## 7. Stay in 3NF or Go to BCNF

When a split loses a rule you choose where it lives. The first answer stays in 3NF and guards the copied column.

```sql
CREATE TABLE teachers (
  teacher_id TEXT PRIMARY KEY,
  instrument TEXT NOT NULL,
  UNIQUE (teacher_id, instrument)
);

CREATE TABLE enrolments (
  student_id TEXT NOT NULL,
  instrument TEXT NOT NULL,
  teacher_id TEXT NOT NULL,
  PRIMARY KEY (student_id, instrument),
  FOREIGN KEY (teacher_id, instrument)
    REFERENCES teachers (teacher_id, instrument)
    ON UPDATE CASCADE
);
```

The primary key allows one teacher per instrument for each student. The foreign key forces each copied instrument to match the teacher. A new teacher goes into teachers alone and a move to another instrument is one cascading UPDATE. UNIQUE is there because a foreign key must point at unique columns.

The second answer goes to BCNF and adds a trigger.

```sql
CREATE TRIGGER one_teacher_per_instrument
BEFORE INSERT ON student_teachers
WHEN EXISTS (
  SELECT 1 FROM student_teachers st
  JOIN teachers t ON t.teacher_id = st.teacher_id
  WHERE st.student_id = NEW.student_id
    AND t.instrument = (SELECT instrument FROM teachers
                        WHERE teacher_id = NEW.teacher_id)
)
BEGIN
  SELECT RAISE(ABORT, 'student already has a teacher for this instrument');
END;
```

It guards inserts only. Updates to student_teachers or to a teacher's instrument need their own triggers. In PostgreSQL two sessions can pass the same check at once unless the trigger locks the student's rows or both run at SERIALIZABLE. A key has neither gap.

| Question | 3NF With a Guard | BCNF With a Trigger |
|---|---|---|
| Repeated data | Instrument on each enrolment | None |
| Teacher changes instrument | One UPDATE that cascades | One UPDATE plus another trigger |
| Main risk | A copied column | Missed write paths and races |

Teams usually keep the guarded table when the lost rule decides money or bookings. A copy that a foreign key keeps in step is not an anomaly.

> **Golden Rule**
> 
> A rule the database does not check will break one day. Give every rule a key or a constraint or a trigger.

---

## 8. Beyond BCNF: 4NF and 5NF

BCNF handles only functional dependencies. Two rarer kinds of repetition get past it.

**Multivalued dependency.** A teacher works on some weekdays and teaches in some languages and the lists are independent. `teacher_days_languages(teacher_id, weekday, language)` then stores every pairing so 4 days and 3 languages make 12 rows. No column decides another so it is in BCNF. Yet one more language needs 4 rows. Fourth normal form removes this `teacher_id ↠ weekday` repeat by splitting into teacher_days and teacher_languages.

**Join dependency.** Fifth normal form covers a table that only three or more of its projections can rebuild. A three way rule causes it such as a vendor supplying an item to a branch whenever each pair of them is linked.

---

## 9. An Interview Exercise

Try it before reading the answer.

**Question.** `rm_desk(customer_id, branch_code, rm_id, rm_phone)` stores each customer's relationship manager per branch. A customer has one manager per branch. A manager works at one branch with one desk phone. Find the keys and the highest normal form. Then decompose into BCNF and name the lost rule.

**Answer.**

1. The rules are `customer_id, branch_code → rm_id` and `rm_id → branch_code, rm_phone`.
2. customer_id is in every key. Closure gives `(customer_id, branch_code)` and `(customer_id, rm_id)`.
3. rm_phone is not prime and depends on rm_id which is part of a key. That partial dependency breaks 2NF so the table is in 1NF.
4. Split on the rm_id rule into `rms(rm_id, branch_code, rm_phone)` and `customer_rms(customer_id, rm_id)`. Both are in BCNF.
5. `customer_id, branch_code → rm_id` is lost. Keep it with a guarded copy of branch_code or a trigger.

A common wrong answer calls rm_desk 3NF like the academy table. The phone fails 2NF first.

**Follow up.** Is every two column table in BCNF? Yes. Its only possible rules are A decides B and B decides A and either makes its left side a key.

---

## 10. A Real Story: Two Tabla Teachers for One Student

Bishnupur in Bankura district of West Bengal is known for its terracotta temples and its own school of classical music.

A music academy there teaches about 420 students sitar and esraj and tabla and vocal music. Each of its 14 teachers takes one instrument. Owner Tapati Karmakar wanted fee bills and timetables from one app.

Developer Ritwik Lahiri had read that BCNF removes every repeat that functional dependencies cause. He built teachers and student_teachers and billed one monthly fee per joined row.

In July a new tabla teacher took over 19 students from a senior colleague. The desk screen could add a teacher but not change one. So the clerk added new pairs and left the old ones and the key accepted them all.

In August those 19 students showed two tabla classes. Each was billed ₹1,500 twice so ₹28,500 too much came in before parents complained.

![The July reshuffle added a new tabla teacher for 19 students while old pairs stayed. They showed two tabla classes and ₹28,500 was billed extra](../images/bcnf/story.png)

*A rule with no key let one student hold two tabla teachers.*

Tapati asked Ritwik how that was possible.

> 💡 **Step by Step**
> 
> - He wrote both rules down with Tapati.
> - Closure gave two overlapping keys and the second rule sat in no table.
> - A GROUP BY on student and instrument with HAVING above 1 found the 19 students.
> - He removed the old pairs and credited each family ₹1,500.
> - enrolments got its instrument column back with a foreign key on teacher and instrument.
> - The desk screen got a change teacher button that runs one UPDATE.

In the October reshuffle 31 students moved teachers and two attempts at a second sitar teacher were refused.

---

## 11. Test BCNF and Its Catch in SQLite

This demo runs both tests and shows the anomalies. It splits the table and finds the lost rule. Then it tries both fixes and solves the exercise and a multivalued example.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const open = () => {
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
  return { db, run, value, list };
};

const TEACHERS = { T1: "sitar", T2: "sitar", T3: "tabla", T4: "tabla", T5: "esraj" };
const PAIRS = [
  ["S01", "T1"],
  ["S01", "T3"],
  ["S02", "T1"],
  ["S02", "T5"],
  ["S03", "T3"],
  ["S04", "T2"],
  ["S04", "T3"],
  ["S05", "T4"],
];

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
const subsets = (xs) => {
  const out = [];
  for (let k = 1; k <= xs.length; k++) {
    const pick = (start, acc) => {
      if (acc.length === k) return out.push(acc);
      for (let i = start; i < xs.length; i++) pick(i + 1, [...acc, xs[i]]);
    };
    pick(0, []);
  }
  return out;
};
const show = (xs) => xs.join(" + ");
const isSuper = (x, table, fds) => {
  const c = closure(x, fds);
  return table.every((a) => c.has(a));
};
const keysOf = (table, fds) => {
  const keys = [];
  for (const s of subsets(table)) {
    if (keys.some((k) => k.every((a) => s.includes(a)))) continue;
    if (isSuper(s, table, fds)) keys.push(s);
  }
  return keys;
};
const determinants = (table, fds) => {
  const out = [];
  for (const x of subsets(table)) {
    if (isSuper(x, table, fds)) continue;
    const y = [...closure(x, fds)].filter((a) => table.includes(a) && !x.includes(a));
    if (y.length) out.push([x, y]);
  }
  return out;
};
const firstBreak = (table, fds) => {
  const dets = determinants(table, fds);
  return dets.find(([x]) => !dets.some(([o]) => o.length < x.length && o.every((a) => x.includes(a))));
};
const highestForm = (table, fds) => {
  const keys = keysOf(table, fds);
  const prime = new Set(keys.flat());
  const dets = determinants(table, fds);
  if (!dets.length) return "BCNF";
  const loose = dets.flatMap(([x, y]) => y.filter((a) => !prime.has(a)).map((a) => [x, a]));
  if (!loose.length) return "3NF";
  return loose.some(([x]) => keys.some((k) => x.length < k.length && x.every((a) => k.includes(a)))) ? "1NF" : "2NF";
};
const decompose = (table, fds, log) => {
  const hit = firstBreak(table, fds);
  if (!hit) return [table];
  const [x, y] = hit;
  const left = [...x, ...table.filter((a) => y.includes(a))];
  const right = table.filter((a) => !y.includes(a));
  log(`${show(x)} → ${y.join(", ")} breaks BCNF in (${table.join(", ")})`);
  log(`  split into (${left.join(", ")}) and (${right.join(", ")})`);
  return [...decompose(left, fds, log), ...decompose(right, fds, log)];
};
const kept = (x, y, tables, fds) => {
  const result = new Set(x);
  let grew = true;
  while (grew) {
    grew = false;
    for (const t of tables) {
      for (const a of closure([...result].filter((c) => t.includes(c)), fds)) {
        if (t.includes(a) && !result.has(a)) {
          result.add(a);
          grew = true;
        }
      }
    }
  }
  return y.every((a) => result.has(a));
};

const ENROL = ["student_id", "instrument", "teacher_id"];
const ENROL_FDS = [
  [["student_id", "instrument"], ["teacher_id"]],
  [["teacher_id"], ["instrument"]],
];

console.log("1. Keys and the two tests on enrolments");
console.log(`  keys ${keysOf(ENROL, ENROL_FDS).map((k) => `(${show(k)})`).join(" ")}`);
const prime = new Set(keysOf(ENROL, ENROL_FDS).flat());
for (const [x, y] of ENROL_FDS) {
  const sup = isSuper(x, ENROL, ENROL_FDS);
  const pr = y.every((a) => prime.has(a));
  console.log(`  ${show(x)} → ${y.join(", ")}  super key: ${sup ? "yes" : "no"}  prime: ${pr ? "yes" : "no"}  3NF: ${sup || pr ? "pass" : "fail"}  BCNF: ${sup ? "pass" : "fail"}`);
}
console.log(`  highest normal form: ${highestForm(ENROL, ENROL_FDS)}`);

const sheet = open();
sheet.db.exec(`
  CREATE TABLE enrolments (
    student_id TEXT NOT NULL,
    instrument TEXT NOT NULL,
    teacher_id TEXT NOT NULL,
    PRIMARY KEY (student_id, instrument),
    UNIQUE (student_id, teacher_id)
  ) STRICT;
`);
const addRow = sheet.db.prepare("INSERT INTO enrolments VALUES (?, ?, ?)");
for (const [s, t] of PAIRS) addRow.run(s, TEACHERS[t], t);

console.log("\n2. Anomalies in enrolments");
console.log(`  ${sheet.value("SELECT count(*) FROM enrolments")} rows and tabla is written next to T3 ${sheet.value("SELECT count(*) FROM enrolments WHERE teacher_id = 'T3'")} times`);
sheet.db.exec("SAVEPOINT anomalies");
console.log(`  S06 learns esraj from T3 by mistake: ${sheet.run("INSERT INTO enrolments VALUES ('S06', 'esraj', 'T3')")}`);
console.log(`  instruments T3 teaches now: ${sheet.list("SELECT DISTINCT instrument FROM enrolments WHERE teacher_id = 'T3' ORDER BY instrument")}`);
console.log(`  T6 joins for sarod with no student yet: ${sheet.run("INSERT INTO enrolments VALUES (NULL, 'sarod', 'T6')")}`);
console.log(`  S05 leaves the academy: ${sheet.run("DELETE FROM enrolments WHERE student_id = 'S05'")}`);
console.log(`  instrument T4 teaches after that: ${sheet.value("SELECT instrument FROM enrolments WHERE teacher_id = 'T4'")}`);
sheet.db.exec("ROLLBACK TO anomalies; RELEASE anomalies");

sheet.db.exec(`
  CREATE TABLE teachers (
    teacher_id TEXT PRIMARY KEY,
    instrument TEXT NOT NULL
  ) STRICT;

  CREATE TABLE student_teachers (
    student_id TEXT NOT NULL,
    teacher_id TEXT NOT NULL REFERENCES teachers (teacher_id),
    PRIMARY KEY (student_id, teacher_id)
  ) STRICT;
`);

console.log("\n3. Splitting into BCNF");
console.log(`  teachers: ${sheet.run("INSERT INTO teachers SELECT DISTINCT teacher_id, instrument FROM enrolments")}`);
console.log(`  student_teachers: ${sheet.run("INSERT INTO student_teachers SELECT student_id, teacher_id FROM enrolments")}`);
const rejoin = "SELECT st.student_id, t.instrument, st.teacher_id FROM student_teachers st JOIN teachers t USING (teacher_id)";
console.log(`  join on teacher_id: ${sheet.value(`SELECT count(*) FROM (${rejoin})`)} rows with ${sheet.value(`SELECT count(*) FROM (SELECT * FROM enrolments EXCEPT ${rejoin})`)} missing and ${sheet.value(`SELECT count(*) FROM (${rejoin} EXCEPT SELECT * FROM enrolments)`)} invented`);
const wrong = "SELECT a.student_id, a.instrument, b.teacher_id FROM (SELECT DISTINCT student_id, instrument FROM enrolments) a JOIN (SELECT DISTINCT instrument, teacher_id FROM enrolments) b USING (instrument)";
console.log(`  wrong split joined on instrument: ${sheet.value(`SELECT count(*) FROM (${wrong})`)} rows with ${sheet.value(`SELECT count(*) FROM (${wrong} EXCEPT SELECT * FROM enrolments)`)} invented`);
const SPLIT = [["teacher_id", "instrument"], ["student_id", "teacher_id"]];
for (const t of SPLIT) console.log(`  (${t.join(", ")}): ${highestForm(t, ENROL_FDS)}`);

console.log("\n4. The rule the split lost");
for (const [x, y] of ENROL_FDS) console.log(`  ${show(x)} → ${y.join(", ")}: ${kept(x, y, SPLIT, ENROL_FDS) ? "kept" : "lost"}`);
sheet.db.exec("SAVEPOINT lost");
console.log(`  S01 gets a second tabla teacher T4: ${sheet.run("INSERT INTO student_teachers VALUES ('S01', 'T4')")}`);
console.log(`  tabla teachers of S01: ${sheet.list(`SELECT teacher_id FROM (${rejoin}) WHERE student_id = 'S01' AND instrument = 'tabla' ORDER BY teacher_id`)}`);
sheet.db.exec("ROLLBACK TO lost; RELEASE lost");

sheet.db.exec(`
  CREATE TRIGGER one_teacher_per_instrument
  BEFORE INSERT ON student_teachers
  WHEN EXISTS (
    SELECT 1 FROM student_teachers st
    JOIN teachers t ON t.teacher_id = st.teacher_id
    WHERE st.student_id = NEW.student_id
      AND t.instrument = (SELECT instrument FROM teachers WHERE teacher_id = NEW.teacher_id)
  )
  BEGIN
    SELECT RAISE(ABORT, 'student already has a teacher for this instrument');
  END;
`);

console.log("\n5. BCNF plus a trigger");
sheet.db.exec("SAVEPOINT trig");
console.log(`  S01 gets a second tabla teacher T4: ${sheet.run("INSERT INTO student_teachers VALUES ('S01', 'T4')")}`);
console.log(`  S03 starts sitar with T2: ${sheet.run("INSERT INTO student_teachers VALUES ('S03', 'T2')")}`);
console.log(`  T3 moves from tabla to sitar: ${sheet.run("UPDATE teachers SET instrument = 'sitar' WHERE teacher_id = 'T3'")}`);
console.log(`  sitar teachers of S01 after that: ${sheet.list(`SELECT teacher_id FROM (${rejoin}) WHERE student_id = 'S01' AND instrument = 'sitar' ORDER BY teacher_id`)}`);
sheet.db.exec("ROLLBACK TO trig; RELEASE trig");

const guarded = open();
guarded.db.exec(`
  CREATE TABLE teachers (
    teacher_id TEXT PRIMARY KEY,
    instrument TEXT NOT NULL,
    UNIQUE (teacher_id, instrument)
  ) STRICT;

  CREATE TABLE enrolments (
    student_id TEXT NOT NULL,
    instrument TEXT NOT NULL,
    teacher_id TEXT NOT NULL,
    PRIMARY KEY (student_id, instrument),
    FOREIGN KEY (teacher_id, instrument)
      REFERENCES teachers (teacher_id, instrument)
      ON UPDATE CASCADE
  ) STRICT;
`);
const addTeacher = guarded.db.prepare("INSERT INTO teachers VALUES (?, ?)");
for (const [t, i] of Object.entries(TEACHERS)) addTeacher.run(t, i);
const addGuarded = guarded.db.prepare("INSERT INTO enrolments VALUES (?, ?, ?)");
for (const [s, t] of PAIRS) addGuarded.run(s, TEACHERS[t], t);

console.log("\n6. 3NF plus a composite foreign key");
console.log(`  loaded ${guarded.value("SELECT count(*) FROM teachers")} teachers and ${guarded.value("SELECT count(*) FROM enrolments")} enrolments`);
console.log(`  S01 gets a second tabla teacher T4: ${guarded.run("INSERT INTO enrolments VALUES ('S01', 'tabla', 'T4')")}`);
console.log(`  S06 learns esraj from T3 by mistake: ${guarded.run("INSERT INTO enrolments VALUES ('S06', 'esraj', 'T3')")}`);
console.log(`  T6 joins for sarod with no student yet: ${guarded.run("INSERT INTO teachers VALUES ('T6', 'sarod')")}`);
console.log(`  T2 moves from sitar to sarod: ${guarded.run("UPDATE teachers SET instrument = 'sarod' WHERE teacher_id = 'T2'")}`);
console.log(`  lessons of S04 after that: ${guarded.list("SELECT instrument || ' with ' || teacher_id FROM enrolments WHERE student_id = 'S04' ORDER BY instrument")}`);
console.log(`  T3 moves from tabla to sitar: ${guarded.run("UPDATE teachers SET instrument = 'sitar' WHERE teacher_id = 'T3'")}`);
console.log(`  S05 leaves the academy: ${guarded.run("DELETE FROM enrolments WHERE student_id = 'S05'")}`);
console.log(`  instrument T4 teaches after that: ${guarded.value("SELECT instrument FROM teachers WHERE teacher_id = 'T4'")}`);
console.log(`  enrolments stays in ${highestForm(ENROL, ENROL_FDS)} and both rules are declared constraints`);

const DESK = ["customer_id", "branch_code", "rm_id", "rm_phone"];
const DESK_FDS = [
  [["customer_id", "branch_code"], ["rm_id"]],
  [["rm_id"], ["branch_code", "rm_phone"]],
];

console.log("\n7. The interview exercise");
console.log(`  rm_desk keys ${keysOf(DESK, DESK_FDS).map((k) => `(${show(k)})`).join(" ")}`);
console.log(`  highest normal form: ${highestForm(DESK, DESK_FDS)}`);
const steps = [];
const pieces = decompose(DESK, DESK_FDS, (line) => steps.push(line));
for (const s of steps) console.log(`  ${s}`);
for (const t of pieces) console.log(`  (${t.join(", ")}): ${highestForm(t, DESK_FDS)}`);
for (const [x, y] of DESK_FDS) console.log(`  ${show(x)} → ${y.join(", ")}: ${kept(x, y, pieces, DESK_FDS) ? "kept" : "lost"}`);

const mv = open();
mv.db.exec(`
  CREATE TABLE teacher_days_languages (
    teacher_id TEXT NOT NULL,
    weekday    TEXT NOT NULL,
    language   TEXT NOT NULL,
    PRIMARY KEY (teacher_id, weekday, language)
  ) STRICT;
  CREATE TABLE teacher_days (teacher_id TEXT NOT NULL, weekday TEXT NOT NULL, PRIMARY KEY (teacher_id, weekday)) STRICT;
  CREATE TABLE teacher_languages (teacher_id TEXT NOT NULL, language TEXT NOT NULL, PRIMARY KEY (teacher_id, language)) STRICT;
`);
const DAYS = ["Mon", "Wed", "Fri", "Sat"];
const LANGS = ["Bengali", "Hindi", "English"];
const addMv = mv.db.prepare("INSERT INTO teacher_days_languages VALUES ('T5', ?, ?)");
for (const d of DAYS) for (const l of LANGS) addMv.run(d, l);
mv.db.exec("INSERT INTO teacher_days SELECT DISTINCT teacher_id, weekday FROM teacher_days_languages");
mv.db.exec("INSERT INTO teacher_languages SELECT DISTINCT teacher_id, language FROM teacher_days_languages");

console.log("\n8. A multivalued fact that BCNF misses");
console.log(`  teacher_days_languages for T5: ${mv.value("SELECT count(*) FROM teacher_days_languages")} rows and ${highestForm(["teacher_id", "weekday", "language"], [])} because no column decides another`);
console.log(`  after the 4NF split: ${mv.value("SELECT count(*) FROM teacher_days")} day rows and ${mv.value("SELECT count(*) FROM teacher_languages")} language rows`);
const rebuilt = "SELECT d.teacher_id, d.weekday, l.language FROM teacher_days d JOIN teacher_languages l USING (teacher_id)";
console.log(`  join of the two halves: ${mv.value(`SELECT count(*) FROM (${rebuilt})`)} rows with ${mv.value(`SELECT count(*) FROM (${rebuilt} EXCEPT SELECT * FROM teacher_days_languages)`)} invented`);
const before = mv.value("SELECT count(*) FROM teacher_days_languages");
mv.db.exec("INSERT INTO teacher_days_languages SELECT teacher_id, weekday, 'Odia' FROM teacher_days");
const after = mv.db.prepare("INSERT INTO teacher_languages VALUES ('T5', 'Odia')").run().changes;
console.log(`  T5 adds Odia: ${mv.value("SELECT count(*) FROM teacher_days_languages") - before} new rows before the split and ${after} after`);
```

Save the file as bcnf.mjs and run `node bcnf.mjs` in a terminal.

```plaintext
1. Keys and the two tests on enrolments
  keys (student_id + instrument) (student_id + teacher_id)
  student_id + instrument → teacher_id  super key: yes  prime: yes  3NF: pass  BCNF: pass
  teacher_id → instrument  super key: no  prime: yes  3NF: pass  BCNF: fail
  highest normal form: 3NF

2. Anomalies in enrolments
  8 rows and tabla is written next to T3 3 times
  S06 learns esraj from T3 by mistake: saved (1 row)
  instruments T3 teaches now: esraj and tabla
  T6 joins for sarod with no student yet: refused (NOT NULL constraint failed: enrolments.student_id)
  S05 leaves the academy: saved (1 row)
  instrument T4 teaches after that: nothing

3. Splitting into BCNF
  teachers: saved (5 rows)
  student_teachers: saved (8 rows)
  join on teacher_id: 8 rows with 0 missing and 0 invented
  wrong split joined on instrument: 15 rows with 7 invented
  (teacher_id, instrument): BCNF
  (student_id, teacher_id): BCNF

4. The rule the split lost
  student_id + instrument → teacher_id: lost
  teacher_id → instrument: kept
  S01 gets a second tabla teacher T4: saved (1 row)
  tabla teachers of S01: T3 and T4

5. BCNF plus a trigger
  S01 gets a second tabla teacher T4: refused (student already has a teacher for this instrument)
  S03 starts sitar with T2: saved (1 row)
  T3 moves from tabla to sitar: saved (1 row)
  sitar teachers of S01 after that: T1 and T3

6. 3NF plus a composite foreign key
  loaded 5 teachers and 8 enrolments
  S01 gets a second tabla teacher T4: refused (UNIQUE constraint failed: enrolments.student_id, enrolments.instrument)
  S06 learns esraj from T3 by mistake: refused (FOREIGN KEY constraint failed)
  T6 joins for sarod with no student yet: saved (1 row)
  T2 moves from sitar to sarod: saved (1 row)
  lessons of S04 after that: sarod with T2 and tabla with T3
  T3 moves from tabla to sitar: refused (UNIQUE constraint failed: enrolments.student_id, enrolments.instrument)
  S05 leaves the academy: saved (1 row)
  instrument T4 teaches after that: tabla
  enrolments stays in 3NF and both rules are declared constraints

7. The interview exercise
  rm_desk keys (customer_id + branch_code) (customer_id + rm_id)
  highest normal form: 1NF
  rm_id → branch_code, rm_phone breaks BCNF in (customer_id, branch_code, rm_id, rm_phone)
    split into (rm_id, branch_code, rm_phone) and (customer_id, rm_id)
  (rm_id, branch_code, rm_phone): BCNF
  (customer_id, rm_id): BCNF
  customer_id + branch_code → rm_id: lost
  rm_id → branch_code, rm_phone: kept

8. A multivalued fact that BCNF misses
  teacher_days_languages for T5: 12 rows and BCNF because no column decides another
  after the 4NF split: 4 day rows and 3 language rows
  join of the two halves: 12 rows with 0 invented
  T5 adds Odia: 4 new rows before the split and 1 after
```

Here is what each part of the code does.

1. **closure and keysOf.** Grow columns through the rules and keep the smallest sets that reach all.
2. **determinants.** Lists sets that decide something without being a super key.
3. **highestForm.** BCNF when that list is empty and 3NF when every decided column is prime.
4. **decompose.** Splits on the first breaking rule and tests both parts.
5. **kept.** Checks whether a rule survives a split.

The right split rebuilds 8 rows while the instrument split invents 7. The trigger stops a second tabla teacher yet a move to sitar slips past. The foreign key design refuses both and still takes a sarod teacher with no students.

Try these changes yourself.

1. Add an UPDATE trigger on teachers and move T3 to sitar again.
2. Give enrolments a surrogate enrolment_id and check that highestForm still says 3NF.
3. Drop rm_phone from rm_desk and see which normal form it reaches.

---

## 12. Common Mistakes

These come up in schema reviews and DBMS rounds.

- Hunting for BCNF problems in a 3NF table whose keys do not overlap.
- Calling a table BCNF because it has a surrogate id. teacher_id still decides the instrument.
- Splitting on a column that keys neither part and getting invented rows.
- Going to BCNF and forgetting the rule the split lost.
- Writing a trigger for inserts and leaving updates unguarded.

---

## 13. Interview Questions

Interviewers ask these right after a 3NF question.

| Question | Short Answer |
|---|---|
| What is BCNF? | For every non trivial X → Y on a table X is a super key. |
| How is it stricter than 3NF? | 3NF also passes X → A when A is prime. BCNF does not. |
| When is a 3NF table not in BCNF? | When composite keys overlap and a non key decides part of a key. |
| Does BCNF always preserve dependencies? | No. A rule can need columns that land in different tables. |
| How do you keep a lost rule? | A 3NF table with a composite foreign key or a trigger on the BCNF tables. |
| What does 4NF add? | It removes multivalued dependencies. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- BCNF asks that the left side of every non trivial rule is a super key.
- 3NF also passes a rule pointing into a prime column and BCNF does not.
- The gap shows up only when composite candidate keys overlap.
- Split on the breaking rule so the shared column keys one part.
- A BCNF split can lose a rule that no key then enforces.
- Keep it with a guarded 3NF table or with BCNF and a trigger.
- 4NF removes multivalued dependencies and 5NF removes join dependencies.

The next lesson **Denormalization** goes the other way and copies data on purpose when fast reads matter more than tidy tables.
