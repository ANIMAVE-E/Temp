# Non-Clustered Index

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/non-clustered-index

The last lesson stored the rows inside one index in key order. Every other index on that table lives beside it as its own sorted structure. Its leaf entries hold a key and a way back to the row. Following that way back costs one more step for every row the index finds.

![A query for conductor 7 walks a secondary index sorted by conductor_id. The leaf entry gives machine 2 and ticket 1 and a second walk down the clustered index returns the full row](../images/non-clustered-index/overview.png)

*Two trees for one row.*

This lesson covers what a non clustered index stores and what its pointer holds in four engines. It prices the extra lookup and explains the tipping point and then wide keys and index counts and moving rows. A bus ticketing startup in Kasaragod and a SQLite demo close it.

---

## 1. Understanding the Words

Engines name these ideas differently.

| Term | Meaning |
|---|---|
| Non clustered index | A sorted structure kept apart from the rows. Also called a secondary index |
| Row locator | What a leaf entry holds to find its row. A key value or a physical address |
| Double lookup | Searching the secondary index and then the clustered index for the same row |
| Key Lookup | SQL Server's name for that second search. Older versions said Bookmark Lookup |
| ctid and RID | Physical row addresses in PostgreSQL and in a SQL Server heap |
| Tipping point | The match count beyond which a full scan costs less than the index route |

> 💡 **Think of It Like This**
> 
> Think about the record room of a district court. Case bundles stand on the shelves in order of case number so OS 412 of 2019 sits right after OS 411 of 2019.
> 
> Clerks also keep index books by advocate name and by police station. Each line holds a name and a case number only. To pull one advocate's cases the clerk reads that book and walks to the shelves once per case number.
> 
> No line says shelf 14. When a full shelf is split across two the books stay correct. Case numbers written as long strings would make every book thick. When a judge wants every civil suit the clerk walks all the shelves instead. A fourth book means one more line to write whenever a case is filed.
> 
> **The shelves are the clustered index and the case number is the primary key. Each book is a non clustered index and each line a leaf entry. The walk to the shelf is the extra lookup and thick books come from a wide key. Walking every shelf is the full scan past the tipping point. The fourth book is the write cost of one more index.**

---

## 2. A Separate Sorted Structure

A secondary index copies chosen columns out of every row and keeps them sorted in a B tree of its own.

![The idx_tickets_conductor leaf lists conductors 7 and 9 and 12 with machine and ticket pairs while the table lists rows by machine and ticket with fare_paise](../images/non-clustered-index/structure.png)

*Index order and table order are unrelated.*

- **Sorted by the index key.** Both tickets of conductor 7 sit together in the index even when their rows are far apart.
- **Leaf entries point back.** Each holds the key and a row locator. Branch pages only steer the search.
- **Many per table.** Rows have one physical order and each index adds another order beside them.

```sql
CREATE TABLE tickets (
  machine_id   INT         NOT NULL,
  ticket_no    INT         NOT NULL,
  conductor_id INT         NOT NULL,
  trip_date    DATE        NOT NULL,
  fare_type    VARCHAR(10) NOT NULL,
  fare_paise   INT         NOT NULL,
  PRIMARY KEY (machine_id, ticket_no)
);

CREATE INDEX idx_tickets_conductor ON tickets (conductor_id);
CREATE INDEX idx_tickets_trip_date ON tickets (trip_date);
```

In MySQL the primary key is the clustered index and both statements build secondary indexes. SQL Server treats a plain CREATE INDEX as nonclustered too.

---

## 3. What the Pointer Holds in Each Engine

Engines differ on what sits beside each key.

| Engine | Leaf Entry Points With | The Extra Step |
|---|---|---|
| MySQL InnoDB | The primary key value | A second search of the clustered index |
| SQL Server clustered table | The clustered key plus a uniquifier if that key repeats | Key Lookup |
| SQL Server heap | A RID of file and page and slot | RID Lookup |
| PostgreSQL | A ctid of heap page and slot | Heap fetch inside an Index Scan |
| SQLite | The rowid or the primary key of a WITHOUT ROWID table | A seek in the table B tree |

InnoDB pays twice. The secondary index gives a primary key value and the engine then searches the clustered index from its root. A SQL Server plan shows the same pair.

```plaintext
Nested Loops (Inner Join)
  Index Seek (NonClustered)   [tickets].[idx_tickets_conductor]
  Key Lookup (Clustered)      [tickets].[pk_tickets]
```

PostgreSQL and a SQL Server heap jump straight to a page because their pointer is a physical address.

---

## 4. What Each Extra Lookup Costs

Finding matches takes a few index page reads. The cost that grows is one lookup per match.

1. The engine walks the index to the first matching key and reads along the leaf.
2. For each entry it fetches the row. In InnoDB that is a fresh walk from the clustered root which is three or four levels deep on a big table.

Branch pages usually stay in memory so each lookup costs about one leaf page. Matches sharing a leaf share that read while scattered ones each need their own. PostgreSQL softens this with a Bitmap Heap Scan that sorts the ctids by page first.

When the index already holds every column a query needs the lookup is skipped. The Covering Index lesson builds on that.

---

## 5. The Tipping Point

As matches grow the index route gets dearer while a full scan costs the same. Somewhere the two cross and the planner switches to the scan.

![Conductor 7 costs 5 index pages and 1,250 lookups on 35 table pages while senior and full fares touch all 564 table pages plus their lookups](../images/non-clustered-index/tipping.png)

*Numbers from the demo below.*

A scan reads every page once in order. The index route pays for index pages plus one lookup per match. Three things move the crossing.

- **Spread.** Matches packed on a few pages stay cheap. Matches on every page cost as much as the scan before any lookup.
- **Memory.** A random disk read costs far more than a buffer pool hit. PostgreSQL by default prices it with random_page_cost at 4 against 1 for seq_page_cost.
- **Statistics.** Stale estimates put the crossing in the wrong place.

So no single percentage fits every table. Hints such as `FORCE INDEX` in MySQL can push a query past that point and keep it there as data grows.

> **Golden Rule**
> 
> Never force an index for a filter that can match a large share of the table. Let the planner choose and refresh its statistics when it chooses badly.

---

## 6. A Wide Primary Key Grows Every Index

The What is Indexing lesson listed what each index costs on every write. Engines that point with the primary key add one more cost. Each secondary entry in InnoDB or a SQL Server clustered table carries a full copy of the key.

| Primary Key | Bytes Copied Into Each Secondary Entry |
|---|---|
| INT | 4 |
| BIGINT or two INT columns | 8 |
| UUID as BINARY(16) | 16 |
| UUID as 36 characters of text | 36 or more |

A table with nine secondary indexes stores its key ten times. In the demo one index on conductor_id took 190 pages with a two integer key and 655 with a 32 character code. PostgreSQL entries carry a 6 byte ctid so a long key there widens only its own index.

---

## 7. How Many Secondary Indexes Is Too Many

InnoDB allows 64 secondary indexes per table and SQL Server allows 999. Trouble starts long before either limit.

- **Keep**: It serves a named query that runs often or must be fast.
- **Drop**: It shows no reads over a full business cycle on every server.
- **Merge**: Two indexes start with the same column. One composite index can often serve both.
- **Watch**: All indexes together outgrow the table or the memory.

SQL Server counts reads and writes per index since the last restart.

```sql
SELECT i.name, s.user_seeks, s.user_scans, s.user_lookups, s.user_updates
FROM sys.dm_db_index_usage_stats s
JOIN sys.indexes i ON i.object_id = s.object_id AND i.index_id = s.index_id
WHERE s.database_id = DB_ID()
  AND s.object_id = OBJECT_ID('dbo.tickets')
ORDER BY s.user_updates DESC;
```

Lakhs of user_updates with no seeks is pure cost. MySQL lists duplicates in `sys.schema_redundant_indexes`.

---

## 8. When a Row Moves

A page split moves half a page and an update can leave a row too big for its page. What happens next depends on the pointer.

![A ctid or RID jumps straight to a page but a moved row needs new entries. A primary key pointer walks the clustered index again but survives page splits](../images/non-clustered-index/pointer-kinds.png)

*Each pointer kind has a strength and a weakness.*

- **InnoDB and SQL Server clustered tables.** A split moves rows and no secondary entry changes because each names a key and not a page.
- **SQL Server heap.** A row that outgrows its page moves and leaves a forwarding pointer at the old RID. Reads through the index take one more hop.
- **PostgreSQL.** An UPDATE writes a new row version with a new ctid and every index usually gets an entry for it.
- **PostgreSQL HOT.** If no indexed column changes and the version fits on the same page the indexes are left alone. A table fillfactor below 100 keeps room for such updates.

---

## 9. A Real Story: The Ticket Code in Every Index

Kasaragod is the northernmost district of Kerala. Private buses carry much of the daily traffic between its towns.

A startup there gives ticket machines and an owner app to about 380 private buses. Founder Sajeev Kunhikannan grew up in a family that ran two buses on the Kanhangad route. Developer Fathimath Rahna runs the backend on MySQL 8 with one replica for the owner app. Machines send tickets every five minutes and the buses sell about 2 lakh a day.

The primary key was a ticket code that joined bus and date and trip and ticket number and machine into 32 characters such as `KL14T4521-20261104-07-0083-M0417`. Over three years nine secondary indexes were added. By October 2026 the table held about 11 crore tickets on a 22 GB buffer pool.

In the evening rush each batch had to update ten B trees that no longer fit in memory. The replica fell 25 minutes behind and owners started phoning conductors for the day's collection.

![A 32 character key copied into nine secondary indexes fills 65 GB on a 22 GB buffer pool until an 8 byte key and five indexes need 23 GB](../images/non-clustered-index/story.png)

*The ticket code was stored ten times per ticket.*

Rahna traced where the memory went.

> 💡 **Step by Step**
> 
> - Page counts in `mysql.innodb_index_stats` came to 15 GB of rows and 50 GB in the nine secondary indexes.
> - A conductor index entry held a 4 byte id beside 33 bytes of ticket code. The code filled most of every index.
> - After a month of uptime `sys.schema_unused_indexes` on both servers listed four indexes no query read.
> - She made the primary key `(machine_id, ticket_no)` which is two 4 byte integers. Machines never reset their numbers so the pair is unique and a resent batch still hits the key.
> - The printed code already holds machine and ticket number so the app splits it to find a ticket.
> - A background copy tool rebuilt the table over a weekend without the four unused indexes.

Five secondary indexes now take 12 GB beside 11 GB of rows and evening lag stays under 5 seconds. Sajeev asks for a size estimate with every new index.

---

## 10. Count the Lookups in SQLite

This demo puts 60,000 tickets from 40 machines over 30 days in a WITHOUT ROWID table clustered on machine_id and ticket_no. It adds four secondary indexes and counts lookups and pages.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const MACHINES = 40;
const DAYS = 30;
const PER_DAY = 50;
const FARE_TYPES = [...Array(17).fill("full"), "student", "student", "senior"];

const tickets = [];
for (let m = 1; m <= MACHINES; m++) {
  for (let d = 0; d < DAYS; d++) {
    const conductor = (((m - 1) * DAYS + d) * 29) % 48 + 1;
    const day = String(d + 1).padStart(2, "0");
    for (let k = 1; k <= PER_DAY; k++) {
      const no = d * PER_DAY + k;
      const from = (no * 3) % 12 + 1;
      const to = from + 1 + (no % 5);
      const type = FARE_TYPES[(no * 7) % 20];
      const full = 1000 + (to - from) * 300;
      const fare = type === "full" ? full : type === "student" ? full / 2 : (full * 3) / 4;
      const code = `KL14T${4000 + m * 37}-202610${day}-${String(Math.ceil(k / 7)).padStart(2, "0")}-${String(no).padStart(4, "0")}-M${String(400 + m).padStart(4, "0")}`;
      tickets.push({ m, no, conductor, date: `2026-10-${day}`, from, to, type, fare, code });
    }
  }
}

const COLUMNS = `
  conductor_id INTEGER NOT NULL,
  trip_date    TEXT    NOT NULL,
  from_stage   INTEGER NOT NULL,
  to_stage     INTEGER NOT NULL,
  fare_type    TEXT    NOT NULL,
  fare_paise   INTEGER NOT NULL`;
const SECONDARY = ["conductor_id", "trip_date", "from_stage", "fare_type"];

const build = (wide) => {
  const db = new DatabaseSync(":memory:");
  const key = wide ? "ticket_code TEXT NOT NULL PRIMARY KEY," : "machine_id INTEGER NOT NULL,\n  ticket_no INTEGER NOT NULL,";
  db.exec(`CREATE TABLE tickets (
  ${key}${COLUMNS}${wide ? "" : ",\n  PRIMARY KEY (machine_id, ticket_no)"}
) STRICT, WITHOUT ROWID;`);
  for (const col of SECONDARY) db.exec(`CREATE INDEX idx_tickets_${col.replace("_id", "")} ON tickets (${col})`);
  const add = db.prepare(`INSERT INTO tickets VALUES (${wide ? "?" : "?, ?"}, ?, ?, ?, ?, ?, ?)`);
  db.exec("BEGIN");
  for (const t of tickets) {
    const rest = [t.conductor, t.date, t.from, t.to, t.type, t.fare];
    if (wide) add.run(t.code, ...rest);
    else add.run(t.m, t.no, ...rest);
  }
  db.exec("COMMIT");
  return db;
};

const pageOfEachEntry = (db, name) => {
  const pages = new Map(db.prepare("SELECT path, pagetype, ncell FROM dbstat WHERE name = ?").all(name).map((r) => [r.path, r]));
  const where = [];
  let leaf = 0;
  let levels = 0;
  const visit = (path, depth) => {
    const page = pages.get(path);
    levels = Math.max(levels, depth);
    if (page.pagetype === "leaf") {
      leaf += 1;
      for (let i = 0; i < page.ncell; i++) where.push(leaf);
      return;
    }
    for (let i = 0; i <= page.ncell; i++) {
      visit(`${path}${i.toString(16).padStart(3, "0")}/`, depth + 1);
      if (i < page.ncell) where.push(0);
    }
  };
  visit("/", 1);
  return { where, leaves: leaf, levels };
};

const distinctLeaves = (list) => new Set(list.filter((p) => p > 0)).size;
const plan = (db, sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).join(" then ");
const rupees = (paise) => `₹${new Intl.NumberFormat("en-IN", { minimumFractionDigits: 2 }).format(paise / 100)}`;

const db = build(false);
let lookups = 0;
db.function("lookup", { deterministic: true }, (value) => {
  lookups += 1;
  return value;
});

const NEEDS_TABLE = "SELECT ticket_no, lookup(fare_paise) AS fare_paise FROM tickets WHERE conductor_id = 7";
const INDEX_ONLY = "SELECT machine_id, ticket_no FROM tickets WHERE conductor_id = 7";

console.log("1. Conductor 7 through idx_tickets_conductor");
console.log(`  needs fare_paise: ${plan(db, NEEDS_TABLE)}`);
console.log(`  needs only the key: ${plan(db, INDEX_ONLY)}`);
const first = db.prepare(`${INDEX_ONLY} LIMIT 3`).all().map((r) => `(7, ${r.machine_id}, ${r.ticket_no})`);
console.log(`  first index entries as (conductor_id, machine_id, ticket_no): ${first.join(" ")}`);

console.log("");
console.log("2. Lookups counted by a JavaScript function around fare_paise");
const entries = db.prepare(INDEX_ONLY).all().length;
const rows = db.prepare(NEEDS_TABLE).all();
console.log(`  conductor 7: ${entries} index entries and ${lookups} lookups into the table for ${rupees(rows.reduce((s, r) => s + r.fare_paise, 0))}`);

console.log("");
console.log("3. The same 60,000 tickets with 4 secondary indexes in pages of 4 KB");
console.log(`  ${"primary key".padEnd(26)} ${"table".padStart(5)} ${"idx_tickets_conductor".padStart(21)} ${"all 4 indexes".padStart(13)} ${"bytes per entry".padStart(15)}`);
for (const [label, wide] of [["machine_id and ticket_no", false], ["32 character ticket_code", true]]) {
  const w = build(wide);
  const sizes = new Map(w.prepare("SELECT name, COUNT(*) AS pages, SUM(ncell) AS cells, SUM(payload) AS payload FROM dbstat GROUP BY name").all().map((r) => [r.name, r]));
  const idx = SECONDARY.reduce((s, c) => s + sizes.get(`idx_tickets_${c.replace("_id", "")}`).pages, 0);
  const conductor = sizes.get("idx_tickets_conductor");
  console.log(`  ${label.padEnd(26)} ${String(sizes.get("tickets").pages).padStart(5)} ${String(conductor.pages).padStart(21)} ${String(idx).padStart(13)} ${String(Math.round(conductor.payload / conductor.cells)).padStart(15)}`);
}

const table = pageOfEachEntry(db, "tickets");
const rank = new Map(db.prepare("SELECT machine_id, ticket_no FROM tickets ORDER BY machine_id, ticket_no").all().map((r, i) => [`${r.machine_id}:${r.ticket_no}`, i]));
const total = rank.size;

const compare = (label, column, value) => {
  const index = pageOfEachEntry(db, `idx_tickets_${column.replace("_id", "")}`);
  const before = db.prepare(`SELECT COUNT(*) AS n FROM tickets WHERE ${column} < ?`).get(value).n;
  lookups = 0;
  const viaIndex = db.prepare(`SELECT machine_id, ticket_no, lookup(fare_paise) AS fare_paise FROM tickets WHERE ${column} = ?`).all(value);
  const indexLookups = lookups;
  const viaScan = db.prepare(`SELECT SUM(fare_paise) AS paise FROM tickets WHERE +${column} = ?`).get(value).paise;
  const tableLeaves = distinctLeaves(viaIndex.map((r) => table.where[rank.get(`${r.machine_id}:${r.ticket_no}`)]));
  const indexLeaves = distinctLeaves(index.where.slice(before, before + viaIndex.length));
  console.log(`  ${label} matches ${viaIndex.length} rows or ${((viaIndex.length / total) * 100).toFixed(1)}%`);
  console.log(`    index route: ${indexLeaves} index leaf pages then ${indexLookups} lookups landing on ${tableLeaves} table leaf pages`);
  console.log(`    full scan: ${table.leaves} table leaf pages and no lookups`);
  return viaScan === viaIndex.reduce((s, r) => s + r.fare_paise, 0);
};

const FULL = "SELECT SUM(fare_paise) FROM tickets WHERE fare_type = 'full'";
console.log("");
console.log(`4. Index route against a full scan of tickets which has ${table.levels} levels and ${table.leaves} leaf pages`);
console.log(`  index route: ${plan(db, FULL)}`);
console.log(`  full scan: ${plan(db, FULL.replace("fare_type", "+fare_type"))}`);
const same = [
  compare("conductor_id = 7", "conductor_id", 7),
  compare("fare_type = 'senior'", "fare_type", "senior"),
  compare("fare_type = 'full'", "fare_type", "full"),
];
console.log(`  both routes give the same totals: ${same.every(Boolean) ? "yes" : "no"}`);
db.exec("ANALYZE");
console.log(`  SQLite picks after ANALYZE for fare_type = 'full': ${plan(db, FULL)}`);
```

Save the file as non_clustered_index.mjs and run `node non_clustered_index.mjs` in a terminal.

```plaintext
1. Conductor 7 through idx_tickets_conductor
  needs fare_paise: SEARCH tickets USING INDEX idx_tickets_conductor (conductor_id=?)
  needs only the key: SEARCH tickets USING COVERING INDEX idx_tickets_conductor (conductor_id=?)
  first index entries as (conductor_id, machine_id, ticket_no): (7, 2, 1) (7, 2, 2) (7, 2, 3)

2. Lookups counted by a JavaScript function around fare_paise
  conductor 7: 1250 index entries and 1250 lookups into the table for ₹22,487.50

3. The same 60,000 tickets with 4 secondary indexes in pages of 4 KB
  primary key                table idx_tickets_conductor all 4 indexes bytes per entry
  machine_id and ticket_no     571                   190           941               8
  32 character ticket_code    1042                   655          2806              36

4. Index route against a full scan of tickets which has 3 levels and 564 leaf pages
  index route: SEARCH tickets USING INDEX idx_tickets_fare_type (fare_type=?)
  full scan: SCAN tickets
  conductor_id = 7 matches 1250 rows or 2.1%
    index route: 5 index leaf pages then 1250 lookups landing on 35 table leaf pages
    full scan: 564 table leaf pages and no lookups
  fare_type = 'senior' matches 3000 rows or 5.0%
    index route: 14 index leaf pages then 3000 lookups landing on 564 table leaf pages
    full scan: 564 table leaf pages and no lookups
  fare_type = 'full' matches 51000 rows or 85.0%
    index route: 196 index leaf pages then 51000 lookups landing on 564 table leaf pages
    full scan: 564 table leaf pages and no lookups
  both routes give the same totals: yes
  SQLite picks after ANALYZE for fare_type = 'full': SEARCH tickets USING INDEX idx_tickets_fare_type (fare_type=?)
```

Here is what each part of the code does.

1. **The ticket loop.** Gives each machine day 50 tickets and one of 48 conductors. 85 percent of tickets are full fare.
2. **build.** Clusters the table on the two integer key or on a 32 character ticket_code with the same four indexes.
3. **lookup.** Wraps fare_paise which only the table row holds so every call is one lookup.
4. **pageOfEachEntry.** Walks the tree that dbstat describes and records the leaf page of every entry.
5. **compare.** Runs each filter through the index and as a scan. The plus sign in `+fare_type` turns the index off for that column.

Part 1 shows leaf entries carrying machine_id and ticket_no. A query needing only those never visits the table so SQLite prints COVERING INDEX. The Covering Index lesson returns to that. In part 3 each entry grows from 8 bytes to 36.

In part 4 conductor 7 wins with the index because its rows sit in blocks of one machine day. Senior fares are only 5 percent yet one sits on every page so the index route reads all 564 pages anyway. SQLite still picks the index for full fare because it keeps only average rows per value while PostgreSQL and MySQL would scan.

Try these changes yourself.

1. Spread each conductor's tickets over every machine day and count table leaf pages again.
2. Make senior fares 1 in 400 and find where the index route reads fewer pages than the scan.
3. Build tickets as a rowid table and compare bytes per entry of idx_tickets_conductor.

---

## 11. Common Mistakes

These turn up in reviews of slow tables.

- A long text code or UUID string as the InnoDB primary key of a heavily indexed table.
- Forcing an index with a hint on a filter that can match most rows.
- Indexing a column like fare_type where one value covers most of the table.
- Adding an index per screen and never checking which ones get read.
- Treating an InnoDB secondary lookup as one step when it is two tree walks.

---

## 12. Interview Questions

Expect these in DBMS and backend rounds.

| Question | Short Answer |
|---|---|
| What does an InnoDB secondary index leaf store? | The indexed columns plus the primary key value. |
| What is a Key Lookup in SQL Server? | Fetching the rest of a row from the clustered index after a nonclustered seek. On a heap it is a RID Lookup. |
| Why can a wide primary key hurt in MySQL? | Every secondary entry carries a copy so every index grows. |
| Why might the planner skip a matching index? | Too many rows match and one lookup per row costs more than reading the table once. |
| What is a HOT update in PostgreSQL? | An update that changes no indexed column and fits on the same page so no index gets a new entry. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- A secondary index is a sorted structure beside the table and a table can have many.
- InnoDB points with the primary key and SQL Server with the clustered key or a RID. PostgreSQL uses a ctid and SQLite the rowid or key.
- Every match costs one lookup into the table.
- Past the tipping point a full scan does less work.
- Key pointers copy the key into every index but survive page splits.

The next lesson **B Tree Index** opens up the tree that both kinds of index are built on.
