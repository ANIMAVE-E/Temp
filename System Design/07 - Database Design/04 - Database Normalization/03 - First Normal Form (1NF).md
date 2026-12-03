# First Normal Form (1NF)

*Database Design › Database Normalization*

Source: https://algorithmxlr8.io/database-design/first-normal-form-1nf

First normal form is the entry rule of the relational model. Every cell holds a single value and every row can be told apart from the others. Most messy schemas fail here first with skills typed into one text box or with phone1 and phone2 and phone3 columns. Every later normal form assumes the table already passes 1NF.

![The four rules of first normal form are atomic values and no repeating groups and a key for every row and a single type in each column. A cell holding Java and SQL breaks it](../images/first-normal-form-1nf/overview.png)

*Four rules that every table must pass first.*

This lesson covers the four rules and the grey areas of atomic values. You will convert a table step by step and see the pain that 1NF removes. You will also learn when a JSON or array column is a fair trade. A training institute in Bardhaman shows what one text search cost.

---

## 1. Understanding the Words

These terms come up whenever a table is checked against 1NF.

| Term | Meaning |
|---|---|
| Atomic value | A value the database and your queries treat as one piece |
| Repeating group | One kind of fact stored many times on a row |
| Numbered columns | Columns like phone1 and phone2 and phone3 that hold one repeating group |
| Child table | A new table with one row for each value of the old list |
| Master table | A table of allowed values such as skills that a child table points to |

> 💡 **Think of It Like This**
> 
> Think about the telephone diary that sat next to the landline in many Indian homes. Each entry had boxes for name and Phone 1 and Phone 2.
> 
> The doctor's three numbers sit in one box with slashes. A cousin's third number goes in the margin. Two entries say Bapi and nobody knows which is the electrician. One phone box says call after 8.
> 
> Your contacts app gives each number its own entry with a label such as home or work.
> 
> **Each entry is a row. Three numbers in one box is a list in a cell. Phone 1 and Phone 2 with a margin overflow are numbered columns. Two Bapi entries are rows with no key. Call after 8 mixes two kinds of value in one column. One labelled number per entry is first normal form.**

---

## 2. The Four Rules of 1NF

Edgar Codd described this form in 1970 as a table built only on simple domains. Today it is taught as four rules.

| Rule | What It Asks | A Violation |
|---|---|---|
| Atomic values | Each cell holds one value from the column's domain | `skills = 'Java, SQL'` |
| No repeating groups | A fact that repeats for one row gets rows of its own | phone1 and phone2 and phone3 |
| Unique rows | A key tells every row apart | Two identical rows after an import |
| One type per column | Every value has the same type and meaning | cgpa holding 8.2 and not given |

Rules 1 and 2 are one problem in two shapes. A list in a cell and a list spread over numbered columns both pack a repeating group into one row.

Rule 3 points back to the primary keys lesson. A relation holds no duplicates while SQL tables accept them until you declare a key. Column types enforce rule 4 and SQLite needs STRICT tables for it.

Some textbooks add that row and column order must carry no meaning. A phone2 that secretly means a parent number breaks that.

---

## 3. What Atomic Really Means

Almost every value can be split. A value is atomic when the way you use it never needs its parts.

| Value | Usually Atomic? | Split It When |
|---|---|---|
| Full address | Yes if it is only printed on a label | You filter by city or pincode |
| A date such as `2026-08-14` | Yes because the DATE type reads its parts | Never. But 14 to 16 Aug in one cell is two dates |
| A full name | Yes for most apps | You sort by surname. Many Indian names have none |
| A JSON array or a PostgreSQL `text[]` | Debated | Any query filters or counts or joins on its items |

Chris Date argues that atomic has no absolute meaning. To him 1NF only asks for one value of the column's type in each cell so an array can count as one value. Interviewers expect the textbook answer that a list in a cell breaks 1NF. Give it and add the practical test.

> **Golden Rule**
> 
> A value stays atomic while no query needs its parts. The day you wrap a column in commas for LIKE or split a string in SQL it has stopped being atomic.

---

## 4. Violations People Make Every Day

Four patterns cause most 1NF failures. Each feels quick on the day it is built.

| Violation | Looks Like | Why It Happens |
|---|---|---|
| Comma separated tags | `tags = 'veg, jain, no onion'` | A multi select box sends text |
| Phone lists | `phones = '90000 51001 / 90000 51011'` | The form had one text box |
| Item lists | `items = 'Atta 5 kg x2, Sugar 1 kg x1'` | The whole order fits on one row |
| Numbered columns | phone1 to phone3 or subject1 to subject6 | It looks tidy in a spreadsheet |

Item lists are the worst because each item has its own quantity and price. Here is the placement sheet from this lesson's story.

```sql
CREATE TABLE students_sheet (
  roll_no TEXT PRIMARY KEY,
  name    TEXT NOT NULL,
  phone1  TEXT,
  phone2  TEXT,
  phone3  TEXT,
  skills  TEXT NOT NULL
);
```

![Rows BD104 and BD105 of students_sheet with phone1 to phone3. BD104 fills all three and BD105 leaves two empty while each skills cell holds a list](../images/first-normal-form-1nf/sheet.png)

*Two kinds of repeating group in one table.*

The phone columns cap each student at three numbers and leave cells empty. The skills cell is one long string to the database. Nothing breaks until the first query.

---

## 5. Converting a Table to 1NF Step by Step

Here are three rows of the sheet before any change.

```plaintext
students_sheet
roll_no  name             phone1       phone2       phone3  skills
BD101    Sayan Kundu      90000 51001  90000 51011          Java, Spring Boot, MySQL
BD105    Souvik Pramanik  90000 51005                       core java, springboot, PostgreSQL
BD107    Debangshu Pal    90000 51007  90000 51017          Java , Spring-Boot , MySQL
```

Name the dependency that breaks the rule. `roll_no → name` holds because one roll number has one name. `roll_no → skill` fails because one student holds several skills. Phones fail the same way. Each value of such a group needs a row of its own.

1. **Find each repeating group.** Here they are skills and phones.
2. **Give each group its own table.** Its key is the parent key plus the value so Java cannot repeat for one student.
3. **Clean values while you split.** Trim spaces and map every spelling to one master row.
4. **Turn hidden meaning into a column.** phone2 always held a parent number so its kind becomes parent.
5. **Move the data and check counts.** Items in must equal rows out.
6. **Drop the old columns.** A view can rebuild the list for old exports.

Here is the same data after the split.

```plaintext
students                  student_phones                    skills
roll_no  name             roll_no  phone        kind         id  name
BD101    Sayan Kundu      BD101    90000 51001  student      1   Java
BD105    Souvik Pramanik  BD101    90000 51011  parent       2   Spring Boot
BD107    Debangshu Pal    BD105    90000 51005  student      3   MySQL
                          BD107    90000 51007  student      11  PostgreSQL
                          BD107    90000 51017  parent

student_skills
roll_no  skill_id
BD101    1
BD101    2
BD101    3
BD105    1
BD105    2
BD105    11
BD107    1
BD107    2
BD107    3
```

![Before the split BD101 has phone1 to phone3 with one empty and three skills in one cell. After it student_phones holds two BD101 rows and student_skills holds three](../images/first-normal-form-1nf/before-after.png)

*One student before and after the split.*

```sql
CREATE TABLE students (
  roll_no TEXT PRIMARY KEY,
  name    TEXT NOT NULL
) STRICT;

CREATE TABLE student_phones (
  roll_no TEXT NOT NULL REFERENCES students (roll_no) ON DELETE CASCADE,
  phone   TEXT NOT NULL,
  kind    TEXT NOT NULL CHECK (kind IN ('student', 'parent', 'other')),
  PRIMARY KEY (roll_no, phone)
) STRICT;

CREATE TABLE skills (
  id   INTEGER PRIMARY KEY,
  name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE student_skills (
  roll_no  TEXT    NOT NULL REFERENCES students (roll_no) ON DELETE CASCADE,
  skill_id INTEGER NOT NULL REFERENCES skills (id),
  PRIMARY KEY (roll_no, skill_id)
) STRICT;
```

Each child table has a composite key so a pair cannot repeat. The foreign key on `skill_id` means a skill must exist before a student can hold it. STRICT refuses values of the wrong type.

---

## 6. The Pain That 1NF Removes

The one to many lesson showed `LIKE '%12%'` matching 112 in a list of ids. Names typed by people fail in more ways.

![In a text cell a Java search also returns JavaScript and counts split core java apart and no foreign key reaches inside. In student_skills all three are exact](../images/first-normal-form-1nf/pain.png)

*Search and count and check before and after 1NF.*

| Task | Skills in a Text Cell | Skills in Their Own Rows |
|---|---|---|
| Search | `LIKE '%Java%'` also returns JavaScript and misses springboot | `skill_id = 1` is exact |
| Count | A recursive split still counts Java and core java apart | `GROUP BY skill_id` |
| Rename | `replace()` turns JavaScript into Java SEScript | One UPDATE on skills |
| Check | No foreign key or UNIQUE rule reaches inside a string | REFERENCES and a composite key |
| Index | A pattern starting with % reads every row | An index on `skill_id` |

Here is a count of skills straight from the sheet.

```sql
WITH RECURSIVE parts(roll_no, item, rest) AS (
  SELECT roll_no, NULL, skills || ',' FROM students_sheet
  UNION ALL
  SELECT roll_no,
         trim(substr(rest, 1, instr(rest, ',') - 1)),
         substr(rest, instr(rest, ',') + 1)
  FROM parts
  WHERE rest <> ''
)
SELECT item, count(*) AS students
FROM parts
WHERE item IS NOT NULL
GROUP BY item;
```

It works and still returns Java and core java as two lines. After 1NF the same report is a plain join.

```sql
SELECT k.name, count(*) AS students
FROM student_skills ss
JOIN skills k ON k.id = ss.skill_id
GROUP BY k.id, k.name
ORDER BY students DESC;
```

Numbered columns hurt in their own way. Every query names each column and a fourth number needs a schema change.

```sql
SELECT roll_no FROM students_sheet
WHERE phone1 = :phone OR phone2 = :phone OR phone3 = :phone;

ALTER TABLE students_sheet ADD COLUMN phone4 TEXT;

SELECT roll_no FROM student_phones WHERE phone = :phone;
```

---

## 7. When JSON or Array Columns Are a Fair Trade

Modern databases can look inside JSON and arrays and even index them. So a list column is a real option if you know the cost.

```sql
CREATE TABLE job_posts (
  id     BIGSERIAL PRIMARY KEY,
  title  TEXT   NOT NULL,
  cities TEXT[] NOT NULL DEFAULT '{}'
);

CREATE INDEX job_posts_cities_gin ON job_posts USING GIN (cities);

SELECT id, title FROM job_posts WHERE cities @> ARRAY['Kolkata'];
```

This is PostgreSQL and the GIN index makes the containment search fast. MySQL 8 has multi valued indexes on JSON arrays and SQLite reads them with json_each. None can put a foreign key or a quantity on one item.

- **A List Column Is Fine**: The list is read and written as a whole and items need no foreign key or columns. UI settings and ordered photo URLs fit.
- **Use a Child Table**: You filter or count or join by item. Items must exist in a master table or carry a quantity of their own.

![If queries filter or count or join by item or an item needs a foreign key then use a child table. Otherwise a JSON or array column works. A comma string in TEXT is never right](../images/first-normal-form-1nf/choice.png)

*Two questions decide where a list belongs.*

> **Golden Rule**
> 
> If even one item needs a foreign key or a count or a column of its own then give every item a row.

---

## 8. What 1NF Does Not Fix

1NF only asks for single values. A table can pass it and still repeat facts. Some textbooks reach 1NF by flattening into one wide table keyed by `roll_no` plus `skill`.

```plaintext
roll_no  skill        name         batch  batch_time
BD101    Java         Sayan Kundu  B7     7 AM
BD101    Spring Boot  Sayan Kundu  B7     7 AM
BD101    MySQL        Sayan Kundu  B7     7 AM
BD103    Java         Arko Halder  B7     7 AM
```

| Repeated Fact | Dependency | Removed By |
|---|---|---|
| name repeats for every skill | `roll_no → name` uses only part of the key | Second normal form |
| batch_time repeats for every student in a batch | `roll_no → batch → batch_time` | Third normal form |

Never flatten two independent lists together. Two phones and three skills would give six rows.

---

## 9. A Real Story: The Java Drive That Went Wrong

Bardhaman in West Bengal is a district town about 100 km from Kolkata where students from nearby villages come to study.

A computer training institute there has trained about 2,400 students since 2019. Owner Tanmoy Biswas runs Java and web and data courses. Its placement cell used a PHP app on MySQL where skills sat in a VARCHAR(255) column typed by students. Phones sat in phone1 and phone2 and phone3.

In August 2026 a software company in Kolkata asked for 30 freshers who knew Java and planned to hire 10. The coordinator ran `skills LIKE '%Java%'` and got 212 students. Of those 71 knew only JavaScript. She sent the top 30 by marks and 11 of them walked out of the Java test early. The search also missed 26 students who had typed J2EE.

The company made 2 offers and dropped the institute for the next year. Tanmoy asked developer Paromita Majumdar to make sure it never happened again.

![A LIKE search for 30 Java freshers returned 212 students and 71 knew only JavaScript. 11 of the 30 sent left the test early and 2 got offers](../images/first-normal-form-1nf/story.png)

*One substring search cost a whole campus drive.*

> 💡 **Step by Step**
> 
> - She split the skills column and found 9,140 items in 318 spellings.
> - With two trainers she mapped each spelling to one of 64 skills in a skills table.
> - student_skills got roll number plus skill id as its key with foreign keys on both.
> - The phone columns became student_phones and 140 fourth numbers came in from a remarks column.
> - The admission form got a skill picker and the search now filters by skill id.

In October another company asked for Java freshers. All 164 students the search returned had Java on file and the company hired 8.

---

## 10. Convert a Sheet to 1NF in SQLite

This demo shows each pain on a small placement sheet. Then it splits the sheet into 1NF tables and asks the same questions again with a JSON column at the end.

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

db.exec(`
  CREATE TABLE students_sheet (
    roll_no TEXT PRIMARY KEY,
    name    TEXT NOT NULL,
    phone1  TEXT,
    phone2  TEXT,
    phone3  TEXT,
    skills  TEXT NOT NULL
  )
`);

const sheet = [
  ["BD101", "Sayan Kundu", "90000 51001", "90000 51011", null, "Java, Spring Boot, MySQL"],
  ["BD102", "Srijita Dey", "90000 51002", null, null, "JavaScript, React, Node.js"],
  ["BD103", "Arko Halder", "90000 51003", null, null, "Python, SQL, Java"],
  ["BD104", "Rupsha Ghoshal", "90000 51004", "90000 51014", "90000 51024", "JavaScript,HTML,CSS"],
  ["BD105", "Souvik Pramanik", "90000 51005", null, null, "core java, springboot, PostgreSQL"],
  ["BD106", "Tania Hazra", "90000 51006", null, null, "NoSQL, MongoDB, Node.js"],
  ["BD107", "Debangshu Pal", "90000 51007", "90000 51017", null, "Java , Spring-Boot , MySQL"],
];
const addRow = db.prepare("INSERT INTO students_sheet VALUES (?, ?, ?, ?, ?, ?)");
for (const row of sheet) addRow.run(...row);

console.log("1. The sheet as imported");
console.log(`  students: ${value("SELECT count(*) FROM students_sheet")}`);
console.log(`  a typo goes in without a word: ${run("INSERT INTO students_sheet VALUES ('BD108', 'Ankana Bera', '90000 51008', NULL, NULL, 'Pyhton, Django')")}`);

console.log("\n2. Searching inside the list");
console.log(`  skills LIKE '%Java%': ${list("SELECT roll_no FROM students_sheet WHERE skills LIKE '%Java%' ORDER BY roll_no")}`);
console.log(`  of those only JavaScript: ${list("SELECT roll_no FROM students_sheet WHERE skills LIKE '%Java%' AND replace(skills, 'JavaScript', '') NOT LIKE '%Java%' ORDER BY roll_no")}`);
console.log(`  skills LIKE '%Spring Boot%': ${list("SELECT roll_no FROM students_sheet WHERE skills LIKE '%Spring Boot%' ORDER BY roll_no")}`);

db.exec(`
  CREATE TABLE raw_items AS
  WITH RECURSIVE parts(roll_no, item, rest) AS (
    SELECT roll_no, NULL, skills || ',' FROM students_sheet
    UNION ALL
    SELECT roll_no, trim(substr(rest, 1, instr(rest, ',') - 1)), substr(rest, instr(rest, ',') + 1)
    FROM parts WHERE rest <> ''
  )
  SELECT roll_no, item FROM parts WHERE item IS NOT NULL
`);

console.log("\n3. Counting and renaming inside the list");
console.log(`  a recursive query splits ${value("SELECT count(*) FROM students_sheet")} cells into ${value("SELECT count(*) FROM raw_items")} items with ${value("SELECT count(DISTINCT item) FROM raw_items")} spellings`);
console.log(`  Java counted by spelling: ${list("SELECT item, count(*) FROM raw_items WHERE item LIKE '%java' GROUP BY item ORDER BY count(*) DESC, item")}`);
console.log(`  Spring Boot counted by spelling: ${list("SELECT item, count(*) FROM raw_items WHERE item LIKE 'spring%' GROUP BY item ORDER BY count(*) DESC, item")}`);
console.log(`  cells that replace(skills, 'Java', 'Java SE') would change: ${value("SELECT count(*) FROM students_sheet WHERE replace(skills, 'Java', 'Java SE') <> skills")}`);
console.log(`  BD102 would read: ${value("SELECT replace(skills, 'Java', 'Java SE') FROM students_sheet WHERE roll_no = 'BD102'")}`);
console.log(`  BD105 would still read: ${value("SELECT replace(skills, 'Java', 'Java SE') FROM students_sheet WHERE roll_no = 'BD105'")}`);

console.log("\n4. Numbered phone columns");
console.log(`  who owns 90000 51017: ${value("SELECT roll_no FROM students_sheet WHERE phone1 = :p OR phone2 = :p OR phone3 = :p", { p: "90000 51017" })}`);
console.log(`  phones stored: ${value("SELECT count(phone1) + count(phone2) + count(phone3) FROM students_sheet")} with ${value("SELECT sum((phone1 IS NULL) + (phone2 IS NULL) + (phone3 IS NULL)) FROM students_sheet")} empty phone cells`);
console.log(`  BD104 adds a fourth number: ${run("UPDATE students_sheet SET phone4 = '90000 51034' WHERE roll_no = 'BD104'")}`);

db.exec(`
  CREATE TABLE students (
    roll_no TEXT PRIMARY KEY,
    name    TEXT NOT NULL
  ) STRICT;

  CREATE TABLE student_phones (
    roll_no TEXT NOT NULL REFERENCES students (roll_no) ON DELETE CASCADE,
    phone   TEXT NOT NULL,
    kind    TEXT NOT NULL CHECK (kind IN ('student', 'parent', 'other')),
    PRIMARY KEY (roll_no, phone)
  ) STRICT;

  CREATE TABLE skills (
    id   INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
  ) STRICT;

  CREATE TABLE student_skills (
    roll_no  TEXT    NOT NULL REFERENCES students (roll_no) ON DELETE CASCADE,
    skill_id INTEGER NOT NULL REFERENCES skills (id),
    PRIMARY KEY (roll_no, skill_id)
  ) STRICT;

  CREATE TABLE spelling_map (
    spelling TEXT    PRIMARY KEY,
    skill_id INTEGER NOT NULL REFERENCES skills (id)
  ) STRICT;
`);

const skillNames = ["Java", "Spring Boot", "MySQL", "JavaScript", "React", "Node.js", "Python", "SQL", "HTML", "CSS", "PostgreSQL", "NoSQL", "MongoDB", "Django"];
const addSkill = db.prepare("INSERT INTO skills (name) VALUES (?)");
for (const name of skillNames) addSkill.run(name);
db.exec("INSERT INTO spelling_map SELECT lower(name), id FROM skills");
const addSpelling = db.prepare("INSERT INTO spelling_map VALUES (?, (SELECT id FROM skills WHERE name = ?))");
for (const [spelling, name] of [["core java", "Java"], ["springboot", "Spring Boot"], ["spring-boot", "Spring Boot"]]) addSpelling.run(spelling, name);

const unmatched = "SELECT DISTINCT item FROM raw_items WHERE lower(item) NOT IN (SELECT spelling FROM spelling_map) ORDER BY item";

console.log("\n5. Splitting into 1NF tables");
console.log(`  students: ${run("INSERT INTO students SELECT roll_no, name FROM students_sheet")}`);
console.log(`  student_phones: ${run(`INSERT INTO student_phones
  SELECT roll_no, phone1, 'student' FROM students_sheet WHERE phone1 IS NOT NULL
  UNION ALL SELECT roll_no, phone2, 'parent' FROM students_sheet WHERE phone2 IS NOT NULL
  UNION ALL SELECT roll_no, phone3, 'other' FROM students_sheet WHERE phone3 IS NOT NULL`)}`);
console.log(`  spellings with no skill: ${list(unmatched)}`);
addSpelling.run("pyhton", "Python");
console.log(`  after mapping pyhton to Python: ${list(unmatched)}`);
console.log(`  student_skills: ${run("INSERT INTO student_skills SELECT DISTINCT r.roll_no, m.skill_id FROM raw_items r JOIN spelling_map m ON m.spelling = lower(r.item)")}`);
console.log(`  items in and rows out: ${value("SELECT count(*) FROM raw_items")} and ${value("SELECT count(*) FROM student_skills")}`);

const holders = "SELECT ss.roll_no FROM student_skills ss JOIN skills k ON k.id = ss.skill_id WHERE k.name = ? ORDER BY ss.roll_no";

console.log("\n6. The same questions after 1NF");
console.log(`  who knows Java: ${list(holders, "Java")}`);
console.log(`  who knows Spring Boot: ${list(holders, "Spring Boot")}`);
console.log(`  skills held by two or more: ${list("SELECT k.name, count(*) FROM student_skills ss JOIN skills k ON k.id = ss.skill_id GROUP BY k.id HAVING count(*) >= 2 ORDER BY count(*) DESC, k.name")}`);
console.log(`  who owns 90000 51017: ${value("SELECT roll_no FROM student_phones WHERE phone = ?", "90000 51017")}`);
console.log(`  BD104 adds a fourth number: ${run("INSERT INTO student_phones VALUES ('BD104', '90000 51034', 'other')")}`);
console.log(`  parent numbers for a fee SMS: ${value("SELECT count(*) FROM student_phones WHERE kind = 'parent'")}`);

db.exec(`
  CREATE VIEW students_export AS
  SELECT st.roll_no, st.name,
         (SELECT group_concat(k.name, ', ' ORDER BY k.name)
          FROM student_skills ss JOIN skills k ON k.id = ss.skill_id
          WHERE ss.roll_no = st.roll_no) AS skills
  FROM students st
`);

console.log("\n7. Rules the database can now enforce");
console.log(`  BD101 gets Java a second time: ${run("INSERT INTO student_skills VALUES ('BD101', 1)")}`);
console.log(`  BD103 gets skill 99 that does not exist: ${run("INSERT INTO student_skills VALUES ('BD103', 99)")}`);
console.log(`  a skill id typed as text: ${run("INSERT INTO student_skills VALUES ('BD103', 'two')")}`);
console.log(`  remove Java while students hold it: ${run("DELETE FROM skills WHERE name = 'Java'")}`);
console.log(`  rename Java to Java SE: ${run("UPDATE skills SET name = 'Java SE' WHERE name = 'Java'")}`);
console.log(`  export view for BD102: ${value("SELECT skills FROM students_export WHERE roll_no = 'BD102'")}`);
console.log(`  export view for BD105: ${value("SELECT skills FROM students_export WHERE roll_no = 'BD105'")}`);

db.exec(`
  CREATE TABLE job_prefs (
    roll_no TEXT PRIMARY KEY REFERENCES students (roll_no),
    cities  TEXT NOT NULL CHECK (json_type(cities) = 'array')
  ) STRICT
`);
const addPref = db.prepare("INSERT INTO job_prefs VALUES (?, ?)");
addPref.run("BD101", '["Kolkata","Bengaluru"]');
addPref.run("BD103", '["Kolkata"]');
addPref.run("BD105", '["Pune","Bengaluru"]');

console.log("\n8. A JSON list read as a whole");
console.log(`  open to Kolkata through json_each: ${list("SELECT p.roll_no FROM job_prefs p, json_each(p.cities) c WHERE c.value = 'Kolkata' ORDER BY p.roll_no")}`);
console.log(`  a comma string instead of JSON: ${run("INSERT INTO job_prefs VALUES ('BD107', 'Kolkata, Pune')")}`);
console.log(`  a misspelt city inside valid JSON: ${run(`INSERT INTO job_prefs VALUES ('BD107', '["Kolkatta"]')`)}`);
```

Save the file as first_normal_form.mjs and run `node first_normal_form.mjs` in a terminal.

```plaintext
1. The sheet as imported
  students: 7
  a typo goes in without a word: saved (1 row)

2. Searching inside the list
  skills LIKE '%Java%': BD101 and BD102 and BD103 and BD104 and BD105 and BD107
  of those only JavaScript: BD102 and BD104
  skills LIKE '%Spring Boot%': BD101

3. Counting and renaming inside the list
  a recursive query splits 8 cells into 23 items with 18 spellings
  Java counted by spelling: Java 3 and core java 1
  Spring Boot counted by spelling: Spring Boot 1 and Spring-Boot 1 and springboot 1
  cells that replace(skills, 'Java', 'Java SE') would change: 5
  BD102 would read: Java SEScript, React, Node.js
  BD105 would still read: core java, springboot, PostgreSQL

4. Numbered phone columns
  who owns 90000 51017: BD107
  phones stored: 12 with 12 empty phone cells
  BD104 adds a fourth number: refused (no such column: phone4)

5. Splitting into 1NF tables
  students: saved (8 rows)
  student_phones: saved (12 rows)
  spellings with no skill: Pyhton
  after mapping pyhton to Python: none
  student_skills: saved (23 rows)
  items in and rows out: 23 and 23

6. The same questions after 1NF
  who knows Java: BD101 and BD103 and BD105 and BD107
  who knows Spring Boot: BD101 and BD105 and BD107
  skills held by two or more: Java 4 and Spring Boot 3 and JavaScript 2 and MySQL 2 and Node.js 2 and Python 2
  who owns 90000 51017: BD107
  BD104 adds a fourth number: saved (1 row)
  parent numbers for a fee SMS: 3

7. Rules the database can now enforce
  BD101 gets Java a second time: refused (UNIQUE constraint failed: student_skills.roll_no, student_skills.skill_id)
  BD103 gets skill 99 that does not exist: refused (FOREIGN KEY constraint failed)
  a skill id typed as text: refused (cannot store TEXT value in INTEGER column student_skills.skill_id)
  remove Java while students hold it: refused (FOREIGN KEY constraint failed)
  rename Java to Java SE: saved (1 row)
  export view for BD102: JavaScript, Node.js, React
  export view for BD105: Java SE, PostgreSQL, Spring Boot

8. A JSON list read as a whole
  open to Kolkata through json_each: BD101 and BD103
  a comma string instead of JSON: refused (malformed JSON)
  a misspelt city inside valid JSON: saved (1 row)
```

Here is what each part of the code does.

1. **students_sheet.** Numbered phones and skills typed in different styles.
2. **raw_items.** A recursive query that cuts each skills cell at its commas.
3. **The four 1NF tables.** STRICT tables with composite keys and foreign keys.
4. **spelling_map.** Maps each spelling to a skill and reports any it cannot place.
5. **students_export.** A view that glues skills back into a sorted list.
6. **job_prefs.** A JSON array column with a CHECK on its shape only.

LIKE found six Java students when only four exist. The fourth phone went from an error to a normal insert. The JSON column refused a comma string but took a misspelt city.

Try these changes yourself.

1. Add a level column to student_skills with a CHECK on three levels.
2. Store skills as a JSON array and count Java students with json_each.
3. Flatten phones and skills into one table and count the rows for BD101.

---

## 11. Common Mistakes

These come up in code reviews and schema rounds.

- Saving a multi select field as a comma string because the form sends it that way.
- Adding phone4 when phone3 fills up.
- Splitting a list into rows but keeping free text spellings with no master table.
- Flattening two independent lists into one table.
- Splitting values nobody queries such as an address that is only printed.
- Moving a list into JSON and expecting the database to check each item.

---

## 12. Interview Questions

Expect these in any DBMS round that covers normal forms.

| Question | Short Answer |
|---|---|
| What is first normal form? | Single values from each column's domain with a key on every row and nothing repeated across numbered columns. |
| What does atomic mean? | The database and your queries treat the value as one piece. |
| Is a table with phone1 and phone2 and phone3 in 1NF? | Every cell is atomic but the columns form a repeating group. Most textbooks say it breaks 1NF. |
| Does a PostgreSQL array column break 1NF? | Strictly yes. It is fine in practice when nobody filters or checks single items. |
| How do you bring a table to 1NF? | Move each repeating group into a child table whose key joins the parent key with the value. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- 1NF wants atomic cells with no lists or numbered columns plus a key and one type per column.
- A value is atomic while no query needs its parts.
- Comma lists and numbered columns are one repeating group in two shapes.
- Convert by giving each group a child table keyed by its parent and the value.
- JSON and array columns suit lists that are always read as a whole.
- 1NF does not remove partial or transitive dependencies.

The next lesson **Second Normal Form (2NF)** takes a table that already passes 1NF and removes columns that depend on only part of a composite key.
