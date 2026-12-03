# Keyset Pagination

*API Design › Pagination & Filtering*

Source: https://algorithmxlr8.io/api-design/keyset-pagination

The last lesson wrapped a position in an opaque cursor. This lesson opens the token and looks at the query behind it. **Keyset pagination** asks for the rows that come after the sort values of the last row the client saw. An index finds the spot in a few steps so page 2,000 costs about the same as page 1. It is also called the **seek method**.

![A cursor carries the last landed_at and id. An index jumps to that key and reads 21 entries for a reply of 20 lots](../images/keyset-pagination/overview.png)

*Every page is one seek and one short read.*

This lesson covers the WHERE clause for one column and for a sort with a tiebreaker. It explains the matching index and directions and going backward and NULL values. A fish auction app in Veraval shows what happens when a cursor hides an offset.

---

## 1. Understanding the Words

These words come up whenever a team tunes a paged query.

- **Keyset pagination:** Paging with a WHERE on the sort columns that starts right after the last row returned. Markus Winand calls it the seek method on his site Use The Index Luke.
- **Key:** The sort values of the last row on a page such as its landing time and id.
- **Row value comparison:** Comparing lists of values in order like `(a, b) < (x, y)`. The first column decides unless it ties.
- **Composite index:** One index over several columns in a fixed order.
- **Index seek:** Jumping to a value in a sorted index without reading the entries before it.
- **Query plan:** The steps a database picks to run a query. EXPLAIN prints them.

> 💡 **Think of It Like This**
> 
> Think about a student copying words from a thick dictionary into her notebook each evening. Yesterday she stopped at the second meaning of bank. Today she does not count 9,000 entries from page one. The thumb tab for B and the guide words on each page take her to bank in seconds and she copies the next 20 entries.
> 
> Her note says bank 2 because the word has four meanings. Going back means reading upward from the same spot. The book cannot open at entry 9,001 and listing words by their last letters needs a rhyming dictionary.
> 
> **Alphabetical order is the ORDER BY and the thumb tabs are the index. Bank 2 is the key with its tiebreaker. Reading upward is going backward. No way to open at entry 9,001 means no page jumps. The rhyming dictionary is a second index for a second sort.**

---

## 2. Keyset Is the Engine Under the Cursor

Cursor and keyset often get used as one word. They describe two layers.

- **Cursor Pagination**: The API contract. The client stores an opaque token and sends it back unread.
- **Keyset Pagination**: The query technique. The server turns the token into sort values and runs a WHERE on them.

Most cursor APIs run keyset queries underneath. Some expose the key directly as in `?after_id=88123`. A cursor that hides an offset inherits every offset problem as the story later shows.

---

## 3. One Unique Column

When the sort column is unique the key is one value. Ids that grow over time such as auto increment numbers or ULIDs fit well.

```sql
SELECT id, boat, species, kg
FROM lots
WHERE id > :last_id
ORDER BY id
LIMIT 21;
```

- Page 1 runs the same query without the WHERE.
- Asking for 21 rows when a page holds 20 shows whether another page exists.
- The primary key index already keeps ids in order and new rows simply appear at the end.

This suits sync jobs that copy a table in id order. Screens usually sort by time or price and those values repeat.

---

## 4. Sorting by a Column That Repeats

Many lots land in the same minute. A key holding only the time cannot say where inside that minute the last page stopped.

![Page 1 ends at lot 520 at 06:12. A key with only the time skips lots 501 to 519. A key with time and id starts page 2 at lot 519](../images/keyset-pagination/ties.png)

*One page boundary with and without a tiebreaker.*

So add id as a tiebreaker and compare both columns as a pair.

```sql
SELECT id, boat, species, kg, landed_at
FROM lots
WHERE (landed_at, id) < (:t, :id)
ORDER BY landed_at DESC, id DESC
LIMIT 21;
```

A row value comparison checks landed_at first and looks at id only when the times are equal. Row values work in PostgreSQL and MySQL 8 and SQLite 3.15 or newer. SQL Server and Oracle reject them with less than or greater than so there you write the rule with OR.

```sql
SELECT id, boat, species, kg, landed_at
FROM lots
WHERE landed_at <= :t
  AND (landed_at < :t OR (landed_at = :t AND id < :id))
ORDER BY landed_at DESC, id DESC
LIMIT 21;
```

The first condition looks redundant but it gives the planner a plain range on the leading column. Without it many planners scan the index from the top. In the demo SQLite reads 10,020 rows without it and 45 with it.

> **Golden Rule**
> 
> End every keyset sort with a unique column and put every sort column in the key.

---

## 5. Why Keyset Stays Fast at Any Depth

A database index is a sorted tree. Finding any value takes a few steps from the root down to a leaf.

OFFSET cannot use that tree to skip because row 40,001 has no address of its own. So the database starts at the first entry and counts. A key is just another value the tree can find before reading forward until the page is full.

![OFFSET 40,000 starts at the first entry and throws away 40,000 entries. Keyset seeks straight to the key and reads only the next 20 entries](../images/keyset-pagination/seek.png)

*Same 20 lots and very different work.*

In the demo keyset reads at most 45 rows at any depth. SQLite seeks on landed_at alone and steps over the 25 lots in the key's minute while PostgreSQL seeks on both columns. The cost depends on ties and never on depth.

---

## 6. Match the Index to the ORDER BY

Keyset is only as fast as its index. The index needs the same columns in the same order as the sort.

```sql
CREATE INDEX lots_seek ON lots (landed_at, id);
```

- **Column order matters.** An index on id then landed_at cannot serve a sort by time.
- **Directions flip together.** A tree reads backward as easily as forward so one index serves all ascending and all descending.
- **Equality filters go first.** A list filtered by market wants `(market_id, landed_at, id)`.
- **Check the plan.** PostgreSQL should show an Index Scan with no Sort node. SQLite should say SEARCH and not `USE TEMP B-TREE`.

![One index on landed_at and id serves both single direction sorts. Mixed directions and a sort on kg each need their own index](../images/keyset-pagination/index-match.png)

*One index serves two sorts and not the other two.*

A sort step on every page is the warning sign.

---

## 7. Ascending and Descending and Mixed Orders

Each column's direction picks its operator. Ascending pages look for greater values and descending pages look for smaller ones.

| Order | ORDER BY | Next Page WHERE |
|---|---|---|
| Oldest first | `landed_at ASC, id ASC` | `(landed_at, id) > (:t, :id)` |
| Newest first | `landed_at DESC, id DESC` | `(landed_at, id) < (:t, :id)` |
| Newest first with rising ids | `landed_at DESC, id ASC` | `landed_at < :t OR (landed_at = :t AND id > :id)` |

A row value compares every column the same way so mixed directions need the expanded form and an index with the same mix such as `(landed_at DESC, id ASC)`. Most teams keep the tiebreaker in the main column's direction so one plain index covers both.

---

## 8. Going Backward

A Previous button needs the rows just above the first row on screen. Flip the comparison and the sort and then flip the rows back.

![From the first row of page 3 the API flips less than to greater than. It reads 21 rows ascending and reverses them into page 2](../images/keyset-pagination/backward.png)

*Two flips in SQL and one in code.*

```sql
SELECT id, boat, species, kg, landed_at
FROM lots
WHERE (landed_at, id) > (:first_t, :first_id)
ORDER BY landed_at ASC, id ASC
LIMIT 21;
```

The query returns the nearest rows oldest first and the API reverses them before replying. Keep DESC with the flipped comparison and you get page 1 instead of page 2.

---

## 9. Sorting by a Column That Can Be NULL

A comparison with NULL gives unknown and WHERE drops the row. If the last row of a page has a NULL bid the next query matches nothing and the list ends early.

Databases also disagree on where NULL sorts. PostgreSQL and Oracle put it first in a descending sort. MySQL and SQLite and SQL Server put it last.

| Fix | How It Works |
|---|---|
| Make the column NOT NULL | Store a real default if the meaning allows |
| Sort on a sentinel | An indexed generated column holds `-1` for a missing bid |
| Split the query | Use NULLS LAST and a cursor flag for the NULL part |

```sql
ALTER TABLE lots
  ADD COLUMN bid_sort integer GENERATED ALWAYS AS (coalesce(bid, -1)) STORED;
CREATE INDEX lots_bid ON lots (bid_sort, id);

SELECT id, boat, bid
FROM lots
WHERE (bid_sort, id) < (:bid_sort, :id)
ORDER BY bid_sort DESC, id DESC
LIMIT 21;
```

The sentinel works when a value like `-1` can never be a real bid.

---

## 10. What Keyset Cannot Do

Keyset trades flexibility for speed. Know its limits before you promise a screen.

| Limit | Why | What Teams Do |
|---|---|---|
| No jump to page 37 | A key only knows its neighbour | Offer filters such as a date |
| Sort columns need an index | Otherwise every page sorts the table | Index every sort offered |
| Many sorts mean many indexes | Each index slows inserts | Offer only sorts people use |
| Sort and filters stay fixed | The key belongs to one ORDER BY | Restart from page 1 on change |

For the database the rule is short. Every sort you allow needs an index built for it.

---

## 11. A Real Story: The Fish Lots Missing From the Night Sync

Veraval on the Saurashtra coast is the largest fishing harbour in Gujarat. Hundreds of boats land ribbon fish and squid and pomfret at its jetty before sunrise.

A startup there runs the jetty auction app where about 40 processing plants buy lots. Founder Jinal Lakhani grew up in her father's fish trading office and developer Mitesh Chudasama built the API on PostgreSQL. By January the season table held 6 lakh lots.

Each night every plant pulled the season's lots through `GET /lots` to reconcile its export records. The cursor was signed and opaque. In one month three problems surfaced.

- **An offset inside the cursor.** The token held a row number and the query ran OFFSET. Last pages read 6 lakh entries in 2.4 seconds and the syncs kept CPU at 85 percent until the 5 AM auction.
- **A key with only the time.** The first keyset fix used `WHERE landed_at > :t`. Up to 30 lots share one weighbridge minute at dawn. One plant found 11,400 lots missing against its payments.
- **A NULL in the key.** Best price sorted by winning bid. PostgreSQL put unsold lots first so the page 1 cursor carried a NULL bid. Boat owners saw 20 unsold lots and then No more lots.

> 💡 **Step by Step**
> 
> - Mitesh replaced the row number in the cursor with the last landed_at and id.
> - The sync query became `WHERE (landed_at, id) > (:t, :id) ORDER BY landed_at, id LIMIT 101`.
> - He added a composite index on landed_at and id and checked EXPLAIN for no Sort node.
> - Best price moved to a bid_sort column holding `-1` for unsold lots with its own index.
> - He dropped a sort by boat name that almost nobody used rather than add another index.
> - The admin screen kept numbered offset pages because staff never pass page 20.

![Before the cursor held a row number and lots went missing with CPU at 85 percent. After it held landed_at and id and every lot arrived with CPU near 20 percent](../images/keyset-pagination/story.png)

*One key and two indexes fixed three problems.*

The last page of a sync fell from 2.4 seconds to 4 ms and the next reconciliation found no missing lots. Jinal now asks one question about every list endpoint. Which index serves this sort?

---

## 12. Compare OFFSET and Keyset in node:sqlite

This demo loads 50,000 fish lots into SQLite with 25 landing in each minute. It prints query plans and counts rows read. Then it walks every page and tries going backward and a bid that can be NULL.

The code needs Node.js 22.13 or newer and uses no packages. Some versions print an experimental warning for SQLite that is safe to ignore.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
let rowsRead = 0;
db.function("seen", () => {
  rowsRead++;
  return 1;
});

db.exec(`CREATE TABLE lots (
  id INTEGER PRIMARY KEY,
  landed_at INTEGER NOT NULL,
  kg INTEGER NOT NULL,
  bid INTEGER,
  bid_sort INTEGER GENERATED ALWAYS AS (coalesce(bid, -1)) VIRTUAL
)`);
const insertLot = db.prepare("INSERT INTO lots (id, landed_at, kg, bid) VALUES (?, ?, ?, ?)");
db.exec("BEGIN");
for (let id = 1; id <= 50000; id++) {
  insertLot.run(id, 7000 + Math.floor((id - 1) / 25), 20 + ((id * 37) % 180), id % 10 === 0 ? null : 150 + ((id * 53) % 400));
}
db.exec("COMMIT");
db.exec("CREATE INDEX lots_seek ON lots (landed_at, id)");

const NEWEST = "ORDER BY landed_at DESC, id DESC";
const sql = {
  offset: `SELECT id, kg FROM lots WHERE seen() ${NEWEST} LIMIT 20 OFFSET ?`,
  keyset: `SELECT id, kg FROM lots WHERE seen() AND (landed_at, id) < (?, ?) ${NEWEST} LIMIT 20`,
  orForm: `SELECT id, kg FROM lots WHERE seen() AND (landed_at < ? OR (landed_at = ? AND id < ?)) ${NEWEST} LIMIT 20`,
  expanded: `SELECT id, kg FROM lots WHERE seen() AND landed_at <= ? AND (landed_at < ? OR (landed_at = ? AND id < ?)) ${NEWEST} LIMIT 20`,
  byId: "SELECT id, kg FROM lots WHERE seen() AND id > ? ORDER BY id LIMIT 20",
  mixed: "SELECT id, kg FROM lots WHERE seen() AND landed_at <= ? AND (landed_at < ? OR (landed_at = ? AND id > ?)) ORDER BY landed_at DESC, id ASC LIMIT 20",
  heaviest: "SELECT id, kg FROM lots WHERE seen() AND (kg, id) < (?, ?) ORDER BY kg DESC, id DESC LIMIT 20",
};

const plan = (text, ...params) => db.prepare(`EXPLAIN QUERY PLAN ${text}`).all(...params).map((row) => row.detail).join(" | ");
const keyAt = (offset) => db.prepare(`SELECT landed_at, id FROM lots ${NEWEST} LIMIT 1 OFFSET ?`).get(offset);
const run = (text, ...params) => {
  rowsRead = 0;
  const rows = db.prepare(text).all(...params);
  return { read: rowsRead, ids: rows.map((row) => row.id).join(" ") };
};

console.log("1. What SQLite plans to do for a page deep in the list");
const k = keyAt(39999);
const show = (name, detail) => console.log(`${name.padEnd(9)} ${detail}`);
show("offset", plan(sql.offset, 40000));
show("keyset", plan(sql.keyset, k.landed_at, k.id));
show("orForm", plan(sql.orForm, k.landed_at, k.landed_at, k.id));
show("expanded", plan(sql.expanded, k.landed_at, k.landed_at, k.landed_at, k.id));
show("byId", plan(sql.byId, 40000));
show("mixed", plan(sql.mixed, k.landed_at, k.landed_at, k.landed_at, k.id));
show("heaviest", plan(sql.heaviest, 120, 500));
db.exec("CREATE INDEX lots_mixed ON lots (landed_at DESC, id ASC)");
show("mixed", `${plan(sql.mixed, k.landed_at, k.landed_at, k.landed_at, k.id)}   after CREATE INDEX lots_mixed`);

console.log("\n2. Rows SQLite reads to return one page of 20");
for (const depth of [0, 1000, 10000, 49980]) {
  const before = depth === 0 ? { landed_at: 99999, id: 99999 } : keyAt(depth - 1);
  const off = run(sql.offset, depth);
  const seek = run(sql.keyset, before.landed_at, before.id);
  console.log(`row ${String(depth).padEnd(6)} offset ${String(off.read).padStart(5)} | keyset ${String(seek.read).padStart(2)} | same rows ${off.ids === seek.ids ? "yes" : "no"}`);
}
const at = keyAt(9999);
console.log(`row 10000  OR form without landed_at <= ? reads ${run(sql.orForm, at.landed_at, at.landed_at, at.id).read}`);
console.log(`row 10000  expanded form with landed_at <= ? reads ${run(sql.expanded, at.landed_at, at.landed_at, at.landed_at, at.id).read}`);
console.log(`any page   heaviest first with no index on kg reads ${run(sql.heaviest, 120, 500).read}`);

console.log("\n3. Walk every page of 30 newest first");
function walk(where, params) {
  const shown = new Set();
  let pages = 0;
  let rows = db.prepare(`SELECT id, landed_at FROM lots ${NEWEST} LIMIT 30`).all();
  while (rows.length > 0) {
    pages++;
    rows.forEach((row) => shown.add(row.id));
    rows = db.prepare(`SELECT id, landed_at FROM lots WHERE ${where} ${NEWEST} LIMIT 30`).all(...params(rows.at(-1)));
  }
  return `${pages} pages  ${shown.size} of 50000 lots  ${50000 - shown.size} skipped`;
}
console.log(`landed_at < ?             ${walk("landed_at < ?", (r) => [r.landed_at])}`);
console.log(`(landed_at, id) < (?, ?)  ${walk("(landed_at, id) < (?, ?)", (r) => [r.landed_at, r.id])}`);

console.log("\n4. Forward to page 3 and then back to page 2");
const forward = (key) => db.prepare(`SELECT id, landed_at FROM lots WHERE (landed_at, id) < (?, ?) ${NEWEST} LIMIT 5`).all(key.landed_at, key.id);
const backward = (key) => db.prepare("SELECT id, landed_at FROM lots WHERE (landed_at, id) > (?, ?) ORDER BY landed_at ASC, id ASC LIMIT 5").all(key.landed_at, key.id);
const ids = (rows) => rows.map((row) => row.id).join(" ");
const page1 = db.prepare(`SELECT id, landed_at FROM lots ${NEWEST} LIMIT 5`).all();
const page2 = forward(page1.at(-1));
const page3 = forward(page2.at(-1));
const back = backward(page3[0]);
console.log(`page 2 going forward    ${ids(page2)}`);
console.log(`page 3 going forward    ${ids(page3)}`);
console.log(`flipped query returns   ${ids(back)}`);
console.log(`reversed for the client ${ids(back.slice().reverse())}`);

console.log("\n5. Best price first when unsold lots have no bid");
function walkByBid(first, next) {
  let total = 0;
  let unsold = 0;
  let rows = db.prepare(first).all();
  while (rows.length > 0) {
    total += rows.length;
    unsold += rows.filter((row) => row.bid === null).length;
    rows = next(rows.at(-1));
  }
  return `${total} of 50000 lots  ${unsold} of 5000 unsold lots`;
}
const naiveSql = "SELECT id, bid FROM lots WHERE (bid, id) < (?, ?) ORDER BY bid DESC, id DESC LIMIT 500";
const naive = walkByBid("SELECT id, bid FROM lots ORDER BY bid DESC, id DESC LIMIT 500", (last) => db.prepare(naiveSql).all(last.bid, last.id));
db.exec("CREATE INDEX lots_bid ON lots (bid_sort, id)");
const safeSql = "SELECT id, bid FROM lots WHERE (bid_sort, id) < (?, ?) ORDER BY bid_sort DESC, id DESC LIMIT 500";
const safe = walkByBid("SELECT id, bid FROM lots ORDER BY bid_sort DESC, id DESC LIMIT 500", (last) => db.prepare(safeSql).all(last.bid ?? -1, last.id));
console.log(`(bid, id) < (?, ?)       ${naive}`);
console.log(`(bid_sort, id) < (?, ?)  ${safe}`);
console.log(`plan ${plan(safeSql, 300, 500)}`);
```

Save the file as keyset_pagination.mjs and run `node keyset_pagination.mjs` in a terminal.

```plaintext
1. What SQLite plans to do for a page deep in the list
offset    SCAN lots USING INDEX lots_seek
keyset    SEARCH lots USING INDEX lots_seek (landed_at<?)
orForm    SCAN lots USING INDEX lots_seek
expanded  SEARCH lots USING INDEX lots_seek (landed_at<?)
byId      SEARCH lots USING INTEGER PRIMARY KEY (rowid>?)
mixed     SEARCH lots USING INDEX lots_seek (landed_at<?) | USE TEMP B-TREE FOR LAST TERM OF ORDER BY
heaviest  SCAN lots | USE TEMP B-TREE FOR ORDER BY
mixed     SEARCH lots USING INDEX lots_mixed (landed_at<?)   after CREATE INDEX lots_mixed

2. Rows SQLite reads to return one page of 20
row 0      offset    20 | keyset 20 | same rows yes
row 1000   offset  1020 | keyset 45 | same rows yes
row 10000  offset 10020 | keyset 45 | same rows yes
row 49980  offset 50000 | keyset 25 | same rows yes
row 10000  OR form without landed_at <= ? reads 10020
row 10000  expanded form with landed_at <= ? reads 45
any page   heaviest first with no index on kg reads 50000

3. Walk every page of 30 newest first
landed_at < ?             1000 pages  30000 of 50000 lots  20000 skipped
(landed_at, id) < (?, ?)  1667 pages  50000 of 50000 lots  0 skipped

4. Forward to page 3 and then back to page 2
page 2 going forward    49995 49994 49993 49992 49991
page 3 going forward    49990 49989 49988 49987 49986
flipped query returns   49991 49992 49993 49994 49995
reversed for the client 49995 49994 49993 49992 49991

5. Best price first when unsold lots have no bid
(bid, id) < (?, ?)       45000 of 50000 lots  0 of 5000 unsold lots
(bid_sort, id) < (?, ?)  50000 of 50000 lots  5000 of 5000 unsold lots
plan SEARCH lots USING INDEX lots_bid (bid_sort<?)
```

Here is what each part of the code does.

1. **seen.** A SQL function that counts each row SQLite looks at. It sits first in each WHERE of parts 1 and 2.
2. **The lots table.** 25 lots per landed_at value and one in ten with no bid. bid_sort turns a missing bid into `-1`.
3. **Parts 1 and 2.** Print query plans and rows read at four depths. SCAN walks from the start and SEARCH jumps.
4. **walk and walkByBid.** Follow the key from page to page until a query comes back empty.
5. **Part 4.** Flips the comparison from page 3 and reverses the result.

Notice that OFFSET reads more the deeper it goes while keyset stays under 50. The time only walk loses 20,000 lots and the naive bid walk never reaches an unsold lot.

Try these changes yourself.

1. Add 25000 to the depths in part 2 and predict both numbers before you run it.
2. Change the page size in walk from 30 to 25 and explain why the time only walk now looks correct.
3. Create an index on kg and id before part 1 and watch the heaviest query switch from SCAN to SEARCH.

---

## 13. Common Mistakes

These show up in most first keyset versions.

- Leaving the tiebreaker out of the key.
- An index whose columns or directions differ from the ORDER BY.
- Writing the OR form without the leading range.
- Hiding an offset inside a cursor and calling it keyset.
- Putting a NULL sort value into the key.
- Offering many sort options with no index behind each one.

---

## 14. Interview Questions

Keyset questions test whether you know what the database does under a page.

| Question | Short Answer |
|---|---|
| What is keyset pagination? | Paging with a WHERE on the sort columns that starts after the last row seen instead of OFFSET. |
| Why is it faster than OFFSET on deep pages? | An index seek jumps to the key. OFFSET reads and discards every skipped row. |
| How do you page by a column that repeats? | Add a unique tiebreaker and compare both with `(created_at, id) < (:t, :id)`. |
| What if the database lacks row values? | Use the OR form with a leading `created_at <= :t` so the planner gets a range. |
| What index does keyset need? | The sort columns in the same order with matching directions or their exact reverse. |
| How do you fetch the previous page? | Flip the comparison and the sort and then reverse the rows. |
| What can keyset not do? | Jump to page N or sort cheaply on columns without an index. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Keyset pages from the last row's sort values and is also called the seek method.
- One unique column needs only `WHERE id > :last ORDER BY id LIMIT n`.
- A repeating sort column needs a tiebreaker and a pair comparison or the OR form.
- An index seek makes every page cost the same at any depth.
- The composite index must follow the ORDER BY columns and directions.
- Go backward by flipping the comparison and reversing the rows and keep NULL out of the key.

The next lesson **Sorting** designs the sort parameter clients send and decides which orders an API should offer.
