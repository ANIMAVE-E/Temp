# Entity Relationship Diagrams

*Database Design › Data Modeling*

Source: https://algorithmxlr8.io/database-design/entity-relationship-diagrams

The previous lesson found the entities and attributes of a business. An entity relationship diagram or ERD puts them on one page. Boxes stand for entities and lines show how they link. Marks at each end of a line say how many rows sit on that side and whether the link is required. Teams draw it before any CREATE TABLE because moving a line on a whiteboard is free. Moving a foreign key in a live database costs a migration.

![A Farmer places one to many Bookings. Booking and Harvester and Operator each link one to many to a Harvest run. Operator keeps a lead_id that points to another Operator](../images/entity-relationship-diagrams/overview.png)

*The whole hire business on one page before any SQL.*

This lesson covers the building blocks and the two common notations. You will read every end symbol and learn degree and participation and a method that goes from requirements to tables. A story from a harvester hire business in Parbhani shows a missing line that cost operators their pay. The demo builds the tables in SQLite and reads the links back from the schema.

---

## 1. Understanding the Words

These words appear on every ERD and in every DBMS paper.

| Term | Meaning | Example |
|---|---|---|
| ER diagram | A picture of entities and their relationships | The whiteboard drawing |
| Entity | A box for a thing the business tracks | Farmer |
| Attribute | A fact kept about an entity | acres |
| Relationship | A named link between entities | Farmer places Booking |
| Cardinality | The most rows allowed at one end of a link | Many bookings per farmer |
| Optionality | The fewest rows required at one end | At least one farmer per booking |
| Participation | Whether every instance must join in | Every booking has a farmer |
| Degree | How many entity types share one relationship | Two for places |

Cardinality and optionality are the two questions asked at each end of a line. At most how many? At least how many?

> 💡 **Think of It Like This**
> 
> Think about the planning chart a family draws before a wedding. Each guest family gets a box with names and arrival train. Rooms and cars get boxes too. Lines join each family to its room and each car to the families it fetches.
> 
> A stroke on a line means one and a fan of strokes means many. A small circle means maybe. An aunt taps a line and says her family needs two rooms. Fixing that costs one eraser stroke. After the hotel advance is paid it costs real money.
> 
> **The chart is the ERD. Boxes are entities and the names inside are attributes. Lines are relationships and the strokes are the notation. The elders are the business review and paying the advance is CREATE TABLE.**

---

## 2. Why Teams Draw the Diagram First

Writing tables straight from a feature list feels faster for about a week.

- **Owners can read it.** Few owners read DDL but any owner can point at a line and say a booking gets two machines.
- **Changes are cheap.** A line moves in a second. A foreign key moved after a season of data needs a migration and a backfill.
- **Gaps show up.** A box with no lines or a fact with no home stands out on one page.
- **Interviews expect it.** Schema rounds usually start with this drawing.

ERDs come in three levels of detail.

| Level | Shows | Made For |
|---|---|---|
| Conceptual | Entities and named relationships | Business owners |
| Logical | Attributes and keys and end marks | Developers |
| Physical | Column types and indexes and foreign key columns | The database |

---

## 3. Chen Notation

Peter Chen introduced the ER model in 1976. His notation gives every concept its own shape.

![Farmer rectangle with ovals name and underlined farmer_id. A places diamond joins Farmer with 1 and Booking with N. Booking has ovals booking_no and acres](../images/entity-relationship-diagrams/chen.png)

*Rectangles for entities and a diamond for the link and ovals for attributes.*

| Shape | Means |
|---|---|
| Rectangle | Entity |
| Double rectangle | Weak entity |
| Oval | Attribute with an underlined name for a key |
| Double oval | Multivalued attribute |
| Dashed oval | Derived attribute |
| Diamond | Relationship with a double diamond for a weak entity |
| 1 and N and M on lines | Cardinality |
| Double line | Total participation |

The thick line in the picture stands for the double line. University exams and GATE use Chen but it gets crowded because twelve columns need twelve ovals.

---

## 4. Crow's Foot Notation

This notation keeps attributes inside the box and drops the diamond. All the counting lives in the marks at each end of a line.

![FARMER to BOOKING is exactly one to zero or many. BOOKING to HARVEST_RUN is exactly one to one or many. HARVESTER and OPERATOR each link exactly one to zero or many runs. OPERATOR has an optional lead](../images/entity-relationship-diagrams/crowsfoot.png)

*The same business drawn with a pair of marks at every end.*

The mark next to the box is the maximum. A bar means one and the three pronged foot means many. The mark further out is the minimum. A circle means zero and a bar means one.

| Marks | Name | Read As |
|---|---|---|
| Bar and bar | One and only one | Exactly one is required |
| Circle and bar | Zero or one | May be missing |
| Bar and crow's foot | One or many | At least one is required |
| Circle and crow's foot | Zero or many | Any number including none |

Read each line both ways. Each farmer places zero or many bookings. Each booking is placed by exactly one farmer. If either sentence sounds wrong to the owner the line is wrong.

Teams often keep ERDs in Mermaid. The two characters beside the dashes are the two marks.

```plaintext
erDiagram
  FARMER    ||--o{ BOOKING     : places
  BOOKING   ||--|{ HARVEST_RUN : "is cut in"
  HARVESTER ||--o{ HARVEST_RUN : "works in"
  OPERATOR  ||--o{ HARVEST_RUN : drives
  OPERATOR  |o--o{ OPERATOR    : leads
```

- **Chen**: Best for learning and exams. Every attribute is a shape so diagrams grow large.
- **Crow's Foot**: Best for real schemas. Compact boxes with an exact minimum and maximum at each end.

---

## 5. Relationship Names and Degree

Name every relationship with a verb such as places or drives. Avoid vague words like has.

The degree of a relationship is the number of entity types in it.

![Unary degree 1 links a type to itself like employee manages employee. Binary degree 2 links two types like farmer places a booking. Ternary degree 3 joins three types like operator drives a harvester on a booking](../images/entity-relationship-diagrams/degree.png)

*Degree counts the entity types in one relationship.*

A unary or recursive relationship links a type to itself. Every employee has a manager who is also an employee. In tables it becomes a column such as manager_id that points at its own table.

Binary links are the most common. Their maximums come in three shapes called one to one and one to many and many to many. The next four lessons cover each one in depth.

A ternary relationship joins three types in one fact. Pratik drove harvester 4417 on booking S26101. Split into pairs and you only learn that Pratik and machine 4417 each worked on S26101. With two drivers and two machines on a booking you lose who drove which. Crow's foot draws a ternary link as a box with three lines called an associative entity.

> **Golden Rule**
> 
> Before splitting a three way fact into pairs check that the pairs can rebuild the original rows. If not then keep one relationship.

---

## 6. Total and Partial Participation

Participation asks whether every instance must take part in a relationship.

- **Total Participation**: Every booking has a farmer. Chen draws a double line on the Booking side while crow's foot puts a bar as the minimum at the Farmer end.
- **Partial Participation**: A new farmer may not have booked yet. Chen draws a single line on the Farmer side while crow's foot puts a circle at the Booking end.

On the child side total participation becomes a NOT NULL foreign key and partial becomes a nullable column like lead_id. The parent side is harder because no foreign key can force a booking to have a run. Save the booking and its runs in one transaction and check the count or use a trigger.

> **Golden Rule**
> 
> Mark the minimum at both ends of every line. A missing circle or bar is a NOT NULL you forgot or a rule nobody enforces.

---

## 7. Drawing an ERD From Requirements

Start from the owner's own sentences and not from a screen design.

```plaintext
Farmers call to book a harvester for their soybean field. We note the village and the acres.
When we take a booking we decide which machines go and who drives each one.
A big field may get two or three machines on the same day with a different driver on each.
Operators earn 150 rupees for every acre they cut. Every new operator works under a lead operator.
```

Then follow the same steps every time.

1. **List the nouns.** Keep those with their own identity. Village and acres become attributes.
2. **Find the verbs between nouns.** Book and drive and work under are candidate relationships.
3. **Count the types in each verb.** Driving on a booking needs three so it is ternary. Working under a lead is unary.
4. **Ask at most and at least at both ends.** Draw the marks.
5. **Place keys and relationship attributes.** Acres cut needs operator and machine and booking together so it sits on the run.
6. **Read every line aloud to the owner.** Fix whatever makes him frown.
7. **Only then write tables.**

---

## 8. Turning the Diagram Into Tables

A finished ERD converts into tables with a few fixed rules.

| ERD Piece | Becomes |
|---|---|
| Strong entity | A table with a PRIMARY KEY |
| Weak entity | A table keyed by owner key plus partial key |
| One to many line | A foreign key on the many side |
| Exactly one at the parent end | That foreign key is NOT NULL |
| Unary line | A foreign key to its own table |
| Ternary relationship | A table with three foreign keys and its own attributes |
| One to one or many to many | A UNIQUE foreign key or a junction table |

```sql
CREATE TABLE operators (
  id        INTEGER PRIMARY KEY,
  full_name TEXT NOT NULL,
  lead_id   INTEGER REFERENCES operators(id)
);

CREATE TABLE bookings (
  id         INTEGER PRIMARY KEY,
  booking_no TEXT    NOT NULL UNIQUE,
  farmer_id  INTEGER NOT NULL REFERENCES farmers(id),
  crop       TEXT    NOT NULL,
  acres      INTEGER NOT NULL CHECK (acres > 0)
);

CREATE TABLE harvest_runs (
  booking_id   INTEGER NOT NULL REFERENCES bookings(id),
  harvester_id INTEGER NOT NULL REFERENCES harvesters(id),
  operator_id  INTEGER NOT NULL REFERENCES operators(id),
  acres_cut    INTEGER NOT NULL CHECK (acres_cut > 0),
  PRIMARY KEY (booking_id, harvester_id)
);
```

The owner said each machine on a booking has one driver. So the key is booking_id plus harvester_id. If drivers could swap mid field the key would need operator_id too. Business rules choose the key of a ternary table.

---

## 9. A Real Story: The Second Harvester

Parbhani in Marathwada grows soybean on most of its farms and the harvest is packed into a few weeks of October.

A harvester hire business there ran nine combine harvesters with fourteen operators. Owner Dattatray Bhosale took about 1,100 bookings a season. Operators earned ₹150 for every acre they cut.

Developer Rupali Chavan copied the paper booking slip straight into tables. It had one box for the machine and one for the operator. So bookings got one harvester_id and one operator_id. Nobody drew a diagram because the slip looked simple.

Big fields broke it. A 40 acre field got two machines on one day and the second driver went into remarks. Pay came from booking acres and the operator on the slip. Pratik Borkar was paid for all 40 acres and Harshad Bagal got nothing for his 18. By the end of October pay slips were wrong by ₹41,250.

![A paper slip with one operator box became one operator_id column. The second driver went into remarks and October pay went wrong by ₹41,250](../images/entity-relationship-diagrams/story.png)

*A form copied into a table with no diagram in between.*

Rupali stopped coding and took a marker.

> 💡 **Step by Step**
> 
> - She drew farmers and bookings and harvesters and operators as boxes.
> - She read one line aloud as each booking is driven by exactly one operator. Dattatray stopped her at once.
> - That line became a harvest run box joined to booking and harvester and operator. Acres cut moved onto it.
> - New operators train under a lead so she drew a leads line from operator back to itself with a circle at the lead end.
> - She marked the minimums. A booking needs a farmer and at least one run.
> - She built the tables and one transaction that saves a booking with its runs.
> - The office typed October again from the slips and pay came from acres cut on each run.

Corrected pay went out within a week. When Dattatray later asked for a diesel log Rupali added one box and one line before any code.

---

## 10. Build the Harvest Schema in SQLite

This demo builds the ERD as tables and reads each relationship back from the schema. It prints the unary and ternary rows and compares pay under both designs before testing the rules.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
  PRAGMA foreign_keys = ON;
  CREATE TABLE farmers (
    id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    village TEXT NOT NULL
  );
  CREATE TABLE harvesters (
    id INTEGER PRIMARY KEY,
    reg_no TEXT NOT NULL UNIQUE
  );
  CREATE TABLE operators (
    id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    lead_id INTEGER REFERENCES operators(id)
  );
  CREATE TABLE bookings (
    id INTEGER PRIMARY KEY,
    booking_no TEXT NOT NULL UNIQUE,
    farmer_id INTEGER NOT NULL REFERENCES farmers(id),
    crop TEXT NOT NULL,
    acres INTEGER NOT NULL CHECK (acres > 0)
  );
  CREATE TABLE harvest_runs (
    booking_id INTEGER NOT NULL REFERENCES bookings(id),
    harvester_id INTEGER NOT NULL REFERENCES harvesters(id),
    operator_id INTEGER NOT NULL REFERENCES operators(id),
    acres_cut INTEGER NOT NULL CHECK (acres_cut > 0),
    PRIMARY KEY (booking_id, harvester_id)
  );

  INSERT INTO farmers VALUES (1, 'Shankar Thorat', 'Pathri'), (2, 'Vitthal Dhage', 'Jintur'), (3, 'Manisha Salunke', 'Selu');
  INSERT INTO harvesters VALUES (1, 'MH22 AB 4417'), (2, 'MH22 AB 4418'), (3, 'MH22 AC 1093');
  INSERT INTO operators VALUES (1, 'Yogesh Sonawane', NULL), (2, 'Pratik Borkar', 1), (3, 'Harshad Bagal', 1), (4, 'Avinash Hiwale', 1);
  INSERT INTO bookings VALUES (1, 'S26101', 1, 'soybean', 40), (2, 'S26102', 2, 'soybean', 12);
  INSERT INTO harvest_runs VALUES (1, 1, 2, 22), (1, 2, 3, 18), (2, 1, 2, 12);

  CREATE TABLE first_bookings (
    booking_no TEXT PRIMARY KEY,
    acres INTEGER NOT NULL,
    harvester_id INTEGER,
    operator_id INTEGER
  );
  INSERT INTO first_bookings VALUES ('S26101', 40, 1, 2), ('S26102', 12, 1, 2);
`);

const run = (label, sql) => {
  try {
    db.exec(sql);
    console.log(`  ${label}: saved`);
  } catch (err) {
    console.log(`  ${label}: refused (${err.message})`);
  }
};

console.log("relationships read back from the schema:");
const links = db.prepare(`
  SELECT m.name AS child, f."from" AS col, f."table" AS parent, i."notnull" AS required
  FROM sqlite_master m
  JOIN pragma_foreign_key_list(m.name) f
  JOIN pragma_table_info(m.name) i ON i.name = f."from"
  WHERE m.type = 'table'
  ORDER BY m.name, f."from"`).all();
for (const r of links) console.log(`  ${r.child}.${r.col} -> ${r.parent}  ${r.required ? "one and only one" : "zero or one"}`);
console.log("");

console.log("unary: each operator and the lead");
for (const r of db.prepare("SELECT o.full_name AS name, l.full_name AS lead FROM operators o LEFT JOIN operators l ON l.id = o.lead_id ORDER BY o.id").all()) {
  console.log(`  ${r.name}  lead: ${r.lead ?? "none"}`);
}
console.log("");

console.log("ternary: who ran which harvester on which booking");
for (const r of db.prepare(`SELECT b.booking_no, h.reg_no, o.full_name, r.acres_cut
  FROM harvest_runs r JOIN bookings b ON b.id = r.booking_id
  JOIN harvesters h ON h.id = r.harvester_id JOIN operators o ON o.id = r.operator_id
  ORDER BY b.id, h.id`).all()) {
  console.log(`  ${r.booking_no}  ${r.reg_no}  ${r.full_name}  ${r.acres_cut} acres`);
}
console.log("");

console.log("operator pay at 150 rupees an acre:");
const pay = db.prepare(`SELECT o.full_name,
  (SELECT COALESCE(SUM(acres), 0) FROM first_bookings WHERE operator_id = o.id) * 150 AS first_design,
  (SELECT COALESCE(SUM(acres_cut), 0) FROM harvest_runs WHERE operator_id = o.id) * 150 AS erd_design
  FROM operators o WHERE o.id IN (2, 3) ORDER BY o.id`).all();
for (const r of pay) console.log(`  ${r.full_name}  first design ${r.first_design}  ERD design ${r.erd_design}`);
console.log("");

console.log("partial participation:");
const names = (sql) => db.prepare(sql).all().map((r) => r.n).join(" and ");
console.log(`  farmers with no booking: ${names("SELECT full_name AS n FROM farmers WHERE id NOT IN (SELECT farmer_id FROM bookings) ORDER BY id")}`);
console.log(`  harvesters with no run: ${names("SELECT reg_no AS n FROM harvesters WHERE id NOT IN (SELECT harvester_id FROM harvest_runs) ORDER BY id")}`);
console.log(`  operators with no run: ${names("SELECT full_name AS n FROM operators WHERE id NOT IN (SELECT operator_id FROM harvest_runs) ORDER BY id")}`);
console.log("");

console.log("rule checks:");
run("booking with no farmer", "INSERT INTO bookings VALUES (3, 'S26103', NULL, 'soybean', 9)");
run("second operator on 4417 for S26101", "INSERT INTO harvest_runs VALUES (1, 1, 4, 5)");
run("run for booking id 9", "INSERT INTO harvest_runs VALUES (9, 3, 4, 5)");
run("new operator with no lead", "INSERT INTO operators VALUES (5, 'Shubham Gite', NULL)");
```

Save the file as erd_harvest.mjs and run `node erd_harvest.mjs` in a terminal.

```plaintext
relationships read back from the schema:
  bookings.farmer_id -> farmers  one and only one
  harvest_runs.booking_id -> bookings  one and only one
  harvest_runs.harvester_id -> harvesters  one and only one
  harvest_runs.operator_id -> operators  one and only one
  operators.lead_id -> operators  zero or one

unary: each operator and the lead
  Yogesh Sonawane  lead: none
  Pratik Borkar  lead: Yogesh Sonawane
  Harshad Bagal  lead: Yogesh Sonawane
  Avinash Hiwale  lead: Yogesh Sonawane

ternary: who ran which harvester on which booking
  S26101  MH22 AB 4417  Pratik Borkar  22 acres
  S26101  MH22 AB 4418  Harshad Bagal  18 acres
  S26102  MH22 AB 4417  Pratik Borkar  12 acres

operator pay at 150 rupees an acre:
  Pratik Borkar  first design 7800  ERD design 5100
  Harshad Bagal  first design 0  ERD design 2700

partial participation:
  farmers with no booking: Manisha Salunke
  harvesters with no run: MH22 AC 1093
  operators with no run: Yogesh Sonawane and Avinash Hiwale

rule checks:
  booking with no farmer: refused (NOT NULL constraint failed: bookings.farmer_id)
  second operator on 4417 for S26101: refused (UNIQUE constraint failed: harvest_runs.booking_id, harvest_runs.harvester_id)
  run for booking id 9: refused (FOREIGN KEY constraint failed)
  new operator with no lead: saved
```

Here is what each part of the code does.

1. **The five tables.** Four entities plus harvest_runs for the ternary link.
2. **first_bookings.** The old design kept only to compare pay.
3. **The relationship query.** Joins sqlite_master with pragma_foreign_key_list and pragma_table_info. NOT NULL marks a mandatory end.
4. **The self join.** Prints each operator with the lead.
5. **run.** Tries one statement and prints whether it was saved or refused.

The schema remembers the end marks and tools use this to draw an ERD from a live database. Each operator is paid for his own acres. Manisha Salunke has no booking while harvester MH22 AC 1093 and Avinash Hiwale have no run. Nothing complains because their participation is partial.

Try these changes yourself.

1. Add a field_no column and decide whether fields deserve their own box.
2. Add operator_id to the primary key of harvest_runs and save two drivers on one machine.
3. Write a query for bookings with no run and decide where that rule should live.

---

## 11. Common Mistakes

These show up in first ERDs and interview answers.

- Copying a paper form straight into tables.
- Leaving lines unnamed or calling them all has.
- Marking only the maximum at each end.
- Reading a line in one direction only.
- Splitting a three way fact into binary pairs.
- Putting a relationship attribute on one entity.

---

## 12. Interview Questions

These are common in DBMS rounds and schema design rounds.

| Question | Short Answer |
|---|---|
| What are the main Chen shapes? | Rectangles for entities and ovals for attributes and diamonds for relationships. |
| What do the two marks at a crow's foot end mean? | The mark next to the box is the maximum. The outer mark is the minimum. |
| What is the degree of a relationship? | The number of entity types in it. Unary is one and ternary is three. |
| Total versus partial participation? | Total means every instance must take part. Partial means some may stay out. |
| How do you map a ternary relationship? | A table with a foreign key to each entity plus the relationship attributes. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- An ERD shows entities as boxes and relationships as named lines.
- Chen uses rectangles and ovals and diamonds. Crow's foot marks the line ends.
- Next to the box is the maximum and further out is the minimum.
- Degree counts entity types from unary to ternary.
- Total participation is NOT NULL on the child side and a transaction check on the parent side.
- Entities become tables and ternary links get their own table.

The next lesson **One to One Relationships** takes the rarest line on an ERD and shows when two tables should hold exactly one row for each other.
