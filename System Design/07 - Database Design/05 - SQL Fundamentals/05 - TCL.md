# TCL

*Database Design › SQL Fundamentals*

Source: https://algorithmxlr8.io/database-design/tcl

A money transfer is two writes. One balance goes down and another goes up. If the app stops between them the money disappears from the books. Transaction Control Language is the small set of commands that ties such writes into one unit. Either every change is saved or none of them is.

![BEGIN opens a unit of work and COMMIT saves it while ROLLBACK throws it away. SAVEPOINT marks a point that ROLLBACK TO returns to and RELEASE forgets](../images/tcl/overview.png)

*Six commands that decide when changes become permanent.*

This lesson covers the commands and autocommit and how libraries run transactions for you. It shows what an error does inside a transaction and how savepoints rescue a batch import. It explains why transactions must stay short and how pools leak them. A credit society in Valsad shows an SMS timeout taking ₹63,42,500 out of its books.

---

## 1. Understanding the Words

These words come up whenever two writes must succeed together.

| Term | Meaning |
|---|---|
| Transaction | A group of statements saved or undone as one unit |
| BEGIN or START TRANSACTION | Opens a transaction on the current connection |
| COMMIT | Makes every change permanent and visible to others |
| ROLLBACK | Throws away every change made since BEGIN |
| SAVEPOINT | A named marker inside an open transaction |
| Autocommit | A mode where each statement is its own transaction |
| Idle in transaction | A session holding an open transaction and doing nothing |

> 💡 **Think of It Like This**
> 
> Think about the cash counter at a cooperative bank. You hand over notes for a deposit. The cashier counts them on a tray and only then sweeps the tray into her drawer and stamps your slip. If you change your mind she hands the whole tray back.
> 
> A big deposit comes in bands of 100 notes and she hands back only a band with a torn note. A new cashier skips the tray and drops notes straight into the drawer. If he is called away the drawer holds half a deposit. When someone leaves a tray out during tea the queue waits.
> 
> **The tray is a transaction and putting it down is BEGIN. Sweeping and stamping is COMMIT and handing the tray back is ROLLBACK. Each band is a SAVEPOINT and returning one band is ROLLBACK TO SAVEPOINT. The new cashier is autocommit. The tea break is a transaction left open while the app waits on something slow.**

---

## 2. BEGIN and COMMIT and ROLLBACK

The three core commands look almost the same in every database.

```sql
BEGIN;
UPDATE accounts SET balance = balance - 48000 WHERE id = 1 AND balance >= 48000;
UPDATE accounts SET balance = balance + 48000 WHERE id = 2;
INSERT INTO ledger (transfer_no, account_id, amount)
VALUES (5121, 1, -48000), (5121, 2, 48000);
COMMIT;

START TRANSACTION;
UPDATE accounts SET balance = balance - 999999 WHERE id = 3;
ROLLBACK;
```

| Database | Opens With | Closes With |
|---|---|---|
| PostgreSQL | BEGIN and START TRANSACTION both work | COMMIT or END and ROLLBACK |
| MySQL | START TRANSACTION and BEGIN as an alias | COMMIT and ROLLBACK |
| SQLite | BEGIN with DEFERRED or IMMEDIATE or EXCLUSIVE | COMMIT or END and ROLLBACK |

- **Nobody else sees the change before COMMIT.** Other sessions keep reading the old balances.
- **COMMIT waits for the log.** It returns once the change is safe in the write ahead log.
- **A lost connection means ROLLBACK.** The server throws away open work when the app dies.
- **BEGIN does not nest.** PostgreSQL warns and carries on while MySQL silently commits the open transaction first. SQLite refuses with an error.

---

## 3. A Money Transfer Done Right

A transfer must check the balance and move the money and write the ledger as one unit. Every step goes inside and every result gets checked.

![BEGIN on one pooled connection and debit the trader only if the balance covers it. If one row changed credit the grower and write ledger lines and an outbox row and COMMIT. Otherwise ROLLBACK](../images/tcl/transfer.png)

*Each step is checked before the next one runs.*

```js
async function transfer(pool, { no, from, to, amount }) {
  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    const out = await client.query(
      "UPDATE accounts SET balance = balance - $1 WHERE id = $2 AND balance >= $1",
      [amount, from],
    );
    if (out.rowCount !== 1) throw new Error("balance too low");
    const into = await client.query("UPDATE accounts SET balance = balance + $1 WHERE id = $2", [amount, to]);
    if (into.rowCount !== 1) throw new Error("no such account");
    await client.query(
      "INSERT INTO ledger (transfer_no, account_id, amount) VALUES ($1, $2, $3), ($1, $4, $5)",
      [no, from, -amount, to, amount],
    );
    await client.query("INSERT INTO sms_outbox (transfer_no, message) VALUES ($1, $2)", [no, `Rs ${amount} received`]);
    await client.query("COMMIT");
  } catch (err) {
    await client.query("ROLLBACK");
    throw err;
  } finally {
    client.release();
  }
}
```

- **One client for the whole transaction.** Sending `BEGIN` through `pool.query` may put each statement on a different connection.
- **The guard lives in the WHERE.** A short balance changes zero rows and zero means roll back.
- **The SMS is a row and not a call.** It commits with the money and a worker sends it later.
- **Clean up on every path.** `ROLLBACK` runs in `catch` and `release` runs in `finally`.

Two opposite transfers can deadlock. Updating the lower account id first avoids most of them and Module 9 explains why.

---

## 4. Autocommit Mode

Most clients and drivers start in autocommit mode where each statement gets a hidden BEGIN and COMMIT. So two separate UPDATE statements are not a transfer. The first is saved before the second starts.

| Tool | Starts In | Notes |
|---|---|---|
| PostgreSQL and psql | Autocommit | `\set AUTOCOMMIT off` makes psql send BEGIN for you |
| MySQL | autocommit = 1 | START TRANSACTION pauses it until COMMIT or ROLLBACK |
| JDBC | Autocommit | `setAutoCommit(false)` switches to manual mode |
| psycopg for Python | Manual mode | The first statement opens a transaction that waits for commit |

MySQL with `autocommit = 0` opens a transaction on the first statement and holds it until you commit. MySQL and Oracle also commit the open transaction before any DDL as the DDL lesson showed.

---

## 5. How Drivers and ORMs Run Transactions

Application code rarely types BEGIN. Libraries send it and each one has its own rules.

| Library | How It Runs a Transaction | Watch Out For |
|---|---|---|
| pg for Node | `pool.connect()` and then BEGIN and COMMIT on that client | Release the client on every path |
| mysql2 for Node | `conn.beginTransaction()` and then `conn.commit()` or `conn.rollback()` | Use one borrowed connection and not the pool |
| Prisma | `prisma.$transaction(fn)` | Interactive transactions time out after 5 seconds |
| Django | `transaction.atomic()` around a block | A nested block becomes a savepoint |
| Spring | `@Transactional` on a method | Rolls back on unchecked exceptions only and a call from the same class skips it |

Prefer the callback forms. The library commits when your function returns and rolls back when it fails.

---

## 6. When a Statement Fails Inside a Transaction

Databases disagree on what an error does to the open transaction. Your error handling must match your database.

![An INSERT works and an UPDATE breaks a CHECK and another INSERT follows. PostgreSQL saves nothing while MySQL and SQLite save steps 1 and 3](../images/tcl/errors.png)

*The same four steps end very differently.*

- **PostgreSQL**: The whole transaction is marked aborted. Every later statement fails with `current transaction is aborted` until ROLLBACK. A COMMIT is answered with ROLLBACK and saves nothing.
- **MySQL and SQLite**: Just the statement that broke is undone. Earlier work stays and the transaction remains open. COMMIT saves everything that worked so your code must decide.

One exception in MySQL is a deadlock which rolls back the whole transaction.

> **Golden Rule**
> 
> When any statement in a transaction fails roll back the whole transaction or roll back to a savepoint. Never commit past an error your code did not handle.

---

## 7. Savepoints for Partial Retries

A savepoint lets you undo part of a transaction. The classic use is a batch import where a few lines are bad and the rest must still go in.

```sql
BEGIN;

SAVEPOINT line_3;
UPDATE accounts SET balance = balance + 1200 WHERE id = 9;
INSERT INTO deposits (line_no, account_id, amount) VALUES (3, 9, 1200);
ROLLBACK TO SAVEPOINT line_3;
RELEASE SAVEPOINT line_3;

SAVEPOINT line_5;
UPDATE accounts SET balance = balance + 4100 WHERE id = 3;
INSERT INTO deposits (line_no, account_id, amount) VALUES (5, 3, 4100);
RELEASE SAVEPOINT line_5;

COMMIT;
```

![Set a savepoint before each row and credit the account and insert the deposit. A failure rolls back to the savepoint and logs the row. Release it and move on and COMMIT the good rows](../images/tcl/savepoints.png)

*One bad line costs one line and not the whole file.*

- **ROLLBACK TO keeps the marker.** You can retry from the same point. RELEASE drops the marker and keeps the work.
- **RELEASE is not COMMIT.** A later ROLLBACK of the whole transaction still undoes released work.
- **It clears the aborted state.** In PostgreSQL this is the only way to carry on after an error.
- **Savepoints cost something.** Each one that writes uses a PostgreSQL subtransaction and more than 64 in one transaction can slow other sessions. Commit big imports in chunks of about 50 lines.

---

## 8. Keep Transactions Short

An open transaction holds things other sessions need. The longer it stays open the more it costs.

- **Row locks.** Rows it changed stay locked until COMMIT so other writers wait. Module 9 covers locking.
- **Old row versions.** Cleanup of old rows waits for it. MVCC in Module 9 explains why.
- **A connection.** The pool has a fixed number and this one stays busy.

| Slow Thing | Do It Instead |
|---|---|
| Payment gateway or SMS call | Before BEGIN or after COMMIT through an outbox row |
| A user confirming in a dialog | Show the preview and run the transaction after the click |
| File upload to storage | Upload first and store only the file key inside |
| Sleeping between retries | Roll back and retry in a fresh transaction |

> **Golden Rule**
> 
> Open the transaction as late as you can and commit as early as you can. Nothing that talks to another server belongs inside it.

---

## 9. Connection Pools and Leaked Transactions

A pool lends connections to requests and takes them back. Transaction state belongs to the connection and not to the request.

![Request A runs BEGIN and a debit and the SMS call throws with no ROLLBACK. The connection goes back still open. Request B borrows it and saves a deposit that a timeout later rolls back](../images/tcl/pool-leak.png)

*A leaked transaction swallows the next request's work.*

A leak happens in two ways. Code that never gives its client back shrinks the pool until requests hang. Code that gives a client back with a transaction open hands it to the next request whose writes then vanish or commit with work they never saw.

```sql
SELECT pid, usename, now() - xact_start AS open_for, left(query, 60) AS last_query
FROM pg_stat_activity
WHERE state = 'idle in transaction'
ORDER BY xact_start;

ALTER ROLE society_app SET idle_in_transaction_session_timeout = '30s';

SELECT trx_mysql_thread_id, trx_started, trx_rows_locked
FROM information_schema.innodb_trx
ORDER BY trx_started;
```

- The first query lists leaked sessions with the last thing each one ran.
- The timeout ends a session left idle inside a transaction for 30 seconds and rolls it back.
- HikariCP for Java rolls back a returned connection with open work. The pg pool for Node does not.

---

## 10. SET TRANSACTION and a Preview of ACID

Two more pieces finish TCL and Module 9 goes deep on both. In PostgreSQL `SET TRANSACTION ISOLATION LEVEL REPEATABLE READ` right after BEGIN picks how much of other sessions' work this transaction can see.

| Letter | Promise | What Gives It |
|---|---|---|
| Atomicity | All of the transaction or none of it | COMMIT and ROLLBACK |
| Consistency | Every rule holds when it commits | Constraints and your own checks |
| Isolation | Concurrent transactions do not see half done work | Locks or MVCC |
| Durability | Committed work survives a crash | The write ahead log |

---

## 11. A Real Story: Money That Left but Never Arrived

Valsad in south Gujarat is mango country. From April to June traders buy fruit from growers every morning and pay the same day.

A cooperative credit society there runs 11,400 member accounts on PostgreSQL. Chairman Dhansukh Halpati launched an app in 2025 so traders could pay growers from their savings. A vendor wrote the transfer as a debit UPDATE and an SMS alert and a credit UPDATE in autocommit mode.

On 16 May 2026 the SMS gateway timed out for 75 minutes. Every timeout threw after the debit and before the credit. 184 transfers took ₹63,42,500 from traders and paid nothing to growers. The evening books were short by that amount.

![A trader pays a grower ₹48,000 and autocommit saves the debit. The SMS gateway times out and the credit never runs. 184 transfers end short by ₹63,42,500](../images/tcl/story.png)

*Two autocommit writes with a network call between them.*

Dhansukh asked developer Rinkal Jariwala to fix it before the next morning's trading.

> 💡 **Step by Step**
> 
> - She matched debits that had no credit in the ledger and repaired all 184 in one transaction each.
> - She rewrote the transfer on one pooled client with BEGIN and both UPDATE statements and two ledger lines and COMMIT.
> - The debit got a balance guard and any count other than one row rolled the transfer back.
> - Her first test kept the SMS call inside. Under load the gateway stalled and all 20 pooled connections sat waiting within a minute.
> - So the SMS became an outbox row written in the same transaction and sent by a worker after COMMIT.
> - She set a 30 second idle timeout on the app role and added a nightly check that debits equal credits.

On 2 June the gateway failed again for 40 minutes. Transfers kept working and 611 alerts went out late. Not one rupee went missing.

---

## 12. Run Every Transaction Command in SQLite

This demo replays the story with three accounts. It also compares the error rules and imports deposits with savepoints and leaks a transaction through a tiny pool.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");
db.exec(`
CREATE TABLE accounts (
  id      INTEGER PRIMARY KEY,
  holder  TEXT    NOT NULL,
  balance INTEGER NOT NULL CHECK (balance >= 0)
);
CREATE TABLE ledger (
  id          INTEGER PRIMARY KEY,
  transfer_no INTEGER NOT NULL,
  account_id  INTEGER NOT NULL REFERENCES accounts (id),
  amount      INTEGER NOT NULL
);
CREATE TABLE sms_outbox (
  id          INTEGER PRIMARY KEY,
  transfer_no INTEGER NOT NULL,
  message     TEXT    NOT NULL
);
CREATE TABLE deposits (
  line_no    INTEGER PRIMARY KEY,
  account_id INTEGER NOT NULL REFERENCES accounts (id),
  amount     INTEGER NOT NULL CHECK (amount > 0)
);
INSERT INTO accounts (id, holder, balance) VALUES
  (1, 'trader T101', 200000),
  (2, 'grower G201', 15000),
  (3, 'grower G202', 8000);
`);

const debit = db.prepare("UPDATE accounts SET balance = balance - ? WHERE id = ? AND balance >= ?");
const credit = db.prepare("UPDATE accounts SET balance = balance + ? WHERE id = ?");
const line = db.prepare("INSERT INTO ledger (transfer_no, account_id, amount) VALUES (?, ?, ?)");
const outbox = db.prepare("INSERT INTO sms_outbox (transfer_no, message) VALUES (?, ?)");
const deposit = db.prepare("INSERT INTO deposits (line_no, account_id, amount) VALUES (?, ?, ?)");
const count = (table) => db.prepare(`SELECT count(*) AS n FROM ${table}`).get().n;
const books = () => {
  const rows = db.prepare("SELECT id, balance FROM accounts ORDER BY id").all();
  const total = rows.reduce((s, r) => s + r.balance, 0);
  return `${rows.map((r) => `${r.id}:${r.balance}`).join(" ")} total ${total}`;
};
const smsGateway = () => {
  throw new Error("SMS gateway timed out");
};

const inTransaction = (work) => {
  db.exec("BEGIN");
  try {
    const result = work();
    db.exec("COMMIT");
    return result;
  } catch (err) {
    db.exec("ROLLBACK");
    throw err;
  }
};

console.log("1. Autocommit transfer of 48000 from 1 to 2");
console.log(`   before  ${books()}`);
try {
  debit.run(48000, 1, 48000);
  smsGateway();
  credit.run(48000, 2);
} catch (err) {
  console.log(`   error   ${err.message}`);
}
console.log(`   after   ${books()}`);
inTransaction(() => {
  credit.run(48000, 2);
  line.run(1, 1, -48000);
  line.run(1, 2, 48000);
});
console.log(`   repair  ${books()}`);

const transfer = (no, from, to, amount) =>
  inTransaction(() => {
    if (debit.run(amount, from, amount).changes !== 1) throw new Error(`balance too low for ${amount}`);
    if (credit.run(amount, to).changes !== 1) throw new Error(`no account ${to}`);
    line.run(no, from, -amount);
    line.run(no, to, amount);
    outbox.run(no, `Rs ${amount} paid to account ${to}`);
  });

console.log("\n2. Every step inside one transaction");
for (const [no, from, to, amount] of [[2, 1, 3, 25000], [3, 1, 2, 500000], [4, 1, 9, 10000]]) {
  try {
    transfer(no, from, to, amount);
    console.log(`   transfer ${no} of ${amount} to ${to}: COMMIT`);
  } catch (err) {
    console.log(`   transfer ${no} of ${amount} to ${to}: ROLLBACK because ${err.message}`);
  }
}
console.log(`   books   ${books()}`);
console.log(`   ledger lines ${count("ledger")} and sms rows ${count("sms_outbox")}`);

const steps = [
  ["INSERT ledger line", "INSERT INTO ledger (transfer_no, account_id, amount) VALUES (901, 3, 1)"],
  ["UPDATE below zero", "UPDATE accounts SET balance = balance - 999999 WHERE id = 3"],
  ["INSERT ledger line", "INSERT INTO ledger (transfer_no, account_id, amount) VALUES (902, 3, 1)"],
];
const saved = () => db.prepare("SELECT count(*) AS n FROM ledger WHERE transfer_no IN (901, 902)").get().n;

console.log("\n3. One statement fails inside a transaction");
console.log("   SQLite and MySQL rule");
db.exec("BEGIN");
for (const [label, sql] of steps) {
  try {
    db.exec(sql);
    console.log(`     ${label}: ok`);
  } catch (err) {
    console.log(`     ${label}: ${err.message}`);
  }
}
db.exec("COMMIT");
console.log(`     COMMIT: saved ${saved()} ledger lines`);
db.exec("DELETE FROM ledger WHERE transfer_no IN (901, 902)");

console.log("   PostgreSQL rule copied in a wrapper");
let aborted = false;
const pg = (sql) => {
  if (aborted) return "current transaction is aborted";
  try {
    db.exec(sql);
    return "ok";
  } catch (err) {
    aborted = true;
    return err.message;
  }
};
db.exec("BEGIN");
for (const [label, sql] of steps) console.log(`     ${label}: ${pg(sql)}`);
db.exec(aborted ? "ROLLBACK" : "COMMIT");
console.log(`     COMMIT: reported as ${aborted ? "ROLLBACK" : "COMMIT"} and saved ${saved()} ledger lines`);

console.log("\n4. BEGIN inside an open transaction");
db.exec("BEGIN");
try {
  db.exec("BEGIN");
} catch (err) {
  console.log(`   ${err.message}`);
}
db.exec("ROLLBACK");

const file = [[1, 2, 5000], [2, 3, 2500], [3, 9, 1200], [4, 2, -700], [5, 3, 4100], [6, 2, 3300]];
const importLine = ([no, account, amount]) => {
  credit.run(amount, account);
  deposit.run(no, account, amount);
};

console.log("\n5. Importing six deposit lines");
const before = books();
try {
  inTransaction(() => file.forEach(importLine));
} catch (err) {
  console.log(`   no savepoints: ${err.message} and all ${file.length} lines rolled back`);
}
console.log(`   books unchanged: ${books() === before}`);
let good = 0;
inTransaction(() => {
  for (const row of file) {
    db.exec("SAVEPOINT line");
    try {
      importLine(row);
      good++;
    } catch (err) {
      db.exec("ROLLBACK TO SAVEPOINT line");
      console.log(`   line ${row[0]} account ${row[1]} amount ${row[2]}: ROLLBACK TO because ${err.message}`);
    }
    db.exec("RELEASE SAVEPOINT line");
  }
});
console.log(`   with savepoints: ${good} of ${file.length} lines committed`);
console.log(`   books   ${books()}`);

const pool = [db];
const borrow = () => pool.pop();
const giveBack = (conn) => pool.push(conn);

console.log("\n6. A pool of one connection");
const leakyRequest = () => {
  const conn = borrow();
  try {
    conn.exec("BEGIN");
    debit.run(1000, 1, 1000);
    smsGateway();
    conn.exec("COMMIT");
  } finally {
    giveBack(conn);
  }
};
try {
  leakyRequest();
} catch (err) {
  console.log(`   request A failed: ${err.message} and gave the connection back`);
}
const requestB = (no) => {
  const conn = borrow();
  try {
    deposit.run(no, 3, 900);
  } finally {
    giveBack(conn);
  }
};
requestB(7);
const has = (no) => db.prepare("SELECT count(*) AS n FROM deposits WHERE line_no = ?").get(no).n;
console.log(`   request B saved deposit 7: ${has(7)} row`);
db.exec("ROLLBACK");
console.log(`   server timeout rolls back A and deposit 7 has ${has(7)} rows`);

const safeRequest = () => {
  const conn = borrow();
  try {
    return inTransaction(() => {
      debit.run(1000, 1, 1000);
      smsGateway();
    });
  } finally {
    giveBack(conn);
  }
};
try {
  safeRequest();
} catch (err) {
  console.log(`   fixed request A failed: ${err.message} and rolled back first`);
}
requestB(8);
console.log(`   request B saved deposit 8: ${has(8)} row and it stays`);
console.log(`   books   ${books()}`);
```

Save the file as tcl.mjs and run `node tcl.mjs` in a terminal.

```plaintext
1. Autocommit transfer of 48000 from 1 to 2
   before  1:200000 2:15000 3:8000 total 223000
   error   SMS gateway timed out
   after   1:152000 2:15000 3:8000 total 175000
   repair  1:152000 2:63000 3:8000 total 223000

2. Every step inside one transaction
   transfer 2 of 25000 to 3: COMMIT
   transfer 3 of 500000 to 2: ROLLBACK because balance too low for 500000
   transfer 4 of 10000 to 9: ROLLBACK because no account 9
   books   1:127000 2:63000 3:33000 total 223000
   ledger lines 4 and sms rows 1

3. One statement fails inside a transaction
   SQLite and MySQL rule
     INSERT ledger line: ok
     UPDATE below zero: CHECK constraint failed: balance >= 0
     INSERT ledger line: ok
     COMMIT: saved 2 ledger lines
   PostgreSQL rule copied in a wrapper
     INSERT ledger line: ok
     UPDATE below zero: CHECK constraint failed: balance >= 0
     INSERT ledger line: current transaction is aborted
     COMMIT: reported as ROLLBACK and saved 0 ledger lines

4. BEGIN inside an open transaction
   cannot start a transaction within a transaction

5. Importing six deposit lines
   no savepoints: FOREIGN KEY constraint failed and all 6 lines rolled back
   books unchanged: true
   line 3 account 9 amount 1200: ROLLBACK TO because FOREIGN KEY constraint failed
   line 4 account 2 amount -700: ROLLBACK TO because CHECK constraint failed: amount > 0
   with savepoints: 4 of 6 lines committed
   books   1:127000 2:71300 3:39600 total 237900

6. A pool of one connection
   request A failed: SMS gateway timed out and gave the connection back
   request B saved deposit 7: 1 row
   server timeout rolls back A and deposit 7 has 0 rows
   fixed request A failed: SMS gateway timed out and rolled back first
   request B saved deposit 8: 1 row and it stays
   books   1:127000 2:71300 3:39600 total 237900
```

Here is what each part of the code does.

1. **inTransaction.** Runs BEGIN and the work and COMMIT. Any error triggers ROLLBACK and is thrown again.
2. **Part 1.** Two autocommit writes with a failing SMS call between them.
3. **transfer.** Checks both row counts and writes ledger and outbox rows before COMMIT.
4. **Part 3.** The SQLite rule and then a wrapper that copies the PostgreSQL rule.
5. **Part 5.** Imports six lines without savepoints and then with one per line.
6. **Part 6.** Request A returns the only connection with a transaction open and request B writes into it.

The total stays at 223000 through every failed transfer. Line 4 shows a savepoint undoing a balance change that had already worked. Deposit 7 is lost even though request B did nothing wrong.

Try these changes yourself.

1. Remove the balance guard and send transfer 3 again to watch the CHECK stop it instead.
2. Commit the import in chunks of two lines and count how many commits run.
3. Make request B send BEGIN before its insert and read the error it gets.

---

## 13. Common Mistakes

These show up in payment bugs and outage reports.

- Running a transfer as separate autocommit statements.
- Calling an API or waiting for a user inside a transaction.
- Sending BEGIN through the pool instead of one borrowed connection.
- Skipping ROLLBACK on errors or never giving the connection back.
- Committing in MySQL after a failed statement without checking.
- Writing a nested BEGIN where a savepoint was needed.

---

## 14. Interview Questions

These come up in DBMS rounds and backend rounds.

| Question | Short Answer |
|---|---|
| Which commands make up TCL? | BEGIN and COMMIT and ROLLBACK and SAVEPOINT and RELEASE SAVEPOINT and SET TRANSACTION. |
| What does an error do inside a PostgreSQL transaction? | It aborts it. Later statements fail and COMMIT acts as ROLLBACK. |
| And in MySQL? | The failed statement alone is undone and the rest carries on. |
| How does ROLLBACK TO SAVEPOINT differ from ROLLBACK? | It undoes only the work after the savepoint and keeps the transaction. |
| Why not call an API inside a transaction? | Locks and a pooled connection stay held while you wait. |
| What does idle in transaction mean? | A session holds an open transaction and does nothing. It is usually a leak. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- BEGIN opens a transaction and COMMIT saves it and ROLLBACK discards it.
- Autocommit makes every statement its own transaction.
- Run a transfer on one connection with guards and ledger lines before COMMIT.
- PostgreSQL aborts the transaction on any error while MySQL undoes one statement.
- Savepoints undo part of a transaction and RELEASE keeps the work.
- Keep network calls and user input outside the transaction and set an idle timeout.

The next lesson **Joins** reads rows from several tables in one query.
