# Relational Database Concepts

*Database Design › Database Fundamentals*

Source: https://algorithmxlr8.io/database-design/relational-database-concepts

The relational model is the base of almost every serious database course and every database interview. It describes data as tables made of rows and columns. It names special columns called keys that identify rows and link tables. It also sets a few integrity rules that keep the data trustworthy. Learn these ideas well because every later lesson on modelling and normalization and indexing builds on them.

![A students table with columns reg_no and name and father_name and branch. Two rows hold GY2026101 Rahul Kumar Suresh Prasad CSE and GY2026187 Rahul Kumar Suresh Prasad Civil. Each column is an attribute and each row is a tuple](../images/relational-database-concepts/overview.png)

*Two students with the same name are told apart only by the key.*

This lesson covers the formal words for tables and their parts and every kind of key. You will learn how NULL behaves and the integrity rules that a relational database enforces. A real story from a college in Gaya shows what happens when a name is used as a key. Then you will run a demo that puts each concept to work in a real SQLite database.

---

## 1. Understanding the Words

Relational databases have formal names for everyday table parts. Interviews use both sets of words.

| Formal Term | Everyday Term | Meaning |
|---|---|---|
| Relation | Table | A set of rows that share the same columns |
| Tuple | Row or record | One entry in the table |
| Attribute | Column or field | One property that every row has |
| Domain | Allowed values | The set of values an attribute may take such as 0 to 100 |
| Degree | Column count | How many attributes the relation has |
| Cardinality | Row count | How many tuples the relation holds right now |
| Schema | Table design | The names and types and rules of the columns |
| Instance | Current data | The rows stored at one moment |

Cardinality has a second meaning in data modelling where it describes how many rows of one table relate to another. Module 2 covers that meaning.

> 💡 **Think of It Like This**
> 
> Think about the reservation chart pasted on a train coach before departure. It is a table. Every line is one passenger and every column is a property like name and age and berth.
> 
> Two passengers can share the same name. So the railway never identifies you by name. It uses the PNR and berth number. The coach and berth together are also unique because no two people get the same berth.
> 
> **The chart is a relation. Each line is a tuple and each column is an attribute. The PNR is a primary key. Coach plus berth is a candidate key spanning two columns. The PNR printed on your ticket points back to the booking like a foreign key.**

---

## 2. Every Kind of Key

A key is a column or a group of columns that uniquely identifies a row. There are several kinds and interviews love to test the differences.

![Super keys are any set of columns that is unique. Candidate keys are the smallest unique sets. From the candidates you choose one primary key and the rest become alternate keys](../images/relational-database-concepts/keys.png)

*Each level is a smaller and stricter set of keys.*

| Key | Meaning | Example in a Students Table |
|---|---|---|
| Super key | Any set of columns whose values are unique for every row | reg_no plus name |
| Candidate key | A super key with no extra columns | reg_no on its own |
| Primary key | The candidate key chosen to identify rows | id |
| Alternate key | A candidate key that was not chosen as primary | reg_no |
| Composite key | A key made of two or more columns | student_id plus subject plus semester in marks |
| Foreign key | A column that refers to the primary key of another table | student_id in marks |
| Natural key | A key that comes from real world data | Aadhaar number or reg_no |
| Surrogate key | A key made up by the database with no meaning | An auto increment id |

Many teams use a surrogate id as the primary key and keep the natural key as a UNIQUE column. Real world values can change or be typed wrong. A surrogate id never needs to change.

---

## 3. Linking Tables With Foreign Keys

Relations become useful when they point to each other. A foreign key stores the primary key of a row in another table.

![The marks table with student_id and subject and semester and score points to the students table with id and reg_no and name. The primary key of marks is student_id plus subject plus semester](../images/relational-database-concepts/foreign-key.png)

*Marks point to students and a composite key stops duplicate entries.*

```sql
CREATE TABLE marks (
  student_id INTEGER NOT NULL REFERENCES students(id),
  subject    TEXT    NOT NULL,
  semester   INTEGER NOT NULL,
  score      INTEGER NOT NULL CHECK (score BETWEEN 0 AND 100),
  PRIMARY KEY (student_id, subject, semester)
);
```

The composite primary key means one student can have only one Maths mark per semester. The foreign key means a mark cannot exist for a student who is not in the students table.

---

## 4. NULL Means Unknown

NULL is not zero and not an empty string. It means the value is missing or unknown.

- Any comparison with NULL gives NULL rather than a yes or a no. Even NULL = NULL is unknown.
- A WHERE clause keeps only rows where the condition holds. So `WHERE phone = NULL` never matches a row.
- Use `IS NULL` and `IS NOT NULL` to test for missing values.
- Most aggregate functions such as SUM and AVG skip NULL values.
- Mark a column NOT NULL whenever a missing value would be a bug.

> **Golden Rule**
> 
> Decide for every column whether it may be unknown. If it must always be known then add NOT NULL on day one.

---

## 5. The Integrity Rules

A relational database protects data with three families of rules.

| Rule | What It Says | How SQL Enforces It |
|---|---|---|
| Entity integrity | Every row has a primary key and it is never NULL | PRIMARY KEY |
| Referential integrity | A foreign key must match an existing row or be NULL | REFERENCES |
| Domain integrity | Each value must be valid for its column | Types and NOT NULL and CHECK and UNIQUE |

These rules live inside the database. Every app and script and admin tool that writes data must obey them. That is far safer than repeating the checks in each program.

---

## 6. A Real Story: Two Rahul Kumars

Gaya in Bihar has several colleges with thousands of students in each batch. Common names repeat often.

A degree college in Gaya ran its exam results on a small database built years ago. Principal Dr Sunita Sinha trusted it because it had worked for a decade. The marks table identified a student by name and father name together. Nobody had thought two students could share both.

Then two students named Rahul Kumar joined the same batch. Both fathers were named Suresh Prasad. One Rahul topped Maths with 78. The other scored 31. The system saw one student and kept overwriting one record with the other's marks. The topper received a backlog notice and the other Rahul was shown as passed.

![Two students named Rahul Kumar have the same father name. Those two names together were used as the key. Both sets of marks land on one record and the topper gets a backlog notice](../images/relational-database-concepts/mixup.png)

*A natural key that was not really unique.*

The family came to the college with the answer sheet. Developer Abhishek Ranjan was asked to fix the system before the next result.

> 💡 **Step by Step**
> 
> - He added a surrogate id as the primary key of the students table.
> - He made the university registration number a UNIQUE alternate key.
> - The marks table now stored student_id as a foreign key instead of the name.
> - He gave marks a composite primary key of student_id and subject and semester.
> - He added a CHECK rule so scores stayed between 0 and 100.
> - Result sheets now printed the registration number next to every name.

The next results went out with both Rahuls on separate lines. The college found three more pairs of matching names and every one of them was now kept apart.

---

## 7. Put Every Concept to Work in SQLite

This demo builds the students and marks tables from the story. It prints the degree and cardinality and tries four bad inserts. Then it shows how NULL behaves and joins marks to the right student.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
  PRAGMA foreign_keys = ON;
  CREATE TABLE students (
    id INTEGER PRIMARY KEY,
    reg_no TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    father_name TEXT NOT NULL,
    phone TEXT
  );
  CREATE TABLE marks (
    student_id INTEGER NOT NULL REFERENCES students(id),
    subject TEXT NOT NULL,
    semester INTEGER NOT NULL,
    score INTEGER NOT NULL CHECK (score BETWEEN 0 AND 100),
    PRIMARY KEY (student_id, subject, semester)
  );
  INSERT INTO students (reg_no, name, father_name, phone) VALUES
    ('GY2026101', 'Rahul Kumar', 'Suresh Prasad', '9800000011'),
    ('GY2026187', 'Rahul Kumar', 'Suresh Prasad', NULL);
  INSERT INTO marks VALUES (1, 'Maths', 3, 78), (2, 'Maths', 3, 31);
`);

const run = (label, sql) => {
  try {
    db.exec(sql);
    console.log(`${label}: saved`);
  } catch (err) {
    console.log(`${label}: refused (${err.message})`);
  }
};

const columns = db.prepare("SELECT COUNT(*) AS n FROM pragma_table_info('students')").get().n;
const rows = db.prepare("SELECT COUNT(*) AS n FROM students").get().n;
console.log(`students table: degree ${columns} columns and cardinality ${rows} rows`);
for (const s of db.prepare("SELECT id, reg_no, name FROM students").all()) console.log(`  id ${s.id}  ${s.reg_no}  ${s.name}`);
console.log("");

run("same registration number again", "INSERT INTO students (reg_no, name, father_name) VALUES ('GY2026101', 'Amit Singh', 'Ravi Singh')");
run("Maths semester 3 again for id 1", "INSERT INTO marks VALUES (1, 'Maths', 3, 90)");
run("marks for student id 9", "INSERT INTO marks VALUES (9, 'Maths', 3, 60)");
run("score of 140", "INSERT INTO marks VALUES (1, 'Physics', 3, 140)");
console.log("");

console.log(`NULL = NULL gives: ${db.prepare("SELECT NULL = NULL AS r").get().r}`);
console.log(`rows WHERE phone = NULL: ${db.prepare("SELECT COUNT(*) AS n FROM students WHERE phone = NULL").get().n}`);
console.log(`rows WHERE phone IS NULL: ${db.prepare("SELECT COUNT(*) AS n FROM students WHERE phone IS NULL").get().n}`);
console.log("");

console.log("marks joined to the right student:");
for (const r of db.prepare("SELECT s.reg_no, s.name, m.subject, m.score FROM marks m JOIN students s ON s.id = m.student_id").all()) {
  console.log(`  ${r.reg_no}  ${r.name}  ${r.subject}  ${r.score}`);
}
```

Save the file as relational_concepts.mjs and run `node relational_concepts.mjs` in a terminal.

```plaintext
students table: degree 5 columns and cardinality 2 rows
  id 1  GY2026101  Rahul Kumar
  id 2  GY2026187  Rahul Kumar

same registration number again: refused (UNIQUE constraint failed: students.reg_no)
Maths semester 3 again for id 1: refused (UNIQUE constraint failed: marks.student_id, marks.subject, marks.semester)
marks for student id 9: refused (FOREIGN KEY constraint failed)
score of 140: refused (CHECK constraint failed: score BETWEEN 0 AND 100)

NULL = NULL gives: null
rows WHERE phone = NULL: 0
rows WHERE phone IS NULL: 1

marks joined to the right student:
  GY2026101  Rahul Kumar  Maths  78
  GY2026187  Rahul Kumar  Maths  31
```

Here is what each part of the code does.

1. **students.** A surrogate id as primary key and reg_no kept unique. Phone may be NULL.
2. **marks.** A foreign key to students and a composite primary key and a CHECK on the score.
3. **The degree and cardinality line.** Counts the columns and the rows of the students table.
4. **run.** Tries one statement and prints whether the database saved it or refused it.
5. **The NULL lines.** Show that equals never matches NULL while IS NULL does.
6. **The join.** Lists each mark next to the right registration number.

Two students who share both names live side by side without trouble because the key tells them apart. All four bad inserts are refused and each refusal names the rule that stopped it.

Try these changes yourself.

1. Make name plus father_name the primary key and try to insert both Rahuls.
2. Add a branch column with a CHECK that allows only CSE and Civil and ECE.
3. Find students with no phone using both = NULL and IS NULL and compare the counts.

---

## 8. Common Mistakes

These mistakes come up in projects and interviews alike.

- Using a person's name as a key.
- Leaving the primary key out of a table because the data looked unique.
- Writing = NULL in a WHERE clause instead of IS NULL.
- Storing a name in a child table instead of the parent's key.
- Mixing up candidate keys with the primary key.
- Allowing NULL in columns that must always have a value.

---

## 9. Interview Questions

These questions are asked in almost every DBMS interview round.

| Question | Short Answer |
|---|---|
| What are a relation and a tuple and an attribute? | A relation is a table. A tuple is a row. An attribute is a column. |
| What is the difference between degree and cardinality? | Degree is the number of columns. Cardinality is the number of rows. |
| What is a candidate key? | A minimal set of columns that uniquely identifies every row. |
| What is the difference between a primary key and a unique key? | A table has one primary key and it cannot be NULL. It can have many unique keys. |
| What is a composite key? | One key formed from several columns at once. |
| What is a surrogate key? | A meaningless id made up by the database such as an auto increment number. |
| Why does WHERE x = NULL return no rows? | Comparisons with NULL give unknown. Use IS NULL instead. |
| Name the three integrity rules. | Entity integrity and referential integrity and domain integrity. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- A relation is a table of tuples with attributes from fixed domains.
- Degree counts columns and cardinality counts rows.
- Super keys contain candidate keys and one candidate becomes the primary key.
- Foreign keys link tables and composite keys span several columns.
- NULL means unknown so test it with IS NULL.
- Entity and referential and domain integrity keep data trustworthy.

The next lesson **Database Architecture** opens the database itself and shows how a query travels from your app to the disk.
