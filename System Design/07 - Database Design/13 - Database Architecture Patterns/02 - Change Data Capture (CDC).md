# Change Data Capture (CDC)

*Database Design › Database Architecture Patterns*

Source: https://algorithmxlr8.io/database-design/change-data-capture-cdc

Every committed change lands in the database log first. Change data capture reads that log and turns each insert, update and delete into an event.

![The app writes rows and a CDC connector reads the change log in order and streams events to a search index and cache and warehouse](../images/change-data-capture-cdc/overview.png)

*One log feeds many copies.*

You will see why CDC beats polling and dual writes. You will also meet the transactional outbox and common traps.

---

## 1. Understanding the Words

Four terms carry this lesson.

- **Change log:** The ordered record of commits. PostgreSQL has the WAL and MySQL has the binlog.
- **Logical decoding:** Turns raw PostgreSQL WAL into row changes.
- **Offset:** The log position a consumer has finished.
- **Outbox:** A table of messages written in the same transaction as the business row.

> 💡 **Think of It Like This**
> 
> In a courtroom a stenographer types every word in order. A reporter outside reads the transcript from the line she last marked.
> 
> **The stenographer is the change log. The reporter is the CDC consumer and her marked line is the offset. The courtroom is the database.**

---

## 2. How CDC Works

The connector acts like a replica that reads the log.

PostgreSQL streams the WAL through a replication slot with logical decoding. MySQL streams the binlog in row format. Each event carries the operation and the row before and after. The common stack is Debezium reading the log and publishing to Kafka topics.

The Denormalization lesson said Module 13 covers change data capture. This is how copies stay in sync without app code.

| Approach | What goes wrong |
|---|---|
| Polling with updated_at | Deleted rows vanish unseen and every poll scans the table |
| Dual write from app code | One write succeeds and the other fails so systems drift |
| CDC from the log | Sees every change in commit order with no extra queries |

> **Golden Rule**
> 
> Golden Rule: let the database log be the single source of change events.

---

## 3. The Transactional Outbox

Some events are business messages and not raw row changes.

Write the order row and an outbox row inside one transaction. Both commit or neither does. CDC or a small relay process then publishes the outbox rows to the broker.

![The order row and the outbox row commit together and CDC publishes the outbox while a dual write can save the row and lose the event](../images/change-data-capture-cdc/outbox.png)

*The outbox closes the dual write gap.*

- **Raw CDC**: Streams table changes as they are. Good for CQRS read models and search indexes and caches.
- **Outbox**: Streams messages you designed. Good when other services need a stable event format.

---

## 4. A Real Story: The Lights Store

A festival lights shop in Chandannagar sells online to 25,000 buyers.

> 💡 **Step by Step**
> 
> - Owner Joyeeta Sanyal saw cancelled lamps still showing in search.
> - Developer Arunava Sengupta found the sync polled updated_at and never saw deleted rows.
> - He switched to Debezium reading the WAL so deletes arrived as events.
> - Search now matches the database within 2 seconds.

---

## 5. CDC in SQLite

Triggers copy every order change into a changes table that stands in for the WAL. A consumer applies them to a search index.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec(`
  CREATE TABLE orders (id INTEGER PRIMARY KEY, item TEXT, status TEXT);
  CREATE TABLE changes (pos INTEGER PRIMARY KEY AUTOINCREMENT, op TEXT, order_id INTEGER, item TEXT, status TEXT);
  CREATE TABLE outbox (id INTEGER PRIMARY KEY, topic TEXT, payload TEXT);
  CREATE TRIGGER orders_ins AFTER INSERT ON orders BEGIN
    INSERT INTO changes (op, order_id, item, status) VALUES ('c', NEW.id, NEW.item, NEW.status);
  END;
  CREATE TRIGGER orders_upd AFTER UPDATE ON orders BEGIN
    INSERT INTO changes (op, order_id, item, status) VALUES ('u', NEW.id, NEW.item, NEW.status);
  END;
  CREATE TRIGGER orders_del AFTER DELETE ON orders BEGIN
    INSERT INTO changes (op, order_id) VALUES ('d', OLD.id);
  END;
`);

const index = new Map();
const readChanges = db.prepare("SELECT * FROM changes WHERE pos > ? ORDER BY pos");

function consume(from) {
  const batch = readChanges.all(from);
  for (const c of batch) {
    if (c.op === "d") index.delete(c.order_id);
    else index.set(c.order_id, `${c.item} ${c.status}`);
  }
  console.log(`read ${batch.length} from pos ${from}`.padEnd(20), JSON.stringify([...index]));
  return batch.length ? batch.at(-1).pos : from;
}

db.exec("INSERT INTO orders VALUES (1, 'lamp', 'placed'), (2, 'lights', 'placed'), (3, 'lantern', 'placed')");
db.exec("UPDATE orders SET status = 'shipped' WHERE id = 1");
db.exec("DELETE FROM orders WHERE id = 2");

let position = consume(0);
consume(0);
console.log("saved position", position);

db.exec("BEGIN");
db.exec("INSERT INTO orders VALUES (4, 'diya set', 'placed')");
db.exec(`INSERT INTO outbox (topic, payload) VALUES ('order.placed', '{"orderId":4}')`);
db.exec("COMMIT");

position = consume(position);
console.log("outbox", JSON.stringify(db.prepare("SELECT * FROM outbox").all()));
```

Save the file as change-data-capture-cdc.mjs and run `node change-data-capture-cdc.mjs` in a terminal.

```plaintext
read 5 from pos 0    [[1,"lamp shipped"],[3,"lantern placed"]]
read 5 from pos 0    [[1,"lamp shipped"],[3,"lantern placed"]]
saved position 5
read 1 from pos 5    [[1,"lamp shipped"],[3,"lantern placed"],[4,"diya set placed"]]
outbox [{"id":1,"topic":"order.placed","payload":"{\"orderId\":4}"}]
```

Here is what each part of the code does.

1. Three triggers write each insert and edit and removal into **changes** with a growing position.
2. **consume** reads rows after a position and applies them to the index Map.
3. Reading the same batch twice leaves the index unchanged because each change sets or removes a key.
4. The order and its outbox row commit in one transaction and the next read picks up only the new change.

Notice that order 2 is gone from the index. Polling would have missed that.

Try these changes yourself.

1. Change the consumer to add a counter instead of setting a key and watch the replay break it.
2. Roll back the outbox transaction and check that neither row exists.
3. Add a relay that reads the outbox and deletes rows it has published.

---

## 6. Common Mistakes

These cause most CDC incidents.

- Assuming global order. Order is kept per key so partition the stream by primary key.
- Consumers that are not idempotent. Delivery is at least once so duplicates will come.
- Renaming columns without a plan. Schema changes break consumers unless events are versioned.
- Leaving a PostgreSQL replication slot unread. It keeps WAL forever and fills the disk.

---

## 7. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| Why not poll the table? | Polling misses deletes and adds load on every run. |
| What problem does the outbox solve? | Saving a row and publishing an event atomically. |
| How do you handle duplicate events? | Make consumers idempotent with upserts or an event id check. |

---

## 8. Quick Revision

The lesson in five lines.

- CDC reads the WAL or binlog and streams every committed change.
- Debezium plus Kafka is the common stack.
- It beats polling and dual writes on correctness and load.
- The outbox commits the row and the message together.
- Keep order per key and idempotent consumers and watch replication slots.

This completes Module 13. The next lesson **Database Backup** shows how to keep a copy you can restore when the primary data is lost.
