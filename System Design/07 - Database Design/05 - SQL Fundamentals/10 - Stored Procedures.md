# Stored Procedures

*Database Design › SQL Fundamentals*

Source: https://algorithmxlr8.io/database-design/stored-procedures

Most apps send SQL one statement at a time and keep their rules in app code. Stored routines turn that around. You save a named program inside the database and callers run it by name with a few values. A function gives back a value and fits inside a query. A procedure starts with CALL and can run a whole job such as moving stock between godowns as one unit.

![A function returns a value inside SELECT. A procedure runs with CALL and returns OUT parameters and can COMMIT. Both need migrations and tests](../images/stored-procedures/overview.png)

*Two kinds of routine that live inside the database.*

This lesson covers PL/pgSQL functions and procedures and their MySQL form. It shows parameters and loops and clear errors. Then come the debate on logic in the database and SECURITY DEFINER and migrations and calls from code. A fertiliser distributor in Raichur shows two screens selling stock that never existed.

---

## 1. Understanding the Words

These words come up whenever code moves into the database.

| Term | Meaning |
|---|---|
| Stored function | Answers with a value or rows and can sit inside a query |
| Stored procedure | Started by CALL and may commit part of its work |
| PL/pgSQL | The PostgreSQL language with variables and IF and loops |
| Parameter mode | IN brings a value in and OUT sends one back and INOUT does both |
| Volatility | IMMUTABLE or STABLE or VOLATILE. It tells the planner when results can change |
| SECURITY DEFINER | The routine runs with the owner's privileges instead of the caller's |

> 💡 **Think of It Like This**
> 
> Think about the short codes on a prepaid phone. Dial *123# and the operator tells you your balance so you can plan the month. Dial a pack code with the amount in it and the operator checks the balance and activates the pack and deducts the money in one go. If the balance is short a clear message says so and nothing changes.
> 
> You never log in to the operator's billing system. The code runs there with the operator's rights and right next to your account. The app and the short code and the corner shop all pass through the same rules.
> 
> **Short codes are routines in the database. A balance code is a function whose answer you can use in your own sums. The pack code is a procedure that finishes the whole job or none of it. Digits you type are IN parameters and the reference number in the reply is an OUT parameter. Running with the operator's rights is SECURITY DEFINER.**

---

## 2. Functions Versus Procedures

They differ in how you call them and what they may do with the transaction.

- **Stored Function**: Returns a value or a set of rows and sits in SELECT and WHERE like any built in function. It runs inside the caller's transaction and can never COMMIT.
- **Stored Procedure**: Runs as its own statement with CALL and hands values back through OUT parameters. It may COMMIT midway when the CALL is not inside a transaction.

PostgreSQL added procedures in version 11 so older code often uses functions that return void instead. A trigger also starts a function and the next lesson covers it.

---

## 3. A Function in PL/pgSQL

A function answers a question. This one tells the team how many days of urea each godown holds at last week's pace.

```sql
CREATE FUNCTION inventory.to_tonnes(bags int, kg_per_bag int)
RETURNS numeric
LANGUAGE sql
IMMUTABLE
AS $$ SELECT bags * kg_per_bag / 1000.0 $$;

CREATE OR REPLACE FUNCTION inventory.cover_days(p_warehouse int, p_product int)
RETURNS numeric
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
  v_bags  int;
  v_daily numeric;
BEGIN
  SELECT bags INTO v_bags
  FROM inventory.stock
  WHERE warehouse_id = p_warehouse AND product_id = p_product;

  SELECT sum(bags) / 7.0 INTO v_daily
  FROM inventory.dispatches
  WHERE warehouse_id = p_warehouse AND product_id = p_product
    AND dispatched_on > current_date - 7;

  IF v_bags IS NULL THEN
    RETURN 0;
  ELSIF v_daily IS NULL OR v_daily = 0 THEN
    RETURN NULL;
  END IF;
  RETURN round(v_bags / v_daily, 1);
END;
$$;

SELECT w.name, inventory.cover_days(w.id, 1) AS urea_days
FROM inventory.warehouses w
ORDER BY urea_days;
```

- **DECLARE** lists variables. `SELECT ... INTO` fills them and IF picks the answer.
- **STABLE** means the same inputs give the same answer within one statement. IMMUTABLE means forever and only IMMUTABLE functions can back an index. Writing neither gives VOLATILE.
- **to_tonnes is plain SQL** so the planner can inline it. A PL/pgSQL body stays a black box.
- **Each call runs two queries.** Over 50,000 rows that is a hidden loop and a join with GROUP BY is far faster.

---

## 4. A Procedure That Moves Stock Atomically

Moving stock is a job and not a question. Two stock rows change and a log row is added and all three must happen together.

```sql
CREATE OR REPLACE PROCEDURE inventory.transfer_stock(
  IN  p_product     int,
  IN  p_from        int,
  IN  p_to          int,
  IN  p_bags        int,
  IN  p_by          text,
  OUT p_transfer_id bigint
)
LANGUAGE plpgsql
AS $$
DECLARE
  v_have   int;
  v_godown text;
BEGIN
  IF p_bags IS NULL OR p_bags <= 0 THEN
    RAISE EXCEPTION 'bags must be a whole number above 0 but got %', p_bags
      USING ERRCODE = 'invalid_parameter_value';
  END IF;
  IF p_from = p_to THEN
    RAISE EXCEPTION 'source and target are both warehouse %', p_from
      USING ERRCODE = 'invalid_parameter_value';
  END IF;

  PERFORM 1 FROM inventory.stock
  WHERE product_id = p_product AND warehouse_id IN (p_from, p_to)
  ORDER BY warehouse_id
  FOR UPDATE;

  SELECT s.bags, w.name INTO v_have, v_godown
  FROM inventory.warehouses w
  LEFT JOIN inventory.stock s ON s.warehouse_id = w.id AND s.product_id = p_product
  WHERE w.id = p_from;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'no warehouse with id %', p_from USING ERRCODE = 'no_data_found';
  END IF;
  IF coalesce(v_have, 0) < p_bags THEN
    RAISE EXCEPTION 'only % bags at % and % were asked for', coalesce(v_have, 0), v_godown, p_bags
      USING HINT = 'Lower the quantity or pick another godown.';
  END IF;

  UPDATE inventory.stock SET bags = bags - p_bags
  WHERE product_id = p_product AND warehouse_id = p_from;

  INSERT INTO inventory.stock AS s (warehouse_id, product_id, bags)
  VALUES (p_to, p_product, p_bags)
  ON CONFLICT (warehouse_id, product_id) DO UPDATE SET bags = s.bags + EXCLUDED.bags;

  INSERT INTO inventory.transfers (product_id, from_wh, to_wh, bags, done_by)
  VALUES (p_product, p_from, p_to, p_bags, p_by)
  RETURNING id INTO p_transfer_id;
END;
$$;
```

![Bad inputs raise an exception. Both stock rows are locked in warehouse order. Too few bags raise a clear message. Otherwise the bags move and the transfer is logged](../images/stored-procedures/transfer.png)

*Every check runs before a single bag moves.*

- **IN and OUT.** Five values come in and the transfer id goes out. Procedures got OUT parameters in PostgreSQL 14 and CALL passes NULL in that slot.
- **Lock in a fixed order.** PERFORM runs a query and discards the rows. Here it locks both rows sorted by warehouse so two opposite transfers cannot deadlock.
- **Check after the lock.** No other session can move those bags before the UPDATE.
- **RAISE EXCEPTION** ends the call and undoes every change it made.

The caller learns exactly what went wrong.

```plaintext
CALL inventory.transfer_stock(1, 10, 30, 300, 'tablet 2', NULL);

ERROR:  only 200 bags at Raichur and 300 were asked for
HINT:  Lower the quantity or pick another godown.
```

A plain RAISE gives SQLSTATE P0001 and the input checks give 22023. So the app can test a code instead of parsing text. RAISE NOTICE prints progress while you debug.

---

## 5. Loops and COMMIT Inside a Procedure

PL/pgSQL has LOOP and WHILE and FOR over a range or a query. The most useful loop in a procedure commits in batches.

```sql
CREATE OR REPLACE PROCEDURE inventory.archive_transfers(p_before date, p_batch int DEFAULT 5000)
LANGUAGE plpgsql
AS $$
DECLARE
  v_moved int;
  v_total int := 0;
BEGIN
  LOOP
    WITH gone AS (
      DELETE FROM inventory.transfers
      WHERE id IN (SELECT id FROM inventory.transfers
                   WHERE created_on < p_before
                   ORDER BY id LIMIT p_batch)
      RETURNING *
    )
    INSERT INTO inventory.transfers_archive SELECT * FROM gone;
    GET DIAGNOSTICS v_moved = ROW_COUNT;
    EXIT WHEN v_moved = 0;
    v_total := v_total + v_moved;
    COMMIT;
  END LOOP;
  RAISE NOTICE 'archived % transfers', v_total;
END;
$$;

CALL inventory.archive_transfers('2026-04-01');
```

- Each COMMIT frees the locks of its batch and a crash loses only the batch in progress.
- Inside BEGIN the COMMIT fails with `invalid transaction termination`.
- A procedure with SECURITY DEFINER or its own SET clause cannot COMMIT.
- Prefer one set based statement to a loop that changes one row per pass.

---

## 6. The Same Procedure in MySQL

MySQL has had procedures since version 5.0 with a few syntax changes.

```sql
DELIMITER //
CREATE PROCEDURE transfer_stock(
  IN  p_product INT, IN p_from INT, IN p_to INT, IN p_bags INT,
  OUT p_left INT
)
BEGIN
  DECLARE v_have INT DEFAULT 0;
  DECLARE v_msg  VARCHAR(120);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  SELECT bags INTO v_have FROM stock
  WHERE product_id = p_product AND warehouse_id = p_from
  FOR UPDATE;

  IF v_have < p_bags THEN
    SET v_msg = CONCAT('only ', v_have, ' bags at warehouse ', p_from,
                       ' and ', p_bags, ' were asked for');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
  END IF;

  UPDATE stock SET bags = bags - p_bags
  WHERE product_id = p_product AND warehouse_id = p_from;
  INSERT INTO stock (warehouse_id, product_id, bags) VALUES (p_to, p_product, p_bags)
  ON DUPLICATE KEY UPDATE bags = bags + p_bags;
  COMMIT;
  SET p_left = v_have - p_bags;
END //
DELIMITER ;

CALL transfer_stock(1, 10, 30, 300, @left);
SELECT @left;
```

- **DELIMITER** belongs to the mysql client so the semicolons in the body do not end the statement early.
- **The EXIT HANDLER** rolls back and RESIGNAL hands the error to the caller.
- **OUT values** land in a session variable such as @left. MySQL functions cannot COMMIT at all.

---

## 7. Should Business Logic Live in the Database

Teams argue about this for years and both sides have a point.

![From the app a transfer needs six network trips. As a procedure one CALL does the work inside the server](../images/stored-procedures/trips.png)

*Six trips become one.*

- **For Logic in the Database**: One network trip instead of six. One place for rules that every app and script must obey. Work runs next to the data. Apps can hold EXECUTE with no UPDATE rights.
- **Against Logic in the Database**: Tests need a real database and code ships through migrations. Debuggers are weak. PL/pgSQL does not run on MySQL or SQL Server or Oracle. The database CPU is the hardest tier to scale while app servers just add machines.

| Good Fit for a Routine | Better Kept in the App |
|---|---|
| Moving stock or money where a broken rule corrupts data | Pricing and offers that change every season |
| Closing a day or archiving in batches | Calls to payment gateways and SMS |
| Writes every app must do the same way | Heavy work like PDF bills |

> **Golden Rule**
> 
> Put a rule in the database when breaking it would corrupt data and every writer must obey it. Keep logic that changes often or talks to other systems in the app.

---

## 8. SECURITY DEFINER With a Safe search_path

Normally a routine runs with the caller's rights. SECURITY DEFINER runs it with its owner's rights so apps can move stock without UPDATE on the tables.

```sql
CREATE OR REPLACE PROCEDURE inventory.transfer_stock(...)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = inventory, pg_temp
AS $$ ... $$;

ALTER PROCEDURE inventory.transfer_stock OWNER TO inventory_owner;
REVOKE ALL ON PROCEDURE inventory.transfer_stock FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE inventory.transfer_stock TO depot_app, billing_app;
REVOKE INSERT, UPDATE, DELETE ON inventory.stock FROM depot_app, billing_app;
```

![The depot_app role holds EXECUTE only and a direct UPDATE is denied. The CALL runs as inventory_owner and changes both tables](../images/stored-procedures/definer.png)

*The app reaches stock only through the procedure.*

- **Pin the search_path.** Otherwise names resolve through the caller's path. A caller who can create objects on that path can plant a table or function with a matching name. The procedure would run it with the owner's rights.
- **Put pg_temp last.** PostgreSQL searches the temporary schema first for tables unless the path names it.
- **Qualify names and use a NOLOGIN owner** that is never a superuser.

The DCL lesson covered REVOKE EXECUTE FROM PUBLIC. MySQL routines run as their definer unless you write SQL SECURITY INVOKER.

> **Golden Rule**
> 
> Give every SECURITY DEFINER routine a fixed search_path and take EXECUTE away from PUBLIC before anyone can call it.

---

## 9. Versioning Procedures in Migrations

A procedure is code. It belongs in Git and reaches the database only through migrations.

```plaintext
db/migrations/
  V30__create_stock_tables.sql
  V31__transfer_stock.sql
  V38__transfer_stock_v2.sql
  V39__drop_transfer_stock_v1.sql
db/tests/
  transfer_stock_test.sql
```

![Migration V38 adds v2 beside v1. Old servers call v1 and new ones call v2 until V39 drops v1](../images/stored-procedures/versions.png)

*Two versions live side by side during a rolling deploy.*

- **CREATE OR REPLACE has limits.** It cannot change the return type or rename an input parameter. Those need DROP and CREATE.
- **A new parameter makes an overload.** Old callers keep reaching the old signature until you drop it.
- **Flyway** reruns a repeatable R__ file whenever its checksum changes. pgTAP runs tests inside PostgreSQL and plpgsql_check lints the body.

---

## 10. Calling Procedures From Application Code

A CALL is one statement so a pooled query is enough.

```js
async function moveStock(pool, { productId, fromId, toId, bags, user }) {
  try {
    const { rows } = await pool.query(
      "CALL inventory.transfer_stock($1, $2, $3, $4, $5, NULL)",
      [productId, fromId, toId, bags, user],
    );
    return { transferId: rows[0].p_transfer_id };
  } catch (err) {
    if (err.code === "P0001" || err.code === "22023") {
      return { error: err.message, hint: err.hint };
    }
    throw err;
  }
}
```

| Stack | How to Call | Watch Out For |
|---|---|---|
| psycopg for Python | CALL with %s placeholders | OUT values arrive as one row |
| JDBC | A PreparedStatement holding CALL | The {call} escape becomes SELECT unless escapeSyntaxCallMode is set |
| mysql2 for Node | CALL with ? and @left | Read @left on the same connection |

Never paste values into the SQL text. Inside a routine use `format('%I', name)` for names in dynamic SQL and USING for values.

---

## 11. A Real Story: 700 Bags Out of a Godown of 600

Raichur in north Karnataka sits between the Krishna and Tungabhadra rivers. Canal water turns its fields into paddy every monsoon.

A fertiliser distributor there supplies about 280 dealers from godowns in Raichur and Sindhanur and Manvi. Owner Amaresh Sajjan ran stock on PostgreSQL behind three apps. Supervisors moved stock from tablets and the office billed from a desktop program. A nightly script added bags that came by rail. Each app had its own stock rules. The tablet API read a balance and wrote back a number worked out in JavaScript.

On 14 July 2026 transplanting was in full swing and urea was short. Raichur held 600 bags. At 10:02 one supervisor sent 400 bags to Sindhanur and another sent 300 to Manvi in the same second. Both screens read 600 and the Manvi save landed last.

![Both screens read 600. A writes 200 and B writes 300 a moment later. The books show 300 left after 700 went out](../images/stored-procedures/story.png)

*The last write won and 400 bags appeared from nowhere.*

The Manvi truck left with the 200 bags really there. Next morning the desk sold the 300 phantom bags to six dealers. Their tractors found an empty godown while farmers queued at their shops. A count that week found 1,140 bags on the books that did not exist.

Amaresh asked developer Vinutha Gouda for one stock rule no app could skip.

> 💡 **Step by Step**
> 
> - She wrote transfer_stock as a procedure that locks both rows in warehouse order and checks the bags first.
> - Refusals raised messages naming the godown and the bags on hand. Tablets showed each one as it came.
> - Billing and the rake script got procedures built the same way and all three apps switched to CALL.
> - She revoked write rights on stock from the app roles. The procedures run as SECURITY DEFINER with search_path pinned to one schema.
> - Each procedure went into a numbered migration with a pgTAP test that fires two transfers at once.
> - Dealer prices and credit limits stayed in the API because they change every season.

In the October rush for DAP the tablets refused 23 transfers with clear messages. The weekly count has matched the books since August.

---

## 12. Simulate a Procedure in SQLite

SQLite runs inside your app's process. There is no network trip to save and no server holding rules for many apps. So it has no stored procedures. It does let the app register functions that SQL can call through `db.function()`. The transfer runs as a JavaScript routine inside BEGIN IMMEDIATE with the steps of the PostgreSQL procedure.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");
db.exec(`
CREATE TABLE warehouses (
  id   INTEGER PRIMARY KEY,
  name TEXT    NOT NULL UNIQUE
);
CREATE TABLE products (
  id     INTEGER PRIMARY KEY,
  name   TEXT    NOT NULL UNIQUE,
  bag_kg INTEGER NOT NULL
);
CREATE TABLE stock (
  warehouse_id INTEGER NOT NULL REFERENCES warehouses (id),
  product_id   INTEGER NOT NULL REFERENCES products (id),
  bags         INTEGER NOT NULL CHECK (bags >= 0),
  PRIMARY KEY (warehouse_id, product_id)
);
CREATE TABLE transfers (
  id         INTEGER PRIMARY KEY,
  product_id INTEGER NOT NULL REFERENCES products (id),
  from_wh    INTEGER NOT NULL REFERENCES warehouses (id),
  to_wh      INTEGER NOT NULL REFERENCES warehouses (id),
  bags       INTEGER NOT NULL CHECK (bags > 0),
  done_by    TEXT    NOT NULL
);
INSERT INTO warehouses VALUES (10, 'Raichur'), (20, 'Sindhanur'), (30, 'Manvi');
INSERT INTO products VALUES (1, 'Urea', 45), (2, 'DAP', 50);
`);

const reset = () => {
  db.exec("DELETE FROM transfers; DELETE FROM stock;");
  db.exec("INSERT INTO stock VALUES (10, 1, 600), (10, 2, 240), (20, 1, 150), (30, 2, 90)");
};
const urea = () => {
  const rows = db.prepare(`
    SELECT w.name, s.bags FROM stock s JOIN warehouses w ON w.id = s.warehouse_id
    WHERE s.product_id = 1 ORDER BY w.id`).all();
  const total = rows.reduce((sum, r) => sum + r.bags, 0);
  return `urea ${rows.map((r) => `${r.name} ${r.bags}`).join(" | ")} | total ${total}`;
};

console.log("1. Asking SQLite for a stored procedure");
try {
  db.exec("CREATE PROCEDURE transfer_stock() BEGIN SELECT 1; END");
} catch (err) {
  console.log(`  ${err.message}`);
}

reset();
db.function("to_tonnes", { deterministic: true }, (bags, kgPerBag) => (bags * kgPerBag) / 1000);
console.log("\n2. A JavaScript function called inside SELECT and WHERE");
const heavy = db.prepare(`
  SELECT w.name AS godown, p.name AS product, s.bags, to_tonnes(s.bags, p.bag_kg) AS tonnes
  FROM stock s
  JOIN warehouses w ON w.id = s.warehouse_id
  JOIN products p ON p.id = s.product_id
  WHERE to_tonnes(s.bags, p.bag_kg) >= 6
  ORDER BY tonnes DESC`);
for (const r of heavy.all()) console.log(`  ${r.godown} ${r.product} ${r.bags} bags = ${r.tonnes} tonnes`);

const readBags = db.prepare("SELECT bags FROM stock WHERE warehouse_id = ? AND product_id = ?");
const writeBags = db.prepare("UPDATE stock SET bags = ? WHERE warehouse_id = ? AND product_id = ?");
const addBags = db.prepare(`
  INSERT INTO stock (warehouse_id, product_id, bags) VALUES (?, ?, ?)
  ON CONFLICT (warehouse_id, product_id) DO UPDATE SET bags = bags + excluded.bags`);

console.log("\n3. Two screens read and then write the Raichur balance");
console.log(`  before ${urea()}`);
const seenByA = readBags.get(10, 1).bags;
const seenByB = readBags.get(10, 1).bags;
console.log(`  screen A reads ${seenByA} and screen B reads ${seenByB}`);
writeBags.run(seenByA - 400, 10, 1);
addBags.run(20, 1, 400);
writeBags.run(seenByB - 300, 10, 1);
addBags.run(30, 1, 300);
console.log("  A sends 400 to Sindhanur and B sends 300 to Manvi");
console.log(`  after  ${urea()}`);

const nameOf = db.prepare("SELECT name FROM warehouses WHERE id = ?");
const productOf = db.prepare("SELECT name FROM products WHERE id = ?");
const takeBags = db.prepare("UPDATE stock SET bags = bags - ? WHERE warehouse_id = ? AND product_id = ? AND bags >= ?");
const logTransfer = db.prepare("INSERT INTO transfers (product_id, from_wh, to_wh, bags, done_by) VALUES (?, ?, ?, ?, ?)");
const raise = (code, message) => Object.assign(new Error(message), { code });

const transferStock = ({ product, from, to, bags, by }) => {
  db.exec("BEGIN IMMEDIATE");
  try {
    if (!Number.isInteger(bags) || bags <= 0) throw raise("22023", `bags must be a whole number above 0 but got ${bags}`);
    const source = nameOf.get(from);
    const target = nameOf.get(to);
    if (!source || !target) throw raise("P0002", `no warehouse with id ${source ? to : from}`);
    if (from === to) throw raise("22023", `source and target are both ${source.name}`);
    const have = readBags.get(from, product)?.bags ?? 0;
    if (have < bags) throw raise("P0001", `only ${have} bags of ${productOf.get(product).name} at ${source.name} and ${bags} were asked for`);
    if (takeBags.run(bags, from, product, bags).changes !== 1) throw raise("P0001", "stock changed while moving");
    addBags.run(to, product, bags);
    const id = Number(logTransfer.run(product, from, to, bags, by).lastInsertRowid);
    db.exec("COMMIT");
    return { transferId: id, leftAtSource: have - bags };
  } catch (err) {
    db.exec("ROLLBACK");
    throw err;
  }
};
const call = (args) => {
  try {
    const out = transferStock(args);
    console.log(`  OK    transfer ${out.transferId} and ${out.leftAtSource} bags left at the source`);
  } catch (err) {
    console.log(`  ERROR ${err.code} ${err.message}`);
  }
};

reset();
console.log("\n4. The same moves through one transfer_stock routine");
call({ product: 1, from: 10, to: 20, bags: 400, by: "screen A" });
call({ product: 1, from: 10, to: 30, bags: 300, by: "screen B" });
call({ product: 1, from: 10, to: 30, bags: 200, by: "screen B" });
console.log(`  ${urea()}`);

console.log("\n5. Bad calls change nothing and say why");
call({ product: 1, from: 20, to: 20, bags: 50, by: "screen C" });
call({ product: 1, from: 20, to: 30, bags: 0, by: "screen C" });
call({ product: 2, from: 20, to: 10, bags: 10, by: "screen C" });
call({ product: 1, from: 40, to: 10, bags: 10, by: "screen C" });
console.log(`  ${urea()}`);

console.log("\n6. The transfers log");
const log = db.prepare(`
  SELECT t.id, p.name AS product, f.name AS source, d.name AS target, t.bags, t.done_by
  FROM transfers t
  JOIN products p ON p.id = t.product_id
  JOIN warehouses f ON f.id = t.from_wh
  JOIN warehouses d ON d.id = t.to_wh
  ORDER BY t.id`);
for (const r of log.all()) console.log(`  ${r.id} | ${r.product} | ${r.source} to ${r.target} | ${r.bags} bags | ${r.done_by}`);
```

Save the file as stored_procedures.mjs and run `node stored_procedures.mjs` in a terminal.

```plaintext
1. Asking SQLite for a stored procedure
  near "PROCEDURE": syntax error

2. A JavaScript function called inside SELECT and WHERE
  Raichur Urea 600 bags = 27 tonnes
  Raichur DAP 240 bags = 12 tonnes
  Sindhanur Urea 150 bags = 6.75 tonnes

3. Two screens read and then write the Raichur balance
  before urea Raichur 600 | Sindhanur 150 | total 750
  screen A reads 600 and screen B reads 600
  A sends 400 to Sindhanur and B sends 300 to Manvi
  after  urea Raichur 300 | Sindhanur 550 | Manvi 300 | total 1150

4. The same moves through one transfer_stock routine
  OK    transfer 1 and 200 bags left at the source
  ERROR P0001 only 200 bags of Urea at Raichur and 300 were asked for
  OK    transfer 2 and 0 bags left at the source
  urea Raichur 0 | Sindhanur 550 | Manvi 200 | total 750

5. Bad calls change nothing and say why
  ERROR 22023 source and target are both Sindhanur
  ERROR 22023 bags must be a whole number above 0 but got 0
  ERROR P0001 only 0 bags of DAP at Sindhanur and 10 were asked for
  ERROR P0002 no warehouse with id 40
  urea Raichur 0 | Sindhanur 550 | Manvi 200 | total 750

6. The transfers log
  1 | Urea | Raichur to Sindhanur | 400 bags | screen A
  2 | Urea | Raichur to Manvi | 200 bags | screen B
```

Here is what each part of the code does.

1. **Part 1.** Sends CREATE PROCEDURE and prints the syntax error.
2. **to_tonnes.** A deterministic JavaScript function used in SELECT and WHERE.
3. **Part 3.** Replays the story with two reads and two fixed writes.
4. **transferStock.** Validates and checks and moves and logs inside one transaction. It returns the id like an OUT parameter and raise adds a SQLSTATE.

Urea grows from 750 bags to 1150 when screens write fixed numbers. Through the routine it stays at 750 and bad calls change nothing.

Try these changes yourself.

1. Register a cover_days function that returns NULL when sales are 0 and sort by it.
2. Make a registered function throw and call it inside a SELECT.
3. Remove the bags check and watch the CHECK constraint stop the move.

---

## 13. Common Mistakes

These show up in stock bugs and security reviews.

- Reading a balance and writing back a number worked out in app code.
- SECURITY DEFINER with the search_path left open.
- Calling a PL/pgSQL function once per row over a large table.
- Adding a parameter and leaving the old overload in place.
- Editing a procedure on the live server outside migrations.
- Building dynamic SQL in a routine by joining strings.

---

## 14. Interview Questions

These come up in DBMS rounds and backend design rounds.

| Question | Short Answer |
|---|---|
| How does a function differ from a procedure? | A function works inside queries. A procedure is its own statement and can control transactions. |
| What are IN and OUT and INOUT? | IN brings a value in. OUT returns one. INOUT does both. |
| Can a PostgreSQL function COMMIT? | No. Only a procedure called outside a transaction block can. |
| What does SECURITY DEFINER do? | Runs the routine as the role that owns it. Set search_path and revoke EXECUTE from PUBLIC. |
| How do you raise an error in PL/pgSQL? | RAISE EXCEPTION with a message and an optional ERRCODE and HINT. MySQL uses SIGNAL. |
| Should business logic live in stored procedures? | Only rules that protect data and bind every writer. Logic that changes often stays in the app. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Functions work inside queries and procedures run with CALL.
- Only a procedure can COMMIT and only when CALL runs on its own.
- Validate first and lock in a fixed order and RAISE clear messages.
- Keep rules that protect data in the database and changing logic in the app.
- SECURITY DEFINER needs search_path pinned and no PUBLIC EXECUTE.
- Ship routines through migrations and drop old overloads.

The next lesson **Triggers** covers functions the database runs on its own whenever rows are added or changed or removed.
