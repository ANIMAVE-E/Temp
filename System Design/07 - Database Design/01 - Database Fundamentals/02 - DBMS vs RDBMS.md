# DBMS vs RDBMS

*Database Design › Database Fundamentals*

Source: https://algorithmxlr8.io/database-design/dbms-vs-rdbms

Students often treat DBMS and RDBMS as two names for the same thing. They are related but not the same. A **DBMS** is any software that stores and manages data. An **RDBMS** is one kind of DBMS that stores data in tables and links those tables with keys. Every RDBMS is a DBMS but many popular DBMS products are not relational at all. The difference decides who protects your data from mistakes. Either the database does it for you or your application code has to.

![DBMS means any software that manages stored data. Under it sit RDBMS with tables and keys and document stores with JSON like records and key value stores for fast lookups and hierarchical systems with a tree of records](../images/dbms-vs-rdbms/overview.png)

*RDBMS is one family inside the bigger DBMS world.*

This lesson explains what each term means and what the relational model adds. You will see the classic comparison table that interviews ask for and where that table is out of date. A real story from a coaching institute in Sikar shows the cost of having no relationships enforced. Then you will run a demo where a relational database refuses bad data that a plain store accepts.

---

## 1. Understanding the Words

Learn these terms before the comparison.

- **DBMS:** Database Management System. Software that stores data and lets programs read and change it safely.
- **RDBMS:** Relational DBMS. A DBMS that follows the relational model with tables and keys and SQL.
- **Relational model:** The idea from E. F. Codd at IBM in 1970 that data should live in tables linked by shared values.
- **Table:** A set of rows that all have the same columns. Also called a relation.
- **Primary key:** A column whose value is unique for every row such as a roll number.
- **Foreign key:** A column that points to the primary key of another table. It links the two tables.
- **SQL:** Structured Query Language. The standard language for asking an RDBMS questions.
- **Constraint:** A rule the database enforces such as amount must be more than zero.

> 💡 **Think of It Like This**
> 
> Think about two schools keeping records. The first school office keeps papers in whatever form is handy. Some are in folders and some in boxes. A fee slip might say Ananya or A. Sharma or roll 101. Nobody checks that the student actually exists.
> 
> The second school keeps a bound admission register with fixed columns for every student. Every fee receipt must quote a roll number from that register. The clerk refuses a receipt for a roll number that is not there. A student cannot be struck off while her fee receipts are still open.
> 
> **Both offices manage records so both are like a DBMS. Only the second one is like an RDBMS. The register is a table and the roll number is a key. The clerk who refuses bad receipts is the database enforcing relationships.**

---

## 2. What a DBMS Does

Any DBMS takes care of a common set of jobs so your application does not have to.

- It stores data on disk in its own efficient format.
- It lets programs add and read and change and remove data through a query language or an API.
- It lets many users work at the same time without corrupting the data.
- It controls who can read or change what.
- It recovers to a safe state after a crash and supports backups.

Older systems from the 1960s stored data as a tree of records or a network of linked records. Modern NoSQL systems store documents or key value pairs or graphs. All of these are DBMS. They differ in how they shape the data and how much checking they do for you.

---

## 3. What the Relational Model Adds

An RDBMS stores every piece of data in tables. Tables are linked through keys and the database itself checks those links.

![The students table holds 101 Ananya JEE and 102 Rohan NEET. The fees table holds receipt 9001 for roll 101 and 9003 for roll 102 and points to students. One query joins both tables by roll number](../images/dbms-vs-rdbms/relational.png)

*Every fee row points to a student row through the roll number.*

Here is how those two tables look in SQL.

```sql
CREATE TABLE students (
  roll  INTEGER PRIMARY KEY,
  name  TEXT NOT NULL,
  batch TEXT NOT NULL
);

CREATE TABLE fees (
  receipt INTEGER PRIMARY KEY,
  roll    INTEGER NOT NULL REFERENCES students(roll),
  amount  INTEGER NOT NULL CHECK (amount > 0)
);
```

The REFERENCES part is a foreign key. From now on the database checks every new fee. A fee for a roll number that does not exist is refused before it is saved.

![A request to insert a fee for roll 999 reaches the database. It checks whether student 999 exists. If not the insert is refused. If yes the fee is saved](../images/dbms-vs-rdbms/guard.png)

*The database checks the link so your code does not have to.*

On top of keys an RDBMS gives you SQL for joining tables and ACID transactions. A transaction means a group of changes either all happen or none happen. Module 9 covers transactions in depth.

---

## 4. DBMS and RDBMS Side by Side

Many college syllabi and interviews ask for this table. The left column describes older or simpler systems.

| Point | DBMS in General | RDBMS |
|---|---|---|
| How data is stored | Files or trees or documents or key value pairs | Tables of rows and columns |
| Relationships | Kept by application code if at all | Foreign keys enforced by the database |
| Rules on data | Few or none | Constraints such as NOT NULL and UNIQUE and CHECK |
| Duplicate data | Common | Reduced through normalization |
| Query language | Varies by product | SQL |
| Transactions | Varies by product | Full ACID transactions |
| Examples | Old file systems and IBM IMS and many NoSQL stores | MySQL and PostgreSQL and Oracle and SQL Server and SQLite |

Older textbooks add two more rows. They say a DBMS supports a single user and handles small data while an RDBMS supports many users and large data. That was true of 1980s desktop tools. It is not true today. MongoDB and Cassandra are not relational yet they serve millions of users. Say this in an interview and you will stand out.

- **Use an RDBMS When**: Your data has clear relationships like students and fees and orders. Correctness matters more than raw write speed. You need joins and transactions.
- **Consider Another DBMS When**: Records have very different shapes. You need simple lookups at huge scale. Relationships are few or are checked in other ways.

> **Golden Rule**
> 
> The real difference is who guards the relationships. An RDBMS guards them in the database. Most other systems leave that job to your code.

---

## 5. A Real Story: The Ghost Students of Sikar

Sikar in Rajasthan has grown into a big coaching town where thousands of students prepare for JEE and NEET.

A coaching institute there ran its admissions and fees and hostel rooms on a document database. Director Neha Agarwal liked how fast the first version was built. Each student was one document. Fee receipts and hostel bookings were separate documents that stored the roll number as plain text.

Nothing linked them for real. When a student left mid year the office deleted the student document. Her fee and hostel records stayed behind. Some receipts had typos in the roll number and pointed to no student at all.

At the end of the year the accounts team pulled the dues report. It listed dues of ₹6.4 lakh that nobody could collect. Many lines belonged to students who no longer existed. The hostel also showed rooms as booked by students who had left months ago.

![A student leaves and the record is deleted. Her fee and hostel records stay behind. Reports count ghost students and the dues list shows 6.4 lakh rupees too much](../images/dbms-vs-rdbms/orphans.png)

*Nothing stopped the delete so the related records became orphans.*

Developer Vikram Saini spent two weeks cleaning the data by hand. Then he moved the core records to PostgreSQL.

> 💡 **Step by Step**
> 
> - He made students and fees and hostel bookings separate tables.
> - Fees and bookings got a foreign key to the student roll number.
> - Deleting a student with open fees was now refused by the database.
> - Leaving students were marked inactive instead of deleted.
> - Amounts got a CHECK rule so no receipt could be zero or negative.
> - A fee payment and its receipt were saved in one transaction.

The next year the dues report matched the bank statement to the rupee. The hostel never again showed a room booked by someone who had left.

---

## 6. See the Difference in JavaScript

This demo first keeps students and fees in a plain key value store. Then it builds the same data in a relational SQLite database with keys and rules.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

console.log("A plain key value store");
const store = new Map();
store.set("student:101", { name: "Ananya", batch: "JEE 2027" });
store.set("fee:9001", { roll: 101, amount: 45000 });
store.set("fee:9002", { roll: 999, amount: 45000 });
store.delete("student:101");
const orphans = [...store].filter(([k, v]) => k.startsWith("fee:") && !store.has(`student:${v.roll}`));
console.log(`  fee rows with no student: ${orphans.map(([k]) => k).join(", ")}`);

console.log("");
console.log("A relational database");
const db = new DatabaseSync(":memory:");
db.exec(`
  PRAGMA foreign_keys = ON;
  CREATE TABLE students (roll INTEGER PRIMARY KEY, name TEXT NOT NULL, batch TEXT NOT NULL);
  CREATE TABLE fees (
    receipt INTEGER PRIMARY KEY,
    roll INTEGER NOT NULL REFERENCES students(roll),
    amount INTEGER NOT NULL CHECK (amount > 0)
  );
  INSERT INTO students VALUES (101, 'Ananya', 'JEE 2027'), (102, 'Rohan', 'NEET 2027');
  INSERT INTO fees VALUES (9001, 101, 45000), (9003, 102, 52000);
`);

const attempt = (label, sql) => {
  try {
    db.exec(sql);
    console.log(`  ${label}: saved`);
  } catch (err) {
    console.log(`  ${label}: refused (${err.message})`);
  }
};

attempt("fee for roll 999", "INSERT INTO fees VALUES (9002, 999, 45000)");
attempt("delete Ananya who has a fee", "DELETE FROM students WHERE roll = 101");
attempt("fee of zero rupees", "INSERT INTO fees VALUES (9004, 102, 0)");

const rows = db.prepare(`
  SELECT s.name, s.batch, f.receipt, f.amount
  FROM fees f JOIN students s ON s.roll = f.roll
  ORDER BY f.receipt
`).all();
console.log("  fees joined with students:");
for (const r of rows) console.log(`    ${r.receipt}  ${r.name.padEnd(7)} ${r.batch.padEnd(10)} ${r.amount}`);
```

Save the file as dbms_vs_rdbms.mjs and run `node dbms_vs_rdbms.mjs` in a terminal.

```plaintext
A plain key value store
  fee rows with no student: fee:9001, fee:9002

A relational database
  fee for roll 999: refused (FOREIGN KEY constraint failed)
  delete Ananya who has a fee: refused (FOREIGN KEY constraint failed)
  fee of zero rupees: refused (CHECK constraint failed: amount > 0)
  fees joined with students:
    9001  Ananya  JEE 2027   45000
    9003  Rohan   NEET 2027  52000
```

Here is what each part of the code does.

1. **The Map store.** Accepts a fee for roll 999 and lets student 101 be deleted while her fee remains.
2. **PRAGMA foreign_keys.** Turns on foreign key checks in SQLite. PostgreSQL and MySQL with InnoDB check them without being asked.
3. **The two tables.** Fees point to students through REFERENCES. Amounts must be more than zero.
4. **attempt.** Runs one statement and prints whether the database saved it or refused it.
5. **The JOIN.** Lists every fee with the student name and batch in one query.

The key value store ends with two orphan fee rows and no warning. The relational database refuses all three bad changes and its join returns only clean data.

Try these changes yourself.

1. Add a hostel table that also points to students and try deleting Rohan.
2. Change the foreign key to ON DELETE CASCADE and see what happens to the fees.
3. Add a UNIQUE rule so one student cannot book two hostel rooms.

---

## 7. Common Mistakes

These mistakes show up in projects and in interviews.

- Using DBMS and RDBMS as if they mean exactly the same thing.
- Saying a non relational DBMS cannot handle many users.
- Storing links between records as plain text with no foreign key.
- Turning off foreign keys to make imports faster and never turning them back on.
- Deleting records that other tables still depend on.
- Checking relationships only in application code that some other script can skip.

---

## 8. Interview Questions

These questions come up often in campus and lateral interviews.

| Question | Short Answer |
|---|---|
| What is the difference between DBMS and RDBMS? | An RDBMS adds tables linked by keys and checks those links itself. Other DBMS products leave that job to your code. |
| Who proposed the relational model? | E. F. Codd at IBM in 1970. |
| What is a foreign key? | A column that refers to the primary key of another table so the database can check the link. |
| Name four RDBMS products. | MySQL and PostgreSQL and Oracle and SQL Server. SQLite is another. |
| Is MongoDB a DBMS? | Yes. It is a document DBMS but it is not relational. |
| Is it true that a DBMS supports only one user? | Not today. That was true of old desktop tools. Many non relational systems serve millions of users. |
| What is an orphan record? | A row that points to a parent row which no longer exists. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- DBMS is the wide family of data management software.
- An RDBMS is a DBMS built on the relational model of tables and keys.
- Every RDBMS is a DBMS but not every DBMS is relational.
- An RDBMS enforces relationships with foreign keys and rules with constraints.
- It speaks SQL and gives full ACID transactions.
- The single user versus many users difference is out of date.

The next lesson **SQL vs NoSQL** compares relational databases with the newer families that drop some of these rules for speed and flexibility.
