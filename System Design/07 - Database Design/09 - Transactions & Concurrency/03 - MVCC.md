# MVCC

*Database Design › Transactions & Concurrency*

Source: https://algorithmxlr8.io/database-design/mvcc

A report reading a busy table should not stop writers and writers should not freeze the report. Multi Version Concurrency Control or MVCC makes this possible. Each write creates a new row version and each transaction reads only the versions its snapshot may see.

![An UPDATE ends the old version and inserts a new one. An older snapshot reads the old version and a later statement reads the new one](../images/mvcc/overview.png)

*Nobody waits.*

You will see MVCC in real PostgreSQL 17 output and learn why one forgotten transaction can bloat a table.

---

## 1. Understanding the Words

Five terms carry the topic.

- **Tuple:** One physical version of a row.
- **xmin and xmax:** The transaction that created a version and the one that ended it. An xmax of 0 means current.
- **Snapshot:** The oldest running id and the next id plus the ids still running.
- **Dead tuple:** A version no running snapshot can see anymore.
- **VACUUM:** Frees dead tuples so their space can be reused.

---

## 2. The Core Idea

MVCC removes the wait between readers and writers by keeping old versions.

| Pair | Waits Under MVCC? | Why |
|---|---|---|
| Reader and reader | No | Both read versions and change nothing |
| Reader and writer | No | The reader keeps the version its snapshot sees |
| Writer and writer on one row | Yes | Only one can stamp xmax on the current version |

A version is visible when its xmin committed before the snapshot and its xmax did not. Read Committed takes a snapshot per statement and Repeatable Read keeps one per transaction as Isolation Levels showed.

---

## 3. xmin and xmax in PostgreSQL

Every PostgreSQL table has hidden xmin and xmax columns and a ctid giving the version's physical spot.

```plaintext
swap=# SELECT xmin, xmax, ctid, * FROM batteries;
 xmin | xmax | ctid  | id | charge | bay
------+------+-------+----+--------+-----
  740 |    0 | (0,1) | 17 |     40 | B3

swap=# UPDATE batteries SET charge = 55 WHERE id = 17;
swap=# SELECT xmin, xmax, ctid, * FROM batteries;
 xmin | xmax | ctid  | id | charge | bay
------+------+-------+----+--------+-----
  741 |    0 | (0,2) | 17 |     55 | B3

swap=# SELECT pg_current_snapshot();
 pg_current_snapshot
---------------------
 742:742:
```

The UPDATE left (0,1) in place with xmax 741 and inserted a new version at (0,2). So an UPDATE is a delete plus an insert. The snapshot reads xmin then xmax then running ids.

A Repeatable Read session then read 55 and stayed open while another set charge to 70. It still saw 55 with xmax 742.

![Version (0,2) holds charge 55 with xmax 742 and version (0,3) holds 70. Older snapshots read the first](../images/mvcc/versions.png)

*One row stored twice on one page.*

MySQL InnoDB updates the row in place and rebuilds old versions from the undo log through a roll pointer. Purge later removes undo no reader needs.

---

## 4. VACUUM and Long Transactions

VACUUM removes a dead tuple only when no running snapshot could still see it.

```plaintext
n_live_tup | n_dead_tup
         1 |          4

VACUUM (VERBOSE) batteries;
tuples: 1 removed, 4 remain, 3 are dead but not yet removable

pid   | backend_xmin | state
44271 |          742 | idle in transaction
```

The idle session held backend_xmin at 742 so three versions stayed. After it committed VACUUM removed them and n_dead_tup fell to 0. Autovacuum does this in the background and the ACID lesson showed how to find such sessions.

> **Golden Rule**
> 
> Set `idle_in_transaction_session_timeout` so a forgotten session cannot freeze cleanup for days.

---

## 5. A Real Story: The Report That Never Closed

A battery swap network for e rickshaws in Vidisha updates the charge of 1,800 batteries every minute. That is about 26 lakh updates a day. Owner Mridula Bhargava saw bay screens slow from 8 ms to 900 ms.

![A laptop session idle for nine days kept every dead version and the table reached 2 GB. Ending it and adding an idle timeout let VACUUM clear it](../images/mvcc/story.png)

*One open transaction held back cleanup.*

> 💡 **Step by Step**
> 
> - Developer Nimisha Batham found 2.3 crore dead tuples and a nine day old backend_xmin.
> - She ended that session and set a five minute idle timeout for the analyst role.
> - VACUUM cleared the dead versions and a VACUUM FULL at 3 AM returned the disk space.

---

## 6. Build a Tiny MVCC Store

This demo keeps versions with xmin and xmax and checks them against snapshots.

The code needs Node.js 18 or newer. No packages are needed.

```js
let nextXid = 100;
const versions = [];
const running = new Set();

const begin = () => {
  const xid = nextXid++;
  running.add(xid);
  return xid;
};
const commit = (xid) => running.delete(xid);
const snapshot = () => ({ xmax: nextXid, active: new Set(running) });

const committedFor = (xid, snap) => xid < snap.xmax && !snap.active.has(xid);
const visible = (v, snap) => committedFor(v.xmin, snap) && !(v.xmax && committedFor(v.xmax, snap));

const insert = (xid, id, charge) => versions.push({ id, charge, xmin: xid, xmax: 0 });
const update = (xid, id, charge) => {
  const live = versions.find((v) => v.id === id && v.xmax === 0);
  live.xmax = xid;
  insert(xid, id, charge);
};
const read = (snap, id) => versions.find((v) => v.id === id && visible(v, snap))?.charge;

const vacuum = (snaps) => {
  const horizon = Math.min(nextXid, ...[...running], ...snaps.map((s) => Math.min(s.xmax, ...s.active)));
  const before = versions.length;
  for (let i = versions.length - 1; i >= 0; i--) {
    const v = versions[i];
    if (v.xmax && v.xmax < horizon && !running.has(v.xmax)) versions.splice(i, 1);
  }
  return `horizon ${horizon} removed ${before - versions.length} kept ${versions.length}`;
};

const show = (title) => {
  console.log(title);
  for (const v of versions) console.log(`  battery ${v.id} charge ${v.charge} xmin ${v.xmin} xmax ${v.xmax}`);
};

const t0 = begin();
insert(t0, 17, 40);
commit(t0);

const report = begin();
const reportSnap = snapshot();

for (const charge of [55, 70, 85]) {
  const t = begin();
  update(t, 17, charge);
  commit(t);
}
show("Version chain after three updates");

const freshSnap = snapshot();
console.log(`Old report snapshot sees charge ${read(reportSnap, 17)}`);
console.log(`Fresh snapshot sees charge ${read(freshSnap, 17)}`);

console.log(`Vacuum while the report is open: ${vacuum([reportSnap, freshSnap])}`);
commit(report);
console.log(`Vacuum after the report commits: ${vacuum([])}`);
show("Versions left");
```

Save the file as mvcc.mjs and run `node mvcc.mjs` in a terminal.

```plaintext
Version chain after three updates
  battery 17 charge 40 xmin 100 xmax 102
  battery 17 charge 55 xmin 102 xmax 103
  battery 17 charge 70 xmin 103 xmax 104
  battery 17 charge 85 xmin 104 xmax 0
Old report snapshot sees charge 40
Fresh snapshot sees charge 85
Vacuum while the report is open: horizon 101 removed 0 kept 4
Vacuum after the report commits: horizon 105 removed 3 kept 1
Versions left
  battery 17 charge 85 xmin 104 xmax 0
```

Here is what each part of the code does.

1. **snapshot** records the next id and the ids still running.
2. **visible** applies the xmin and xmax rule.
3. **The writer** stamps xmax and inserts a new version.
4. **vacuum** drops versions ended before the oldest open transaction.

The report reads 40 after three commits and vacuum frees nothing until it ends.

Try these changes yourself.

1. Roll back one write and skip aborted ids.
2. Take a new snapshot per read to mimic Read Committed.
3. Report a conflict when two writers stamp one version.

---

## 7. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| How does MVCC stop readers blocking writers? | Writers add versions and readers keep what their snapshot sees. |
| What does a PostgreSQL UPDATE do on disk? | It sets xmax on the old tuple and inserts a new tuple with a new ctid. |
| Why can a long transaction bloat a table? | Its snapshot holds back the horizon so VACUUM keeps newer dead tuples. |

---

## 8. Quick Revision

The lesson in five lines.

- Each write makes a new version and readers pick versions by snapshot.
- PostgreSQL tags versions with xmin and xmax and an UPDATE leaves a dead tuple.
- Read Committed takes a snapshot per statement and Repeatable Read one per transaction.
- VACUUM frees dead tuples only once no snapshot can see them.
- InnoDB keeps old versions in undo and purge cleans them.

MVCC still makes two writers on one row take turns. The next lesson **Optimistic Locking** shows how apps catch such clashes without holding locks.
