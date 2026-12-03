# Table Partitioning

*Database Design › Database Scaling*

Source: https://algorithmxlr8.io/database-design/table-partitioning

Sharding spread rows over many servers. Partitioning stays on one server and splits one huge table into child tables. Your queries still name the parent and the database picks the right children.

![A query on the parent table reads only the September partition](../images/table-partitioning/overview.png)

*The planner skips partitions that cannot match.*

You will learn range and list and hash partitioning in PostgreSQL. You will also see pruning and fast retention and the rules that trip people up.

---

## 1. Understanding the Words

Four terms carry this lesson.

- **Parent table:** The name your app queries. It stores no rows itself.
- **Partition:** A child table that holds one slice of rows.
- **Partition key:** The column that decides which child gets a row.
- **Pruning:** The planner skips children whose slice cannot match the WHERE clause.

> 💡 **Think of It Like This**
> 
> An electricity billing office keeps paid bills on one shelf per month. A clerk asked about a June bill walks to the June shelf only. Each year the oldest shelf is boxed and sent away in one go.
> 
> **The office is the parent table and each shelf is a partition. The month is the partition key. Walking to one shelf is pruning and boxing a shelf is DROP.**

---

## 2. Range, List and Hash

PostgreSQL declarative partitioning supports three methods. Range suits dates.

```sql
CREATE TABLE slips (
  id bigint GENERATED ALWAYS AS IDENTITY,
  truck_id int NOT NULL,
  created_at timestamptz NOT NULL,
  weight_kg int NOT NULL,
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE slips_2025_09 PARTITION OF slips
  FOR VALUES FROM ('2025-09-01') TO ('2025-10-01');

CREATE TABLE slips_default PARTITION OF slips DEFAULT;
```

List suits a few known values such as a state code. Hash spreads rows evenly when no natural range exists.

```sql
CREATE TABLE stores (
  id int, state text, PRIMARY KEY (id, state)
) PARTITION BY LIST (state);
CREATE TABLE stores_south PARTITION OF stores FOR VALUES IN ('KA', 'TN', 'KL');

CREATE TABLE trucks (id int PRIMARY KEY) PARTITION BY HASH (id);
CREATE TABLE trucks_p0 PARTITION OF trucks FOR VALUES WITH (MODULUS 4, REMAINDER 0);
```

MySQL supports RANGE and LIST and HASH and KEY partitioning with similar syntax.

---

## 3. Pruning and Fast Retention

Pruning works only when the WHERE clause filters on the partition key. A query by truck alone still visits every month.

```sql
SELECT count(*) FROM slips
WHERE created_at >= '2025-09-01' AND created_at < '2025-09-15';

ALTER TABLE slips DETACH PARTITION slips_2025_04;
DROP TABLE slips_2025_04;
```

Removing old data is the biggest win. A DELETE touches every row and leaves dead tuples behind. DETACH or DROP is a quick catalog change. The BRIN Index lesson pointed here for monthly partitions with BRIN inside each one.

![Deleting old rows one by one against dropping the whole partition](../images/table-partitioning/retention.png)

*Retention becomes a single statement.*

---

## 4. The Rules

Most partitioning bugs come from these three.

| Rule | Why |
|---|---|
| Primary key and unique constraints include the partition key | Each child enforces uniqueness alone so the key must route to one child |
| Create future partitions ahead or keep a DEFAULT | An insert with no matching child fails |
| Keep the count in the hundreds at most | Thousands of children slow planning and use more memory |

> **Golden Rule**
> 
> Golden Rule: partition only when a table is huge and your queries or retention filter on one column.

---

## 5. Partitioning Against Sharding

People mix them up in interviews.

- **Partitioning**: Child tables in one database. One server and normal joins and transactions. Helps pruning and retention.
- **Sharding**: Rows on separate servers. Spreads writes and storage but adds routing and cross shard queries.

---

## 6. A Real Story: The Midnight Purge

A cotton weighbridge app in Wardha logs every truck that enters a ginning mill.

> 💡 **Step by Step**
> 
> - Owner Kavitha Nagarkar saw the slips table pass nine crore rows.
> - A nightly DELETE of slips older than two years ran four hours and blocked morning weighings.
> - Developer Imran Bilgi moved slips to monthly range partitions on `created_at`.
> - The purge is now one DETACH and DROP and runs in under a second.

---

## 7. Monthly Partitions in Plain JavaScript

It splits 1,20,000 weighbridge slips into twelve monthly partitions.

The code needs Node.js 18 or newer. No packages are needed.

```js
const months = ["2025_04", "2025_05", "2025_06", "2025_07", "2025_08", "2025_09", "2025_10", "2025_11", "2025_12", "2026_01", "2026_02", "2026_03"];
const rows = Array.from({ length: 120000 }, (_, i) => ({ id: i + 1, month: months[Math.floor(i / 10000)], day: (i % 28) + 1, truck: (i * 7919) % 3000 }));

const byMonth = new Map(months.map((m) => [m, []]));
for (const r of rows) byMonth.get(r.month).push(r);

const fmt = (n) => n.toLocaleString("en-IN");

let fullRead = 0, fullHits = 0;
for (const r of rows) { fullRead++; if (r.month === "2025_09" && r.day <= 14) fullHits++; }

let prunedRead = 0, prunedHits = 0, touched = 0;
for (const [m, part] of byMonth) {
  if (m !== "2025_09") continue;
  touched++;
  for (const r of part) { prunedRead++; if (r.day <= 14) prunedHits++; }
}

console.log("Query: slips from 1 to 14 September 2025");
console.log(`Full scan     : ${fmt(fullRead)} rows read, ${fmt(fullHits)} matched`);
console.log(`With pruning  : ${fmt(prunedRead)} rows read, ${fmt(prunedHits)} matched, ${touched} of ${months.length} partitions touched`);

const mix = (x) => { x = Math.imul(x ^ (x >>> 16), 0x45d9f3b) >>> 0; return (x ^ (x >>> 16)) >>> 0; };
const hashParts = [0, 0, 0, 0];
for (const r of rows) hashParts[mix(r.truck) % 4]++;
console.log("");
console.log("Hash by truck, MODULUS 4:");
hashParts.forEach((n, i) => console.log(`  remainder ${i}: ${fmt(n)} rows (${((n / rows.length) * 100).toFixed(1)}%)`));

let deleteOps = 0;
const table = rows.slice();
for (let i = table.length - 1; i >= 0; i--) {
  if (table[i].month === months[0]) { table.splice(i, 1); deleteOps++; }
}
const scanned = rows.length;

let dropOps = 0;
byMonth.delete(months[0]);
dropOps++;

console.log("");
console.log(`Remove April 2025 by DELETE : ${fmt(scanned)} rows checked, ${fmt(deleteOps)} rows removed one by one`);
console.log(`Remove April 2025 by DROP   : ${dropOps} operation, ${byMonth.size} partitions left`);
```

Save the file as table-partitioning.mjs and run `node table-partitioning.mjs` in a terminal.

```plaintext
Query: slips from 1 to 14 September 2025
Full scan     : 1,20,000 rows read, 4,998 matched
With pruning  : 10,000 rows read, 4,998 matched, 1 of 12 partitions touched

Hash by truck, MODULUS 4:
  remainder 0: 29,960 rows (25.0%)
  remainder 1: 30,040 rows (25.0%)
  remainder 2: 30,040 rows (25.0%)
  remainder 3: 29,960 rows (25.0%)

Remove April 2025 by DELETE : 1,20,000 rows checked, 10,000 rows removed one by one
Remove April 2025 by DROP   : 1 operation, 11 partitions left
```

Here is what each part of the code does.

1. **byMonth** holds one array per month like a range partition.
2. The full scan reads every row while the pruned scan opens only September.
3. **mix** hashes the truck id and the remainder of 4 picks a hash partition.
4. The last part removes April by splicing rows against deleting one map entry.

![Rows read and removal steps for one table against monthly partitions](../images/table-partitioning/result.png)

*Same answers with a fraction of the work.*

Both scans match 4,998 rows. Hash partitions hold about 25 percent each.

Try these changes yourself.

1. Query by truck id alone and count rows read.
2. Use daily partitions and count the children.
3. Hash on `id % 4` with no mixing.

---

## 8. Interview Questions

These come up most.

| Question | Short Answer |
|---|---|
| What is partition pruning? | The planner skips children whose range cannot match the WHERE clause. |
| Why must the primary key hold the partition key? | Each child checks uniqueness alone so a key must map to one child. |
| Partitioning or sharding? | Partitioning splits a table on one server. Sharding splits rows across servers. |

---

## 9. Quick Revision

The lesson in five lines.

- Partitioning splits one table into child tables inside one database.
- Range fits dates and list fits known values and hash spreads evenly.
- Pruning needs a filter on the partition key.
- DROP or DETACH a partition beats a slow DELETE for retention.
- Keys include the partition key and future partitions exist before inserts.

This completes Module 10. The next lesson **MongoDB Schema Design** moves from tables to documents.
