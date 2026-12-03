# Denormalization

*Database Design › Database Normalization*

Source: https://algorithmxlr8.io/database-design/denormalization

Normalization gave every fact one home. A news page that lists articles with their author and section and comment count joins four tables and counts rows on every load. On most pages that cost is tiny. On a few hot pages it decides whether the site stays up. Denormalization stores a copy or a precomputed value on purpose to make those reads cheap. It is a measured choice made after normalizing and the copy must then be kept correct.

![Measure the hot read and add one copy with a sync path and a recount. The price is extra writes and drift](../images/denormalization/overview.png)

*Denormalization is a loop of measuring and copying and checking.*

This lesson covers the read problems that justify a copy and six techniques with SQL. You will see how copies stay correct and how stale each method gets. A news portal in Hoshiarpur shows a count that took the site down and later lied. A SQLite demo then runs the whole cycle.

---

## 1. Understanding the Words

These words come up whenever a team copies data for speed.

| Term | Meaning |
|---|---|
| Denormalization | A deliberate copy or derived value added to a normalized schema for faster reads |
| Stored counter | A count kept in a column such as comments_count |
| Summary table | Totals built from detail rows for one page or report |
| Materialized view | A saved query whose result is stored and refreshed later |
| Staleness | How far a copy may lag behind the truth |
| Drift | A copy that is wrong and will not fix itself |

> 💡 **Think of It Like This**
> 
> Think about the main gate of a big housing society. The guard writes every visitor in a register with a flat number and times in and out.
> 
> Residents keep asking how many visitors are inside. So he also keeps a whiteboard that says Inside now 14 and changes it with every entry. A board near the lift lists owners copied from society records and is repainted each month.
> 
> One evening the back gate guard signs two guests out in the register and forgets the whiteboard. At night the main guard counts open lines and fixes the board.
> 
> **The register is the normalized table and the truth. Its whiteboard is a stored counter. The lift board is a copied column refreshed on a schedule. A back gate is a write path that skips the copy and the night count is the recount.**

---

## 2. Normalize First and Copy Later

Denormalizing is not the same as never normalizing.

A schema that was never normalized has copies nobody chose and no truth to rebuild from. That is the harmful redundancy from the first lesson of this module. A denormalized schema starts in 3NF or BCNF. Every fact keeps one home and each copy sits beside it with a reason and an owner. A broken copy can always be rebuilt from the normalized tables.

> **Golden Rule**
> 
> Normalize first. Copy one measured hot read at a time and keep the normalized tables as the only truth.

---

## 3. The Read Problems That Justify It

A copy pays off only when a read repeats work that the answer does not need.

- **Many Joins on a Hot Path**: Five or six joins on every request. Primary key lookups are cheap but joins that fan out are not.
- **Counts on Every View**: COUNT or SUM runs on every page load. The work grows with the data while the answer barely moves.
- **Sorting by a Derived Value**: A most commented list cannot use an index on a value that is not stored.
- **Reports Over Months**: A dashboard sums a year of detail rows each time it opens.

Here is the normalized list query of a news portal.

```sql
SELECT a.id, a.title, au.name AS author, s.name AS section,
       count(c.id) AS comments
FROM articles a
JOIN authors  au ON au.id = a.author_id
JOIN sections s  ON s.id  = a.section_id
LEFT JOIN comments c ON c.article_id = a.id
GROUP BY a.id, au.name, s.name
ORDER BY a.published_at DESC
LIMIT 30;
```

LIMIT cannot apply until every article is grouped. So the database counts comments for every article ever published just to show 30 of them.

---

## 4. Measure Before You Copy

A copy is a guess until a measurement backs it.

1. **Find the hot query.** pg_stat_statements in PostgreSQL lists every query with its calls and total time.
2. **Read its plan.** `EXPLAIN ANALYZE` runs the query and shows real time and rows per step.
3. **Time the page.** Record p95 page time and database CPU while replaying a busy hour.
4. **Try cheap fixes first.** An index or a rewrite fixes most slow reads.
5. **Measure again.** Same numbers and same traffic after the change.

Here is the trimmed plan from the portal in the story.

```plaintext
EXPLAIN (ANALYZE, COSTS OFF) SELECT ... LIMIT 30;

Limit (actual time=638.912..638.920 rows=30 loops=1)
  ->  Sort (actual time=638.910..638.914 rows=30 loops=1)
        Sort Key: a.published_at DESC
        ->  HashAggregate (actual time=601.774..632.408 rows=48210 loops=1)
              ->  Hash Right Join (actual time=4.233..394.061 rows=2611480 loops=1)
                    Hash Cond: (c.article_id = a.id)
                    ->  Seq Scan on comments c (actual time=0.009..161.337 rows=2604311 loops=1)
                    ->  Hash (actual time=4.102..4.104 rows=48210 loops=1)
                          ->  Hash Join (actual time=0.061..2.981 rows=48210 loops=1)
Execution Time: 640.318 ms
```

The joins take about 4 ms. Reading and grouping 26 lakh comments takes the other 636 ms. So a stored count fixes the query and copied author names would buy nothing. After the copy the plan walks the published_at index backwards and stops at 30 rows.

```plaintext
Limit (actual time=0.031..0.112 rows=30 loops=1)
  ->  Nested Loop (actual time=0.030..0.108 rows=30 loops=1)
        ->  Nested Loop (actual time=0.022..0.071 rows=30 loops=1)
              ->  Index Scan Backward using articles_published_idx on articles a (actual time=0.012..0.026 rows=30 loops=1)
              ->  Index Scan using authors_pkey on authors au (actual time=0.001..0.001 rows=1 loops=30)
        ->  Index Scan using sections_pkey on sections s (actual time=0.001..0.001 rows=1 loops=30)
Execution Time: 0.141 ms
```

EXPLAIN ANALYZE really runs the statement so wrap writes in BEGIN and ROLLBACK. Module 8 covers plans in depth.

---

## 5. The Same Data Before and After

Here is a slice of the portal before the copy. All three tables are in 3NF.

```plaintext
authors              articles                                comments
id  name             id    title              author_id        id   article_id
3   Sukhjit Kang     8812  Counting day live  3                701  8812
5   Baljit Sohi      8813  Ward 14 result     5                702  8812
                                                               703  8813
```

After denormalizing the articles table carries two copies.

```plaintext
articles
id    title              author_id  author_name   comments_count
8812  Counting day live  3          Sukhjit Kang  2
8813  Ward 14 result     5          Baljit Sohi   1
```

![Articles before and after gaining author_name and a stored comment count](../images/denormalization/before-after.png)

*The same two articles with and without copies.*

Name what each copy breaks. `author_id → author_name` now sits in a table keyed by article id. That transitive dependency is what 3NF removed. The stored count restates a fact that comments already hold as rows.

```sql
CREATE TABLE sections (
  id   BIGINT PRIMARY KEY,
  name TEXT   NOT NULL UNIQUE
);

CREATE TABLE authors (
  id   BIGINT PRIMARY KEY,
  name TEXT   NOT NULL
);

CREATE TABLE articles (
  id           BIGINT      PRIMARY KEY,
  title        TEXT        NOT NULL,
  author_id    BIGINT      NOT NULL REFERENCES authors (id),
  section_id   BIGINT      NOT NULL REFERENCES sections (id),
  published_at TIMESTAMPTZ NOT NULL
);

CREATE TABLE comments (
  id         BIGINT PRIMARY KEY,
  article_id BIGINT NOT NULL REFERENCES articles (id),
  user_id    BIGINT NOT NULL,
  body       TEXT   NOT NULL
);

ALTER TABLE articles
  ADD COLUMN author_name    TEXT,
  ADD COLUMN comments_count INTEGER NOT NULL DEFAULT 0
    CHECK (comments_count >= 0);
```

The CHECK catches a counter below zero which usually means a delete was counted twice.

---

## 6. Six Common Techniques

Pick the smallest technique that fixes the measured read.

**1. Duplicated column.** customer_name on orders lets the order list skip a join. If it is a synced copy and not a snapshot then a rename must fan out.

```sql
ALTER TABLE orders ADD COLUMN customer_name TEXT;

UPDATE orders o
SET customer_name = c.name
FROM customers c
WHERE c.id = o.customer_id;

UPDATE orders SET customer_name = 'Doaba Agro Traders'
WHERE customer_id = 4417;
```

That last statement rewrites every order the customer ever placed.

**2. Stored counter.** Change the count in the same transaction as the comment.

```sql
BEGIN;
INSERT INTO comments (article_id, user_id, body)
VALUES (8812, 501, 'Ward 9 is going to a recount');
UPDATE articles SET comments_count = comments_count + 1
WHERE id = 8812;
COMMIT;
```

Use `comments_count = comments_count + 1` and never write back a number the app read. Two requests that read 211 and write 212 lose a comment. The single statement locks the row so increments queue and none is lost.

**3. Summary table.** Build totals from a closed time window and overwrite them so a rerun is safe.

```sql
INSERT INTO article_views_hourly (article_id, hour, views)
SELECT article_id, date_trunc('hour', viewed_at), count(*)
FROM page_views
WHERE viewed_at >= '2026-11-12 10:00' AND viewed_at < '2026-11-12 11:00'
GROUP BY 1, 2
ON CONFLICT (article_id, hour) DO UPDATE SET views = excluded.views;
```

A job that added to the old total would count a rerun hour twice.

**4. Materialized view.** PostgreSQL stores a query result and serves it until you refresh it.

```sql
CREATE MATERIALIZED VIEW most_read_last_hour AS
SELECT v.article_id, a.title, count(*) AS views
FROM page_views v
JOIN articles a ON a.id = v.article_id
WHERE v.viewed_at >= now() - interval '1 hour'
GROUP BY v.article_id, a.title;

CREATE UNIQUE INDEX ON most_read_last_hour (article_id);

REFRESH MATERIALIZED VIEW CONCURRENTLY most_read_last_hour;
```

| Refresh Strategy | Trade Off |
|---|---|
| Plain REFRESH | Rebuilds the result and blocks readers meanwhile |
| REFRESH CONCURRENTLY | Needs a unique index and runs longer while readers carry on |
| On a schedule | Stale for up to the interval plus the refresh time |
| Incremental | Oracle fast refresh on commit and SQL Server indexed views stay fresh while every write pays |

The clock in the view is read at refresh time. MySQL has no materialized views so teams there use a summary table and a job.

**5. JSON snapshot column.** Store everything one card needs in jsonb and rebuild it when the article is saved.

```sql
ALTER TABLE articles ADD COLUMN card JSONB;

UPDATE articles a
SET card = jsonb_build_object(
  'title',   a.title,
  'author',  au.name,
  'section', s.name,
  'photo',   a.photo_url)
FROM authors au, sections s
WHERE au.id = a.author_id AND s.id = a.section_id AND a.id = 8812;

SELECT id, card FROM articles ORDER BY published_at DESC LIMIT 30;
```

The home page reads one column per row. A renamed author must queue a rebuild of every card that names her.

**6. Read model from events.** A consumer reads change events in order and updates a table shaped for one screen.

```sql
UPDATE feed_cards
SET comments_count = comments_count + 1,
    last_event_id  = 99214
WHERE article_id = 8812
  AND last_event_id < 99214;
```

The event id guard makes a replayed event harmless. The model lags by the consumer delay. Module 13 covers CQRS.

---

## 7. Keeping Copies Correct

Every copy needs a path that changes it whenever the original does. The four common paths differ in staleness.

![Same transaction and triggers never go stale while jobs and CDC lag. A skipped path drifts](../images/denormalization/sync-paths.png)

*Four sync paths and how far each lags.*

| Method | How Stale | Main Risk |
|---|---|---|
| Same transaction | Never | A write path that forgets it such as an admin script |
| Trigger | Never | Hidden work on each write and TRUNCATE fires no row trigger |
| Background job | Up to the interval plus run time | A failed job nobody notices |
| Change data capture such as Debezium | Seconds or more when the consumer lags | Lost or reordered events |

Module 5 ends with a lesson on triggers and Module 13 covers change data capture. Whatever the path add a recount that rebuilds the copy from the truth.

```sql
UPDATE articles a
SET comments_count = (SELECT count(*) FROM comments c WHERE c.article_id = a.id)
WHERE a.comments_count <> (SELECT count(*) FROM comments c WHERE c.article_id = a.id);
```

The rows it changes are your drift so log them nightly and alert above zero. Count per article as above. A repair joined to grouped counts skips articles whose real count fell to zero.

> **Golden Rule**
> 
> Every copy needs one sync path that covers every write and one recount that can rebuild it from the truth.

---

## 8. The Write Cost and the Drift Risk

Reads get cheaper because writes get dearer.

| Cost | What Happens |
|---|---|
| More writes | One comment becomes an insert plus an update |
| Hot row contention | Comments on a viral article queue for one row lock |
| Rename fan out | One copied name change rewrites thousands of rows |
| Slower bulk loads | Triggers fire for every imported row |
| Drift | Hand written SQL or a failed job leaves the copy wrong |

For a hot row keep the counter in eight slot rows. The app passes a random slot from 0 to 7 as $1 and readers sum the rows. Writers rarely collide.

```sql
INSERT INTO article_comment_slots (article_id, slot, n)
VALUES (8812, $1, 1)
ON CONFLICT (article_id, slot) DO UPDATE SET n = article_comment_slots.n + 1;

SELECT sum(n) FROM article_comment_slots WHERE article_id = 8812;
```

---

## 9. A Checklist Before You Denormalize

Answer these in the pull request before adding any copy.

![Keep it normalized unless an index fails. Then pick a fresh or lagging sync path and add a recount](../images/denormalization/decide.png)

*Three questions decide whether and how to copy.*

1. Is the schema normalized and the slow read measured on a hot path?
2. Did an index or a rewrite or a short cache fail to fix it?
3. Which value is copied and which table owns it?
4. Is it a snapshot or a synced copy?
5. Which write paths change the original including scripts and admin tools?
6. Which sync method fits and how much staleness is acceptable?
7. Where is the recount and who gets the drift alert?

---

## 10. A Real Story: The Comment Count on Counting Day

Hoshiarpur sits at the foot of the Shivalik hills in Punjab and its news travels across the Doaba region.

A Punjabi news portal there has 14 reporters and about 4 lakh page views a day. Owner and editor Kamaljit Ghuman had it built on PostgreSQL in clean 3NF. By 2026 it held 48,210 articles and 26 lakh comments. Its home and section pages showed counts through the query in section 3.

On municipal election counting day those list pages drew 60 views a second by 9 AM. Each view spent about 640 ms of database time. The 8 vCPU database hit 100 percent and pages timed out for 50 minutes.

Developer Tejinder Hundal found that query using 93 percent of database time. An index on comments (article_id) with a count per article cut it to 31 ms. The results page still counted 18,000 comments per view. So he added comments_count and changed it in the same transaction as each comment.

Three weeks later a moderator removed 2,400 spam comments with one DELETE in a SQL console that bypassed the app. The results page showed 612 comments while readers could find 212.

![Counting day load fixed by a stored counter which a console delete later broke](../images/denormalization/story.png)

*A copy that saved the site and then lied.*

Kamaljit asked him to make the count trustworthy.

> 💡 **Step by Step**
> 
> - The recount found 61 wrong articles and the largest gap was 400.
> - He moved the counter into insert and update and delete triggers.
> - He removed the app's own counter update so nothing counted twice.
> - Author and section names stayed uncopied because those joins cost almost nothing.
> - The most read box became a materialized view refreshed concurrently every minute.
> - A nightly recount now alerts the team when drift is above zero.

A replay of counting day traffic took p95 page time from 9.4 seconds to 120 ms. The next counting day passed without a timeout.

---

## 11. Compare and Repair in SQLite

This demo builds the portal's tables and compares three versions of the list query. Then it lets the counter drift and repairs it.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");
db.exec("PRAGMA foreign_keys = ON");

const n = (x) => Number(x).toLocaleString("en-IN");
const value = (sql, ...params) => Object.values(db.prepare(sql).get(...params))[0];
const writes = () => value("SELECT total_changes()");
const run = (sql, ...params) => {
  try {
    const r = db.prepare(sql).run(...params);
    return `saved (${n(r.changes)} row${r.changes === 1 ? "" : "s"})`;
  } catch (err) {
    return `refused (${err.message})`;
  }
};
const plan = (sql) => db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all().map((r) => `    plan: ${r.detail}`).join("\n");

db.exec(`
  CREATE TABLE sections (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE);
  CREATE TABLE authors (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
  CREATE TABLE articles (
    id           INTEGER PRIMARY KEY,
    title        TEXT    NOT NULL,
    author_id    INTEGER NOT NULL REFERENCES authors (id),
    section_id   INTEGER NOT NULL REFERENCES sections (id),
    published_at INTEGER NOT NULL
  );
  CREATE INDEX idx_articles_published ON articles (published_at);
  CREATE TABLE comments (
    id         INTEGER PRIMARY KEY,
    article_id INTEGER NOT NULL REFERENCES articles (id),
    user_id    INTEGER NOT NULL,
    body       TEXT    NOT NULL
  );
`);

const sections = ["Doaba", "Punjab", "Elections", "Farming"];
const authors = ["Sukhjit Kang", "Harjot Toor", "Jasleen Johal", "Gurnoor Pannu", "Baljit Sohi"];
sections.forEach((s, i) => db.prepare("INSERT INTO sections VALUES (?, ?)").run(i + 1, s));
authors.forEach((a, i) => db.prepare("INSERT INTO authors VALUES (?, ?)").run(i + 1, a));

const addArticle = db.prepare("INSERT INTO articles VALUES (?, ?, ?, ?, ?)");
const addRow = db.prepare("INSERT INTO comments (article_id, user_id, body) VALUES (?, ?, ?)");
db.exec("BEGIN");
for (let a = 1; a <= 400; a++) {
  const id = 8000 + a;
  addArticle.run(id, a === 400 ? "Counting day live" : `Ward ${a} report`, (a % 5) + 1, a === 400 ? 3 : ((a * 3) % 4) + 1, a);
  const real = a === 400 ? 1800 : (a * 7) % 23;
  for (let k = 0; k < real; k++) addRow.run(id, 100 + ((a + k) % 700), "comment");
  const spam = a === 400 ? 300 : a % 9 === 0 ? 1 : 0;
  for (let k = 0; k < spam; k++) addRow.run(id, 999, "buy followers");
}
db.exec("COMMIT");

const normalized = `SELECT a.id, a.title, au.name AS author, s.name AS section, count(c.id) AS comments
FROM articles a
JOIN authors au ON au.id = a.author_id
JOIN sections s ON s.id = a.section_id
LEFT JOIN comments c ON c.article_id = a.id
GROUP BY a.id
ORDER BY a.published_at DESC
LIMIT 10`;

const indexed = `SELECT a.id, a.title, au.name AS author, s.name AS section,
  (SELECT count(*) FROM comments c WHERE c.article_id = a.id) AS comments
FROM articles a
JOIN authors au ON au.id = a.author_id
JOIN sections s ON s.id = a.section_id
ORDER BY a.published_at DESC
LIMIT 10`;

const stored = `SELECT a.id, a.title, au.name AS author, s.name AS section, a.comments_count AS comments
FROM articles a
JOIN authors au ON au.id = a.author_id
JOIN sections s ON s.id = a.section_id
ORDER BY a.published_at DESC
LIMIT 10`;

const answer = (sql) => JSON.stringify(db.prepare(sql).all());
const latestTen = "(SELECT id FROM articles ORDER BY published_at DESC LIMIT 10)";
const first = answer(normalized);
const top = db.prepare(normalized).get();

console.log("1. The normalized tables");
console.log(`  sections ${value("SELECT count(*) FROM sections")} and authors ${value("SELECT count(*) FROM authors")} and articles ${value("SELECT count(*) FROM articles")} and comments ${n(value("SELECT count(*) FROM comments"))}`);
console.log(`  newest article: ${top.id} ${top.title} by ${top.author} in ${top.section} with ${n(top.comments)} comments`);

console.log("\n2. Home page the normalized way: join and count every comment");
console.log(plan(normalized));
console.log(`  comment rows the count reads: ${n(value("SELECT count(*) FROM comments"))}`);

db.exec("CREATE INDEX idx_comments_article ON comments (article_id)");
console.log("\n3. Try an index first: count only the comments of the 10 newest articles");
console.log(plan(indexed));
console.log(`  comment rows the count reads: ${n(value(`SELECT count(*) FROM comments WHERE article_id IN ${latestTen}`))}`);
console.log(`  same answer as before: ${answer(indexed) === first ? "yes" : "no"}`);

db.exec(`
  ALTER TABLE articles ADD COLUMN comments_count INTEGER NOT NULL DEFAULT 0;
  UPDATE articles SET comments_count = (SELECT count(*) FROM comments c WHERE c.article_id = articles.id);
`);
console.log("\n4. Denormalized: read a stored comments_count");
console.log(plan(stored));
console.log("  comment rows the count reads: 0");
console.log(`  same answer as before: ${answer(stored) === first ? "yes" : "no"}`);

const addComment = (articleId, userId, body) => {
  db.exec("BEGIN");
  try {
    db.prepare("INSERT INTO comments (article_id, user_id, body) VALUES (?, ?, ?)").run(articleId, userId, body);
    db.prepare("UPDATE articles SET comments_count = comments_count + 1 WHERE id = ?").run(articleId);
    db.exec("COMMIT");
    return "saved";
  } catch (err) {
    db.exec("ROLLBACK");
    return `refused (${err.message})`;
  }
};
const shown = (id) => value("SELECT comments_count FROM articles WHERE id = ?", id);
const real = (id) => value("SELECT count(*) FROM comments WHERE article_id = ?", id);
const wrong = () => value("SELECT count(*) FROM articles a WHERE a.comments_count <> (SELECT count(*) FROM comments c WHERE c.article_id = a.id)");

console.log("\n5. Keep the counter right in the same transaction");
let before = writes();
console.log(`  new comment on 8400: ${addComment(8400, 412, "Ward 9 recount")} and rows written ${writes() - before}`);
console.log(`  8400 shows ${n(shown(8400))} and really has ${n(real(8400))}`);
console.log(`  comment on a missing article 9999: ${addComment(9999, 412, "hello")}`);
console.log(`  articles whose counter is wrong: ${wrong()}`);

console.log("\n6. Drift: a moderator deletes spam straight from a SQL console");
console.log(`  DELETE FROM comments WHERE user_id = 999: ${run("DELETE FROM comments WHERE user_id = 999")}`);
console.log(`  articles whose counter is wrong: ${wrong()}`);
console.log(`  8400 shows ${n(shown(8400))} and really has ${n(real(8400))}`);
console.log(`  8207 shows ${shown(8207)} and really has ${real(8207)}`);

console.log("\n7. Repair the drift");
console.log(`  repair joined to a grouped count: ${run(`UPDATE articles SET comments_count = g.n
  FROM (SELECT article_id, count(*) AS n FROM comments GROUP BY article_id) AS g
  WHERE g.article_id = articles.id AND articles.comments_count <> g.n`)}`);
console.log(`  articles whose counter is wrong: ${wrong()} and 8207 still shows ${shown(8207)}`);
console.log(`  repair with a count per article: ${run(`UPDATE articles
  SET comments_count = (SELECT count(*) FROM comments c WHERE c.article_id = articles.id)
  WHERE comments_count <> (SELECT count(*) FROM comments c WHERE c.article_id = articles.id)`)}`);
console.log(`  articles whose counter is wrong: ${wrong()}`);

db.exec(`
  CREATE TRIGGER comments_count_insert AFTER INSERT ON comments BEGIN
    UPDATE articles SET comments_count = comments_count + 1 WHERE id = NEW.article_id;
  END;
  CREATE TRIGGER comments_count_delete AFTER DELETE ON comments BEGIN
    UPDATE articles SET comments_count = comments_count - 1 WHERE id = OLD.article_id;
  END;
  CREATE TRIGGER comments_count_move AFTER UPDATE OF article_id ON comments BEGIN
    UPDATE articles SET comments_count = comments_count - 1 WHERE id = OLD.article_id;
    UPDATE articles SET comments_count = comments_count + 1 WHERE id = NEW.article_id;
  END;
`);

console.log("\n8. Move the counter into triggers so every write path keeps it");
db.exec("BEGIN");
for (let a = 1; a <= 20; a++) addRow.run(8000 + a * 3, 998, "cheap loans");
db.exec("COMMIT");
before = writes();
console.log(`  console deletes 20 new spam comments: ${run("DELETE FROM comments WHERE user_id = 998")} and rows written ${writes() - before}`);
console.log(`  articles whose counter is wrong: ${wrong()}`);
const was = shown(8400);
console.log(`  old app code that still adds 1 itself: ${addComment(8400, 413, "Ward 12 result")}`);
console.log(`  8400 counter rose by ${shown(8400) - was} for one comment`);
console.log(`  articles whose counter is wrong: ${wrong()}`);
console.log(`  nightly recount: ${run(`UPDATE articles
  SET comments_count = (SELECT count(*) FROM comments c WHERE c.article_id = articles.id)
  WHERE comments_count <> (SELECT count(*) FROM comments c WHERE c.article_id = articles.id)`)} and wrong counters left ${wrong()}`);

console.log("\n9. The write cost of a copied name");
db.exec(`
  ALTER TABLE articles ADD COLUMN author_name TEXT;
  UPDATE articles SET author_name = (SELECT name FROM authors WHERE id = articles.author_id);
`);
console.log(`  Jasleen Johal changes her byline in authors: ${run("UPDATE authors SET name = 'Jasleen Kaur Johal' WHERE id = 3")}`);
console.log(`  the same change in every copied author_name: ${run("UPDATE articles SET author_name = 'Jasleen Kaur Johal' WHERE author_id = 3")}`);
```

Save the file as denormalization.mjs and run `node denormalization.mjs` in a terminal.

```plaintext
1. The normalized tables
  sections 4 and authors 5 and articles 400 and comments 6,536
  newest article: 8400 Counting day live by Sukhjit Kang in Elections with 2,100 comments

2. Home page the normalized way: join and count every comment
    plan: SCAN a
    plan: SEARCH au USING INTEGER PRIMARY KEY (rowid=?)
    plan: SEARCH s USING INTEGER PRIMARY KEY (rowid=?)
    plan: BLOOM FILTER ON c (article_id=?)
    plan: SEARCH c USING AUTOMATIC COVERING INDEX (article_id=?) LEFT-JOIN
    plan: USE TEMP B-TREE FOR ORDER BY
  comment rows the count reads: 6,536

3. Try an index first: count only the comments of the 10 newest articles
    plan: SCAN a USING INDEX idx_articles_published
    plan: SEARCH au USING INTEGER PRIMARY KEY (rowid=?)
    plan: SEARCH s USING INTEGER PRIMARY KEY (rowid=?)
    plan: CORRELATED SCALAR SUBQUERY 1
    plan: SEARCH c USING COVERING INDEX idx_comments_article (article_id=?)
  comment rows the count reads: 2,192
  same answer as before: yes

4. Denormalized: read a stored comments_count
    plan: SCAN a USING INDEX idx_articles_published
    plan: SEARCH au USING INTEGER PRIMARY KEY (rowid=?)
    plan: SEARCH s USING INTEGER PRIMARY KEY (rowid=?)
  comment rows the count reads: 0
  same answer as before: yes

5. Keep the counter right in the same transaction
  new comment on 8400: saved and rows written 2
  8400 shows 2,101 and really has 2,101
  comment on a missing article 9999: refused (FOREIGN KEY constraint failed)
  articles whose counter is wrong: 0

6. Drift: a moderator deletes spam straight from a SQL console
  DELETE FROM comments WHERE user_id = 999: saved (344 rows)
  articles whose counter is wrong: 45
  8400 shows 2,101 and really has 1,801
  8207 shows 1 and really has 0

7. Repair the drift
  repair joined to a grouped count: saved (44 rows)
  articles whose counter is wrong: 1 and 8207 still shows 1
  repair with a count per article: saved (1 row)
  articles whose counter is wrong: 0

8. Move the counter into triggers so every write path keeps it
  console deletes 20 new spam comments: saved (20 rows) and rows written 40
  articles whose counter is wrong: 0
  old app code that still adds 1 itself: saved
  8400 counter rose by 2 for one comment
  articles whose counter is wrong: 1
  nightly recount: saved (1 row) and wrong counters left 0

9. The write cost of a copied name
  Jasleen Johal changes her byline in authors: saved (1 row)
  the same change in every copied author_name: saved (80 rows)
```

Here is what each part of the code does.

1. **The seed loop.** 400 articles and 6,536 comments. Article 8400 has 1,800 real and 300 spam comments.
2. **normalized and indexed and stored.** One list query three ways. answer checks that they return identical rows.
3. **addComment.** Writes the comment and the counter in one transaction.
4. **wrong.** Counts articles whose stored count differs from a fresh count.
5. **The triggers.** Keep the counter on insert and delete and when a comment moves.

The indexed version still reads 2,100 rows for one hot article while the stored counter reads none. The grouped repair missed 8207 whose real count fell to zero. Triggers stopped console drift yet old app code counted one comment twice.

Try these changes yourself.

1. Copy section_name into articles and decide whether the shorter plan is worth the write cost.
2. Write a removeComment function that lowers the counter itself and run it once before and once after the triggers exist.
3. Add an is_hidden column and make the triggers skip hidden comments.

---

## 12. Common Mistakes

These show up in design reviews and in incidents.

- Skipping normalization and calling the result denormalized.
- Copying data before reading the plan when an index was enough.
- Writing back a count the app read so concurrent requests lose updates.
- Keeping the app update after adding a trigger.
- Repairing with grouped counts and missing rows whose real count is zero.
- Adding a copy with no recount and no drift alert.

---

## 13. Interview Questions

These come up in DBMS rounds and design rounds.

| Question | Short Answer |
|---|---|
| What is denormalization? | Adding copies or derived values to a normalized schema on purpose to speed up hot reads. |
| Is it the same as not normalizing? | No. You normalize first and keep those tables as the truth. |
| When would you denormalize? | When a measured hot read stays slow after indexes and rewrites. |
| How do you keep a counter correct? | Use count = count + 1 in the same transaction or a trigger plus a recount job. |
| View or materialized view? | A view runs its query on every read. A materialized view stores the result until refreshed. |
| What does denormalization cost? | More writes and lock contention and rename fan out and the risk of drift. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Normalize first and keep those tables as the only truth.
- Copy only a hot read you measured with EXPLAIN and real timings.
- Try an index or a rewrite before any copy.
- Same transaction and triggers stay fresh while jobs and CDC lag.
- Every copy costs writes and can drift so add a recount.

This completes Module 4. The next lesson **DDL** starts Module 5 with the statements that create and change tables.
