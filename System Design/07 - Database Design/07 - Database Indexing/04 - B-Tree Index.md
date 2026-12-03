# B-Tree Index

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/b-tree-index

Earlier lessons called an index a B tree and moved on. This lesson opens the tree. It is short and wide and built from fixed size pages that each hold hundreds of sorted keys. A search reads one page per level and crores of rows need only three or four levels.

![A search reads the root and a branch and then a leaf of sorted keys with row pointers that links to its neighbour](../images/b-tree-index/overview.png)

*Three reads from the root down to a leaf.*

This lesson covers the page types and fan out and the B tree against the B+ tree. It walks a search and a range scan and lists what the tree can serve before pages split. A phone repair chain in Chhindwara and a tiny JavaScript tree close it.

---

## 1. Understanding the Words

These words describe how an index is laid out on disk.

| Term | Meaning |
|---|---|
| B tree | A balanced tree of pages where every leaf sits at the same depth |
| B+ tree | A B tree that keeps all entries in linked leaves |
| Root page | The single top page where every search starts |
| Branch page | A middle page of separator keys and child pointers. Also called an internal page |
| Leaf page | A bottom page holding the index entries |
| Fan out | How many children one branch page points to |
| Page split | Moving half of a full page to a new page |

> 💡 **Think of It Like This**
> 
> Think about the back office of a bank branch. Account opening forms sit in box files in account number order. A chart by the door maps shelves to number ranges and a strip on each shelf maps its boxes. Each box label names the next box.
> 
> The clerk reads the chart and one strip and opens one box. That is three looks for any of a lakh forms. For accounts 4100 to 4400 she moves along the boxes until she passes 4400.
> 
> When a full box gets a new form half its forms move to a fresh box and the strip gains a line. A full strip splits its shelf and the door chart gains a line. A full door chart gets a new chart above it. Closed accounts leave gaps until a weekend repack. No chart finds accounts ending in 77.
> 
> **The door chart is the root and the strips are branch pages. Boxes are leaves and the next box label is the leaf link. Moving along boxes is a range scan and moving half a box is a page split. The new door chart is the root growing taller. The gaps are bloat and the repack is REINDEX. Accounts ending in 77 are a suffix search.**

---

## 2. Root and Branch and Leaf Pages

An index is built from pages of one fixed size and the engine always reads a whole page. Here is the demo tree after 16 inserts with room for 3 keys per page.

```plaintext
level 1: p8[63]
level 2: p3[25 42 54] p7[88]
level 3: p1[8 12 17] p4[25 29 33] p5[42 47] p9[54 60] p2[63 70 79] p6[88 91 96]
```

- **Root.** One page where every search starts. It rarely leaves memory.
- **Branches.** Separator keys between child pointers. In p3 the child left of 25 holds smaller keys and the child right of 54 holds 54 and above.
- **Leaves.** Every key with its row pointer or the whole row in a clustered index. Leaves link to their neighbours.
- **Balanced.** Keys inside a page are sorted for a binary search and every leaf sits at the same depth.

PostgreSQL and SQL Server use 8 KB pages and InnoDB uses 16 KB. SQLite uses 4 KB unless you change page_size.

---

## 3. Why the Tree Stays Shallow

Fan out is the number of children per branch page. Real pages hold hundreds of keys.

![At fan out 300 one level holds 300 keys and two hold 90,000. Three levels hold 2.7 crore and four hold 810 crore](../images/b-tree-index/fanout.png)

*Capacity grows by the fan out at every level.*

Each level multiplies capacity by the fan out. With 300 that gives 2.7 crore keys in 3 levels and 810 crore or 8.1 billion in 4. Depth grows with the logarithm of the rows so ten times more rows rarely adds a level. Fan out depends on page size and key size.

| Key | Bytes per Entry | Entries per Leaf |
|---|---|---|
| bigint in PostgreSQL | About 20 | Close to 400 |
| UUID as 36 character text in PostgreSQL | About 52 | About 150 |
| 10 digit TEXT mobile in SQLite from the demo | About 16 of payload | 216 |

---

## 4. B Tree Versus B+ Tree

Rudolf Bayer and Edward McCreight described the B tree around 1970. Database indexes almost always use its B+ variant.

![A classic B tree keeps entries on every level while a B+ tree keeps them only in linked leaves](../images/b-tree-index/b-vs-bplus.png)

*Where the entries live is the difference.*

So branches fit more keys and every search costs exactly the depth.

| Engine | Structure |
|---|---|
| PostgreSQL | B+ tree on the Lehman and Yao design. Pages link to both neighbours |
| MySQL InnoDB | B+ trees. Pages on each level form a doubly linked list |
| SQL Server | B+ trees. Each page points to the previous and next page |
| SQLite | Tables are B+ trees. Indexes keep some entries on internal pages like a classic B tree. No sibling links |

People say B tree for all of them. In an interview say B+ tree and mention the linked leaves.

---

## 5. A Search From Root to Leaf

A lookup picks one child at every level.

![Searching for 60 reads root p8 and branch p3 and finds 60 on leaf p9 in 3 page reads](../images/b-tree-index/search-walk.png)

*Part 2 of the demo.*

The root and the branch compare 60 with their keys and pick one child. A missing 50 costs the same 3 reads. Then the engine fetches the row as the last lesson showed. A 4 level index over crores of rows needs 4 page reads and the top 3 are usually in the buffer pool.

---

## 6. Range Scans Walk the Linked Leaves

A range query walks down once and then reads sideways.

```sql
SELECT id, mobile, customer_name
FROM job_sheets
WHERE ready_day BETWEEN 40 AND 45
ORDER BY ready_day;
```

1. Walk down to the leaf holding 40.
2. Read along it and follow each next link.
3. Stop at the first key past 45.

Cost is the depth plus the leaves in range. In the demo the range 25 to 63 read 2 pages down and 4 leaves along. Rows come out sorted so ORDER BY ready_day needs no sort. Reading leaves backwards serves DESC and PostgreSQL prints Index Scan Backward.

---

## 7. Queries the Tree Can Serve

Any filter that maps to one stretch of sorted keys can use the tree.

| Query Shape | Example |
|---|---|
| Equality | mobile = '9876501234' |
| Less than and greater than | ready_day > 40 |
| BETWEEN | ready_day BETWEEN 40 AND 45 |
| ORDER BY with LIMIT | ORDER BY mobile LIMIT 5 |
| Prefix LIKE as a range from pras to prat | customer_name LIKE 'pras%' |
| MIN and MAX from the first or last leaf | MAX(ready_day) |

Prefix LIKE has a catch in PostgreSQL.

```sql
CREATE INDEX idx_job_sheets_name_pattern
  ON job_sheets (customer_name text_pattern_ops);

EXPLAIN SELECT * FROM job_sheets WHERE customer_name LIKE 'pras%';

 Index Scan using idx_job_sheets_name_pattern on job_sheets
   Index Cond: ((customer_name ~>=~ 'pras'::text) AND (customer_name ~<~ 'prat'::text))
   Filter: (customer_name ~~ 'pras%'::text)
```

PostgreSQL uses a B tree for `LIKE 'pras%'` only when the index compares plain characters. That needs the C collation or the `text_pattern_ops` operator class shown here. An index under `en_US.UTF-8` still serves equality and ranges and ORDER BY. SQLite LIKE ignores case so it needs a NOCASE index and MySQL needs no extra setup.

---

## 8. Queries the Tree Cannot Serve

The tree helps only when the query starts at the left end of the stored value and leaves the column untouched.

- **Suffix and infix LIKE.** `LIKE '%4512'` can match on any leaf because sorting starts at the first character. The Trigram Index lesson handles infix search.
- **Functions on the column.** `lower(email)` or `substr(mobile, 7)` produce values the index never stored. The Expression Index lesson indexes them.
- **Arithmetic on the column.** `ready_day + 1 = 46` scans while `ready_day = 45` searches.
- **Type mismatch in MySQL.** `mobile = 9876501234` on a VARCHAR column converts every row to a number. Quote the value.

```sql
SELECT * FROM job_sheets
WHERE ready_at::date = DATE '2026-11-03';

SELECT * FROM job_sheets
WHERE ready_at >= DATE '2026-11-03'
  AND ready_at <  DATE '2026-11-04';
```

The cast in the first query must be computed for every row. The second leaves ready_at bare and reads one range of the index.

> **Golden Rule**
> 
> Keep the indexed column bare in WHERE. Move every function and calculation to the value side of the comparison.

---

## 9. Inserts Split Pages and Grow the Root

An insert walks to its leaf like a search and adds the key in order. Trouble starts when that leaf is full.

![Inserting 70 splits leaf p2 and sends 88 up. Branch p3 overflows and splits and 63 goes up into a new root p8](../images/b-tree-index/split.png)

*One insert from the demo adds a level.*

1. The full leaf splits and half its keys move to a new page in the leaf chain.
2. The first key of the new page is copied into the parent.
3. An overflowing parent splits too and pushes its middle key up.
4. A root split makes a new root one level higher.

Growth happens only at the top so every leaf stays at the same depth. Increasing keys fill the last page instead of splitting it in half.

Deletes leave free space and PostgreSQL frees a page only once VACUUM finds it empty. A big purge can leave the index bloated and `REINDEX INDEX CONCURRENTLY` rebuilds it packed while writes go on.

---

## 10. Why Every Engine Defaults to It

CREATE INDEX with no type gives a B tree in every major SQL database.

- **PostgreSQL**: A btree unless USING names another method.
- **MySQL InnoDB**: Primary keys and secondary indexes are B+ trees.
- **SQLite**: Every table and index in the file is a B tree.
- **SQL Server**: Rowstore clustered and nonclustered indexes are B+ trees.

One structure serves equality and ranges and sorting and prefixes and stays balanced on its own. Other index types win narrower jobs in later lessons.

---

## 11. A Real Story: The Last Four Digits

Chhindwara sits on the Satpura plateau in Madhya Pradesh and is known for its maize.

Vinita Dhurve opened a phone repair counter near its bus stand in 2017. Today 14 counters across the district log about 700 job sheets a day. Developer Shubham Chourasia runs the backend on PostgreSQL 16 and job_sheets reached 18 lakh rows in October 2026.

Customers collecting a phone give the last four digits of their mobile number. The search ran `mobile LIKE '%' || $1` beside a B tree on mobile. In the week before Diwali every counter searched at once each evening and a search took 6 to 8 seconds.

![Matches for 4512 sit on almost every leaf so each search reads 18 lakh rows until a mobile_last4 index answers in 5 ms](../images/b-tree-index/story.png)

*Sorted from the first digit but searched from the last.*

Shubham read the plans one by one.

> 💡 **Step by Step**
> 
> - EXPLAIN ANALYZE showed a Parallel Seq Scan over all 18 lakh rows to return 3.
> - The index sorts from the first digit so matching numbers sit on almost every leaf.
> - He added a `mobile_last4` column that the API fills on insert. After a backfill he indexed it and the search became an equality reading about 4 pages.
> - The name box ran `lower(customer_name) LIKE 'pras%'`. Names were already saved in lower case so he dropped the function. He rebuilt the name index with `text_pattern_ops` because the database used `en_US.UTF-8`.
> - The pickup screen filtered on `ready_at::date = current_date`. He rewrote it as a range from midnight to midnight and indexed ready_at. The plan became an Index Scan Backward with no Sort.

The changes shipped in two days and searches fell under 5 ms. An index on `right(mobile, 4)` would also work and the Expression Index lesson shows how.

---

## 12. Build a B+ Tree and Measure SQLite

This demo builds a tiny B+ tree in plain JavaScript with 3 keys per page so splits show early. Then it reads real SQLite tree shapes for 2,00,000 job sheets from dbstat.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const MAX_KEYS = 3;
let pageCount = 0;
const newPage = (leaf) => ({ id: ++pageCount, leaf, keys: [], kids: [], next: null });
let root = newPage(true);

const show = (page) => `p${page.id}[${page.keys.join(" ")}]`;
const childFor = (page, key) => {
  let i = 0;
  while (i < page.keys.length && key >= page.keys[i]) i++;
  return page.kids[i];
};

const insert = (key) => {
  const path = [];
  let page = root;
  while (!page.leaf) {
    path.push(page);
    page = childFor(page, key);
  }
  page.keys.push(key);
  page.keys.sort((a, b) => a - b);
  while (page.keys.length > MAX_KEYS) {
    const mid = Math.floor(page.keys.length / 2);
    const right = newPage(page.leaf);
    let up;
    if (page.leaf) {
      right.keys = page.keys.splice(mid);
      right.next = page.next;
      page.next = right;
      up = right.keys[0];
    } else {
      right.keys = page.keys.splice(mid + 1);
      up = page.keys.pop();
      right.kids = page.kids.splice(mid + 1);
    }
    console.log(`  insert ${key}: ${page.leaf ? "leaf" : "branch"} split into ${show(page)} and ${show(right)} and ${up} goes up`);
    const parent = path.pop();
    if (!parent) {
      root = newPage(false);
      root.keys = [up];
      root.kids = [page, right];
      console.log(`  insert ${key}: new root p${root.id} so the tree grows one level taller`);
      return;
    }
    const at = parent.kids.indexOf(page);
    parent.keys.splice(at, 0, up);
    parent.kids.splice(at + 1, 0, right);
    page = parent;
  }
};

const printTree = () => {
  let level = [root];
  let depth = 1;
  while (level.length) {
    console.log(`    level ${depth}: ${level.map(show).join(" ")}`);
    level = level.flatMap((p) => p.kids);
    depth++;
  }
};

const search = (key) => {
  const visited = [];
  let page = root;
  for (;;) {
    visited.push(show(page));
    if (page.leaf) break;
    page = childFor(page, key);
  }
  console.log(`  search ${key}: ${visited.join(" > ")} so ${visited.length} page reads and ${page.keys.includes(key) ? "found" : "not found"}`);
};

const range = (low, high) => {
  let page = root;
  let reads = 0;
  while (!page.leaf) {
    reads++;
    page = childFor(page, low);
  }
  const leaves = [];
  const keys = [];
  while (page) {
    reads++;
    leaves.push(show(page));
    keys.push(...page.keys.filter((k) => k >= low && k <= high));
    if (page.keys[page.keys.length - 1] > high) break;
    page = page.next;
  }
  console.log(`  range ${low} to ${high}: down to ${leaves[0]} then along ${leaves.slice(1).join(" > ")}`);
  console.log(`  range ${low} to ${high}: keys ${keys.join(" ")} in ${reads} page reads`);
};

console.log(`1. A tiny B+ tree where each page holds at most ${MAX_KEYS} keys`);
const ORDER = [42, 17, 88, 63, 25, 91, 8, 54, 33, 70, 12, 79, 47, 96, 29, 60];
const SNAPSHOTS = new Set([3, 4, 9, 16]);
ORDER.forEach((key, i) => {
  insert(key);
  if (SNAPSHOTS.has(i + 1)) {
    console.log(`  tree after ${i + 1} keys`);
    printTree();
  }
});

console.log("");
console.log("2. Searches walk from the root to one leaf");
search(60);
search(50);

console.log("");
console.log("3. A range scan finds the first leaf and follows the next links");
range(25, 63);

const db = new DatabaseSync(":memory:");
db.exec(`CREATE TABLE job_sheets (
  id            INTEGER PRIMARY KEY,
  mobile        TEXT    NOT NULL,
  customer_name TEXT    NOT NULL COLLATE NOCASE,
  ready_day     INTEGER NOT NULL
)`);
const FIRST = ["prakash", "sunita", "rahul", "kavya", "imran", "meena", "arjun", "pooja", "sohan", "farida", "vikas", "lata"];
const LAST = ["verma", "joshi", "sahu", "khan", "yadav", "thakur", "patel", "nagle", "mishra", "gupta"];
const add = db.prepare("INSERT INTO job_sheets (mobile, customer_name, ready_day) VALUES (?, ?, ?)");
let x = 1;
db.exec("BEGIN");
for (let i = 0; i < 200000; i++) {
  x = (x * 48271) % 2147483647;
  const mobile = `${6 + (x % 4)}${String(x % 1000000000).padStart(9, "0")}`;
  add.run(mobile, `${FIRST[x % 12]} ${LAST[(x >> 4) % 10]}`, 1 + Math.floor(i / 120));
}
db.exec("COMMIT");
db.exec("CREATE INDEX idx_job_sheets_ready_day ON job_sheets (ready_day)");
db.exec("CREATE INDEX idx_job_sheets_mobile ON job_sheets (mobile)");
db.exec("CREATE INDEX idx_job_sheets_name ON job_sheets (customer_name)");

const fmt = (n) => n.toLocaleString("en-IN");
const total = db.prepare("SELECT COUNT(*) AS n FROM job_sheets").get().n;
const describe = (name, what) => {
  const pages = db.prepare("SELECT path, pagetype, ncell, payload FROM dbstat WHERE name = ?").all(name);
  const levels = new Map();
  for (const p of pages) {
    const level = p.path.split("/").length - 1;
    const row = levels.get(level) ?? { pages: 0, cells: 0, type: p.pagetype };
    row.pages++;
    row.cells += p.ncell;
    levels.set(level, row);
  }
  const depth = Math.max(...levels.keys());
  console.log(`  ${name}`);
  for (const [level, row] of [...levels].sort((a, b) => a[0] - b[0])) {
    console.log(`    level ${level}: ${fmt(row.pages)} ${row.type} page${row.pages > 1 ? "s" : ""} with ${fmt(row.cells)} cell${row.cells > 1 ? "s" : ""}`);
  }
  const leaf = levels.get(depth);
  console.log(`    ${what} on leaf pages: ${fmt(leaf.cells)} of ${fmt(total)}`);
  return { leaf, branch: levels.get(depth - 1), pages };
};

console.log("");
console.log(`4. Real SQLite B trees for ${fmt(total)} job sheets with ${db.prepare("PRAGMA page_size").get().page_size} byte pages`);
describe("job_sheets", "rows");
for (const name of ["idx_job_sheets_ready_day", "idx_job_sheets_mobile"]) {
  const { leaf, branch, pages } = describe(name, "entries");
  const bytes = Math.round(pages.reduce((s, p) => s + p.payload, 0) / pages.reduce((s, p) => s + p.ncell, 0));
  const perLeaf = Math.round(leaf.cells / leaf.pages);
  const fanOut = Math.round((branch.cells + branch.pages) / branch.pages);
  console.log(`    about ${bytes} bytes per entry and ${perLeaf} entries per leaf and ${fanOut} children per branch page`);
  console.log(`    full pages like these reach about ${fmt(fanOut * fanOut * perLeaf)} keys in 3 levels and ${fmt(fanOut ** 3 * perLeaf)} in 4`);
}

console.log("");
console.log("5. Which filters can use the sorted order");
const plan = (label, sql) => console.log(`  ${label.padEnd(31)} ${db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => r.detail).join(" then ")}`);
plan("mobile = one number", "SELECT * FROM job_sheets WHERE mobile = '9876501234'");
plan("ready_day BETWEEN 40 AND 45", "SELECT * FROM job_sheets WHERE ready_day BETWEEN 40 AND 45");
plan("ORDER BY mobile LIMIT 5", "SELECT * FROM job_sheets ORDER BY mobile LIMIT 5");
plan("MAX of ready_day", "SELECT MAX(ready_day) FROM job_sheets");
plan("customer_name LIKE 'pras%'", "SELECT * FROM job_sheets WHERE customer_name LIKE 'pras%'");
plan("mobile LIKE '98765%'", "SELECT * FROM job_sheets WHERE mobile LIKE '98765%'");
plan("mobile GLOB '98765*'", "SELECT * FROM job_sheets WHERE mobile GLOB '98765*'");
plan("mobile LIKE '%4512'", "SELECT * FROM job_sheets WHERE mobile LIKE '%4512'");
plan("substr(mobile, 7) = '4512'", "SELECT * FROM job_sheets WHERE substr(mobile, 7) = '4512'");
plan("ready_day + 1 = 46", "SELECT * FROM job_sheets WHERE ready_day + 1 = 46");
const suffix = db.prepare("SELECT COUNT(*) AS n FROM job_sheets WHERE mobile LIKE '%4512'").get().n;
console.log(`  mobile LIKE '%4512' found ${suffix} rows after testing all ${fmt(total)} of them`);
```

Save the file as b_tree_index.mjs and run `node b_tree_index.mjs` in a terminal.

```plaintext
1. A tiny B+ tree where each page holds at most 3 keys
  tree after 3 keys
    level 1: p1[17 42 88]
  insert 63: leaf split into p1[17 42] and p2[63 88] and 63 goes up
  insert 63: new root p3 so the tree grows one level taller
  tree after 4 keys
    level 1: p3[63]
    level 2: p1[17 42] p2[63 88]
  insert 8: leaf split into p1[8 17] and p4[25 42] and 25 goes up
  insert 33: leaf split into p4[25 33] and p5[42 54] and 42 goes up
  tree after 9 keys
    level 1: p3[25 42 63]
    level 2: p1[8 17] p4[25 33] p5[42 54] p2[63 88 91]
  insert 70: leaf split into p2[63 70] and p6[88 91] and 88 goes up
  insert 70: branch split into p3[25 42] and p7[88] and 63 goes up
  insert 70: new root p8 so the tree grows one level taller
  insert 60: leaf split into p5[42 47] and p9[54 60] and 54 goes up
  tree after 16 keys
    level 1: p8[63]
    level 2: p3[25 42 54] p7[88]
    level 3: p1[8 12 17] p4[25 29 33] p5[42 47] p9[54 60] p2[63 70 79] p6[88 91 96]

2. Searches walk from the root to one leaf
  search 60: p8[63] > p3[25 42 54] > p9[54 60] so 3 page reads and found
  search 50: p8[63] > p3[25 42 54] > p5[42 47] so 3 page reads and not found

3. A range scan finds the first leaf and follows the next links
  range 25 to 63: down to p4[25 29 33] then along p5[42 47] > p9[54 60] > p2[63 70 79]
  range 25 to 63: keys 25 29 33 42 47 54 60 63 in 6 page reads

4. Real SQLite B trees for 2,00,000 job sheets with 4096 byte pages
  job_sheets
    level 1: 1 internal page with 3 cells
    level 2: 4 internal pages with 1,671 cells
    level 3: 1,675 leaf pages with 2,00,000 cells
    rows on leaf pages: 2,00,000 of 2,00,000
  idx_job_sheets_ready_day
    level 1: 1 internal page with 1 cell
    level 2: 2 internal pages with 524 cells
    level 3: 526 leaf pages with 1,99,475 cells
    entries on leaf pages: 1,99,475 of 2,00,000
    about 8 bytes per entry and 379 entries per leaf and 263 children per branch page
    full pages like these reach about 2,62,15,051 keys in 3 levels and 6,89,45,58,413 in 4
  idx_job_sheets_mobile
    level 1: 1 internal page with 5 cells
    level 2: 6 internal pages with 914 cells
    level 3: 920 leaf pages with 1,99,081 cells
    entries on leaf pages: 1,99,081 of 2,00,000
    about 16 bytes per entry and 216 entries per leaf and 153 children per branch page
    full pages like these reach about 50,56,344 keys in 3 levels and 77,36,20,632 in 4

5. Which filters can use the sorted order
  mobile = one number             SEARCH job_sheets USING INDEX idx_job_sheets_mobile (mobile=?)
  ready_day BETWEEN 40 AND 45     SEARCH job_sheets USING INDEX idx_job_sheets_ready_day (ready_day>? AND ready_day<?)
  ORDER BY mobile LIMIT 5         SCAN job_sheets USING INDEX idx_job_sheets_mobile
  MAX of ready_day                SEARCH job_sheets USING COVERING INDEX idx_job_sheets_ready_day
  customer_name LIKE 'pras%'      SEARCH job_sheets USING INDEX idx_job_sheets_name (customer_name>? AND customer_name<?)
  mobile LIKE '98765%'            SCAN job_sheets
  mobile GLOB '98765*'            SEARCH job_sheets USING INDEX idx_job_sheets_mobile (mobile>? AND mobile<?)
  mobile LIKE '%4512'             SCAN job_sheets
  substr(mobile, 7) = '4512'      SCAN job_sheets
  ready_day + 1 = 46              SCAN job_sheets
  mobile LIKE '%4512' found 10 rows after testing all 2,00,000 of them
```

Here is what each part of the code does.

1. **insert.** Adds the key to its leaf and splits any page over MAX_KEYS. A root split makes a new root.
2. **printTree.** Prints each level from the root down.
3. **search and range.** Record every page they read. range follows next links past the high end.
4. **The job_sheets loop.** A fixed number generator keeps every run the same.
5. **describe.** Counts pages per level from the slashes in each dbstat path.
6. **plan.** Prints the plan SQLite picks for each filter.

In part 1 the tree grows only when the root splits at inserts 63 and 70. Parts 2 and 3 read 3 pages for any key and 6 for the range.

Part 4 shows both shapes in one engine. The table keeps every row on its leaves while the indexes keep 525 and 919 entries on internal pages. Mobile entries are twice as wide so that index needs 920 leaves against 526 yet both have 3 levels.

In part 5 LIKE on mobile scans while GLOB searches because LIKE ignores case and that index uses binary order.

Try these changes yourself.

1. Change MAX_KEYS to 4 and see the 16 keys fit in 2 levels.
2. Run `PRAGMA page_size = 1024` first and watch the mobile index grow a fourth level.
3. Index a mobile_last4 column filled from `substr(mobile, 7)` and compare its plan with the suffix LIKE.

---

## 13. Common Mistakes

These turn up in slow query reviews.

- Searching with a leading % and expecting the index to help.
- Wrapping the indexed column in lower or a date cast inside WHERE.
- Expecting a PostgreSQL index under `en_US.UTF-8` to serve LIKE prefixes.
- Comparing a MySQL VARCHAR column with an unquoted number.
- Never rebuilding an index after purging most of its rows.

---

## 14. Interview Questions

Expect these in DBMS and backend rounds.

| Question | Short Answer |
|---|---|
| How is a B+ tree different from a B tree? | It keeps every entry in linked leaves. Branch pages hold only separators. |
| Why are these indexes only 3 or 4 levels deep? | Each page holds hundreds of keys so every level multiplies capacity by hundreds. |
| How many page reads does a lookup take? | One per level plus the row fetch. Upper levels are usually cached. |
| Why can LIKE '%abc' not use the index? | Keys are sorted from the first character so matches can sit on any leaf. |
| What happens when a leaf page is full? | It splits in two and a separator goes up. A root split adds a level. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- A root and branches and leaves form a balanced tree of pages.
- Fan out in the hundreds keeps depth at 3 or 4 even for billions of keys.
- Databases build B+ trees with entries only in linked leaves.
- A search reads one page per level and a range scan then walks the leaves.
- Equality and ranges and ORDER BY and prefix LIKE use the tree. Suffix LIKE and functions on the column do not.
- Full pages split and the tree grows taller only at the root.

The next lesson **Hash Index** looks at an index built only for equality lookups.
