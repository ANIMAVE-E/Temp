# Offset Pagination

*API Design › Pagination & Filtering*

Source: https://algorithmxlr8.io/api-design/offset-pagination

A list endpoint that works with 50 rows on day one can fall over a year later with five lakh. One reply holding every row eats server memory and mobile data and keeps the screen blank. **Offset pagination** is the simplest fix. The client asks for a slice such as `limit=20` and `offset=40` and the server returns only those rows plus a few facts about the rest.

![The app asks for limit 20 and offset 40. The API checks the default and maximum. SQL sorts by time and id and skips 40 rows. The reply holds data and meta and links](../images/offset-pagination/overview.png)

*One page from the URL to the reply.*

This lesson covers limit and offset with their SQL and reply fields. It explains tiebreakers and the price of a total count and the two weak spots of offsets. A story from a textile lot marketplace in Karur hits each of them.

---

## 1. Understanding the Words

These words appear in every paging discussion.

- **Pagination:** Splitting a long list into pages fetched one at a time.
- **Limit:** The most rows one page may hold.
- **Offset:** How many rows to skip before the page starts.
- **Page and pageSize:** The same slice counted in pages. Some APIs write page_size or per_page.
- **Total count:** How many rows match across all pages.
- **hasMore:** A flag that says another page exists. Stripe spells it has_more.
- **Tiebreaker:** A unique column at the end of the sort so no two rows ever tie.

> 💡 **Think of It Like This**
> 
> Think about a college office putting up an admission merit list of 3,000 names with 50 on each sheet. For sheet 3 the clerk runs a finger down the master register past 100 names before copying 50. For sheet 60 his finger passes 2,950 names first.
> 
> Students with equal marks also need roll number order or they swap places between printings and one name lands on two sheets. If a revaluation adds a name near the top while you read, every name below slides down one place. Writing Total 3,000 on each sheet means counting the register again.
> 
> **Fifty names per sheet is the limit. The names his finger passes are the offset and a database reads each one too. Roll number order is the tiebreaker and a revaluation is a new row that shifts later pages. Counting for the total line is COUNT(*).**

---

## 2. Why Every List Needs Pages

Returning every row looks fine in testing because the test database is small. Production tables only grow.

| Problem | What Happens Without Pages |
|---|---|
| Server memory | Every row is loaded and turned into one huge JSON string |
| Response size | 40,000 lots at 600 bytes each is a 24 MB download on mobile data |
| Slow screens | A spinner stays until the last byte arrives |
| Database load | Each call reads the whole table and holds a connection for seconds |

With pages the first screen costs about the same for a thousand rows or a crore. Later sections show where offsets break that promise.

> **Golden Rule**
> 
> Ship every list endpoint with pagination from day one. Adding it later changes what old clients receive and that is a breaking change.

---

## 3. Limit and Offset in the URL

The client describes the slice in query parameters. Two spellings are common.

```plaintext
GET /lots?limit=20&offset=0      first 20 lots
GET /lots?limit=20&offset=40     lots 41 to 60

GET /lots?page=1&pageSize=20     first 20 lots
GET /lots?page=3&pageSize=20     lots 41 to 60
```

- **Limit and Offset**: Counts rows. It maps straight to SQL and allows any slice such as offset 35.
- **Page and Page Size**: Counts pages and suits numbered pages. The offset is page minus one times pageSize.

Pick one style for the whole API. Pages start at 1 and offsets start at 0 and mixing them is the classic off by one bug.

---

## 4. Defaults and Caps on Page Size

Never trust the client to pick a sensible page size. Anyone can edit a URL.

- Use a default such as 20 when no limit is sent.
- Set a documented maximum such as 100.
- Reject anything above it with 400 and a message naming the allowed range.
- Reject zero and negative numbers and text such as `limit=ten`.

```js
const DEFAULT_LIMIT = 20;
const MAX_LIMIT = 100;

function parsePaging(query) {
  const limit = query.limit === undefined ? DEFAULT_LIMIT : Number(query.limit);
  const offset = query.offset === undefined ? 0 : Number(query.offset);
  if (!Number.isInteger(limit) || limit < 1 || limit > MAX_LIMIT) {
    throw new BadRequestError(`limit must be a whole number from 1 to ${MAX_LIMIT}`);
  }
  if (!Number.isInteger(offset) || offset < 0) {
    throw new BadRequestError("offset must be a whole number of 0 or more");
  }
  return { limit, offset };
}
```

Some APIs quietly lower a big value instead. GitHub caps per_page at 100. If you clamp then echo the real limit in the reply. A clear 400 is easier to debug because the client learns the cap on its first call.

---

## 5. The SQL Behind a Page

Under the API a page is one query. The order matters as much as the numbers.

```sql
SELECT id, title, price_paise, posted_at
FROM lots
ORDER BY posted_at DESC, id DESC
LIMIT 20 OFFSET 40;
```

- **ORDER BY** is required. Without it SQL promises no order and pages can overlap.
- **id DESC** is the tiebreaker. Many lots share a posted_at value but never an id.
- **LIMIT 20 OFFSET 40** skips 40 rows and returns the next 20.
- An index on `(posted_at, id)` lets the database walk rows in this order without a full sort.

Rows that tie on every sort column may come back in any order. That order can change after an edit or a vacuum or a new query plan. Page 1 and page 2 are separate queries so a tied row can land on both while another lands on neither.

![Five lots share one second. Sorted by time only an edit moves KR102 so page 2 repeats KR103 and loses KR102. Adding code to the sort shows each lot once](../images/offset-pagination/ties.png)

*Same data and same pages with one extra sort column.*

Spreadsheet uploads and prices and ratings tie all the time. The Sorting lesson later in this module covers sort options in depth.

> **Golden Rule**
> 
> Always end ORDER BY with a unique column such as the primary key. Then two queries can never disagree about where a row belongs.

---

## 6. What the Reply Should Carry

A page of data alone leaves the client guessing. A few extra fields say where it is and where to go next.

```json
{
  "data": [
    { "id": 40812, "title": "Bath towels 3,000 pieces", "pricePaise": 4500000 },
    { "id": 40811, "title": "Bed sheets 1,200 pieces", "pricePaise": 2160000 }
  ],
  "meta": { "limit": 2, "offset": 40, "total": 140212, "hasMore": true },
  "links": {
    "next": "/lots?limit=2&offset=42",
    "prev": "/lots?limit=2&offset=38"
  }
}
```

| Field | What It Tells the Client |
|---|---|
| meta.limit and meta.offset | The slice the server really used |
| meta.total | How many rows match so a screen can show page numbers |
| meta.hasMore | Whether to show a Load more button |
| links.next and links.prev | Ready URLs or null at either end |

Clients should follow links.next instead of building URLs. Then the paging style can change later without breaking them.

hasMore needs no count at all. Ask the database for `limit + 1` rows. If the extra row comes back another page exists. Drop it before replying.

---

## 7. The Cost of an Exact Count

The total looks harmless but on a big table it can cost more than the page.

To answer COUNT(*) the database visits every matching row or index entry. PostgreSQL keeps no stored row count because each transaction may see different rows. So counting 20 lakh rows reads 20 lakh rows on every page request.

| Option | How It Works | Good For |
|---|---|---|
| Exact count | COUNT(*) on every call | Small tables and admin screens |
| Estimated count | Planner estimate from pg_class or EXPLAIN | A line like about 1.4 lakh lots |
| Cached count | Count once and keep it a few minutes | Totals that may lag a little |
| Capped count | Stop at 1,001 and show 1,000+ | Search results |
| hasMore only | Fetch one extra row and skip counting | Feeds and infinite scroll |

Infinite scroll never needs a total. Ask product before paying for one on every call.

---

## 8. Why Deep Pages Get Slow

OFFSET cannot jump to row 40,001 because the database has no idea where that row sits.

To skip rows it must find them. It walks the index in sort order and reads each skipped row and throws it away before collecting the page.

![Page 3 reads and drops 40 rows and sends 20. Page 2,000 reads and drops 39,980 rows and sends the same 20](../images/offset-pagination/deep.png)

*The client gets 20 rows either way while the database does very different work.*

Real users rarely pass page 10. Deep offsets come from crawlers and export scripts.

- Cap the offset and answer 400 beyond it. Elasticsearch caps results at 10,000 by default through max_result_window.
- Give bulk readers a nightly file or an async export job.
- Sort on indexed columns so skipped rows come from the index and not a full sort.
- For feeds and huge tables switch to cursor pagination.

---

## 9. Rows Shift Between Page Loads

An offset is a position and positions move. Data can change in the seconds between page 1 and page 2.

![New lots push rows down so page 2 repeats KR209 and KR208. Selling KR209 moves rows up so KR207 is never shown](../images/offset-pagination/shift.png)

*Inserts repeat rows and deletes hide them.*

An insert above the reader makes page 2 begin earlier and repeat rows. A delete makes it begin later and skip one. On a busy feed both happen all day.

- Drop ids the client already shows so repeats never reach the screen.
- Pin the session to the first page time with a filter such as `postedBefore` so new rows wait for a refresh.
- Mark sold rows instead of deleting them while sessions may still be paging.

None of these fixes deletes fully. Cursor and keyset pagination start after a known row instead of at a position and the next two lessons cover them.

- **Where Offset Fits**: Admin tables with page numbers and small or slow changing lists.
- **Where Offset Struggles**: Infinite feeds and huge tables and lists that change every second.

---

## 10. A Real Story: The Towel Lot That Showed Up Twice

Karur in Tamil Nadu is one of India's biggest hubs for exported bed sheets and towels and curtains.

Units there often hold surplus when a buyer cancels. A startup built an app where about 650 units list these lots for 11,000 retailers across India. Founder Shanmugapriya Rathinam grew up in a family weaving unit. Developer Boopathi Kamalakannan built the API.

The feed was `GET /lots?page=N&pageSize=20` with the newest lots first and about 1.4 lakh lots live. In one month three problems landed together.

- **Repeats and gaps.** A retailer saw one towel lot twice and missed 3,000 bath towels that a rival bought. Each spreadsheet upload stamped 200 lots with one second and with no tiebreaker PostgreSQL ordered those ties differently on each page. New lots pushed rows down too.
- **The database at 90 percent.** A partner price site crawled every lot hourly with pageSize 500 and its last page at offset 1,39,500 took 2.9 seconds. One call with pageSize 50,000 ran 14 seconds and returned 38 MB.
- **The count.** Every page ran an exact COUNT(*) with filters that took 180 ms of each 230 ms call.

> 💡 **Step by Step**
> 
> - Boopathi sorted by `posted_at DESC, id DESC` and indexed both columns.
> - He set a default page size of 20 and a maximum of 100 with 400 above it.
> - He capped the offset at 10,000 and gave the partner a nightly CSV of live lots.
> - hasMore from one extra row replaced the exact count and the header showed a count cached for five minutes.
> - The app dropped lot ids already on screen and pinned each scroll session to its first page time.

![Before there was no tiebreaker or page cap and every call counted while CPU hit 90 percent. After id joined the sort and caps and a cached count cut CPU to about 25 percent](../images/offset-pagination/story.png)

*Five small changes and no new hardware.*

Feed p95 fell from 1.4 seconds to 60 ms and complaints about repeated lots stopped within a week. Shanmugapriya then asked for cursors so a sold lot could never hide the one after it.

---

## 11. Page Through Real SQL in Node.js

This demo serves lots over HTTP from node:sqlite and counts the rows SQLite reads. Then it recreates ties and shifting rows.

The code needs Node.js 22.13 or newer and uses no packages. Some versions print an experimental warning for SQLite that is safe to ignore.

```js
import { createServer } from "node:http";
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
let rowsRead = 0;
db.function("seen", () => {
  rowsRead++;
  return 1;
});

db.exec("CREATE TABLE lots (id INTEGER PRIMARY KEY, posted_at INTEGER NOT NULL, title TEXT NOT NULL)");
const insertLot = db.prepare("INSERT INTO lots (id, posted_at, title) VALUES (?, ?, ?)");
const kinds = ["Bath towels", "Bed sheets", "Curtains", "Table linen", "Kitchen towels"];
db.exec("BEGIN");
for (let id = 1; id <= 40000; id++) insertLot.run(id, 1000 + Math.floor((id - 1) / 50), `${kinds[id % 5]} lot ${id}`);
db.exec("COMMIT");
db.exec("CREATE INDEX lots_feed ON lots (posted_at DESC, id DESC)");

const DEFAULT_LIMIT = 20;
const MAX_LIMIT = 100;
const pageQuery = db.prepare("SELECT id, title FROM lots ORDER BY posted_at DESC, id DESC LIMIT ? OFFSET ?");
const countQuery = db.prepare("SELECT COUNT(*) AS total FROM lots");

function parsePaging(params) {
  const limit = params.has("limit") ? Number(params.get("limit")) : DEFAULT_LIMIT;
  const offset = params.has("offset") ? Number(params.get("offset")) : 0;
  if (!Number.isInteger(limit) || limit < 1 || limit > MAX_LIMIT) return { error: `limit must be a whole number from 1 to ${MAX_LIMIT}` };
  if (!Number.isInteger(offset) || offset < 0) return { error: "offset must be a whole number of 0 or more" };
  return { limit, offset };
}

const link = (limit, offset) => `/lots?limit=${limit}&offset=${offset}`;

const server = createServer((req, res) => {
  const url = new URL(req.url, "http://localhost");
  const paging = parsePaging(url.searchParams);
  res.setHeader("Content-Type", "application/json");
  if (paging.error) {
    res.statusCode = 400;
    return res.end(JSON.stringify({ error: { code: "invalid_paging", message: paging.error } }));
  }
  const { limit, offset } = paging;
  const rows = pageQuery.all(limit + 1, offset);
  const hasMore = rows.length > limit;
  const { total } = countQuery.get();
  res.end(JSON.stringify({
    data: rows.slice(0, limit),
    meta: { limit, offset, total, hasMore },
    links: {
      next: hasMore ? link(limit, offset + limit) : null,
      prev: offset > 0 ? link(limit, Math.max(0, offset - limit)) : null,
    },
  }));
});

await new Promise((resolve) => server.listen(0, resolve));
const base = `http://localhost:${server.address().port}`;

console.log("1. Pages from the API");
for (const path of ["/lots?limit=3", "/lots?limit=3&offset=3", "/lots?limit=3&offset=39998", "/lots", "/lots?limit=5000", "/lots?limit=ten", "/lots?offset=-20"]) {
  const res = await fetch(base + path);
  const body = await res.json();
  if (res.status !== 200) {
    console.log(`GET ${path} -> ${res.status} ${body.error.message}`);
    continue;
  }
  if (body.data.length > 3) {
    console.log(`GET ${path} -> 200 with ${body.data.length} lots by default`);
    continue;
  }
  console.log(`GET ${path} -> 200`);
  console.log(`  data  ${body.data.map((lot) => lot.id).join(" ")}`);
  console.log(`  meta  ${JSON.stringify(body.meta)}`);
  console.log(`  links ${JSON.stringify(body.links)}`);
}
server.close();

console.log("\n2. Rows SQLite reads to return one page of 20");
const countedPage = db.prepare("SELECT id FROM lots WHERE seen() ORDER BY posted_at DESC, id DESC LIMIT ? OFFSET ?");
for (const offset of [0, 1000, 10000, 39980]) {
  rowsRead = 0;
  countedPage.all(20, offset);
  console.log(`offset ${String(offset).padEnd(6)} reads ${String(rowsRead).padStart(5)} rows`);
}
rowsRead = 0;
db.prepare("SELECT COUNT(*) FROM lots WHERE seen()").get();
console.log(`COUNT(*)      reads ${String(rowsRead).padStart(5)} rows for one number`);
rowsRead = 0;
countedPage.all(21, 0);
console.log(`limit 21      reads ${String(rowsRead).padStart(5)} rows to learn hasMore`);

function freshFeed(codes, timeOf) {
  db.exec("DROP TABLE IF EXISTS feed");
  db.exec("CREATE TABLE feed (code TEXT PRIMARY KEY, posted_at INTEGER NOT NULL, price INTEGER NOT NULL)");
  db.exec("CREATE INDEX feed_time ON feed (posted_at)");
  codes.forEach((code, i) => db.prepare("INSERT INTO feed VALUES (?, ?, 100)").run(code, timeOf(i)));
}

const readPage = (order, offset) => db.prepare(`SELECT code FROM feed ORDER BY ${order} LIMIT 3 OFFSET ?`).all(offset).map((r) => r.code);

function compare(first, second, everything) {
  const shown = [...first, ...second];
  const twice = shown.filter((code, i) => shown.indexOf(code) !== i);
  const missed = everything.slice(0, everything.indexOf(second.at(-1)) + 1).filter((code) => !shown.includes(code));
  return `twice: ${twice.join(" ") || "none"}  never shown: ${missed.join(" ") || "none"}`;
}

console.log("\n3. Five lots posted in the same second");
for (const order of ["posted_at DESC", "posted_at DESC, code DESC"]) {
  freshFeed(["KR101", "KR102", "KR103", "KR104", "KR105"], () => 500);
  const first = readPage(order, 0);
  db.prepare("INSERT OR REPLACE INTO feed VALUES ('KR102', 500, 90)").run();
  const second = readPage(order, 3);
  const everything = ["KR105", "KR104", "KR103", "KR102", "KR101"];
  console.log(`ORDER BY ${order}`);
  console.log(`  page 1 ${first.join(" ")} | seller edits KR102 | page 2 ${second.join(" ")}`);
  console.log(`  ${compare(first, second, everything)}`);
}

console.log("\n4. Rows shift between page loads");
const codes = Array.from({ length: 10 }, (_, i) => `KR${201 + i}`);
const oldList = codes.slice().reverse();
const byTime = "posted_at DESC, code DESC";
freshFeed(codes, (i) => 600 + i);
let first = readPage(byTime, 0);
db.prepare("INSERT INTO feed VALUES ('KR211', 611, 100), ('KR212', 612, 100)").run();
let second = readPage(byTime, 3);
console.log(`  page 1 ${first.join(" ")} | two new lots posted | page 2 ${second.join(" ")}`);
console.log(`  ${compare(first, second, oldList)}`);
freshFeed(codes, (i) => 600 + i);
first = readPage(byTime, 0);
db.prepare("DELETE FROM feed WHERE code = 'KR209'").run();
second = readPage(byTime, 3);
console.log(`  page 1 ${first.join(" ")} | KR209 sold and removed | page 2 ${second.join(" ")}`);
console.log(`  ${compare(first, second, oldList.filter((code) => code !== "KR209"))}`);
```

Save the file as offset_pagination.mjs and run `node offset_pagination.mjs` in a terminal.

```plaintext
1. Pages from the API
GET /lots?limit=3 -> 200
  data  40000 39999 39998
  meta  {"limit":3,"offset":0,"total":40000,"hasMore":true}
  links {"next":"/lots?limit=3&offset=3","prev":null}
GET /lots?limit=3&offset=3 -> 200
  data  39997 39996 39995
  meta  {"limit":3,"offset":3,"total":40000,"hasMore":true}
  links {"next":"/lots?limit=3&offset=6","prev":"/lots?limit=3&offset=0"}
GET /lots?limit=3&offset=39998 -> 200
  data  2 1
  meta  {"limit":3,"offset":39998,"total":40000,"hasMore":false}
  links {"next":null,"prev":"/lots?limit=3&offset=39995"}
GET /lots -> 200 with 20 lots by default
GET /lots?limit=5000 -> 400 limit must be a whole number from 1 to 100
GET /lots?limit=ten -> 400 limit must be a whole number from 1 to 100
GET /lots?offset=-20 -> 400 offset must be a whole number of 0 or more

2. Rows SQLite reads to return one page of 20
offset 0      reads    20 rows
offset 1000   reads  1020 rows
offset 10000  reads 10020 rows
offset 39980  reads 40000 rows
COUNT(*)      reads 40000 rows for one number
limit 21      reads    21 rows to learn hasMore

3. Five lots posted in the same second
ORDER BY posted_at DESC
  page 1 KR105 KR104 KR103 | seller edits KR102 | page 2 KR103 KR101
  twice: KR103  never shown: KR102
ORDER BY posted_at DESC, code DESC
  page 1 KR105 KR104 KR103 | seller edits KR102 | page 2 KR102 KR101
  twice: none  never shown: none

4. Rows shift between page loads
  page 1 KR210 KR209 KR208 | two new lots posted | page 2 KR209 KR208 KR207
  twice: KR209 KR208  never shown: none
  page 1 KR210 KR209 KR208 | KR209 sold and removed | page 2 KR206 KR205 KR204
  twice: none  never shown: KR207
```

Here is what each part of the code does.

1. **seen.** A SQL function that bumps a counter for each row SQLite looks at.
2. **The lots table.** 40,000 lots where every 50 share one posted_at value.
3. **parsePaging.** Applies the default and the maximum and rejects bad input with 400.
4. **The server.** Fetches one extra row for hasMore and builds next and prev links.
5. **Part 2.** Runs the page query at four offsets and prints the rows read.
6. **freshFeed and compare.** Build a small table and report lots seen twice or never.

Notice that every page is the same size while the work grows from 20 rows to 40,000. In part 3 SQLite orders ties by a hidden rowid and INSERT OR REPLACE gives KR102 a fresh one. Part 4 sorts correctly and still repeats or skips lots because positions moved.

Try these changes yourself.

1. Add a MAX_OFFSET of 10,000 and watch offset 39,998 get a 400.
2. Drop the lots_feed index and see how many rows each page reads.
3. Make the count stop at 1,001 rows and send 1000+ at the cap.

---

## 12. Common Mistakes

These show up in most first versions of a list endpoint.

- Returning every row with no pages at all.
- Sorting without a unique tiebreaker.
- Accepting any limit so one call can pull the whole table.
- Running an exact COUNT(*) on every page of a large table.
- Letting crawlers reach huge offsets instead of offering an export.
- Using offsets for an infinite feed that changes every second.

---

## 13. Interview Questions

Paging comes up in almost every API design round.

| Question | Short Answer |
|---|---|
| Why paginate a list endpoint? | To keep memory and payload and database work small as data grows. |
| How do limit and offset map to SQL? | ORDER BY a stable sort then LIMIT for page size and OFFSET for rows to skip. |
| Why add a tiebreaker to ORDER BY? | Tied rows can come back in any order so a row may repeat or vanish across pages. |
| Why do deep offsets get slow? | The database reads every skipped row and discards it. |
| How do you avoid an expensive COUNT(*)? | Use hasMore from one extra row or an estimated or cached or capped count. |
| What if rows change while a user pages? | Inserts repeat rows on the next page and deletes skip one. |
| What should the API do with limit=10000? | Return 400 naming the maximum or clamp and report the real limit. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Every list endpoint needs pagination from the first release.
- Limit sets the page size and offset sets the rows to skip.
- Use a default and a maximum and reject bad values with 400.
- End the sort with a unique tiebreaker.
- Return meta and links and avoid exact counts on big tables.
- Deep offsets read every skipped row so cap them.
- Inserts and deletes between loads repeat or hide rows.

The next lesson **Cursor-Based Pagination** fixes deep pages and shifting rows by starting each page right after the last row the client saw.
