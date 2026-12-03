# Many-to-Many Relationships

*Database Design › Data Modeling*

Source: https://algorithmxlr8.io/database-design/many-to-many-relationships

In a many to many relationship each row on either side can link to many rows on the other side. A student joins many batches and every batch has many students. A product carries many tags and every tag sits on many products. No single foreign key can hold that. The answer is a third table that turns one hard link into two easy one to many links.

![students and batches each link to enrollments with a one to many line. A UNIQUE pair on enrollments stops a student joining a batch twice](../images/many-to-many-relationships/overview.png)

*Two parents and one junction table in the middle.*

This lesson shows why one foreign key fails and how a junction table works. You will key it so pairs never repeat and give it data and an id when needed. Then come queries in both directions and the any or all tag filter and the two indexes every junction needs and tables that link to themselves. A story from a dance school in Chidambaram shows what one missing UNIQUE rule did to its admissions.

---

## 1. Understanding the Words

These words come up whenever both sides of a link can have many.

| Term | Meaning |
|---|---|
| Many to many | Each row on either side can link to many rows on the other side |
| Junction table | A third table with one row per linked pair. Also called a join or bridge or associative or link table |
| Composite primary key | A primary key made of both foreign key columns together |
| Relationship attribute | A fact that belongs to the pair such as joined_on or grade |
| Associative entity | A junction with its own id and data that is referenced elsewhere |
| Relational division | Finding rows linked to every item in a given list |
| Self referencing link | Both foreign keys of the junction point at the same table |

> 💡 **Think of It Like This**
> 
> Think about the groups on your phone. You are in the family group and the office group and the apartment group. Each group holds dozens of people. Nobody writes group names inside your contact card.
> 
> The app keeps a member list instead. Every line says this person is in that group and notes when they joined and whether they are an admin. Add someone who is already in and the app refuses. Open a contact and you see groups in common. Open a group and you see its members.
> 
> **People and groups are the two entities. The member list is the junction table and each line points at one person and one group. The joined date and the admin badge are attributes of the relationship. Refusing a second add is the unique pair. Groups in common and the member list are one table read from both sides.**

---

## 2. Many on Both Sides

Read the line in both directions. When both readings say many the link is many to many.

| Pair | One Way | Other Way | Junction Table |
|---|---|---|---|
| Students and courses | A student takes many courses | A course has many students | enrollments |
| Doctors and patients | A doctor sees many patients | A patient sees many doctors | appointments |
| Products and tags | A product carries many tags | A tag sits on many products | product_tags |
| Orders and products | An order holds many products | A product is in many orders | order_lines |

The order_lines table from the last lesson was already a junction because each line pointed at one order and one product. Every many to many link is really two one to many links that meet in a third table.

---

## 3. Why One Foreign Key Cannot Hold It

A foreign key column stores one value per row. Both sides need many values so every shortcut breaks somewhere.

- **batch_id on students.** A girl in three batches needs three rows and an edit can miss one copy of her phone.
- **student_id on batches.** The batch is copied once per student.
- **Numbered columns.** With batch1_id and batch2_id and batch3_id a fourth batch has nowhere to go and every query needs OR.
- **A list of ids in one column.** The last lesson showed how that loses the foreign key.

![Top grid: Yazhini is stored three times and one copy has a different phone. Bottom grid: numbered batch columns leave NULL gaps and no room for a fourth batch](../images/many-to-many-relationships/one-fk.png)

*Two shortcuts and the way each one breaks.*

Each attempt forces one side to act like the one side. The link needs a table of its own.

---

## 4. The Junction Table

A junction table holds one row for every linked pair. It needs a foreign key to each side and a key on the pair.

```sql
CREATE TABLE products (
  id   INTEGER PRIMARY KEY,
  name TEXT NOT NULL
);

CREATE TABLE tags (
  id   INTEGER PRIMARY KEY,
  name TEXT NOT NULL UNIQUE
);

CREATE TABLE product_tags (
  product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  tag_id     INTEGER NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
  PRIMARY KEY (product_id, tag_id)
);
```

Both columns are NOT NULL because a link with a missing end means nothing. Removing a product removes its links and leaves the tags alone. The composite primary key refuses a pair that already exists.

![Rows of product_tags pair product 1 with tags 1 and 2. A second row for product 1 and tag 2 is refused](../images/many-to-many-relationships/junction.png)

*The key on both columns turns a repeat into an error.*

Name the table after the relationship such as enrollments or memberships. Otherwise join the two names as in product_tags. There are two ways to key it.

- **Composite Primary Key**: Best for a pure link with no data of its own. No extra column is needed and the key itself blocks repeats.
- **Own Id Plus UNIQUE Pair**: Best when payments or notes refer to the link or a framework expects an id. Keep the UNIQUE pair or repeats come back.

The Composite Keys lesson in Module 3 compares the two in depth.

> **Golden Rule**
> 
> Every junction table needs a key on the pair. Use a composite primary key or a UNIQUE constraint on both columns. Without one a double tap becomes a duplicate row.

---

## 5. When the Link Has Its Own Data

Some facts belong to the pair and not to either side. The date a girl joined a batch says nothing about her alone or about the batch alone.

| Relationship | Data on the Pair |
|---|---|
| Student and batch | joined_on and monthly_fee |
| Student and course | grade and attempt number |
| Order and product | quantity and price |

Once other tables need to refer to a link the junction becomes an entity of its own. The ER diagrams lesson called this an associative entity. Give it an id and keep the pair unique.

```sql
CREATE TABLE enrollments (
  id          INTEGER PRIMARY KEY,
  student_id  INTEGER NOT NULL REFERENCES students(id),
  batch_id    INTEGER NOT NULL REFERENCES batches(id),
  joined_on   TEXT    NOT NULL,
  monthly_fee INTEGER NOT NULL CHECK (monthly_fee > 0),
  UNIQUE (student_id, batch_id)
);

CREATE TABLE fee_payments (
  id            INTEGER PRIMARY KEY,
  enrollment_id INTEGER NOT NULL REFERENCES enrollments(id),
  month         TEXT    NOT NULL,
  amount        INTEGER NOT NULL,
  UNIQUE (enrollment_id, month)
);
```

Without that id each payment would carry both keys and repeat the pair.

Ask whether the same pair can happen twice. A patient sees the same doctor every month so appointments get an id and no unique pair. The rule moves elsewhere such as one booking per doctor per time slot. A student who leaves and rejoins raises the same question.

---

## 6. Querying Both Directions

The junction sits in the middle so most questions are two joins. Start from the side the screen starts from.

```sql
SELECT b.name, e.joined_on
FROM enrollments e
JOIN batches b ON b.id = e.batch_id
WHERE e.student_id = 41;

SELECT s.name
FROM enrollments e
JOIN students s ON s.id = e.student_id
WHERE e.batch_id = 5;

SELECT b.name, b.capacity, COUNT(e.id) AS strength
FROM batches b
LEFT JOIN enrollments e ON e.batch_id = b.id
GROUP BY b.id;
```

The first lists the batches of student 41 and the second lists the students of batch 5. The third counts strength with LEFT JOIN so an empty batch shows 0. That count is only right while the pair is unique.

---

## 7. All of a Set of Tags or Any of Them

A shop filter for cotton and blue can mean two things. Any means at least one of the tags. All means every tag in the list.

```sql
SELECT DISTINCT p.id, p.name
FROM products p
JOIN product_tags pt ON pt.product_id = p.id
JOIN tags t ON t.id = pt.tag_id
WHERE t.name IN ('cotton', 'blue');

SELECT p.id, p.name
FROM products p
JOIN product_tags pt ON pt.product_id = p.id
JOIN tags t ON t.id = pt.tag_id
WHERE t.name IN ('cotton', 'blue')
GROUP BY p.id, p.name
HAVING COUNT(DISTINCT t.id) = 2;
```

![Five kurtas with their tags. Any of cotton or blue matches four kurtas. All of cotton and blue matches only kurtas 1 and 5](../images/many-to-many-relationships/all-vs-any.png)

*Any returns four kurtas while all returns two.*

Any needs DISTINCT because a product with both tags matches twice. All groups the matches per product and keeps those that matched every tag. The number in HAVING must equal the count of tags in the list. Textbooks call this relational division.

A common first try is `WHERE t.name = 'cotton' AND t.name = 'blue'`. It returns nothing because each junction row holds one tag. To leave out a tag use NOT EXISTS.

---

## 8. Index Both Foreign Key Columns

Queries arrive from both sides so both columns need an index. The composite key covers only one of them.

A key on product_id plus tag_id is sorted by product first. It cannot help a search by tag alone just as a phone book sorted by surname cannot find everyone named Priya.

```sql
EXPLAIN QUERY PLAN SELECT product_id FROM product_tags WHERE tag_id = 4;

SCAN product_tags

CREATE INDEX idx_product_tags_tag ON product_tags(tag_id, product_id);

SEARCH product_tags USING COVERING INDEX idx_product_tags_tag (tag_id=?)
```

Index the reverse pair rather than tag_id alone so the query reads only the index. Most databases will not add it for you.

> **Golden Rule**
> 
> Give every junction two indexes. The key serves one direction and a reverse index on the same two columns serves the other.

---

## 9. Self Referencing Many to Many

Sometimes both sides are the same table. A user follows many users and has many followers. A course needs other courses first. Both foreign keys of the junction then point at one table.

```sql
CREATE TABLE follows (
  follower_id INTEGER NOT NULL REFERENCES users(id),
  followee_id INTEGER NOT NULL REFERENCES users(id),
  PRIMARY KEY (follower_id, followee_id),
  CHECK (follower_id <> followee_id)
);

CREATE INDEX idx_follows_followee ON follows(followee_id, follower_id);

SELECT a.followee_id AS friend
FROM follows a
JOIN follows b ON b.follower_id = a.followee_id
              AND b.followee_id = a.follower_id
WHERE a.follower_id = 7;
```

![Rows of follows: 7 and 9 follow each other so they are friends. 12 has not followed 7 back. A row where 7 follows 7 is refused by the CHECK](../images/many-to-many-relationships/self.png)

*One table holds both directions of following.*

Follows is directed. A friendship is mutual so store each pair once with `CHECK (user_a < user_b)` and the reverse copy cannot sneak in. Or store both directions in one transaction for simpler queries and twice the rows.

---

## 10. A Real Story: The Batch That Looked Full

Chidambaram in Cuddalore district is home to the Nataraja temple. Around Maha Shivaratri each year dancers from across India perform there at the Natyanjali festival.

A music and dance school in the town teaches about 340 students in 18 batches. Founder Kalaiselvi Hariharan runs Bharatanatyam and Carnatic vocal and veena classes. She caps every dance batch at 20 because her hall floor holds no more. Developer Sudharsan Mathivanan built the admission app the front desk uses on a tablet.

He put an enrollments table between students and batches. Each row had its own id and a joined date and a monthly fee. The pair had no UNIQUE rule because nobody thought it could repeat.

The desk sat in a corner with a weak signal. When a save hung the staff tapped Save again and the app also retried on its own. In the June rush the beginners Bharatanatyam batch showed 20 of 20 and the desk turned away 11 children.

Two weeks later one of those mothers walked past the hall on a Saturday. She counted 14 girls on the floor and asked Kalaiselvi why her daughter could not join. The same week 37 families complained that their fee reminder listed one batch twice.

![A weak signal made the desk tap Save twice and one girl in one batch became two rows. The beginners batch counted 20 with only 14 real girls so 11 children were turned away](../images/many-to-many-relationships/story.png)

*A missing unique pair filled a half empty hall.*

Sudharsan found the repeats in minutes. Cleaning them took care because payments pointed at enrollment ids.

> 💡 **Step by Step**
> 
> - A GROUP BY on the pair with HAVING COUNT(*) above 1 found 41 extra rows.
> - For each pair he kept the oldest row and moved payments from the extra rows onto it.
> - He deleted the 41 extra rows and added UNIQUE on student_id and batch_id.
> - Saves now used ON CONFLICT DO NOTHING so a second tap changed nothing.
> - He added a reverse index on batch_id and student_id for the strength screen.

The beginners batch went back to 14 of 20. Kalaiselvi called the eleven families and six girls joined the next Monday.

---

## 11. Build an Admission Book in SQLite

This demo saves 108 enrollments for 80 students in six batches from a tablet that sometimes saves twice. It compares junctions with and without a unique pair and runs each query from this lesson.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
  PRAGMA foreign_keys = ON;
  CREATE TABLE students (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL
  );
  CREATE TABLE batches (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    capacity INTEGER NOT NULL,
    monthly_fee INTEGER NOT NULL
  );
  CREATE TABLE students_one_fk (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    phone TEXT NOT NULL,
    batch_id INTEGER REFERENCES batches(id)
  );
  CREATE TABLE enrollments_old (
    id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    batch_id INTEGER NOT NULL REFERENCES batches(id),
    joined_on TEXT NOT NULL
  );
  CREATE TABLE enrollments (
    id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    batch_id INTEGER NOT NULL REFERENCES batches(id) ON DELETE RESTRICT,
    joined_on TEXT NOT NULL,
    monthly_fee INTEGER NOT NULL CHECK (monthly_fee > 0),
    UNIQUE (student_id, batch_id)
  );
  CREATE TABLE fee_payments (
    id INTEGER PRIMARY KEY,
    enrollment_id INTEGER NOT NULL REFERENCES enrollments(id) ON DELETE CASCADE,
    month TEXT NOT NULL,
    amount INTEGER NOT NULL,
    UNIQUE (enrollment_id, month)
  );
  CREATE TABLE prerequisites (
    batch_id INTEGER NOT NULL REFERENCES batches(id),
    needs_batch_id INTEGER NOT NULL REFERENCES batches(id),
    PRIMARY KEY (batch_id, needs_batch_id),
    CHECK (batch_id <> needs_batch_id)
  );

  INSERT INTO batches VALUES
    (1, 'Bharatanatyam Beginners', 20, 1500), (2, 'Bharatanatyam Juniors', 20, 1800),
    (3, 'Vocal Level 1', 30, 1200), (4, 'Vocal Level 2', 30, 1400),
    (5, 'Veena Level 1', 12, 2000), (6, 'Veena Level 2', 12, 2200);
`);

const run = (label, sql) => {
  try {
    db.prepare(sql).run();
    console.log(`  ${label}: saved`);
  } catch (err) {
    console.log(`  ${label}: refused (${err.message})`);
  }
};
const one = (sql, ...params) => db.prepare(sql).get(...params);
const list = (names) => (names.length > 1 ? `${names.slice(0, -1).join(", ")} and ${names.at(-1)}` : names[0]);

console.log("one batch_id column on students");
db.exec(`INSERT INTO students_one_fk (name, phone, batch_id) VALUES
  ('Student 040', '94430 00111', 1), ('Student 040', '94430 00111', 3), ('Student 040', '94430 00111', 5)`);
console.log(`  Student 040 in 3 batches needs ${one("SELECT COUNT(*) AS n FROM students_one_fk WHERE name = 'Student 040'").n} rows`);
db.exec("UPDATE students_one_fk SET phone = '94430 00222' WHERE id = 1");
console.log(`  after a phone change on one row: ${one("SELECT COUNT(DISTINCT phone) AS n FROM students_one_fk WHERE name = 'Student 040'").n} different phones for one girl`);
console.log("");

const plan = [];
for (let s = 1; s <= 80; s++) {
  const picks = [s % 16 === 0 ? 4 : s % 4 === 0 ? 1 : s % 4 === 2 ? 2 : s % 4 === 1 ? 3 : 4];
  if (s % 10 === 0) picks.push(3);
  if (s % 7 === 0) picks.push(5);
  if (s % 9 === 4) picks.push(6);
  for (const b of picks) plan.push([s, b]);
}

const addStudent = db.prepare("INSERT INTO students VALUES (?, ?)");
const saveOld = db.prepare("INSERT INTO enrollments_old (student_id, batch_id, joined_on) VALUES (?, ?, '2026-06-02')");
const saveNew = db.prepare(`INSERT INTO enrollments (student_id, batch_id, joined_on, monthly_fee)
  SELECT ?, id, '2026-06-02', monthly_fee FROM batches WHERE id = ?
  ON CONFLICT (student_id, batch_id) DO NOTHING`);
let ignored = 0;
db.exec("BEGIN");
for (let s = 1; s <= 80; s++) addStudent.run(s, `Student ${String(s).padStart(3, "0")}`);
plan.forEach(([s, b], k) => {
  const slowSignal = k % 7 === 3 || (b === 1 && s % 12 === 0);
  for (let t = 0; t < (slowSignal ? 2 : 1); t++) {
    saveOld.run(s, b);
    if (saveNew.run(s, b).changes === 0) ignored++;
  }
});
db.exec("COMMIT");

console.log(`saving ${plan.length} enrollments from a tablet that retries`);
console.log(`  enrollments_old rows: ${one("SELECT COUNT(*) AS n FROM enrollments_old").n}`);
console.log(`  pairs saved twice: ${one("SELECT COUNT(*) AS n FROM (SELECT 1 FROM enrollments_old GROUP BY student_id, batch_id HAVING COUNT(*) > 1)").n}`);
console.log(`  enrollments rows: ${one("SELECT COUNT(*) AS n FROM enrollments").n} with ${ignored} repeats ignored by ON CONFLICT`);
run("plain INSERT of a repeat", "INSERT INTO enrollments (student_id, batch_id, joined_on, monthly_fee) VALUES (40, 1, '2026-06-09', 1500)");
console.log("");

console.log("batch strength against capacity");
for (const r of db.prepare(`SELECT b.name, b.capacity,
    (SELECT COUNT(*) FROM enrollments_old o WHERE o.batch_id = b.id) AS old,
    (SELECT COUNT(*) FROM enrollments e WHERE e.batch_id = b.id) AS real
  FROM batches b ORDER BY b.id`).all()) {
  const flag = r.old >= r.capacity ? " shown as FULL" : "";
  console.log(`  ${r.name}: old ${r.old} and real ${r.real} of ${r.capacity}${flag}`);
}
const billOld = one("SELECT SUM(b.monthly_fee) AS t FROM enrollments_old o JOIN batches b ON b.id = o.batch_id").t;
const billNew = one("SELECT SUM(monthly_fee) AS t FROM enrollments").t;
console.log(`  June fees billed from old rows: ₹${billOld.toLocaleString("en-IN")}`);
console.log(`  June fees billed from enrollments: ₹${billNew.toLocaleString("en-IN")}`);
console.log("");

console.log("reading both directions");
const of40 = db.prepare(`SELECT b.name FROM enrollments e JOIN batches b ON b.id = e.batch_id
  WHERE e.student_id = 40 ORDER BY b.id`).all().map((r) => r.name);
console.log(`  batches of Student 040: ${list(of40)}`);
const inVeena2 = db.prepare(`SELECT s.name FROM enrollments e JOIN students s ON s.id = e.student_id
  WHERE e.batch_id = 6 ORDER BY s.id`).all().map((r) => r.name.slice(8));
console.log(`  students in Veena Level 2: ${inVeena2.length} (numbers ${list(inVeena2)})`);
console.log("");

console.log("any or all of Vocal Level 1 and Veena Level 1");
console.log(`  IN without DISTINCT: ${one("SELECT COUNT(*) AS n FROM enrollments WHERE batch_id IN (3, 5)").n} rows`);
console.log(`  any with DISTINCT: ${one("SELECT COUNT(DISTINCT student_id) AS n FROM enrollments WHERE batch_id IN (3, 5)").n} students`);
console.log(`  AND on one column: ${one("SELECT COUNT(*) AS n FROM enrollments WHERE batch_id = 3 AND batch_id = 5").n} students`);
const both = db.prepare(`SELECT s.name FROM enrollments e JOIN students s ON s.id = e.student_id
  WHERE e.batch_id IN (3, 5) GROUP BY s.id HAVING COUNT(DISTINCT e.batch_id) = 2 ORDER BY s.id`).all().map((r) => r.name);
console.log(`  all with HAVING: ${both.length} students (${list(both)})`);
console.log("");

console.log("index plans on enrollments");
const explain = (sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).join(" / ");
console.log(`  batches of one student: ${explain("SELECT batch_id FROM enrollments WHERE student_id = 40")}`);
console.log(`  students of one batch before: ${explain("SELECT student_id FROM enrollments WHERE batch_id = 6")}`);
db.exec("CREATE INDEX idx_enrollments_batch ON enrollments(batch_id, student_id)");
console.log(`  students of one batch after: ${explain("SELECT student_id FROM enrollments WHERE batch_id = 6")}`);
console.log("");

console.log("the junction as an entity with its own id");
db.exec(`INSERT INTO fee_payments (enrollment_id, month, amount)
  SELECT id, '2026-06', monthly_fee FROM enrollments WHERE student_id IN (7, 14, 40)`);
console.log(`  June payments linked by enrollment id: ${one("SELECT COUNT(*) AS n FROM fee_payments").n}`);
run("payment for enrollment 9999", "INSERT INTO fee_payments (enrollment_id, month, amount) VALUES (9999, '2026-06', 1500)");
run("second June payment for one enrollment", "INSERT INTO fee_payments (enrollment_id, month, amount) SELECT enrollment_id, '2026-06', 1500 FROM fee_payments ORDER BY id LIMIT 1");
console.log("");

console.log("prerequisites as a self referencing many to many");
db.exec("INSERT INTO prerequisites VALUES (2, 1), (4, 3), (6, 5), (6, 3)");
for (const r of db.prepare(`SELECT b.name AS batch, GROUP_CONCAT(n.name, ' and ') AS needs
  FROM prerequisites p JOIN batches b ON b.id = p.batch_id JOIN batches n ON n.id = p.needs_batch_id
  GROUP BY b.id ORDER BY b.id`).all()) {
  console.log(`  ${r.batch} needs ${r.needs}`);
}
const opens = db.prepare(`SELECT b.name FROM prerequisites p JOIN batches b ON b.id = p.batch_id
  WHERE p.needs_batch_id = 3 ORDER BY b.id`).all().map((r) => r.name);
console.log(`  Vocal Level 1 opens the way to ${list(opens)}`);
run("Veena Level 1 as its own prerequisite", "INSERT INTO prerequisites VALUES (5, 5)");
run("the same prerequisite twice", "INSERT INTO prerequisites VALUES (2, 1)");
console.log("");

console.log("removing rows on either side");
const before = one("SELECT COUNT(*) AS n FROM enrollments WHERE student_id = 7").n;
db.exec("DELETE FROM students WHERE id = 7");
console.log(`  Student 007 removed: enrollments ${before} before and ${one("SELECT COUNT(*) AS n FROM enrollments WHERE student_id = 7").n} after`);
run("remove Veena Level 2 while students are in it", "DELETE FROM batches WHERE id = 6");
```

Save the file as many_to_many.mjs and run `node many_to_many.mjs` in a terminal.

```plaintext
one batch_id column on students
  Student 040 in 3 batches needs 3 rows
  after a phone change on one row: 2 different phones for one girl

saving 108 enrollments from a tablet that retries
  enrollments_old rows: 127
  pairs saved twice: 19
  enrollments rows: 108 with 19 repeats ignored by ON CONFLICT
  plain INSERT of a repeat: refused (UNIQUE constraint failed: enrollments.student_id, enrollments.batch_id)

batch strength against capacity
  Bharatanatyam Beginners: old 23 and real 15 of 20 shown as FULL
  Bharatanatyam Juniors: old 24 and real 20 of 20 shown as FULL
  Vocal Level 1: old 32 and real 28 of 30 shown as FULL
  Vocal Level 2: old 26 and real 25 of 30
  Veena Level 1: old 12 and real 11 of 12 shown as FULL
  Veena Level 2: old 10 and real 9 of 12
  June fees billed from old rows: ₹1,98,500
  June fees billed from enrollments: ₹1,68,900

reading both directions
  batches of Student 040: Bharatanatyam Beginners, Vocal Level 1 and Veena Level 2
  students in Veena Level 2: 9 (numbers 004, 013, 022, 031, 040, 049, 058, 067 and 076)

any or all of Vocal Level 1 and Veena Level 1
  IN without DISTINCT: 39 rows
  any with DISTINCT: 35 students
  AND on one column: 0 students
  all with HAVING: 4 students (Student 021, Student 049, Student 070 and Student 077)

index plans on enrollments
  batches of one student: SEARCH enrollments USING COVERING INDEX sqlite_autoindex_enrollments_1 (student_id=?)
  students of one batch before: SCAN enrollments USING COVERING INDEX sqlite_autoindex_enrollments_1
  students of one batch after: SEARCH enrollments USING COVERING INDEX idx_enrollments_batch (batch_id=?)

the junction as an entity with its own id
  June payments linked by enrollment id: 7
  payment for enrollment 9999: refused (FOREIGN KEY constraint failed)
  second June payment for one enrollment: refused (UNIQUE constraint failed: fee_payments.enrollment_id, fee_payments.month)

prerequisites as a self referencing many to many
  Bharatanatyam Juniors needs Bharatanatyam Beginners
  Vocal Level 2 needs Vocal Level 1
  Veena Level 2 needs Veena Level 1 and Vocal Level 1
  Vocal Level 1 opens the way to Vocal Level 2 and Veena Level 2
  Veena Level 1 as its own prerequisite: refused (CHECK constraint failed: batch_id <> needs_batch_id)
  the same prerequisite twice: refused (UNIQUE constraint failed: prerequisites.batch_id, prerequisites.needs_batch_id)

removing rows on either side
  Student 007 removed: enrollments 2 before and 0 after
  remove Veena Level 2 while students are in it: refused (FOREIGN KEY constraint failed)
```

Here is what each part of the code does.

1. **students_one_fk.** The shortcut that repeats a student for every batch.
2. **enrollments_old.** A junction with its own id and no rule on the pair.
3. **enrollments.** The fixed junction with a UNIQUE pair.
4. **fee_payments.** Points at an enrollment id with one payment a month.
5. **prerequisites.** A self referencing junction whose CHECK stops a batch needing itself.
6. **slowSignal.** Picks the saves sent twice. ON CONFLICT DO NOTHING ignores each repeat.

The old table shows four batches as full while only Bharatanatyam Juniors really is. June fees come out ₹29,600 too high. The pair index serves student lookups and the reverse index turns the batch side from SCAN to SEARCH.

Try these changes yourself.

1. Drop the UNIQUE pair from enrollments and run the demo again.
2. List students in Vocal Level 1 who are not in Veena Level 1 using NOT EXISTS.
3. Add a batch with no students and confirm the LEFT JOIN count shows 0.

---

## 12. Common Mistakes

These mistakes turn up in first schemas and in old production code.

- Putting one side's id on the other table and repeating rows.
- Adding a numbered column for each extra batch.
- Leaving the junction with no key on the pair or dropping it after adding an id.
- Indexing only the first column of the key so one direction scans.
- Writing AND on one column to find items with every tag.
- Forcing a unique pair where the pair can really repeat.

---

## 13. Interview Questions

These come up in DBMS rounds and schema design rounds.

| Question | Short Answer |
|---|---|
| How do you store a many to many relationship? | A junction table with a foreign key to each side. |
| Why can one foreign key not hold it? | A column holds a single value and both sides need many. |
| What is the primary key of a junction table? | The two foreign keys together or an own id with a UNIQUE pair. |
| Where do grade or quantity go? | On the junction row because they describe the pair. |
| When does a junction need its own id? | When other tables reference it or the pair can repeat. |
| How do you find products with all of a set of tags? | Filter with IN and GROUP BY product with HAVING COUNT(DISTINCT tag) equal to the list size. |
| Which indexes does a junction need? | The key on both columns and a reverse index on the same two. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Many to many means both sides can have many and needs a third table.
- The junction points at both parents and has a key on the pair.
- Data about the pair lives on the junction row.
- A junction that others point at gets its own id and keeps the pair UNIQUE.
- Any uses DISTINCT and all uses GROUP BY with HAVING.
- Index both directions and use a CHECK when a table links to itself.

The next lesson **Cardinality** puts exact minimum and maximum numbers on both ends of every link.
