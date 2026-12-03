# Normalization

*Master High Level Design › Database Fundamentals*

Source: https://algorithmxlr8.io/hld/normalization

A coaching institute in Ranchi tracks enrolments in a database table that began life as a spreadsheet. Each row has the student's ID and name and phone numbers and the course code and name and fee and the teacher's name and phone and the student's grade.

The physics fee goes up from ₹18,000 to ₹20,000. The office updates the rows they can find but 300 of the 3,000 physics rows keep the old fee and those students get the wrong invoice. A new chemistry course cannot be added until the first student joins because every row needs a student. When the last student of a weekend batch leaves the course record disappears along with its fee and teacher.

All three problems come from one cause. Facts about courses and teachers were stored inside rows about enrolments.

![One wide enrolments table causes an update anomaly where fees change in some rows only and an insert anomaly where a course needs a student and a delete anomaly where the course vanishes with its last student](../images/normalization/overview.png)

*Three anomalies caused by one wide table*

This topic explains **normalization**. You will learn functional dependencies and each normal form from first normal form to BCNF with worked tables. You will also learn when breaking the rules on purpose is the right call.

---

## 1. What Is Normalization?

Normalization is a method for organising tables so that each fact is stored in exactly one place. It splits a table that mixes several subjects into smaller tables that each describe one subject and links them with keys.

Edgar Codd introduced the idea in 1970 along with the relational model. He defined the first three normal forms in 1970 and 1971. Boyce and Codd added BCNF in 1974. Ronald Fagin later defined fourth and fifth normal forms. Each normal form is a rule. A table that follows a rule is said to be in that normal form.

> 💡 **Think of a School Register**
> 
> A school keeps a separate register for students and another for teachers and another for subjects. The attendance sheet just lists roll numbers.
> 
> Imagine instead that every attendance line had the student's address and the teacher's phone written out in full. A teacher changing phones would mean rewriting a whole year of attendance sheets.
> 
> **Normalization is keeping one register per subject and pointing to it by number instead of copying it everywhere.**

---

## 2. The Three Anomalies

Normalization exists to remove three kinds of anomaly. Each one is a way that duplicated facts go wrong.

| Anomaly | What Goes Wrong | Ranchi Example |
|---|---|---|
| Update | A fact stored in many rows is changed in some and not others | 300 physics rows keep the old fee |
| Insert | A fact cannot be stored until some unrelated fact exists | A course cannot be added before a student enrols |
| Delete | Removing one fact removes another by accident | The last student leaves and the course details vanish |

Each anomaly produces wrong data without any error message. That makes them far more dangerous than a crash.

---

## 3. Functional Dependencies

Every normal form is defined using one idea called a **functional dependency**. Column B depends on column A if knowing A always tells you exactly one value of B. It is written A → B.

| Dependency | Meaning |
|---|---|
| student_id → student_name | One student ID always has one name |
| course_code → course_fee | One course always has one fee |
| course_code → teacher_name | Each course has one teacher |
| teacher_name → teacher_phone | Each teacher has one phone |
| student_id and course_code → grade | A grade belongs to one student in one course |

A **candidate key** is a smallest set of columns that determines every other column in the table. In the enrolments table that set is the student ID together with the course code. One of the candidate keys is chosen as the primary key.

Dependencies come from business rules and not from the data you happen to see. If two teachers could share one course then course_code → teacher_name would be false even if today every course has one teacher. Ask the business before you decide.

A practical way to find dependencies is to take each column and ask what decides its value. The fee is decided by the course. The phone is decided by the teacher. The grade is decided by the student and the course together. Each answer is a dependency and each group of columns decided by the same thing usually wants its own table.

---

## 4. The Normal Forms at a Glance

Each normal form builds on the one before. A table in third normal form is also in second and first.

![A ladder of normal forms from 1NF with one value per cell to 2NF with no partial dependency to 3NF with no dependency on non key columns to BCNF where every determinant is a candidate key](../images/normalization/ladder.png)

*Each normal form adds one rule*

Most production schemas aim for third normal form or BCNF. Higher forms matter only in special cases that section 8 describes.

---

## 5. First Normal Form

The first rule is simple. Every cell holds a single value and there are no repeating groups of columns.

The Ranchi table breaks this rule in the phones column. Some cells hold two numbers separated by a space. You cannot index one of those numbers or search for it reliably or attach a label to it.

| Bad Design | Problem | 1NF Fix |
|---|---|---|
| phones holds two numbers in one cell | Cannot search or index a single number | A student_phones table with one row per number |
| Columns phone1 and phone2 and phone3 | A fourth number has nowhere to go and most cells are empty | The same student_phones table |
| A courses column listing physics and maths | Cannot join or count properly | One enrolment row per course |

JSON and array columns in modern databases bend this rule. They are fine for data you always read as one unit. They are a poor fit for anything you need to search or join or constrain.

Whether a value counts as single depends on how you use it. A full address in one text column is fine if you only ever print it. If the app filters students by city then city should be its own column. Atomic means atomic for your queries.

---

## 6. Second Normal Form

Second normal form requires 1NF plus one more rule. No column may depend on only part of a composite key. This rule matters only for tables whose key has more than one column.

The enrolments key is that same pair of columns. Look at each other column.

| Column | Depends On | Verdict |
|---|---|---|
| grade | Both key columns | Full key so it stays |
| student_name | student_id only | Moves to a students table |
| course_name and course_fee | course_code only | Move to a courses table |
| teacher_name and teacher_phone | course_code only | Move to courses for now |

The fix creates a students table keyed by student_id and a courses table keyed by course_code. Enrolments keeps only the two keys and the grade. The fee now lives in one row per course which removes the update anomaly from the story.

---

## 7. Third Normal Form

Third normal form requires 2NF and adds one more rule. No column may depend on another column that is not part of a key. Such a chain is called a **transitive dependency**.

The new courses table has course_code as its key. It holds teacher_name and teacher_phone. The phone does not depend on the course directly. It depends on the teacher who in turn depends on the course. If a teacher takes three courses the phone is stored three times.

The fix moves teachers into their own table with a teacher_id. Courses keep only teacher_id. A common way to remember 3NF is that every column must depend on the key and the whole key and nothing but the key.

![The wide enrolments table with nine columns splits into students and student_phones and courses and teachers plus a narrow enrolments table with student_id and course_code and grade](../images/normalization/split.png)

*The Ranchi table after 1NF and 2NF and 3NF*

---

## 8. BCNF and Higher Forms

Beyond 3NF there are stricter forms. Only BCNF comes up often in real projects.

### 8.1 Boyce Codd Normal Form

BCNF tightens 3NF. Every column that determines another column must be a candidate key. Most 3NF tables already meet it. The exceptions involve overlapping candidate keys.

The Ranchi institute also runs doubt sessions. A table holds student_id and subject and mentor. Each student has one mentor per subject and each mentor handles only one subject. The key is student_id and subject. But mentor → subject and mentor is not a candidate key. So the table is in 3NF yet not in BCNF. The subject of a mentor is repeated in every row for that mentor.

The BCNF fix splits it into one table of student_id and mentor and another of mentor and subject. There is a cost. The rule that a student has one mentor per subject now spans two tables and cannot be enforced by a simple unique constraint. This trade off between BCNF and keeping every dependency easy to enforce is why some teams stop at 3NF.

### 8.2 Fourth and Fifth Normal Forms

Fourth normal form deals with independent lists stored together. Suppose one table stores each teacher's subjects and spoken languages. A teacher with 2 subjects and 3 languages needs 2 × 3 = 6 rows to list every pairing. Splitting into teacher_subjects and teacher_languages needs only 2 + 3 = 5 rows and adding a language means one new row instead of one per subject.

Fifth normal form handles rare cases where a table can only be rebuilt correctly from three or more smaller tables. Most engineers never need it in practice.

---

## 9. Splitting Safely

Every split must keep two properties.

- **Lossless join:** joining the smaller tables back must give exactly the original rows with nothing missing and nothing extra. Splitting on a shared key column makes sure of it.
- **Dependency preservation:** each business rule should still be checkable inside one table. BCNF sometimes gives this up as section 8 showed.

A bad split creates fake rows when joined. Splitting enrolments into one table of student and teacher and another of teacher and course would produce wrong pairs whenever a teacher takes several courses. Always split along real dependencies.

---

## 10. Normalization and Performance

A common worry is that normalized schemas are slow because they need joins. In practice the picture is mixed.

- **Joins on indexed keys are fast:** relational databases are built for them. Joining enrolments to students by an indexed ID costs microseconds per row.
- **Smaller rows help:** narrow tables fit more rows into each disk page and into memory so scans and caches work better.
- **Writes get cheaper:** one fact changes in one row so updates touch less data and hold fewer locks.
- **Some reads get slower:** a page that needs data from six tables does six lookups. At very high traffic this is where denormalization or caching enters.

Index every foreign key column. Most join slowness in normalized schemas comes from a missing index on the many side such as course_code in enrolments.

---

## 11. When to Denormalize

Normalization optimises for correct writes. Some systems are dominated by reads and choose to copy data on purpose.

| Situation | Denormalized Choice | Why |
|---|---|---|
| A feed showing author names on every post | Copy the author name into each post | Avoids a join on every page load |
| Analytics and reporting | Star schemas with wide fact and dimension tables | Fast scans over billions of rows |
| Counters such as likes per post | A stored count column | Counting rows on every view is slow |
| Document databases | Embed related data in one document | One read gets everything |

Denormalize after measuring and keep the copies in sync with triggers or events or scheduled jobs. Normalize first because it is far easier to add a copy later than to clean up years of disagreeing copies. The **Denormalization** topic covers the techniques.

---

## 12. A Worked Example

The Ranchi institute has 12,000 students and 40 courses and 25 teachers and 50,000 enrolments.

> 💡 **Dry Run**
> 
> - **Fee change before:** physics has 3,000 enrolment rows each holding the fee. Changing it means 3,000 updates and any missed row bills the wrong amount.
> - **Fee change after:** one row in courses. Every invoice reads the same value.
> - **Teacher phone change before:** a teacher with 3 courses and 4,500 enrolments has the phone in 4,500 rows.
> - **Teacher phone change after:** one row in teachers.
> - **Adding a course before:** impossible without a fake student row.
> - **Adding a course after:** insert one row in courses whenever the office is ready.
> - **Cost of the change:** listing a course's students now joins enrolments with students. With an index on course_code this reads about 3,000 small rows and takes a few milliseconds.

| Change | Rows Touched Before | Rows Touched After |
|---|---|---|
| Physics fee update | 3,000 | 1 |
| Teacher phone update | 4,500 | 1 |
| New course with no students | Not possible | 1 |
| Last student leaves | Course details lost | Course stays |

---

## 13. Common Mistakes

Teams get normalization wrong in both directions.

- **Storing lists in one cell:** comma separated tags or phone numbers break first normal form.
- **Repeating columns:** phone1 and phone2 and phone3 run out and waste space.
- **Guessing dependencies from sample data:** today's data may hide tomorrow's exceptions.
- **Over splitting:** separating every column into its own table adds joins without removing any duplication.
- **Denormalizing first:** copies are made before any read problem exists and then drift apart.
- **Copies with no sync plan:** a denormalized author name never updates after a rename.

---

## 14. Questions Interviewers Ask

Normalization questions appear in database rounds and in system design when a schema is discussed. These answers cover the usual follow ups.

- **Why normalize?** To store each fact once and remove update and insert and delete anomalies.
- **What is a functional dependency?** A rule that one column's value fixes another column's value such as course code fixing the fee.
- **What is the difference between 2NF and 3NF?** 2NF removes dependence on part of a composite key. 3NF removes dependence on columns that are not keys.
- **What does BCNF add?** Every determinant must be a candidate key. It matters when candidate keys overlap.
- **When would you denormalize?** For read heavy paths and analytics after measuring with a clear plan to keep copies in sync.
- **Is a JSON column a violation of 1NF?** Strictly yes. It is acceptable for data read as one unit and poor for anything searched or joined.

> **Golden Rule**
> 
> Store each fact in one place by making every column depend on the key and the whole key and nothing but the key. Copy data only after measurements prove a read needs it.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Goal | Each fact stored in exactly one place |
| Anomalies | Update and insert and delete |
| Functional dependency | A → B means A fixes the value of B |
| Candidate key | Smallest column set that determines every column |
| 1NF | One value per cell and no repeating groups |
| 2NF | No dependency on part of a composite key |
| 3NF | No dependency on non key columns |
| BCNF | Every determinant is a candidate key |
| 4NF | Independent lists go in separate tables |
| Safe split | Lossless join along real dependencies |
| Denormalize | Only after measuring and with a sync plan |
