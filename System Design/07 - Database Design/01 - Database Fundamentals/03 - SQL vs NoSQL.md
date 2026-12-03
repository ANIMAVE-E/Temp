# SQL vs NoSQL

*Database Design › Database Fundamentals*

Source: https://algorithmxlr8.io/database-design/sql-vs-nosql

When you start a new project one of the first questions is which database to use. The answer usually begins with a bigger choice. Do you want a **SQL** database that stores data in related tables? Or a **NoSQL** database that stores documents or key value pairs or graphs? Both are mature and both run some of the largest apps in India. They make different promises. Picking the wrong one for a job causes pain that is hard to undo later.

![SQL uses tables with a fixed schema and joins across tables and strong ACID transactions. It scales up first and then adds replicas. NoSQL uses documents or keys with a flexible schema and data shaped for each query. It often uses eventual consistency and is built to spread across many nodes](../images/sql-vs-nosql/overview.png)

*Four ways the two worlds differ.*

This lesson explains how each side models data and keeps it correct and grows with traffic. You will learn which myths to drop and how to choose for a real product. A real story from a festival tent booking app in Kutch shows what happens when rules are skipped. Then you will run a demo that compares a flexible document store with a SQL table that has a uniqueness rule.

---

## 1. Understanding the Words

These terms come up in every SQL and NoSQL discussion.

- **SQL database:** A relational database that stores data in tables and is queried with SQL. PostgreSQL and MySQL are examples.
- **NoSQL database:** A database that does not use the relational table model. The name is read as not only SQL.
- **Schema:** The fixed shape of the data such as which columns a table has and their types.
- **Schemaless:** Records in the same collection can have different fields. The shape is checked by the app if at all.
- **Document:** One JSON like record that can hold nested lists and objects.
- **ACID:** Atomic and Consistent and Isolated and Durable. The promise that a transaction is all or nothing and safe.
- **Eventual consistency:** Copies of the data may differ for a short time but will agree soon.
- **Horizontal scaling:** Adding more machines and spreading the data across them.

> 💡 **Think of It Like This**
> 
> Think about two ways of serving lunch. A restaurant thali has fixed compartments. Every plate has a place for dal and sabzi and rice and roti and sweet. If a compartment is empty everyone can see it. To add a new dish the restaurant needs a new plate design.
> 
> A buffet plate has no compartments. Each guest fills it the way they like. It is quick and flexible and no two plates look the same. Nobody stops a guest from skipping the dal or taking three sweets.
> 
> **The thali is a SQL table with a fixed schema. The buffet plate is a NoSQL document. Changing the plate design is a schema migration. Nobody checking the buffet plate is what schemaless really means.**

---

## 2. How Each Side Shapes the Same Data

Take a tent in a festival tent city. It has a type and a price and a list of amenities and some photos.

![In SQL the data is split into three tables. Tents hold id and type and price. Amenities hold tent id and item. Photos hold tent id and url. In a document store one record for T7 holds type and price and a list of amenities and a list of photos](../images/sql-vs-nosql/shapes.png)

*Split into related tables or kept together as one record.*

SQL splits the data so each fact is stored once. To show a tent page you join the three tables. A document store keeps everything about the tent in one record. One read returns the whole page with no join.

```json
{
  "_id": "T7",
  "type": "Darbari",
  "price": 21000,
  "amenities": ["AC", "sofa", "private sit out"],
  "photos": ["front.jpg", "inside.jpg"]
}
```

This is why document stores feel fast to build with. The trouble starts when the same data is needed in many shapes or when several records must change together.

---

## 3. Consistency and Transactions

SQL databases were built around ACID transactions. A booking and its payment can be saved together so either both happen or neither does.

Many NoSQL systems were built for huge scale first. They often allow copies to disagree for a moment so that writes stay fast even when machines fail. This is called eventual consistency. Modern NoSQL products have closed much of the gap. MongoDB has supported multi document transactions since version 4.0. Yet transactions there are an extra feature you must reach for while in SQL they are the normal way of working.

| Question | SQL | NoSQL |
|---|---|---|
| Can several rows change all or nothing? | Yes and it is the normal way | Often yes in modern products with some limits |
| Does the database enforce links between records? | Yes with foreign keys | Usually no |
| Does every reader see the latest write at once? | Yes on a single primary | Depends on settings and may lag |
| Can a rule block duplicates? | Yes with UNIQUE constraints | Yes with unique indexes if you add them |

---

## 4. Scaling Up and Scaling Out

Growth is the other big difference. A SQL database usually starts on one strong machine. You scale it up with more CPU and RAM and add read replicas for read heavy traffic. Splitting it across many machines is possible but takes real work.

Most NoSQL databases were designed from day one to spread data across many machines. Adding a node adds capacity. That makes them a strong fit for very large write volumes such as chat messages or sensor readings.

Do not over learn this point. A single well tuned PostgreSQL server handles far more traffic than most Indian startups will ever see. Pick NoSQL for scale only when you can name the numbers that need it.

---

## 5. Choosing Between Them

Use the shape of your data and your correctness needs to choose. Popularity is a poor guide.

| Your Situation | Better Fit | Why |
|---|---|---|
| Money and bookings and inventory | SQL | Transactions and unique rules and foreign keys |
| Product catalog where items have very different fields | Document NoSQL | Each record keeps its own shape |
| Sessions and carts and caches | Key value NoSQL | Very fast lookups by one key |
| Billions of time stamped events | Wide column NoSQL | Spreads writes across many nodes |
| Friends and follows and recommendations | Graph NoSQL | Walks relationships quickly |
| Reports that slice data many ways | SQL | Joins and grouping in one query |

- **Myths About SQL**: SQL cannot scale. SQL is old and slow. Schemas slow teams down. All three are false for most products.
- **Myths About NoSQL**: NoSQL is always faster. NoSQL needs no design. NoSQL cannot do transactions. All three are false too.

Many real systems use both. That is called polyglot persistence. The story below ends exactly there.

> **Golden Rule**
> 
> Store money and bookings where rules are enforced. Use flexible stores for data that is mostly read and has many shapes.

---

## 6. A Real Story: Two Families and One Tent

Every winter the white desert of Kutch hosts the Rann Utsav. A tent city rises near Dhordo and full moon nights sell out weeks ahead.

A travel startup sold these tents online. Founder Hetvi Jadeja wanted the site live within a month. The team picked a document database for everything because it let them launch without designing tables. Tent listings fit it well since every tent type had different amenities and photos.

Bookings were stored the same way. The code checked if a tent was free on a night and then saved a booking. There was no rule in the database that blocked two bookings for the same tent and night.

On the busiest full moon weekend two families booked the same Darbari tent within the same second. Both requests saw the tent as free. Both saved a booking. Both paid. One family arrived after a long drive to find another family already inside.

![Request A and request B both check tent T7 for 24 November. Each sees it free and saves a booking. The result is two families for one tent](../images/sql-vs-nosql/double-booking.png)

*A check and a save with no rule between them.*

A unique index in the document store would have blocked the second booking. Nobody had added one because the team thought schemaless meant no rules were needed. Payments were also saved separately from bookings so a failed booking sometimes kept the money.

Developer Parth Thakkar split the data by what each part needed.

> 💡 **Step by Step**
> 
> - He moved bookings and payments to PostgreSQL.
> - He added a UNIQUE rule on the tent and the night.
> - A booking and its payment were saved in one transaction.
> - Tent listings and reviews stayed in the document store where their varied shapes fit well.
> - The booking table stored only the tent id that pointed to the listing.

![The booking app backend writes bookings and payments to PostgreSQL. It reads tent listings and reviews from a document store](../images/sql-vs-nosql/split.png)

*Each kind of data lives where its rules fit.*

The next season sold more tents than ever with zero double bookings. Listing pages stayed as fast as before.

---

## 7. Compare Both in JavaScript

This demo stores tents as flexible documents and books a tent with a check then insert flow. Then it books the same tent in a SQL table with a UNIQUE rule.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const tents = [
  { _id: "T7", type: "Darbari", price: 21000, amenities: ["AC", "sofa", "private sit out"], view: "white desert" },
  { _id: "T12", type: "Premium", price: 14000, amenities: ["AC"] },
  { _id: "T30", type: "Deluxe", price: 9000, heater: true, photos: ["front.jpg", "inside.jpg"] },
];

console.log("Document side: every tent can have its own shape");
for (const t of tents) console.log(`  ${t._id}: ${Object.keys(t).filter((k) => k !== "_id").join(", ")}`);
console.log(`  one lookup returns everything about T7: ${JSON.stringify(tents.find((t) => t._id === "T7"))}`);

console.log("");
console.log("Document side: booking with check then insert and no rule");
const bookings = [];
const isFree = (tent, night) => !bookings.some((b) => b.tent === tent && b.night === night);
const seenByA = isFree("T7", "2026-11-24");
const seenByB = isFree("T7", "2026-11-24");
if (seenByA) bookings.push({ tent: "T7", night: "2026-11-24", guest: "Mehta family" });
if (seenByB) bookings.push({ tent: "T7", night: "2026-11-24", guest: "Iyer family" });
console.log(`  bookings for T7 on 24 Nov: ${bookings.map((b) => b.guest).join(" and ")}`);

console.log("");
console.log("SQL side: a UNIQUE rule on tent and night");
const db = new DatabaseSync(":memory:");
db.exec(`CREATE TABLE bookings (
  id INTEGER PRIMARY KEY,
  tent TEXT NOT NULL,
  night TEXT NOT NULL,
  guest TEXT NOT NULL,
  UNIQUE (tent, night)
)`);
const book = db.prepare("INSERT INTO bookings (tent, night, guest) VALUES (?, ?, ?)");
for (const guest of ["Mehta family", "Iyer family"]) {
  try {
    book.run("T7", "2026-11-24", guest);
    console.log(`  ${guest}: booked`);
  } catch (err) {
    console.log(`  ${guest}: refused (${err.message})`);
  }
}
```

Save the file as sql_vs_nosql.mjs and run `node sql_vs_nosql.mjs` in a terminal.

```plaintext
Document side: every tent can have its own shape
  T7: type, price, amenities, view
  T12: type, price, amenities
  T30: type, price, heater, photos
  one lookup returns everything about T7: {"_id":"T7","type":"Darbari","price":21000,"amenities":["AC","sofa","private sit out"],"view":"white desert"}

Document side: booking with check then insert and no rule
  bookings for T7 on 24 Nov: Mehta family and Iyer family

SQL side: a UNIQUE rule on tent and night
  Mehta family: booked
  Iyer family: refused (UNIQUE constraint failed: bookings.tent, bookings.night)
```

Here is what each part of the code does.

1. **tents.** Three documents that each have a different set of fields.
2. **isFree.** Checks for an existing booking. Both requests run it before either one saves.
3. **The two pushes.** Both requests save because both saw the tent as free.
4. **The bookings table.** UNIQUE on tent and night makes the database itself refuse a second booking.
5. **The loop.** Tries both families and prints whether each booking was accepted.

The document side shows the strength of flexible records. One lookup returns a full tent. It also shows the risk. With no rule both families are booked. The SQL side lets the first family in and refuses the second with a clear error.

Try these changes yourself.

1. Add a unique check to the document side and make it refuse the second booking.
2. Add a payments table and save a booking and its payment in one transaction.
3. Add a new field to one tent document and see that nothing else has to change.

---

## 8. Common Mistakes

These mistakes come from picking a side for the wrong reasons.

- Choosing NoSQL because it sounds modern and not because the data needs it.
- Thinking schemaless means no rules are needed.
- Storing money in a system without transactions and unique rules.
- Forcing a varied catalog into one SQL table with fifty empty columns.
- Assuming SQL cannot handle growth before measuring anything.
- Using one database for every kind of data when two would fit better.

---

## 9. Interview Questions

These questions come up in almost every backend interview.

| Question | Short Answer |
|---|---|
| What is the main difference between SQL and NoSQL? | SQL stores related tables with a fixed schema and joins. NoSQL uses other models like documents or key value with flexible schemas. |
| What does NoSQL stand for? | Not only SQL. |
| What are the main NoSQL families? | Document and key value and wide column and graph. |
| Do NoSQL databases support transactions? | Many modern ones do. MongoDB has multi document transactions since 4.0. SQL databases make them the default. |
| What is eventual consistency? | Copies may differ for a short time but will agree soon. |
| When would you pick a document database? | When records have varied shapes and are mostly read as a whole. |
| What is polyglot persistence? | Using different databases for different parts of one system. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- SQL keeps related tables with fixed columns and gives joins and ACID.
- NoSQL uses documents or keys or wide columns or graphs with flexible schemas.
- NoSQL was built to spread across many machines while SQL usually scales up first.
- Schemaless does not mean rule free.
- Money and bookings belong where rules and transactions are enforced.
- Many systems use both and pick per kind of data.

The next lesson **Types of Databases** walks through every major database family and the job each one does best.
