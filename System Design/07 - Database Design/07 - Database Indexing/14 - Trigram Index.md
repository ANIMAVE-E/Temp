# Trigram Index

*Database Design › Database Indexing*

Source: https://algorithmxlr8.io/database-design/trigram-index

A B tree is sorted from the first character. So `LIKE 'sharma%'` is quick while `LIKE '%sharma%'` and `LIKE '%4512'` must read every row. A trigram index cuts each value into overlapping pieces of three characters and indexes the pieces. Any part of a word and even a misspelt word then shares pieces with the stored value. PostgreSQL ships this as the pg_trgm extension.

![pune is padded into five trigrams and a GIN index lists rows under each so an infix LIKE reads two lists](../images/trigram-index/overview.png)

*One word becomes five indexed pieces.*

This lesson covers how pg_trgm splits words and scores similarity. It shows what the index speeds up and why ordering by distance needs GiST. Then come short strings and Hindi text and the write cost and a comparison with full text search. A lodge group in Tiruvannamalai and an FTS5 demo close the module.

---

## 1. Understanding the Words

These terms appear in the pg_trgm docs and in query plans.

| Term | Meaning |
|---|---|
| Trigram | Three consecutive characters taken from a word |
| Padding | Two spaces before each word and one after so starts and ends become trigrams too |
| Similarity | Shared trigrams divided by all distinct trigrams of both strings. It runs from 0 to 1 |
| `%` operator | True when similarity reaches `pg_trgm.similarity_threshold` which is 0.3 unless changed |
| `<->` operator | Distance which is 1 minus similarity. Used in ORDER BY |
| gin_trgm_ops and gist_trgm_ops | The two operator classes that put trigrams under GIN or GiST |

> 💡 **Think of It Like This**
> 
> Think about Tambola night at a housing society during Diwali. Every ticket carries fifteen numbers. For the lucky draw on old tickets the organiser keeps a register with one page per number that lists every ticket holding it.
> 
> A resident shouts the numbers she remembers from her ticket. The organiser opens only those pages and counts how often each ticket shows up. A ticket holding most of the called numbers is surely hers even if she misheard one. He hands a ticket over only when about a third of its numbers match. Corner numbers matter more because they mark the edges of a ticket.
> 
> With only one or two numbers half the hall matches and he checks every ticket. A ticket printed in numerals his register does not list never appears. Each new ticket goes on fifteen pages so the register grows thick.
> 
> **Each ticket is a row and its numbers are its trigrams. The register is the GIN index and each page is a list of row ids. Counting matches is similarity and the one third rule is the 0.3 threshold. Corner numbers are padded trigrams. One or two numbers are a search under three characters. Unlisted numerals are scripts the locale does not treat as letters. Fifteen pages per ticket is the write cost.**

---

## 2. How a Word Becomes Trigrams

pg_trgm lower cases the text and splits it into words at every character that is not a letter or digit. Each word is padded and cut into pieces.

```sql
CREATE EXTENSION pg_trgm;

SELECT show_trgm('pune');
          show_trgm
-----------------------------
 {"  p"," pu","ne ",pun,une}

SELECT show_trgm('Anil Sharma');
                           show_trgm
---------------------------------------------------------------
 {"  a","  s"," an"," sh",ani,arm,har,"il ","ma ",nil,rma,sha}

SELECT show_trgm('4512');
          show_trgm
-----------------------------
 {"  4"," 45","12 ",451,512}
```

- **Padding.** Two leading spaces and one trailing space give pune five trigrams. A word of n characters gives up to n plus 1.
- **Case.** `show_trgm('Pune')` returned the same five so ILIKE needs no lower() index.
- **Words.** No piece of Anil Sharma crosses the space. Punctuation splits words too.
- **No order.** Duplicates collapse and position is lost.

pg_trgm 1.6 came with PostgreSQL 17.11 from Homebrew as part of contrib. The B Tree Index lesson sent infix LIKE here and What is Indexing? listed this index in its module map.

---

## 3. Similarity and the Percent Operator

Two strings are similar when they share a large part of their trigrams. Order does not matter.

![banglore and bangalore share seven of twelve trigrams for a score of 0.583](../images/trigram-index/similarity.png)

*A typo keeps most trigrams intact.*

```sql
SELECT similarity('banglore', 'bangalore');               0.5833333
SELECT 'banglore' % 'bangalore';                         t
SHOW pg_trgm.similarity_threshold;                       0.3

SELECT similarity('pune', 'flat 4 near pune station');        0.2
SELECT word_similarity('pune', 'flat 4 near pune station');   1
SELECT 'pune' <% 'flat 4 near pune station';                  t
SHOW pg_trgm.word_similarity_threshold;                       0.6

SELECT similarity('Senthil Kumar', 'Kumar Senthil');     1
SELECT similarity('banglore', 'bengaluru');              0.055555556

SET pg_trgm.similarity_threshold = 0.4;
```

- **similarity.** Compares whole strings so a short query scores low against a long address.
- **word_similarity.** Finds the best matching stretch of the second string. Its operator `<%` uses a threshold of 0.6 and strict_word_similarity uses 0.5.
- **Swapped words.** Senthil Kumar and Kumar Senthil score 1 because a set has no order.
- **Renamed places.** Bengaluru shares almost nothing with Banglore. Trigrams catch spelling slips and not synonyms.

---

## 4. What a Trigram Index Speeds Up

Every test here ran on PostgreSQL 17 over 2,00,000 guest rows with a name and a mobile and a full address.

```sql
CREATE INDEX guests_name_trgm   ON guests USING gin (full_name gin_trgm_ops);
CREATE INDEX guests_mobile_trgm ON guests USING gin (mobile gin_trgm_ops);
CREATE INDEX guests_addr_trgm   ON guests USING gin (address gin_trgm_ops);
```

```plaintext
EXPLAIN (ANALYZE, BUFFERS, COSTS OFF, TIMING OFF)
SELECT id FROM guests WHERE mobile LIKE '%4512';

 Bitmap Heap Scan on guests (actual rows=20 loops=1)
   Recheck Cond: (mobile ~~ '%4512'::text)
   Heap Blocks: exact=20
   ->  Bitmap Index Scan on guests_mobile_trgm (actual rows=20 loops=1)
         Index Cond: (mobile ~~ '%4512'::text)
         Buffers: shared hit=9
```

| Query | Plan | Buffers |
|---|---|---|
| `mobile LIKE '%4512'` with no trigram index | Seq Scan dropping 1,99,980 rows | 3,013 |
| `mobile LIKE '%4512'` | 20 rows found | 9 index and 20 heap |
| `full_name ILIKE '%sharma%'` | 8,000 rows found | 20 index |
| `address ~ 'Sathuva(c\|ch)ari'` | 12,502 rows found | 76 index |
| `address ~* '^4[0-9]{2} tagore'` | Recheck dropped 13,750 rows | 49 index |
| `full_name % 'Senthil Krishnan'` | Recheck dropped 1,720 rows | 114 index |

Every indexed query used a bitmap scan. A LIKE pattern gets no padding next to a wildcard. So `'%4512'` looks up 451 and 512 and the anchored end gives `"12 "`. Matches are always rechecked. For accents an expression index works like the lower() one in the Expression Index lesson. Yet `CREATE INDEX ... (unaccent(name) gin_trgm_ops)` failed with functions in index expression must be marked IMMUTABLE because unaccent is only STABLE.

---

## 5. Ordering by Distance Needs GiST

A did you mean box wants the five closest spellings in order. That is a nearest neighbour search like the one in the GiST Index lesson.

```sql
SELECT address FROM guests
ORDER BY address <-> '75 Vivekanada Stret Anna Nagar', id
LIMIT 5;

SELECT a.amname, o.oprname, ao.amoppurpose
FROM pg_amop ao
JOIN pg_operator o ON o.oid = ao.amopopr
JOIN pg_am a ON a.oid = ao.amopmethod
JOIN pg_opfamily f ON f.oid = ao.amopfamily
WHERE f.opfname LIKE '%trgm%' AND o.oprname = '<->';

 amname | oprname | amoppurpose
--------+---------+-------------
 gist   | <->     | o
```

Only gist_trgm_ops lists `<->` as an ordering operator. GIN has no ordering at all.

| Index on address | Plan for ORDER BY distance LIMIT 5 | Time |
|---|---|---|
| GIN only | Seq Scan of 2,00,000 rows then a top N sort | 469 ms |
| GiST | Index Scan with Order By | 37 ms |

Many addresses tied on distance and the two runs returned different rows so add a tiebreak such as id. On 6,724 place names GiST read 62 buffers to rank bangalore first for banglore.

---

## 6. GIN or GiST for Trigrams

Both classes serve LIKE and ILIKE and regex and the similarity operators. They differ in size and speed and ordering.

![GIN was smaller and searched faster while GiST took inserts in half the time and alone served ORDER BY distance](../images/trigram-index/gin-gist.png)

*The same column under the two operator classes.*

- **Build.** GIN took 0.79 seconds and GiST 1.13. A 13 MB B tree took 0.68.
- **Writes.** GIN adds an entry per trigram per row. With fastupdate off the inserts took 26 seconds and 2.7 GB of WAL. The GIN Index lesson covered that pending list.
- **Reads.** GiST keeps lossy signatures in its tree and walks many branches so it read 100 times more index pages for the phone search.

- **Pick GIN**: Searches by part of a name or number or address on a table that is read far more than written. The usual first choice.
- **Pick GiST**: A nearest spelling list sorted by distance or a table with heavy inserts where a slower search is acceptable.

---

## 7. Where Trigrams Stop

Three limits show up in real systems.

```plaintext
SET enable_seqscan = off;
EXPLAIN (ANALYZE, BUFFERS, COSTS OFF, TIMING OFF)
SELECT id FROM guests WHERE address ILIKE '%ab%';

 Bitmap Heap Scan on guests (actual rows=12500 loops=1)
   Rows Removed by Index Recheck: 187500
   Buffers: shared hit=4911
   ->  Bitmap Index Scan on guests_addr_trgm (actual rows=200000 loops=1)
         Buffers: shared hit=1898
```

- **Short strings.** ab inside two wildcards yields no trigram so the index returns every row. Left alone the planner chose a Seq Scan of 3,013 buffers. `mobile LIKE '%45%'` scanned too.
- **Size and writes.** 15 MB of GIN beside a 24 MB table and nearly ten times the WAL on insert.
- **Scripts.** A character counts only when the C library of the server says it is a letter or digit under the database LC_CTYPE.

| Server and LC_CTYPE | `show_trgm('पुणे')` | `similarity('पुणे', 'पाणी')` |
|---|---|---|
| PostgreSQL 16 on Debian Linux with en_US.utf8 | 5 trigrams shown as hex codes | 0.111 |
| PostgreSQL 17 on macOS with en_US.UTF-8 | 4 trigrams because the vowel signs were dropped and प and ण stood alone | 1 so Pune matched the word for water |
| PostgreSQL 17 with LC_CTYPE C | An empty set | No trigrams to compare |

Trigrams with non ASCII letters are kept as a three byte hash and print as hex. Test Hindi or Tamil on the production operating system and locale first.

> **Golden Rule**
> 
> Index text with pg_trgm only where users type parts of values and only search once they have typed three characters.

---

## 8. Trigrams Against Full Text Against a Search Engine

The Searching lesson of the API Design course said pg_trgm makes LIKE fast and listed tsvector and the SQLite trigram tokenizer. Here is when each tool fits.

| Point | pg_trgm | Full Text Search | Elasticsearch or OpenSearch |
|---|---|---|---|
| Matches | Any piece of a value and spelling slips | Whole words and their stems | Words with fuzziness and synonyms |
| Ranking | Spelling distance only | ts_rank on word frequency | Relevance scoring with boosts |
| Best for | Names and phones and codes and short addresses | Articles and descriptions | Product search with facets at scale |
| Cost | One extension and an index | A tsvector column and GIN | A second system kept in sync |

![Pieces of names lead to pg_trgm and ranked words to full text search while synonyms at scale lead to a search engine](../images/trigram-index/choose.png)

*Pick the smallest tool that fits the search.*

- **MySQL**: InnoDB full text indexes accept the ngram parser built for Chinese and Japanese and Korean. MySQL 8.4 showed ngram_token_size as 2.
- **SQLite**: FTS5 has had a trigram tokenizer since 3.34. Node.js 24 with SQLite 3.53.4 ran it and it serves MATCH and LIKE and GLOB.

---

## 9. A Real Story: The Deepam Week Front Desk

Tiruvannamalai in Tamil Nadu sits at the foot of the Arunachala hill. Every full moon lakhs of devotees walk the 14 km path around it and Karthigai Deepam brings far more.

Sivagami Arunachalam runs 11 lodges near the temple. Developer Vetrivel Elumalai built their booking system on PostgreSQL 16 and the guests table holds 9,40,000 rows. Repeat devotees phone with lines like Srinivasan from Banglore who stayed last Deepam.

The desk search ran `full_name ILIKE '%' || $1 || '%'` and the same on city and mobile. Each search read the whole table in about 1.5 seconds. In Deepam week of 2025 forty staff searched at once and a search took 9 seconds. Staff gave up and created fresh records so 27,000 guests ended up with two profiles.

![Leading wildcard searches over 9,40,000 rows took 9 seconds and caused duplicate profiles until trigram indexes fixed them](../images/trigram-index/story.png)

*How a slow search box turned into duplicate guests.*

Sivagami asked for a fix before the next full moon.

> 💡 **Step by Step**
> 
> - EXPLAIN ANALYZE showed a Seq Scan over every row. The B tree on full_name never helped because each pattern began with a wildcard.
> - He ran CREATE EXTENSION pg_trgm and built GIN trigram indexes on mobile and city with CREATE INDEX CONCURRENTLY so bookings kept flowing.
> - On full_name he chose GiST so one index served ILIKE and the percent operator and the did you mean list.
> - When ILIKE found nothing the API ran `full_name % $1 ORDER BY full_name <-> $1, id LIMIT 8`. Srinivsan now offered Srinivasan.
> - The desk screen searched on every keystroke so two letters like ra scanned the table. The box now waits for three characters and 300 ms of quiet.
> - Bengaluru and Bangalore share almost no trigrams. A small alias table now maps such city names to one spelling before the search.
> - A nightly job lists pairs with the same mobile and name similarity above 0.8 for staff to merge.

Desk searches now take 10 to 40 ms even in Deepam week. Staff merged 19,000 duplicates in a month.

---

## 10. Infix and Typo Search in SQLite

This demo loads 20,000 guests into a plain table and an FTS5 trigram table. It counts rows checked for infix searches and then builds a typo search in plain JavaScript.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module. No packages are needed.

```js
import { DatabaseSync } from "node:sqlite";

const db = new DatabaseSync(":memory:");

let seed = 1561;
const rand = () => {
  seed = (Math.imul(seed, 1103515245) + 12345) >>> 0;
  return seed / 4294967296;
};
const pick = (list) => list[Math.floor(rand() * list.length)];
const fmt = (n) => n.toLocaleString("en-IN");

const FIRST = ["Lakshmi", "Ramesh", "Senthil", "Priya", "Arun", "Kavitha", "Murali", "Deepa", "Suresh", "Anitha", "Karthik", "Meena", "Vignesh", "Sangeetha", "Prakash", "Revathy", "Ganesh", "Divya", "Balaji", "Nithya", "Anil", "Pooja", "Rahul", "Sneha", "Manoj"];
const LAST = ["Srinivasan", "Sharma", "Iyer", "Reddy", "Nair", "Pillai", "Rao", "Naidu", "Gupta", "Menon", "Krishnan", "Subramanian", "Venkatesan", "Chandrasekaran", "Patel", "Joshi", "Hegde", "Gowda", "Raman", "Banerjee"];
const STREET = ["Gandhi Street", "Nehru Road", "Kamaraj Nagar", "Bharathi Street", "Anna Salai", "Periyar Road", "Tagore Lane", "Ambedkar Colony", "Vivekananda Road", "Patel Street"];
const AREA = ["Jayanagar", "Kuvempunagar", "RS Puram", "KK Nagar", "Kothrud", "Andheri", "Fairlands", "Sathuvachari", "Srirangam", "Banjara Hills", "Lawspet", "Kakkanad"];
const CITY = ["Bangalore", "Bangalore", "Bangalore", "Chennai", "Chennai", "Chennai", "Hyderabad", "Coimbatore", "Madurai", "Salem", "Vellore", "Pune", "Mumbai", "Puducherry", "Banglore", "Bengaluru"];
const ROWS = 20000;

db.exec(`
  CREATE TABLE guests (id INTEGER PRIMARY KEY, full_name TEXT NOT NULL, address TEXT NOT NULL, city TEXT NOT NULL, mobile TEXT NOT NULL);
  CREATE VIRTUAL TABLE guests_fts USING fts5(full_name, address, mobile, tokenize = 'trigram');
`);
const putGuest = db.prepare("INSERT INTO guests VALUES (?, ?, ?, ?, ?)");
const putFts = db.prepare("INSERT INTO guests_fts (rowid, full_name, address, mobile) VALUES (?, ?, ?, ?)");
db.exec("BEGIN");
for (let id = 1; id <= ROWS; id++) {
  const name = `${pick(FIRST)} ${pick(LAST)}`;
  const city = pick(CITY);
  const address = `${1 + Math.floor(rand() * 400)} ${pick(STREET)} ${pick(AREA)} ${city}`;
  const mobile = `9${String(Math.floor(rand() * 1e9)).padStart(9, "0")}`;
  putGuest.run(id, name, address, city, mobile);
  putFts.run(id, name, address, mobile);
}
db.exec("COMMIT");

let checked = 0;
db.function("probe", (id) => {
  checked++;
  return 1;
});
const run = (sql, arg) => {
  checked = 0;
  const ids = db.prepare(sql).all(arg).map((r) => r.id);
  const plan = db.prepare(`EXPLAIN QUERY PLAN ${sql}`).all(arg).map((r) => r.detail).join(" | ");
  return { ids, plan, checked };
};

const first = db.prepare("SELECT * FROM guests WHERE id = 1").get();
console.log(`1. ${fmt(ROWS)} guests in a plain table and in an FTS5 trigram table`);
console.log(`  row 1: ${first.full_name} | ${first.address} | ${first.mobile}`);

const searches = [
  ["full_name", "%sharma%"],
  ["mobile", "%4512"],
  ["address", "%kuvempu%"],
];
console.log("\n2. Infix LIKE on the plain table");
const plainIds = [];
for (const [col, pattern] of searches) {
  const r = run(`SELECT id FROM guests WHERE probe(id) AND ${col} LIKE ?`, pattern);
  plainIds.push(r.ids.join());
  console.log(`  ${`${col} LIKE '${pattern}'`.padEnd(28)} plan ${r.plan.padEnd(12)} rows checked ${fmt(r.checked).padStart(6)}  found ${fmt(r.ids.length)}`);
}

console.log("\n3. The same LIKE and a MATCH on the FTS5 trigram table");
searches.forEach(([col, pattern], i) => {
  const r = run(`SELECT rowid AS id FROM guests_fts WHERE probe(rowid) AND ${col} LIKE ?`, pattern);
  const same = r.ids.join() === plainIds[i] ? "same rows" : "different rows";
  console.log(`  ${`${col} LIKE '${pattern}'`.padEnd(28)} rows checked ${fmt(r.checked).padStart(6)}  found ${fmt(r.ids.length).padStart(5)}  ${same}`);
});
const m = run("SELECT rowid AS id FROM guests_fts WHERE probe(rowid) AND guests_fts MATCH ?", 'full_name : "sharma"');
console.log(`  ${"MATCH full_name : sharma".padEnd(28)} rows checked ${fmt(m.checked).padStart(6)}  found ${fmt(m.ids.length).padStart(5)}`);
console.log(`  plan: ${m.plan}`);

const trigrams = (text) => {
  const out = new Set();
  for (const word of text.toLowerCase().split(/[^\p{L}\p{N}]+/u)) {
    if (!word) continue;
    const padded = `  ${word} `;
    for (let i = 0; i + 3 <= padded.length; i++) out.add(padded.slice(i, i + 3));
  }
  return [...out].sort();
};
const similarity = (a, b) => {
  const ta = trigrams(a);
  const tb = new Set(trigrams(b));
  const shared = ta.filter((t) => tb.has(t)).length;
  return { shared, union: ta.length + tb.size - shared, score: shared / (ta.length + tb.size - shared) };
};
const show = (list) => list.map((t) => `"${t}"`).join(" ");

console.log("\n4. Trigrams in plain JavaScript");
for (const word of ["pune", "bangalore", "banglore"]) console.log(`  ${word.padEnd(10)} ${String(trigrams(word).length).padStart(2)}  ${show(trigrams(word))}`);
const s = similarity("banglore", "bangalore");
console.log(`  banglore and bangalore share ${s.shared} of ${s.union} so similarity = ${s.score.toFixed(3)}`);
console.log(`  "Senthil Kumar" and "Kumar Senthil" similarity = ${similarity("Senthil Kumar", "Kumar Senthil").score.toFixed(3)}`);

const index = new Map();
const rows = db.prepare("SELECT id, full_name, city FROM guests").all();
for (const r of rows) {
  for (const t of trigrams(r.city)) {
    if (!index.has(t)) index.set(t, new Set());
    index.get(t).add(r.id);
  }
}
const byId = new Map(rows.map((r) => [r.id, r]));
const typo = "banglore";
const wanted = trigrams(typo);
const hits = new Map();
for (const t of wanted) for (const id of index.get(t) ?? []) hits.set(id, (hits.get(id) ?? 0) + 1);
const candidates = [...hits].filter(([, n]) => n / wanted.length >= 0.3).map(([id]) => id);
const scores = new Map();
for (const id of candidates) {
  const city = byId.get(id).city;
  if (!scores.has(city)) scores.set(city, { city, score: similarity(typo, city).score, guests: 0 });
  scores.get(city).guests++;
}
const ranked = [...scores.values()].sort((a, b) => b.score - a.score || a.city.localeCompare(b.city));
console.log(`\n5. Typo search for city '${typo}' through a trigram index`);
console.log(`  ${wanted.length} trigrams touch ${fmt(hits.size)} rows and ${fmt(candidates.length)} share at least 30 percent of them`);
for (const c of ranked) console.log(`  ${c.city.padEnd(10)} similarity ${c.score.toFixed(3)}  ${c.score >= 0.3 ? "kept" : "dropped"}  guests ${fmt(c.guests)}`);
console.log(`  Bengaluru  similarity ${similarity(typo, "Bengaluru").score.toFixed(3)}  too few shared trigrams to be a candidate`);

const nameTypo = "Lakshmi Srinivsan";
const nameScores = new Map();
for (const r of rows) if (!nameScores.has(r.full_name)) nameScores.set(r.full_name, similarity(nameTypo, r.full_name).score);
const top = [...nameScores].sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0])).slice(0, 3);
console.log(`  name '${nameTypo}' best matches: ${top.map(([n, sc]) => `${n} ${sc.toFixed(3)}`).join(" | ")}`);

const likeTrigrams = (pattern) => {
  const out = new Set();
  const parts = pattern.toLowerCase().split("%");
  parts.forEach((part, i) => {
    const words = part.split(/[^\p{L}\p{N}]+/u);
    words.forEach((word, j) => {
      if (!word) return;
      const left = j === 0 && i > 0 ? "" : "  ";
      const right = j === words.length - 1 && i < parts.length - 1 ? "" : " ";
      const padded = left + word + right;
      for (let k = 0; k + 3 <= padded.length; k++) out.add(padded.slice(k, k + 3));
    });
  });
  return [...out].sort();
};

console.log("\n6. Short searches the index cannot narrow");
for (const pattern of ["%sharma%", "%4512", "%ra%"]) {
  const t = likeTrigrams(pattern);
  console.log(`  LIKE '${pattern}'`.padEnd(20) + ` trigrams from the pattern: ${t.length ? show(t) : "none so every row is a candidate"}`);
}
const shortLike = run("SELECT rowid AS id FROM guests_fts WHERE probe(rowid) AND full_name LIKE ?", "%ra%");
console.log(`  FTS5 full_name LIKE '%ra%'  rows checked ${fmt(shortLike.checked)}  found ${fmt(shortLike.ids.length)}`);
const shortMatch = run("SELECT rowid AS id FROM guests_fts WHERE guests_fts MATCH ?", 'full_name : "ra"');
console.log(`  FTS5 MATCH full_name : ra   found ${fmt(shortMatch.ids.length)}`);
```

Save the file as trigram_index.mjs and run `node trigram_index.mjs` in a terminal.

```plaintext
1. 20,000 guests in a plain table and in an FTS5 trigram table
  row 1: Ramesh Venkatesan | 94 Vivekananda Road Sathuvachari Bangalore | 9651681689

2. Infix LIKE on the plain table
  full_name LIKE '%sharma%'    plan SCAN guests  rows checked 20,000  found 978
  mobile LIKE '%4512'          plan SCAN guests  rows checked 20,000  found 3
  address LIKE '%kuvempu%'     plan SCAN guests  rows checked 20,000  found 1,616

3. The same LIKE and a MATCH on the FTS5 trigram table
  full_name LIKE '%sharma%'    rows checked    978  found   978  same rows
  mobile LIKE '%4512'          rows checked     15  found     3  same rows
  address LIKE '%kuvempu%'     rows checked  1,616  found 1,616  same rows
  MATCH full_name : sharma     rows checked    978  found   978
  plan: SCAN guests_fts VIRTUAL TABLE INDEX 0:M3

4. Trigrams in plain JavaScript
  pune        5  "  p" " pu" "ne " "pun" "une"
  bangalore  10  "  b" " ba" "alo" "ang" "ban" "gal" "lor" "nga" "ore" "re "
  banglore    9  "  b" " ba" "ang" "ban" "glo" "lor" "ngl" "ore" "re "
  banglore and bangalore share 7 of 12 so similarity = 0.583
  "Senthil Kumar" and "Kumar Senthil" similarity = 1.000

5. Typo search for city 'banglore' through a trigram index
  9 trigrams touch 8,764 rows and 6,281 share at least 30 percent of them
  Banglore   similarity 1.000  kept  guests 1,263
  Bangalore  similarity 0.583  kept  guests 3,761
  Vellore    similarity 0.214  dropped  guests 1,257
  Bengaluru  similarity 0.056  too few shared trigrams to be a candidate
  name 'Lakshmi Srinivsan' best matches: Lakshmi Srinivasan 0.762 | Lakshmi Raman 0.391 | Lakshmi Sharma 0.375

6. Short searches the index cannot narrow
  LIKE '%sharma%'    trigrams from the pattern: "arm" "har" "rma" "sha"
  LIKE '%4512'       trigrams from the pattern: "12 " "451" "512"
  LIKE '%ra%'        trigrams from the pattern: none so every row is a candidate
  FTS5 full_name LIKE '%ra%'  rows checked 20,000  found 6,647
  FTS5 MATCH full_name : ra   found 0
```

Here is what each part of the code does.

1. **guests and guests_fts.** The same rows in a normal table and in an FTS5 table with `tokenize = 'trigram'`.
2. **probe.** A tiny SQL function that counts every row SQLite hands to the rest of the WHERE clause.
3. **run.** Runs one query and returns its ids with its plan and its count of rows checked.
4. **trigrams and similarity.** Mirror pg_trgm by lower casing and padding each word and dividing shared trigrams by distinct ones.
5. **index and hits.** An inverted index on city that keeps rows sharing 30 percent of the query trigrams.
6. **likeTrigrams.** Pads a LIKE pattern only where no wildcard sits.

The plain table checked all 20,000 rows each time while FTS5 checked only candidates and returned the same rows. The phone search checked 15 rows for 3 because FTS5 trigrams carry no padding and cannot see the anchored end. Vellore passed the index step and the exact score dropped it as pg_trgm does in its recheck. For ra the trigram LIKE fell back to every row and MATCH silently found nothing.

Try these changes yourself.

1. Search for city Bengalooru and see which rows survive the 0.3 cut.
2. Count rows checked for LIKE with three characters such as kak.
3. Add a Hindi name to guests_fts and search for it with MATCH.

---

## 11. Common Mistakes

These come up on almost every search box built on pg_trgm.

- Adding a B tree for `LIKE '%text%'` and expecting it to help.
- Searching on every keystroke from the first letter.
- Expecting GIN to serve ORDER BY distance.
- Ordering by distance with no tiebreak so pages shift between runs.
- Trusting trigram matches on Hindi or Tamil without testing the production locale.

---

## 12. Interview Questions

Expect these in backend rounds that touch search.

| Question | Short Answer |
|---|---|
| What is a trigram? | Three consecutive characters of a word after padding with two spaces before and one after. |
| Why can a B tree not serve LIKE '%abc'? | It is sorted from the first character so matches sit on any leaf. |
| How is similarity computed in pg_trgm? | Shared trigrams divided by all distinct trigrams of both strings. |
| What does the % operator do? | Returns true when similarity reaches pg_trgm.similarity_threshold which is 0.3 by default. |
| GIN or GiST for trigrams? | GIN for faster searches. GiST for ORDER BY distance and cheaper writes. |
| Why does LIKE '%ab%' not use the index? | Two characters inside wildcards give no trigram to look up. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- pg_trgm lower cases and pads each word and indexes its three character pieces.
- Similarity is shared trigrams over distinct trigrams and % uses 0.3 unless changed.
- A trigram index serves infix and suffix LIKE and ILIKE and regex and typo search.
- Only GiST orders by `<->` while GIN searches faster and stays smaller.
- Under three characters the index cannot narrow anything.
- Non Latin scripts depend on the server locale so test them on production settings.

This completes Module 7. The next lesson **Query Execution Plan** starts Module 8 on query optimization and shows how PostgreSQL picks between all these indexes.
