# What Is a Database

*Database Design › Database Fundamentals*

Source: https://algorithmxlr8.io/database-design/what-is-a-database

Every app you use remembers things. Your bank remembers every rupee you sent. A food app remembers your address and your last ten orders. A college remembers every mark of every student for years. That memory does not live inside the app. It lives in a **database**. A database is an organised collection of data that is stored safely and managed by special software so that many people and programs can use it at the same time.

![A mobile app and a website and a billing counter all talk to the DBMS which is the software in charge. The DBMS reads and writes the stored data kept as tables on disk](../images/what-is-a-database/overview.png)

*Apps never touch the files directly. The DBMS sits in between.*

This lesson explains what a database is and how it differs from plain files and spreadsheets. You will see what a database gives you that a file cannot. A real story from a sweet shop in Tirunelveli shows how festival orders vanished from a shared file. Then you will run a demo that loses an order with a file and keeps it with a real database.

---

## 1. Understanding the Words

These words come up in every lesson of this course.

- **Data:** Raw facts such as a number or a name or a date.
- **Information:** Data with meaning attached so a person can act on it.
- **Database:** An organised collection of related data stored so it can be found and changed easily.
- **DBMS:** Database Management System. The software that stores the data and answers questions about it. MySQL and PostgreSQL and MongoDB are examples.
- **Record:** One entry such as one order or one student. In a table it is one row.
- **Field:** One piece of a record such as the price or the phone number. In a table it is one column.
- **Query:** A question or command sent to the database such as show all orders for today.
- **Persistence:** Data stays saved after the program stops or the machine restarts.

> 💡 **Think of It Like This**
> 
> Think about an old wholesale shop in a grain market. The munim keeps every sale in a thick red bahi khata. Only he can write in it. When two buyers come at once one has to wait. Finding what one trader owed last Diwali takes an hour of turning pages. If the book gets wet in the monsoon the records are gone.
> 
> Now picture the same shop with a computer system. Three clerks enter sales at the same time. A search shows any trader's dues in a second. Totals for the month appear with one click. A copy is saved every night in a safe place.
> 
> **The bahi khata is a file. The computer system is a database. The rules that let three clerks write at once and the nightly copy are what the DBMS adds.**

---

## 2. Data and Information and a Database

These three words are often mixed up. The difference is about meaning and organisation.

![Data is raw facts such as 450 and 2 kg and 14 Nov. Information is facts with meaning such as order 450 is 2 kg of halwa for 14 Nov. A database keeps every order stored and searchable and safe](../images/what-is-a-database/data-info.png)

*Raw facts become useful once they have meaning and a safe home.*

A single number like 450 means nothing alone. Once you know it is an order number for 2 kg of halwa due on 14 November it becomes information. A database stores thousands of such orders in a fixed structure. Then anyone can ask questions like how much halwa is due on Diwali morning.

---

## 3. Why Not Just Use Files or Spreadsheets

Small businesses often start with an Excel sheet or a JSON file. That works for one person. It breaks once several people and programs need the same data.

- **Files and Spreadsheets**: The whole file is read and written as one piece. Two people saving at the same time overwrite each other. Anyone with the file sees everything. A crash in the middle of saving can corrupt it.
- **A Database**: Each change touches only the rows it needs. Many users write at the same time without losing work. Each user gets only the access they need. Every change is logged so a crash cannot leave half saved data.

Here are the classic problems with keeping important data in files.

| Problem | What It Looks Like in Real Life |
|---|---|
| Lost updates | Two staff save the same sheet and one person's changes vanish |
| Duplicate data | The customer phone number sits in four sheets with four different values |
| No rules | Someone types two kg in a number column and every total breaks |
| Hard questions | Finding last month's top customers needs an hour of copy and paste |
| No access control | The delivery boy can open the profit sheet |
| Crash damage | Power cut while saving and the file will not open |

The first problem is the most dangerous because nobody notices it until a customer complains.

![Counter A and counter B both read the file with 10 orders. Each adds one order and saves 11 orders. The file keeps only B's copy so A's order is gone](../images/what-is-a-database/lost-update.png)

*Two saves of the whole file and one order quietly disappears.*

---

## 4. What a Database Gives You

A DBMS adds a set of guarantees on top of plain storage. These are the reasons every serious product uses one.

![Durability means saved data survives a crash. Queries let you ask any question in one line. Concurrency lets many users write at once safely. Integrity rules block bad data. Security lets each user see only what is allowed. Recovery gives backups and point in time restore](../images/what-is-a-database/features.png)

*Six guarantees that a plain file cannot give you.*

A short query shows how much easier questions become.

```sql
SELECT item, SUM(kg) AS total_kg
FROM orders
WHERE due_date = '2026-11-14'
GROUP BY item
ORDER BY total_kg DESC;
```

One line asks how much of each sweet is due on one day. The database finds the rows and adds them up. In a spreadsheet that is a filter and a pivot table and a prayer that nobody edits the sheet while you work.

> **Golden Rule**
> 
> If more than one person or program writes the same data then it belongs in a database and not in a file.

---

## 5. Where the Database Sits in an App

In a real product users never talk to the database directly. Their app calls a backend API and only the backend talks to the database.

1. The user taps place order in the app.
2. The app sends a request to the backend API.
3. The backend checks the request and sends a query to the DBMS.
4. The DBMS writes the order to disk and confirms it.
5. The backend answers the app and the app shows a confirmation.

This keeps the database password on the server and lets the backend check every change. The rest of this course is about designing what sits inside that database so it stays fast and correct as the data grows.

---

## 6. A Real Story: The Diwali Orders That Vanished

Tirunelveli is famous across Tamil Nadu for its soft and glossy wheat halwa. Before Deepavali every sweet shop in the town takes hundreds of advance orders.

A well known halwa shop there had three counters. Owner Lakshmi Subramanian kept all advance orders in one Excel file on a shared folder. Each counter opened the file and added new orders and saved it. For years the rush was small enough that it worked.

One Deepavali the shop took orders on every counter at the same time. Two counters often had the file open together. Whoever saved last wiped out the other counter's new rows. Nobody saw an error message.

On Deepavali morning sixty customers arrived with receipts for orders that were not in the file. The kitchen had made too little halwa. The shop lost money and trust in one morning.

Her nephew Karthik Raja worked as a backend developer in Chennai. He moved the orders into a proper database with a small web form for each counter.

> 💡 **Step by Step**
> 
> - He created an orders table with a column for the customer and the item and the weight and the due date.
> - Each counter now inserted one row per order instead of saving the whole file.
> - He made the weight and the due date required so half filled orders were rejected.
> - Every order got a unique number from the database that was printed on the receipt.
> - A query showed the kitchen exactly how many kilos to make for each day.
> - The database was backed up every night to a second machine.

The next Deepavali the shop took more orders than ever and every single receipt matched a row. The kitchen planned its batches from the daily query and nothing ran short.

---

## 7. See the Lost Order in JavaScript

This demo first stores orders in a JSON file the way the shop did. Two counters read the file at the same moment and each saves its own copy. Then it does the same work with a real SQLite database.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { DatabaseSync } from "node:sqlite";

const file = join(tmpdir(), "halwa-orders.json");
writeFileSync(file, JSON.stringify([{ id: 1, item: "Halwa", kg: 1 }]));

const readOrders = () => JSON.parse(readFileSync(file, "utf8"));
const saveOrders = (orders) => writeFileSync(file, JSON.stringify(orders));

const counterA = readOrders();
const counterB = readOrders();
counterA.push({ id: 2, item: "Halwa", kg: 2 });
counterB.push({ id: 3, item: "Mixture", kg: 0.5 });
saveOrders(counterA);
saveOrders(counterB);

console.log("File approach");
console.log(`  orders taken: 3  orders in the file: ${readOrders().length}`);
console.log(`  ${JSON.stringify(readOrders())}`);
rmSync(file);

const db = new DatabaseSync(":memory:");
db.exec("CREATE TABLE orders (id INTEGER PRIMARY KEY, item TEXT NOT NULL, kg REAL NOT NULL)");
const addOrder = db.prepare("INSERT INTO orders (item, kg) VALUES (?, ?)");
addOrder.run("Halwa", 1);
addOrder.run("Halwa", 2);
addOrder.run("Mixture", 0.5);

console.log("");
console.log("Database approach");
console.log(`  orders in the table: ${db.prepare("SELECT COUNT(*) AS n FROM orders").get().n}`);
console.log(`  halwa to prepare: ${db.prepare("SELECT SUM(kg) AS kg FROM orders WHERE item = 'Halwa'").get().kg} kg`);
try {
  addOrder.run("Halwa", null);
} catch (err) {
  console.log(`  rejected a bad order: ${err.message}`);
}
```

Save the file as orders_demo.mjs and run `node orders_demo.mjs` in a terminal. Node may print a short warning that SQLite support is still young. You can ignore it.

```plaintext
File approach
  orders taken: 3  orders in the file: 2
  [{"id":1,"item":"Halwa","kg":1},{"id":3,"item":"Mixture","kg":0.5}]

Database approach
  orders in the table: 3
  halwa to prepare: 3 kg
  rejected a bad order: NOT NULL constraint failed: orders.kg
```

Here is what each part of the code does.

1. **readOrders and saveOrders.** Read and write the whole file at once like a spreadsheet.
2. **counterA and counterB.** Both read the file before either one saves. That is the moment the trouble starts.
3. **The two saves.** B saves last so its copy replaces A's copy completely.
4. **The orders table.** Each order is one row. Inserting a row never rewrites the others.
5. **The two queries.** Count the orders and add up the halwa in one line each.
6. **The NOT NULL rule.** The database refuses an order with no weight.

The file ends with two orders even though three were taken. The table keeps all three and answers questions about them in one line. It also blocks bad data that a spreadsheet would have accepted without a word.

Try these changes yourself.

1. Add a third counter that also reads the file early and see how many orders survive.
2. Add a due date column to the table and list the orders for one day.
3. Make the item column accept only Halwa or Mixture with a CHECK rule.

---

## 8. Common Mistakes

These mistakes show up again and again in small teams.

- Keeping shared business data in a spreadsheet that several people edit.
- Saving whole JSON files to disk as the main store for an app.
- Letting apps connect straight to the database instead of through a backend.
- Skipping required fields and rules so bad data slips in.
- Never testing whether the backups can actually be restored.
- Calling the software a database when you mean the DBMS.

---

## 9. Interview Questions

These questions check the basics of this lesson.

| Question | Short Answer |
|---|---|
| What is a database? | An organised collection of related data stored safely so it can be searched and changed easily. |
| What is the difference between data and information? | Data is raw facts. Information is data with meaning that a person can act on. |
| What is a DBMS? | The software that stores the data and controls access and answers queries. MySQL and PostgreSQL are examples. |
| Why not use files for app data? | Files suffer lost updates and duplicate data and have no rules or access control or crash safety. |
| What is a lost update? | Two users read the same data and both save. The second save silently wipes out the first. |
| Name four things a DBMS gives you. | Durability and queries and safe concurrent writes and integrity rules. |
| Should a mobile app connect directly to the database? | No. It should call a backend API and only the backend talks to the database. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- A database is an organised collection of data managed by a DBMS.
- Information is data that carries meaning for a person.
- Files and spreadsheets break when many people write at once.
- A DBMS adds durability and queries and safe concurrency and rules and security and recovery.
- Apps reach the database only through a backend.
- If more than one writer shares the data it belongs in a database.

The next lesson **DBMS vs RDBMS** explains what makes a relational database different from other database systems.
