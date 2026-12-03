# Database Replication

*Database Design › Database Scaling*

Source: https://algorithmxlr8.io/database-design/database-replication

One database server can only do so much. Replication adds more servers that each hold a full copy of the data.

![App writes reach a primary that streams its log to two replicas serving reads](../images/database-replication/overview.png)

*One primary takes writes and replicas serve reads.*

You will learn how replicas get changes and how sync and async differ. You will also fix the stale read that lag causes.

---

## 1. Understanding the Words

Scaling up means a bigger server with more CPU and memory until no bigger box exists. Scaling out means more servers that share the load.

- **Primary:** The one server that accepts writes.
- **Replica:** A copy that replays the primary's changes and answers reads.
- **WAL or binlog:** The ordered change log in PostgreSQL or MySQL that replicas consume.
- **Replication lag:** How far a replica is behind the primary.

> 💡 **Think of It Like This**
> 
> At a temple fairground the organiser writes every show change in one diary. Two loudspeaker booths at the far gates copy it every few minutes and announce from their copy. A visitor at a far gate may hear an old show time.
> 
> **The diary is the primary and its pages are the log. The gate booths are replicas and the old announcement is a stale read.**

---

## 2. How the Primary Feeds Replicas

Every change already goes into the log before the data files. Replication ships that same log.

Physical replication copies the WAL byte for byte into an exact clone. Logical replication sends row changes per table so you can copy a subset or upgrade versions.

```sql
SELECT client_addr, state, sync_state, replay_lag
FROM   pg_stat_replication;
```

This lists each replica with its mode and lag.

---

## 3. Synchronous or Asynchronous

The question is when the primary tells the client the commit worked.

![Sync commits wait for a replica while async commits reply at once and risk the newest writes](../images/database-replication/sync.png)

*Durability costs a network round trip.*

- **Synchronous**: The commit waits until a replica has the change. A crash loses nothing but every write pays the network delay.
- **Asynchronous**: The commit returns after the local log write. Writes are fast but a crash can lose the last few seconds.

This stretches the D in ACID across machines so a commit survives losing a whole server.

> **Golden Rule**
> 
> Golden Rule: use synchronous replication for money and bookings and asynchronous for analytics and feeds.

---

## 4. Replication Lag and Stale Reads

Async replicas trail by milliseconds on a calm day and by seconds under load.

A user saves a change and the next page reads a replica that has not seen it. The user thinks the save failed.

![A lagging replica still shows room 12 free so the guest who booked it reads from the primary](../images/database-replication/ryw.png)

*Send recent writers to the primary.*

| Fix | How It Works |
|---|---|
| Primary after a write | Route that user's reads to the primary for a few seconds |
| Last write time | Use a replica whose lag is under the time since the user wrote |
| LSN check | Read from a replica that has replayed past the write's log position |

On failover a replica is promoted to primary and takes the writes. Multi primary setups accept writes on several nodes but two nodes may change one row and the conflict needs resolving.

---

## 5. A Real Story: The Booking That Looked Lost

A pilgrim guest house site in Bhadrachalam takes about 900 bookings a day in festival weeks.

> 💡 **Step by Step**
> 
> - Owner Nandakishore Bhoyar saw guests book twice because the next page said the room was free.
> - Developer Lohita Vemuri found that page read an async replica two seconds behind.
> - She sent each guest's reads to the primary for ten seconds after a booking.
> - The double bookings stopped.

---

## 6. Replication Lag in Plain JavaScript

A primary keeps a log and two async replicas apply it on fixed ticks.

The code needs Node.js 18 or newer. No packages are needed.

```js
const log = [];
const primary = { name: "primary", data: new Map() };
const replicaA = { name: "replica A", delay: 1, applied: 0, data: new Map() };
const replicaB = { name: "replica B", delay: 3, applied: 0, data: new Map() };
const lastWrite = new Map();
const STICKY_TICKS = 4;
let tick = 0;

function write(user, key, value) {
  log.push({ lsn: log.length + 1, tick, key, value });
  primary.data.set(key, value);
  lastWrite.set(user, tick);
  console.log(`t${tick} ${user} writes ${key} = ${value} at lsn ${log.length}`);
}

function advance(steps) {
  for (let i = 0; i < steps; i++) {
    tick++;
    for (const r of [replicaA, replicaB]) {
      while (r.applied < log.length && log[r.applied].tick + r.delay <= tick) {
        const e = log[r.applied++];
        r.data.set(e.key, e.value);
      }
    }
  }
  console.log(`t${tick} replica A at lsn ${replicaA.applied} and replica B at lsn ${replicaB.applied}`);
}

function read(user, key, replica, sticky) {
  const recent = sticky && lastWrite.has(user) && tick - lastWrite.get(user) < STICKY_TICKS;
  const source = recent ? primary : replica;
  console.log(`t${tick} ${user} reads ${key} from ${source.name}: ${source.data.get(key)}`);
}

write("guest 7", "room 12", "free");
advance(3);
write("guest 7", "room 12", "booked");
advance(1);
console.log("Without the fix");
read("guest 7", "room 12", replicaB, false);
read("guest 7", "room 12", replicaA, false);
console.log("With read your own writes");
read("guest 7", "room 12", replicaB, true);
read("guest 9", "room 12", replicaB, true);
advance(4);
read("guest 7", "room 12", replicaB, true);
```

Save the file as database-replication.mjs and run `node database-replication.mjs` in a terminal.

```plaintext
t0 guest 7 writes room 12 = free at lsn 1
t3 replica A at lsn 1 and replica B at lsn 1
t3 guest 7 writes room 12 = booked at lsn 2
t4 replica A at lsn 2 and replica B at lsn 1
Without the fix
t4 guest 7 reads room 12 from replica B: free
t4 guest 7 reads room 12 from replica A: booked
With read your own writes
t4 guest 7 reads room 12 from primary: booked
t4 guest 9 reads room 12 from replica B: free
t8 replica A at lsn 2 and replica B at lsn 2
t8 guest 7 reads room 12 from replica B: booked
```

Here is what each part of the code does.

1. **write** appends an entry with its LSN and records the user's write tick.
2. **advance** moves time and each replica applies entries past its delay.
3. **read** sends a user who wrote within four ticks to the primary.

Notice that guest 9 still reads the old value since only the writer needs the fresh view.

Try these changes yourself.

1. Route by LSN instead of time.
2. Give replica B a delay of 6.
3. Promote replica A when the primary stops.

---

## 7. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| Sync or async replication? | Sync never loses a commit but adds latency. Async is fast but can lose writes. |
| What is replication lag? | The delay before a replica replays a change so its reads can be stale. |
| How do you give read your own writes? | Read the primary after a write or a replica past the write LSN. |

---

## 8. Quick Revision

The lesson in five lines.

- Scale up with a bigger box or out with more boxes.
- The primary takes writes and streams its WAL or binlog to replicas.
- Replicas serve reads and one is promoted on failover.
- Sync trades latency for durability and async does the reverse.
- Route recent writers to the primary to avoid stale reads.

The next lesson **Database Sharding** splits the data across servers when one primary cannot take all the writes.
