# Database Schema Design

*Master High Level Design › Database Fundamentals*

Source: https://algorithmxlr8.io/hld/database-schema-design

A clinic booking app in Nashik lets patients book appointments with doctors across 60 clinics. The first version stored everything in one table called bookings. Each row held the patient's name and phone and the doctor's name and phone and the clinic's address and the appointment time.

Two years later the table has 900,000 rows. A popular doctor changes her phone number and a developer updates 40,000 rows by hand. A few thousand rows get missed and patients keep calling the old number. The same patient appears under five spellings of her name. Twice in one week two patients are booked into the same slot with the same doctor.

None of these were bugs in the code. They were built into the shape of the data.

![One big table needs 40,000 row edits when a doctor changes phone and some get missed while separate tables need one row edit and every screen shows the new number](../images/database-schema-design/overview.png)

*Good schema design stores each fact once*

This topic explains **database schema design**. You will learn a step by step process from entities to indexes and how to pick keys and types and how to make the database guard your rules. You will also see the common patterns and mistakes and how the same thinking applies to NoSQL.

---

## 1. What Is a Schema?

A schema is the structure of your data. In a relational database it lists the tables and their columns and the type of each column. It also defines how tables relate to each other and which rules every row must follow.

Schema design is the act of choosing that structure. It decides what is easy and what is hard for years. Code can be rewritten in a week. Moving 900,000 rows into a different shape while the app is running is much harder.

> 💡 **Think of a Hospital Records Room**
> 
> A well run hospital keeps one file per patient and one register of doctors. An appointment slip just says patient file 4512 sees doctor 17 at 10 AM.
> 
> A badly run hospital writes the patient's full details and the doctor's full details on every slip. When a doctor's number changes someone has to find and fix thousands of slips.
> 
> **Schema design is deciding how the records room is organised before the first patient walks in.**

---

## 2. Why Schema Design Matters

A good schema pays off in four ways.

- **Correctness:** the database itself refuses bad data such as an appointment for a doctor who does not exist.
- **Consistency:** each fact lives in one place so it cannot disagree with itself.
- **Performance:** the shape and indexes match the queries the app runs most.
- **Ease of change:** new features fit in without rewriting old data.

---

## 3. A Step by Step Process

Experienced engineers follow roughly the same eight steps. The first four describe the problem and the last four shape the solution.

![Eight steps from entities and relationships and access patterns and keys to normalizing and constraints and indexes and careful denormalization](../images/database-schema-design/process.png)

*Eight steps from requirements to a working schema*

### 3.1 Find the Entities

Read the requirements and underline the nouns. For the clinic app they are patient and doctor and clinic and appointment and later payment and prescription. Each important noun usually becomes a table.

### 3.2 Map the Relationships

For each pair of entities ask how many of one relate to how many of the other. The answer decides where the link lives.

| Relationship | Example | How to Store It |
|---|---|---|
| One to one | A doctor has one licence record | A foreign key with a unique constraint or the same table |
| One to many | A clinic has many doctors | A clinic_id column in doctors |
| Many to many | A doctor works at many clinics and a clinic has many doctors | A junction table such as doctor_clinics with both IDs |

### 3.3 List the Access Patterns

Write down the queries the app will run and how often. Show a doctor's slots for tomorrow. Show a patient's past appointments. Count today's bookings per clinic. These queries later decide the indexes and whether any denormalization is needed.

| Query | How Often | What It Needs |
|---|---|---|
| Free slots for one doctor tomorrow | Thousands of times an hour | An index on doctor_id and starts_at |
| A patient's past appointments | Hundreds of times an hour | An index on patient_id and starts_at |
| Find a patient by phone at the desk | Hundreds of times an hour | A unique index on phone |
| Bookings per clinic per day | Once a night for reports | Can run on a read replica or a summary table |

The frequency column matters as much as the query. A query that runs thousands of times an hour deserves an index and maybe a cache. A nightly report can afford a slower plan on a replica.

### 3.4 Choose Keys and Types

Give each table a primary key and give each column the most precise type that fits. Sections 5 and 6 cover these choices.

### 3.5 to 3.8 Normalize and Protect and Speed Up

Remove duplicated facts by normalizing as the **Normalization** topic explains. Add constraints so the database enforces your rules. Add indexes for the access patterns from step three. Denormalize only where measured reads demand it as the **Denormalization** topic explains.

---

## 4. The Clinic Schema

Applying the steps gives four core tables. Each foreign key points from the many side to the one side.

![Four tables where appointments hold patient_id and doctor_id foreign keys and doctors hold a clinic_id foreign key with phone unique on patients](../images/database-schema-design/tables.png)

*The core clinic tables and their links*

Notice what the appointments table does not hold. It has no patient name and no doctor phone and no clinic address. It holds only IDs that point to the one place where each of those facts lives.

Each table has a clear job. patients holds facts about a person that do not depend on any visit. doctors holds facts about a doctor and points to the clinic where the doctor works. clinics holds the address once. appointments records one event that connects a patient and a doctor at a time and carries only the facts that belong to that event such as its status. If a doctor later works at several clinics the clinic_id column moves into a junction table and nothing else has to change.

---

## 5. Choosing Primary Keys

Every table needs a primary key that uniquely identifies each row and never changes.

| Key Type | Strength | Weakness |
|---|---|---|
| Auto increment integer | Small and fast and naturally ordered | Reveals counts and is hard to generate across shards |
| Random UUID version 4 | Can be created anywhere without coordination | 16 bytes and random inserts scatter across the index |
| Time ordered UUID version 7 | Created anywhere and roughly ordered by time | Still 16 bytes |
| Natural key such as a phone number | Meaningful | Real world values change and break every reference |

Prefer a surrogate key that carries no business meaning. A patient's phone number feels unique until two family members share one or someone changes numbers. Put a unique constraint on the phone if needed but keep the primary key separate. The **Keys and Constraints** topic goes deeper.

---

## 6. Choosing Data Types

The right type saves space and blocks whole classes of bugs.

| Data | Good Type | Avoid |
|---|---|---|
| Money | DECIMAL or an integer count of paise | FLOAT because 0.1 cannot be stored exactly |
| Points in time | A timestamp with time zone stored in UTC | Text such as 12 March 10am |
| Dates without time | DATE | A timestamp set to midnight |
| Yes or no | BOOLEAN | A text column holding Y or yes or 1 |
| A fixed list such as status | A small lookup table or an enum | Free text that gains typos over time |
| Phone numbers | Text in one normalized format | Integers which drop leading zeros and plus signs |

Store times in UTC and convert to Indian time only when showing them. Mixing time zones inside the database causes off by five and a half hours bugs that are painful to trace.

---

## 7. Naming Conventions

Names are read thousands of times and changed almost never. Pick a style once and use it everywhere.

- **Use one case style** such as snake_case for every table and column.
- **Pick plural or singular table names** and stick to it such as patients and doctors.
- **Name foreign keys after the table they point to** such as doctor_id and clinic_id.
- **Add created_at and updated_at** to every table. They answer many support questions later.
- **Start booleans with is or has** such as is_active so their meaning is obvious.
- **Avoid reserved words** such as user and order as table names because many databases then force you to quote them in every query.

---

## 8. Let the Database Enforce Rules

Application code has bugs and many code paths write to the same tables. Rules enforced by the database hold no matter which code writes.

- **NOT NULL** on columns that must always have a value such as starts_at.
- **Foreign keys** so an appointment cannot point to a doctor who does not exist.
- **UNIQUE** on values that must not repeat such as a patient's phone.
- **CHECK** constraints for simple rules such as a fee above zero.
- **Unique slot rule** on doctor_id and starts_at together so one doctor cannot be booked twice in one slot.

Fixed slots make double booking easy to block with that unique rule. When appointments have flexible lengths PostgreSQL offers an exclusion constraint. It rejects any new row for the same doctor whose time range overlaps an existing one.

---

## 9. Common Patterns

Some problems appear in almost every schema. These patterns are well tested answers.

| Need | Pattern | Watch Out For |
|---|---|---|
| Keep deleted rows for history | Soft delete with a deleted_at column | Every query must filter deleted rows |
| Know who changed what | created_at and updated_at plus an audit table | Audit tables grow fast |
| Track old values | A history table with valid from and valid to times | Queries for a past date need care |
| Flexible attributes per item | A JSON column such as JSONB in PostgreSQL | Hard to enforce types inside the JSON |
| Categories inside categories | Parent ID column or a closure table | Deep trees need recursive queries |

Two patterns cause trouble often. **Entity attribute value** tables store every field as a row of name and value. They look flexible but make simple queries slow and types impossible to enforce. **Polymorphic links** where one column points to different tables depending on another column cannot have a real foreign key. Prefer separate link columns or separate tables.

---

## 10. Schema Design in NoSQL

NoSQL databases still have a schema. It just lives in your application and your access patterns instead of in table definitions.

| Choice | Embed the Data | Reference by ID |
|---|---|---|
| Example in MongoDB | Store a clinic's address inside each doctor document | Store only clinic_id in the doctor document |
| Reads | One read gets everything | Needs a second lookup |
| Updates | Change it in every copy | Change it in one place |
| Best when | Data is read together and rarely changes | Data is shared or changes often or grows without limit |

Document databases have limits that shape design. A MongoDB document can be at most 16 MB so a list that grows forever such as every appointment of a doctor must not be embedded. DynamoDB designs usually start from access patterns and often place several entity types in one table so a single query can fetch related items together.

---

## 11. A Worked Example

The Nashik team redesigns the schema. There are 60 clinics and 400 doctors and 250,000 patients and 900,000 appointments growing by 40,000 each month.

> 💡 **Dry Run**
> 
> - **Row size before:** each booking row repeats about 300 bytes of patient and doctor and clinic text. 900,000 rows hold about 270 MB of mostly duplicated text.
> - **Row size after:** an appointment row holds a few IDs and a timestamp and a status in about 60 bytes. 900,000 rows take about 54 MB and the names live once in their own tables.
> - **Phone change before:** 40,000 rows to update with a real chance of missing some.
> - **Phone change after:** one row in doctors. Every screen reads the new number at once.
> - **Tomorrow's slots before:** the query scans all 900,000 rows matching doctor names as text.
> - **Tomorrow's slots after:** the new composite index jumps straight to about 20 rows.
> - **Double booking:** a unique rule on the doctor and slot columns makes the second insert fail. The app shows the patient that the slot was just taken.

| Measure | One Big Table | Designed Schema |
|---|---|---|
| Storage for appointments | About 270 MB | About 54 MB |
| Rows touched for a phone change | 40,000 | 1 |
| Rows read for tomorrow's slots | About 900,000 | About 20 |
| Double bookings | Possible | Blocked by the database |

---

## 12. Designing for Change

No schema survives contact with real users unchanged. Design so that change is cheap.

- **Add rather than alter:** new nullable columns and new tables are safe changes. Renaming or retyping a busy column is risky.
- **Keep migrations in version control** so every environment has the same schema as the **Database Migrations** topic explains.
- **Avoid encoding meaning in IDs** such as clinic code inside a patient number because the meaning will change.
- **Plan for growth:** think about which tables will reach millions of rows and how they might be partitioned or archived later.

---

## 13. Common Mistakes

Most schema problems come from a short list.

- **Copying the same fact into many rows:** updates miss some copies and data starts to disagree.
- **No foreign keys:** orphan rows point to things that no longer exist.
- **Wrong types:** money in FLOAT and dates in text and phone numbers as integers.
- **Natural keys as primary keys:** a changed phone number breaks every reference.
- **Designing without the queries:** the schema is tidy but every important page is slow.
- **Comma separated lists in one column:** they cannot be indexed or joined properly.
- **Entity attribute value tables for everything:** flexibility at the cost of every query.

---

## 14. Questions Interviewers Ask

Schema design is part of almost every system design round. These answers cover the usual follow ups.

- **How do you start designing a schema?** List entities and relationships and the main queries first and then choose keys and types.
- **How do you store a many to many relationship?** A junction table holding both foreign keys with a unique constraint on the pair.
- **Auto increment or UUID?** Integers are compact and fast on one database. Time ordered UUIDs suit systems that create IDs in many places.
- **How would you prevent double booking?** A unique constraint on doctor and slot or an exclusion constraint for overlapping time ranges.
- **How do you store money?** DECIMAL or an integer count of the smallest unit such as paise.
- **When would you embed data in a document database?** When it is read together and bounded in size and rarely changes.

> **Golden Rule**
> 
> Store every fact in exactly one place and let the database enforce the rules. Then shape keys and indexes around the queries your app really runs.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Schema | Tables and columns and types and relationships and rules |
| Process | Entities then relationships then queries then keys |
| One to many | Foreign key on the many side |
| Many to many | Junction table with both IDs |
| Primary key | Surrogate key that never changes |
| Money | DECIMAL or integer paise |
| Time | Timestamp with time zone stored in UTC |
| Constraints | NOT NULL and foreign keys and UNIQUE and CHECK |
| Double booking | Unique slot rule or an exclusion constraint |
| NoSQL | Embed when read together and reference when shared |
| Change | Add columns and tables rather than altering busy ones |
