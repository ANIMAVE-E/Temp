# Optimistic Locking

*Database Design › Transactions & Concurrency*

Source: https://algorithmxlr8.io/database-design/optimistic-locking

Two people open the same record and both press save. Without a guard the later save quietly wipes the earlier one. Optimistic locking lets everyone read and edit freely and checks for a clash only at the moment of writing.

![The app reads a row at version 3 and saves with a WHERE clause that demands version 3. One row changed means saved and zero rows means someone else got there first](../images/optimistic-locking/overview.png)

*The check happens inside the write.*

You will see the version check in SQL and in HTTP and learn when it fits and when it does not.

---

## 1. Understanding the Words

Isolation Levels showed the lost update and Audit Columns added a version column. Status Management used a conditional UPDATE. This lesson joins those ideas.

- **Lost update:** A later write silently overwrites a change it never saw.
- **Version column:** An integer that rises by one on every save.
- **Think time:** The gap between a user reading a form and pressing save.

> 💡 **Think of It Like This**
> 
> A cricket club pins team sheet 3 on its board. Captain and coach each copy it and edit at home. When the captain returns first he pins sheet 4. Seeing 4 on the board makes the coach reread it before writing.
> 
> **Sheet number is the version column and checking the board is the WHERE clause. Finding sheet 4 is the zero row result and rereading is the retry.**

---

## 2. The Version Check

Read the version with the row and send it back with the write.

```sql
SELECT id, price, stock, version FROM listings WHERE id = 7;

UPDATE listings
SET    price = 1600, version = version + 1
WHERE  id = 7 AND version = 3;
```

The database reports how many rows changed. One means your save landed. Zero means another save moved the version first so you reload and retry or show the user a conflict.

An updated_at value also works but two saves in one clock tick look identical.

APIs carry the same idea over HTTP. The server sends the version as an ETag and the client returns it in an If-Match header. A mismatch gets 412 Precondition Failed as the API Design course explains.

> **Golden Rule**
> 
> Every write must check and bump the version in the same statement. One path that skips it brings the lost update back.

---

## 3. When It Fits

Optimistic locking bets that clashes are rare.

- **Good Fit**: Low contention and long think time. Admin forms and product listings stay open for minutes and rarely clash. No lock is held while the user thinks.
- **Poor Fit**: Hot rows hit every second like a wallet balance or seat counter. Most saves fail and retry. Locking the row or an atomic UPDATE works better.

Most ORMs build this in. JPA adds the check to a field marked `@Version` and throws an OptimisticLockException on zero rows. Mongoose keeps a `__v` key and checks it on every save when the schema sets `optimisticConcurrency`.

---

## 4. A Real Story: The Elephants Sold Twice

A brass craft shop in Dhenkanal sells 400 cast pieces online. Owner Vaidehi Samal noticed stock counts climbing back after sales.

> 💡 **Step by Step**
> 
> - One staff member spent 15 minutes on an elephant listing while another marked 3 sold at a fair.
> - The long edit saved stock 12 over stock 9 and three buyers waited weeks for new castings.
> - Developer Pratyush Baral added a version column and the check to every listing save.
> - Clashes now show a reload prompt and stock stays right.

---

## 5. Two Desks and One Row

This demo races two saves on one row and then retries the loser.

![Both desks read version 3. Desk A saves and Desk B gets zero rows then reloads version 4 and saves to reach version 5](../images/optimistic-locking/race.png)

*The loser reloads instead of overwriting.*

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`CREATE TABLE listings (
  id INTEGER PRIMARY KEY,
  title TEXT NOT NULL,
  price INTEGER NOT NULL,
  stock INTEGER NOT NULL,
  version INTEGER NOT NULL DEFAULT 1
)`);
db.prepare("INSERT INTO listings VALUES (?, ?, ?, ?, ?)").run(7, "Brass elephant", 1450, 12, 3);

const load = () => db.prepare("SELECT price, stock, version FROM listings WHERE id = 7").get();
const save = db.prepare(`UPDATE listings SET price = ?, stock = ?, version = version + 1
  WHERE id = 7 AND version = ?`);
const show = (label) => {
  const r = load();
  console.log(`${label}: price ${r.price} stock ${r.stock} version ${r.version}`);
};

show("Start");
const a = load();
const b = load();
console.log(`Desk A read version ${a.version} and Desk B read version ${b.version}`);

const first = save.run(1600, a.stock, a.version);
console.log(`Desk A saves price 1600 with version ${a.version}: changes ${first.changes}`);
const second = save.run(b.price, b.stock - 2, b.version);
console.log(`Desk B saves stock 10 with version ${b.version}: changes ${second.changes}`);
show("After both saves");

const saveWithRetry = (row, change, tries = 3) => {
  for (let attempt = 1; attempt <= tries; attempt++) {
    const next = change(row);
    const { changes } = save.run(next.price, next.stock, row.version);
    console.log(`Attempt ${attempt} with version ${row.version}: changes ${changes}`);
    if (changes === 1) return true;
    row = load();
  }
  return false;
};

console.log("Desk B retries and reloads on a conflict");
saveWithRetry(b, (r) => ({ price: r.price, stock: r.stock - 2 }));
show("Final");
```

Save the file as optimistic-locking.mjs and run `node optimistic-locking.mjs` in a terminal.

```plaintext
Start: price 1450 stock 12 version 3
Desk A read version 3 and Desk B read version 3
Desk A saves price 1600 with version 3: changes 1
Desk B saves stock 10 with version 3: changes 0
After both saves: price 1600 stock 12 version 4
Desk B retries and reloads on a conflict
Attempt 1 with version 3: changes 0
Attempt 2 with version 4: changes 1
Final: price 1600 stock 10 version 5
```

Here is what each part of the code does.

1. **save** bumps the version only when the version still matches.
2. **Desk B** holds version 3 so its first write changes nothing.
3. **saveWithRetry** reloads after a zero and reapplies the change.

Price 1600 and stock 10 both survive. A blind write would have put price 1450 back.

Try these changes yourself.

1. Drop the version condition and watch the price revert.
2. Set tries to 1 and print a conflict message instead.
3. Swap version for an updated_at text value.

---

## 6. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| How does optimistic locking detect a clash? | The UPDATE requires the version you read and zero rows changed means someone saved first. |
| Why is an integer better than updated_at? | Two saves in the same clock tick share a timestamp but never a version. |
| When would you avoid it? | On hot rows with many writers because retries pile up. |

---

## 7. Quick Revision

The lesson in five lines.

- A lost update happens when a later write overwrites a change it never saw.
- Check and bump the version in one UPDATE.
- Zero rows means reload and retry or show a conflict.
- Over HTTP the version travels as an ETag with If-Match and 412.
- It suits rare clashes and long think time but not hot rows.

Sometimes you would rather wait than retry. The next lesson **Pessimistic Locking** shows how to lock a row before you change it.
