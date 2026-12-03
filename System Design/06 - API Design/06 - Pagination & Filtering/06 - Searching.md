# Searching

*API Design › Pagination & Filtering*

Source: https://algorithmxlr8.io/api-design/searching

A search box looks like one more query parameter but it plays by different rules. A filter asks an exact question and each row passes or fails. Someone typing writes taanpura or tambura or तानपुरा and expects the same instrument on top. **Search** turns loose and misspelt text into a ranked list.

![The client sends taanpura with a price filter. The API checks length and rate limit and fixes spellings. An inverted index scores rows and filters narrow them. The page returns by score with matches marked](../images/searching/overview.png)

*Six steps from typed text to a ranked page.*

This lesson compares search with filtering and shows where q lives. It explains why LIKE fails and how full text indexes and engines work. Then come ranking and typos and autocomplete and Hinglish queries. It ends with highlights and pages and guards and a story from an instrument market in Miraj.

---

## 1. Understanding the Words

These terms come up whenever users type into a search box.

- **Search:** Finding rows that match free text and ranking them by how well they match.
- **Token:** One lowercased word after a tokenizer splits the text.
- **Stemming:** Cutting a word to its root so strings and string match.
- **Inverted index:** A map from each token to the rows that contain it.
- **Relevance score:** A number for how well a row matches. BM25 is the usual formula.
- **Typo tolerance:** Matching words one or two letters away from what was typed.
- **Transliteration:** Writing a word in another script such as तानपुरा as tanpura.

> 💡 **Think of It Like This**
> 
> Think about the DJ at a wedding reception. Guests shout requests all night. One gives the Hindi title and another the English meaning while a cousin mishears the words.
> 
> A good DJ still plays the original most guests mean and not some remix. When the bride wants something slow he picks only slow matches. Two words in and he is already scrolling. He ignores a child shouting one letter and an uncle asking every minute. A song released today is missing until he downloads it during dinner. He notes each request he could not play.
> 
> **Requests are the q parameter. Mishearing and two titles are typos and transliteration. The original over the remix is relevance with a popularity boost and slow songs are a filter. Scrolling early is autocomplete. The child and the uncle meet the minimum length and the rate limit. The missing song is index lag and his notes are zero result analytics.**

---

## 2. Search Is Not Filtering

Both narrow a list but promise different things.

| Question | Filter | Search |
|---|---|---|
| Input | Exact values from a fixed set | Free text from a person |
| Match | Yes or no | Better or worse |
| Default order | The sort parameter | Best score first |
| Misspelt value | 400 with the allowed values | Corrected and answered |
| Index | B tree on columns | Inverted index on words |

The last lesson answered `herb=Ashwagandha` with a 400. A search for Ashwagandha should simply find it.

---

## 3. The q Parameter or a Search Endpoint

Search usually lives in one of two places.

- **q on the Collection**: `GET /products?q=tanpura` keeps the list shape with its filters and pages. Only the default order becomes relevance.
- **A Search Endpoint**: `GET /search?q=sitar` suits results that mix resource types or come from another store. GitHub has `/search/repositories`.

Stripe search such as `/v1/customers/search` sits apart from its list endpoints and new data can take up to a minute to appear there. Keep search on GET so links can be shared and cached.

---

## 4. Why LIKE Falls Short

The first search most teams write wraps the term in wildcards.

```sql
SELECT id, name FROM products
WHERE name ILIKE '%' || $1 || '%'
ORDER BY id
LIMIT 20;
```

- **No normal index helps.** A B tree serves `LIKE 'tan%'` but not a leading wildcard so each search reads every row.
- **It matches inside words.** ring finds every product with strings.
- **It misses word forms and typos.** covers misses Cover and tampura misses tanpura.
- **It cannot rank.** The best match may sit on page four.

![LIKE reads every row and finds five rows for ring and nothing for covers or tampura. The index finds the tabla rings and the cover by its stem and tanpuras with typo tolerance in score order](../images/searching/like-vs-index.png)

*Five questions asked of LIKE and of a full text index.*

A pg_trgm index can make LIKE fast in PostgreSQL but it still cannot rank.

---

## 5. Full Text Search Inside the Database

Most databases ship a full text index and it is the right first step.

At write time text is split into lowercased and stemmed tokens. The index keeps each token with the rows that hold it. A query reads only the lists for its own words.

![Each token points to its products. tanpura has four and string has five and ring has one. sitar strings reads two lists and keeps 104 and 106](../images/searching/inverted-index.png)

*Short lists instead of whole rows.*

In PostgreSQL a generated tsvector column and a GIN index do the job.

```sql
ALTER TABLE products ADD COLUMN search tsvector
  GENERATED ALWAYS AS (
    setweight(to_tsvector('english', name), 'A') ||
    setweight(to_tsvector('simple', hindi_name), 'B') ||
    setweight(to_tsvector('english', details), 'C')
  ) STORED;

CREATE INDEX products_search ON products USING GIN (search);

SELECT id, name, ts_rank(search, query) AS score
FROM products, websearch_to_tsquery('english', $1) AS query
WHERE search @@ query
ORDER BY score DESC, id
LIMIT 20;
```

Weights A and B and C rank a name match above a details match. `websearch_to_tsquery` accepts raw user text without syntax errors.

| Store | Full Text Feature | Typo Help |
|---|---|---|
| PostgreSQL | tsvector with GIN | pg_trgm similarity |
| MySQL | FULLTEXT with MATCH AGAINST | None built in |
| SQLite | FTS5 with bm25 | Trigram tokenizer |
| MongoDB | Text index | Atlas Search fuzzy |

---

## 6. A Dedicated Search Engine and Its Lag

Teams move to Elasticsearch or OpenSearch or Meilisearch for typo tolerance and synonyms and facets and fast autocomplete at scale. Search load also leaves the main database.

The engine holds a copy and the database stays the truth.

![A seller adds a product. The row and an outbox row are written in one transaction. An indexer reads the outbox and the engine updates seconds later. The product page reads the database by id at once](../images/searching/sync.png)

*Search sees the change late while a read by id sees it at once.*

- **Outbox.** The change and an outbox row commit together and an indexer drains the outbox.
- **Change data capture.** Debezium or a similar tool streams the database log to the indexer.
- **Full rebuild.** Build a new index beside the live one and switch an alias.

The copy trails by seconds or more. Show fresh items by id from the database and never trust search for stock or price.

> **Golden Rule**
> 
> The database is the truth and the search index is a copy that lags.

---

## 7. Relevance and the Default Order

In search the order is the answer because few users scroll.

- **Term frequency.** More mentions score a bit higher.
- **Rarity.** A rare word like mizrab counts more than pair.
- **Field length.** A match in a short field counts more.

BM25 mixes these three and field weights lift name matches. Text alone still misleads. In the demo a ₹2,200 cover beat every tanpura because its name is short until a sales boost on each row fixed it.

Order by relevance whenever q is present and echo `"sort": "relevance"`. Allow `sort=price` as an override with id as the tiebreaker.

---

## 8. Typos and Autocomplete

Phone keyboards cause typos so the API should meet users halfway.

- **Edit distance.** tampura is one changed letter from tanpura.
- **Scale with length.** No typo in short words and one or two in longer ones. Elasticsearch fuzziness AUTO and Meilisearch work this way.
- **Correct only unknown words.** Leave words the index knows alone.
- **Say what changed.** Return the corrected text so the app can offer the exact words too.

Autocomplete is a prefix search on every keystroke with its own small endpoint.

```plaintext
GET /products/suggest?q=sitar+st

{"data":["Sitar Strings Set","Sitar Student"]}
```

Match the last word as a prefix and return five names only. A prefix index such as `prefix='2 3'` in FTS5 keeps it fast. The app should wait about 250 ms after the last key.

---

## 9. Hinglish and Mixed Language Queries

Indian users search in two scripts and many spellings.

![taanpura has doubled letters merged. tamboora and peti come from the synonym list. mijrab treats z and j as one sound. ghunghru is one typo away. The Devanagari word matches the Hindi name field](../images/searching/hinglish.png)

*Six ways users wrote four products.*

- **Store both names.** Index the Hindi name as its own field.
- **Normalise on both sides.** Merge doubled letters and read ee as i and oo as u and z as j for indexed words and queries alike.
- **Keep a synonym list.** peti and baja mean harmonium.
- **Read each word alone.** sitar तार mixes scripts in one query.
- **Test Indian scripts.** The default SQLite FTS5 tokenizer breaks a Hindi word into small pieces at its vowel signs. Near spellings then match by accident. Use an analyzer built for Indian scripts and test with real data.

---

## 10. Highlighting Matches

Highlights show why a row matched. FTS5 has highlight and PostgreSQL has ts_headline.

```json
{
  "id": 106,
  "name_html": "<mark>Sitar</mark> <mark>Strings</mark> Set",
  "price": 650,
  "score": 4.71
}
```

Seller text can hold HTML so escape it first and then add the mark tags. Or return match positions and let the app draw them.

---

## 11. Search With Filters and Pages

A student wants a tanpura under ₹27,000 that is in stock.

```plaintext
GET /products?q=tanpura&price[lte]=27000&in_stock=true&limit=10
```

- **One query.** Text and filters run together so totals and pages stay right.
- **Same filter rules.** Bracket operators and the allow list stay as in the filtering lesson.
- **Offset with a cap.** Scores shift as the index changes so a keyset on score fails. Elasticsearch stops at 10,000 results and the demo at 50.
- **Deep exports.** Use an engine cursor such as search_after.

---

## 12. Guard the Search Box

Search is the costliest read in most APIs and the easiest to abuse.

| Guard | Example | Answer |
|---|---|---|
| Minimum length | `q=a` | 400 since one letter matches nearly everything |
| Maximum length | A pasted paragraph | 400 above 60 characters or six words |
| Query syntax | `q=tabla"` | Quote each word so a stray quote never causes a 500 |
| Rate limit | 35 calls in a minute | 429 with Retry-After once past 30 |
| Deep pages | `offset=5000` | 400 asking for more words |

Autocomplete needs its own higher limit. Cache popular queries for a minute.

---

## 13. Learn From Zero Result Queries

Every search tells you what a user wants.

- Log the normalised query and the result count and the clicked position.
- Track the share of searches with no results and review the top misses weekly.
- Add synonyms for spellings and pass product gaps to the business.
- Strip phone numbers and emails before storing queries.

> **Golden Rule**
> 
> A zero result page is a bug report from a customer.

---

## 14. A Real Story: The Tanpura Nobody Could Find

Miraj in Sangli district of Maharashtra has made sitars and tanpuras for well over a century from dried gourds and toon wood.

A startup there lets about 90 workshops sell 3,200 items online. Founder Ruksar Mujawar grew up sanding sitar necks in her uncle's workshop. Developer Chinmay Apte built search as a plain `ILIKE` on PostgreSQL.

- **Empty pages.** 34 percent of searches found nothing. Top misses were tambura and taanpura and peti and Hindi words.
- **Wrong order.** tabla ring returned every string product. After the first fix a padded cover topped every tanpura search.
- **A slow site.** A scraping bot sent single letters 20 times a second and pages slowed to 1.9 seconds.
- **Double listings.** After a move to Meilisearch sellers could not find new products at once and relisted 140 of them.

> 💡 **Step by Step**
> 
> - Chinmay moved to full text search with weights for the name and the Hindi name.
> - He built a spelling normaliser and synonyms from the top 200 misses.
> - Typo tolerance scaled with word length and responses said what changed.
> - A sales boost put instruments above covers.
> - Queries under two characters got a 400 and each client got 30 searches a minute.
> - An outbox fed Meilisearch and the seller's own list read from the database.
> - A weekly report sent the top misses to Ruksar.

![Before a third of searches found nothing and a cover topped tanpura. Bots slowed pages to 1.9 s and 140 products were listed twice. After misses fell to 7 percent and the right tanpura led. Bad calls got 400 or 429 and sellers read new items from the database](../images/searching/story.png)

*Five problems and how each one ended.*

One surprise came from that report. Students kept searching for sarangi and three workshops began making them that winter.

---

## 15. Build a Search Endpoint in Node.js

This demo serves search and autocomplete for an instrument catalog in SQLite with FTS5.

The code needs Node.js 22.13 or newer because it uses the built in node:sqlite module and no packages. Some versions first print an experimental warning.

```js
import { createServer } from "node:http";
import { DatabaseSync } from "node:sqlite";

const MIN_CHARS = 2;
const MAX_CHARS = 60;
const MAX_TERMS = 6;
const MAX_RESULTS = 50;
const RATE_LIMIT = 30;
const STOP_WORDS = new Set(["a", "and", "or", "not", "the", "for", "with", "of"]);
const ALIASES = new Map([["tambura", "tanpura"], ["peti", "harmonium"], ["baja", "harmonium"], ["surmandal", "swarmandal"]]);
const TEXT_SCORE = "bm25(products_fts, 10.0, 6.0, 1.0)";
const RANK = `${TEXT_SCORE} - p.boost`;

const db = new DatabaseSync(":memory:");
db.exec(`
  CREATE TABLE products (id INTEGER PRIMARY KEY, name TEXT NOT NULL, hindi TEXT NOT NULL, details TEXT NOT NULL, price INTEGER NOT NULL, in_stock INTEGER NOT NULL, boost REAL NOT NULL);
  CREATE TABLE outbox (seq INTEGER PRIMARY KEY, product_id INTEGER NOT NULL);
  CREATE TRIGGER products_outbox AFTER INSERT ON products BEGIN INSERT INTO outbox (product_id) VALUES (new.id); END;
  CREATE VIRTUAL TABLE products_fts USING fts5(name, hindi, details, tokenize = 'porter unicode61', prefix = '2 3');
`);

const addProduct = db.prepare("INSERT INTO products VALUES (?, ?, ?, ?, ?, ?, ?)");
[
  [101, "Tanpura Male 4 Strings", "तानपुरा", "Miraj gourd tanpura in toon wood for male voices", 28000, 1, 1.5],
  [102, "Tanpura Female 4 Strings", "तानपुरा", "Smaller gourd tuned for female voices", 26500, 1, 1.2],
  [103, "Tanpura Student Size", "तानपुरा", "Light body for daily practice", 14500, 0, 0.8],
  [104, "Sitar Concert Full Size", "सितार", "Toon wood sitar with two gourds and 7 main strings", 42000, 1, 0.6],
  [105, "Sitar Student", "सितार", "Beginner sitar with a single gourd", 14500, 1, 1.0],
  [106, "Sitar Strings Set", "सितार तार", "Steel and brass strings for one sitar", 650, 1, 1.3],
  [107, "Mizrab Pack of 3", "मिज़राब", "Wire plectrum worn on the finger", 180, 1, 0.9],
  [108, "Harmonium 3.5 Octave Scale Changer", "हारमोनियम", "Nine stopper harmonium with a scale changer", 18000, 1, 1.4],
  [109, "Harmonium Portable 2.5 Octave", "हारमोनियम", "Folding body for travel and teaching", 8500, 1, 0.7],
  [110, "Tabla Set Brass Bayan", "तबला", "Sheesham dayan with a brass bayan", 9800, 1, 1.1],
  [111, "Tabla Ring Pair", "तबला गद्दी", "Cushion rings that hold the drums steady", 600, 1, 0.4],
  [112, "Ghungroo Pair 100 Bells", "घुंघरू", "Brass bells on cotton pads for dance", 1200, 1, 0.8],
  [113, "Swarmandal 21 Strings", "स्वरमंडल", "Zither played along with vocal music", 6800, 1, 0.3],
  [114, "Tanpura Cover Padded", "", "Padded cover with a shoulder strap", 2200, 1, 0.3],
].forEach((row) => addProduct.run(...row));

const vocab = new Set();
const latinWords = (text) => text.toLowerCase().match(/[a-z]+/g) ?? [];
function syncIndex() {
  const jobs = db.prepare("SELECT seq, product_id FROM outbox ORDER BY seq").all();
  for (const job of jobs) {
    const p = db.prepare("SELECT * FROM products WHERE id = ?").get(job.product_id);
    db.prepare("INSERT INTO products_fts (rowid, name, hindi, details) VALUES (?, ?, ?, ?)").run(p.id, p.name, p.hindi, p.details);
    latinWords(`${p.name} ${p.details}`).forEach((w) => vocab.add(w));
    db.prepare("DELETE FROM outbox WHERE seq = ?").run(job.seq);
  }
  return jobs.length;
}
syncIndex();

const hinglish = (w) => w.replace(/aa/g, "a").replace(/ee/g, "i").replace(/oo/g, "u").replace(/w/g, "v").replace(/z/g, "j").replace(/ph/g, "f").replace(/(.)\1+/g, "$1");
function distance(a, b) {
  let prev = Array.from({ length: b.length + 1 }, (_, j) => j);
  for (let i = 1; i <= a.length; i++) {
    const cur = [i];
    for (let j = 1; j <= b.length; j++) cur[j] = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
    prev = cur;
  }
  return prev[b.length];
}
const typoBudget = (w) => (w.length >= 8 ? 2 : w.length >= 5 ? 1 : 0);
const quote = (t) => `"${t}"`;
const indexHas = (t) => db.prepare("SELECT count(*) AS n FROM products_fts WHERE products_fts MATCH ?").get(quote(t)).n > 0;

function understand(term) {
  if (!/^[a-z]+$/.test(term) || indexHas(term)) return { word: term };
  const key = hinglish(term);
  if (ALIASES.has(key)) return { word: ALIASES.get(key), why: "synonym" };
  const best = [...vocab]
    .map((w) => ({ w, d: distance(key, hinglish(w)) }))
    .filter((c) => c.d <= typoBudget(key))
    .sort((a, b) => a.d - b.d || a.w.localeCompare(b.w))[0];
  return best ? { word: best.w, why: best.d === 0 ? "spelling" : "typo" } : { word: term };
}

class ApiError extends Error {
  constructor(status, code, message) {
    super(message);
    this.status = status;
    this.code = code;
  }
}
const fail = (status, code, message) => {
  throw new ApiError(status, code, message);
};

function readQuery(raw) {
  const q = raw.trim().replace(/\s+/g, " ");
  if (q.length < MIN_CHARS) fail(400, "query_too_short", `q needs at least ${MIN_CHARS} characters`);
  if (q.length > MAX_CHARS) fail(400, "query_too_long", `q takes at most ${MAX_CHARS} characters`);
  const terms = (q.toLowerCase().match(/[\p{L}\p{M}\p{N}]+/gu) ?? []).filter((t) => !STOP_WORDS.has(t));
  if (!terms.length) fail(400, "query_empty", "q has no searchable words");
  if (terms.length > MAX_TERMS) fail(400, "query_too_long", `q takes at most ${MAX_TERMS} words`);
  return { q, terms };
}

const escapeHtml = (s) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
const markHtml = (s) => escapeHtml(s).replaceAll("\u0002", "<mark>").replaceAll("\u0003", "</mark>");
const searchLog = [];
const searchesThisMinute = new Map();

function search(params) {
  const where = [];
  const values = [];
  const meta = { sort: "id" };
  let match = null;
  for (const [key, raw] of params) {
    if (key === "q" || key === "limit" || key === "offset") continue;
    if (key === "price[lte]" && /^\d+$/.test(raw)) where.push("p.price <= ?"), values.push(Number(raw));
    else if (key === "in_stock" && (raw === "true" || raw === "false")) where.push("p.in_stock = ?"), values.push(raw === "true" ? 1 : 0);
    else fail(400, "invalid_filter", `unknown or bad filter ${key}. Allowed: price[lte], in_stock`);
  }
  if (params.has("q")) {
    const { q, terms } = readQuery(params.get("q"));
    const read = terms.map(understand);
    match = read.map((r) => quote(r.word)).join(" ");
    Object.assign(meta, { q, searched_for: read.map((r) => r.word).join(" "), sort: "relevance" });
    meta.changes = read.flatMap((r, i) => (r.why ? [`${terms[i]} → ${r.word} (${r.why})`] : []));
    where.unshift("products_fts MATCH ?");
    values.unshift(match);
  }
  const limit = Math.min(Number(params.get("limit") ?? 3), 10);
  const offset = Number(params.get("offset") ?? 0);
  if (offset + limit > MAX_RESULTS) fail(400, "search_too_deep", `search pages stop at ${MAX_RESULTS} results. Add words or filters`);
  const from = match ? "products_fts JOIN products p ON p.id = products_fts.rowid" : "products p";
  const cols = match ? `highlight(products_fts, 0, char(2), char(3)) AS marked, ${RANK} AS score` : "p.name AS marked, NULL AS score";
  const filter = where.length ? `WHERE ${where.join(" AND ")}` : "";
  const total = db.prepare(`SELECT count(*) AS n FROM ${from} ${filter}`).get(...values).n;
  const rows = db.prepare(`SELECT p.id, p.price, p.in_stock, ${cols} FROM ${from} ${filter} ORDER BY ${match ? "score, p.id" : "p.id"} LIMIT ? OFFSET ?`).all(...values, limit, offset);
  if (match) searchLog.push({ q: meta.q.toLowerCase(), total });
  const data = rows.map((r) => ({ id: r.id, name_html: markHtml(r.marked), price: r.price, in_stock: r.in_stock === 1, score: r.score === null ? null : Number((-r.score).toFixed(2)) }));
  return { data, meta: { ...meta, total, next_offset: offset + limit < total ? offset + limit : null } };
}

function suggest(params) {
  const { terms } = readQuery(params.get("q") ?? "");
  const match = `{name hindi} : (${terms.map((t, i) => (i === terms.length - 1 ? `${quote(t)}*` : quote(t))).join(" ")})`;
  const rows = db.prepare(`SELECT p.name FROM products_fts JOIN products p ON p.id = products_fts.rowid WHERE products_fts MATCH ? ORDER BY ${RANK}, p.id LIMIT 5`).all(match);
  return { data: rows.map((r) => r.name) };
}

const server = createServer((req, res) => {
  const url = new URL(req.url, "http://localhost");
  const send = (status, body, headers = {}) => {
    res.writeHead(status, { "Content-Type": "application/json; charset=utf-8", ...headers });
    res.end(JSON.stringify(body));
  };
  const client = req.headers["x-client-id"] ?? "anonymous";
  const count = (searchesThisMinute.get(client) ?? 0) + 1;
  searchesThisMinute.set(client, count);
  if (count > RATE_LIMIT) return send(429, { error: { code: "rate_limited", message: `at most ${RATE_LIMIT} searches a minute` } }, { "Retry-After": "60" });
  try {
    if (url.pathname === "/products") return send(200, search(url.searchParams));
    if (url.pathname === "/products/suggest") return send(200, suggest(url.searchParams));
    return send(404, { error: { code: "not_found", message: "no such path" } });
  } catch (err) {
    if (err instanceof ApiError) return send(err.status, { error: { code: err.code, message: err.message } });
    throw err;
  }
});

await new Promise((resolve) => server.listen(0, resolve));
const base = `http://localhost:${server.address().port}`;
const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;

async function show(path, client = "shop_14") {
  console.log(`GET ${path}`);
  const res = await fetch(base + path, { headers: { "X-Client-Id": client } });
  const body = await res.json();
  if (res.status !== 200) return console.log(`  ${res.status} ${body.error.code}: ${body.error.message}`);
  if (!body.meta) return console.log(`  200 ${body.data.join(" | ")}`);
  const m = body.meta;
  const read = m.searched_for && m.searched_for !== m.q.toLowerCase() ? `  searched for "${m.searched_for}"` : "";
  console.log(`  200 total=${m.total} sort=${m.sort}${read}${m.changes?.length ? `  [${m.changes.join(", ")}]` : ""}`);
  for (const r of body.data) console.log(`  ${r.id}  ${r.score === null ? "" : `${r.score.toFixed(2).padStart(5)}  `}${r.name_html}  ${rupees(r.price)}${r.in_stock ? "" : "  out of stock"}`);
  if (m.next_offset !== null) console.log(`  next_offset=${m.next_offset}`);
}

console.log("1. LIKE versus the full text index");
const likeRows = db.prepare("SELECT name FROM products WHERE name LIKE ? ORDER BY id");
const ftsRows = db.prepare(`SELECT name FROM products_fts WHERE products_fts MATCH ? ORDER BY ${TEXT_SCORE}`);
const listOf = (names) => `${names.length} ${names.length === 1 ? "row" : "rows"}${names.length ? `  ${names.join(" | ")}` : ""}`;
for (const word of ["ring", "covers", "tampura"]) {
  console.log(word);
  console.log(`  LIKE '%${word}%'  ${listOf(likeRows.all(`%${word}%`).map((r) => r.name))}`);
  console.log(`  MATCH "${word}"  ${listOf(ftsRows.all(quote(word)).map((r) => r.name))}`);
}
console.log(`plan for LIKE   ${db.prepare("EXPLAIN QUERY PLAN SELECT id FROM products WHERE name LIKE '%ring%'").get().detail}`);
console.log(`plan for MATCH  ${db.prepare("EXPLAIN QUERY PLAN SELECT rowid FROM products_fts WHERE products_fts MATCH 'ring'").get().detail}`);

console.log("\n2. Ranking tanpura by text alone and with a popularity boost");
for (const [label, order] of [["text score only", TEXT_SCORE], ["text score plus boost", RANK]]) {
  console.log(label);
  const rows = db.prepare(`SELECT p.id, p.name, -(${order}) AS s FROM products_fts JOIN products p ON p.id = products_fts.rowid WHERE products_fts MATCH '"tanpura"' ORDER BY ${order}, p.id`).all();
  for (const r of rows) console.log(`  ${r.id}  ${r.s.toFixed(2)}  ${r.name}`);
}

console.log("\n3. One search box for many spellings");
for (const q of ["tampura", "taanpura", "tamboora", "peti", "ghunghru", "mijrab", "तानपुरा", "sitar+strings", "sarangi", "veena"]) {
  await show(`/products?q=${q}&limit=${q.includes("+") ? 2 : 1}`);
}

console.log("\n4. Search with filters and pages");
await show("/products?q=tanpura&price[lte]=27000&in_stock=true&limit=1");
await show("/products?q=tanpura&price[lte]=27000&in_stock=true&limit=1&offset=1");
await show("/products?q=tanpura&colour=brown");
await show("/products?q=tanpura&limit=5&offset=48");
await show("/products?in_stock=false");

console.log("\n5. Autocomplete and guards");
await show("/products/suggest?q=s");
await show("/products/suggest?q=ta");
await show("/products/suggest?q=sitar+st");
try {
  db.prepare("SELECT rowid FROM products_fts WHERE products_fts MATCH ?").all('tabla"');
} catch (err) {
  console.log(`raw MATCH 'tabla"' fails with: ${err.message}`);
}
await show('/products?q=tabla"&limit=1');
await show("/products?q=a");
const statuses = [];
for (let i = 0; i < 35; i++) statuses.push((await fetch(`${base}/products/suggest?q=si`, { headers: { "X-Client-Id": "bot_9" } })).status);
console.log(`bot_9 sent 35 suggest calls: ${statuses.filter((s) => s === 200).length} got 200 and ${statuses.filter((s) => s === 429).length} got 429 with Retry-After 60`);

console.log("\n6. The search index lags behind the database");
addProduct.run(115, "Sarangi Handmade", "सारंगी", "Bowed instrument carved from one block of toon wood", 32000, 1, 0.0);
console.log(`products table has ${db.prepare("SELECT count(*) AS n FROM products").get().n} rows and ${db.prepare("SELECT count(*) AS n FROM outbox").get().n} change waits in the outbox`);
await show("/products?q=sarangi");
console.log(`index sync copied ${syncIndex()} change`);
await show("/products?q=sarangi");

console.log("\n7. Zero result queries from the search log");
const zero = searchLog.filter((s) => s.total === 0);
console.log(`searches ${searchLog.length}  with zero results ${zero.length} (${Math.round((zero.length / searchLog.length) * 100)}%)`);
const counts = new Map();
for (const s of zero) counts.set(s.q, (counts.get(s.q) ?? 0) + 1);
for (const [q, n] of [...counts].sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))) console.log(`  ${q.padEnd(10)}${n}`);

server.close();
```

Save the file as searching.mjs and run `node searching.mjs` in a terminal.

```plaintext
1. LIKE versus the full text index
ring
  LIKE '%ring%'  5 rows  Tanpura Male 4 Strings | Tanpura Female 4 Strings | Sitar Strings Set | Tabla Ring Pair | Swarmandal 21 Strings
  MATCH "ring"  1 row  Tabla Ring Pair
covers
  LIKE '%covers%'  0 rows
  MATCH "covers"  1 row  Tanpura Cover Padded
tampura
  LIKE '%tampura%'  0 rows
  MATCH "tampura"  0 rows
plan for LIKE   SCAN products
plan for MATCH  SCAN products_fts VIRTUAL TABLE INDEX 0:M3

2. Ranking tanpura by text alone and with a popularity boost
text score only
  114  1.71  Tanpura Cover Padded
  103  1.69  Tanpura Student Size
  102  1.67  Tanpura Female 4 Strings
  101  1.66  Tanpura Male 4 Strings
text score plus boost
  101  3.16  Tanpura Male 4 Strings
  102  2.87  Tanpura Female 4 Strings
  103  2.49  Tanpura Student Size
  114  2.01  Tanpura Cover Padded

3. One search box for many spellings
GET /products?q=tampura&limit=1
  200 total=4 sort=relevance  searched for "tanpura"  [tampura → tanpura (typo)]
  101   3.16  <mark>Tanpura</mark> Male 4 Strings  ₹28,000
  next_offset=1
GET /products?q=taanpura&limit=1
  200 total=4 sort=relevance  searched for "tanpura"  [taanpura → tanpura (spelling)]
  101   3.16  <mark>Tanpura</mark> Male 4 Strings  ₹28,000
  next_offset=1
GET /products?q=tamboora&limit=1
  200 total=4 sort=relevance  searched for "tanpura"  [tamboora → tanpura (synonym)]
  101   3.16  <mark>Tanpura</mark> Male 4 Strings  ₹28,000
  next_offset=1
GET /products?q=peti&limit=1
  200 total=2 sort=relevance  searched for "harmonium"  [peti → harmonium (synonym)]
  108   4.53  <mark>Harmonium</mark> 3.5 Octave Scale Changer  ₹18,000
  next_offset=1
GET /products?q=ghunghru&limit=1
  200 total=1 sort=relevance  searched for "ghungroo"  [ghunghru → ghungroo (typo)]
  112   5.13  <mark>Ghungroo</mark> Pair 100 Bells  ₹1,200
GET /products?q=mijrab&limit=1
  200 total=1 sort=relevance  searched for "mizrab"  [mijrab → mizrab (spelling)]
  107   5.20  <mark>Mizrab</mark> Pack of 3  ₹180
GET /products?q=तानपुरा&limit=1
  200 total=3 sort=relevance
  101   3.63  Tanpura Male 4 Strings  ₹28,000
  next_offset=1
GET /products?q=sitar+strings&limit=2
  200 total=2 sort=relevance
  106   4.71  <mark>Sitar</mark> <mark>Strings</mark> Set  ₹650
  104   3.40  <mark>Sitar</mark> Concert Full Size  ₹42,000
GET /products?q=sarangi&limit=1
  200 total=0 sort=relevance
GET /products?q=veena&limit=1
  200 total=0 sort=relevance

4. Search with filters and pages
GET /products?q=tanpura&price[lte]=27000&in_stock=true&limit=1
  200 total=2 sort=relevance
  102   2.87  <mark>Tanpura</mark> Female 4 Strings  ₹26,500
  next_offset=1
GET /products?q=tanpura&price[lte]=27000&in_stock=true&limit=1&offset=1
  200 total=2 sort=relevance
  114   2.01  <mark>Tanpura</mark> Cover Padded  ₹2,200
GET /products?q=tanpura&colour=brown
  400 invalid_filter: unknown or bad filter colour. Allowed: price[lte], in_stock
GET /products?q=tanpura&limit=5&offset=48
  400 search_too_deep: search pages stop at 50 results. Add words or filters
GET /products?in_stock=false
  200 total=1 sort=id
  103  Tanpura Student Size  ₹14,500  out of stock

5. Autocomplete and guards
GET /products/suggest?q=s
  400 query_too_short: q needs at least 2 characters
GET /products/suggest?q=ta
  200 Tanpura Male 4 Strings | Tanpura Female 4 Strings | Tabla Set Brass Bayan | Tanpura Student Size | Tabla Ring Pair
GET /products/suggest?q=sitar+st
  200 Sitar Strings Set | Sitar Student
raw MATCH 'tabla"' fails with: unterminated string
GET /products?q=tabla"&limit=1
  200 total=2 sort=relevance  searched for "tabla"
  110   4.31  <mark>Tabla</mark> Set Brass Bayan  ₹9,800
  next_offset=1
GET /products?q=a
  400 query_too_short: q needs at least 2 characters
bot_9 sent 35 suggest calls: 30 got 200 and 5 got 429 with Retry-After 60

6. The search index lags behind the database
products table has 15 rows and 1 change waits in the outbox
GET /products?q=sarangi
  200 total=0 sort=relevance
index sync copied 1 change
GET /products?q=sarangi
  200 total=1 sort=relevance
  115   4.44  <mark>Sarangi</mark> Handmade  ₹32,000

7. Zero result queries from the search log
searches 15  with zero results 3 (20%)
  sarangi   2
  veena     1
```

Here is what each part of the code does.

1. **The tables.** products holds the truth and a trigger fills the outbox. products_fts is the stemmed index.
2. **syncIndex.** Acts as the indexer and copies waiting changes.
3. **understand.** Keeps known words or tries synonyms and Hinglish rules and typos.
4. **search.** Runs one MATCH with the filters and orders by text score plus boost.
5. **suggest.** A prefix search on names. Each client gets 30 calls before a 429.

Notice that LIKE found five rows for ring and the index one. Text score alone put the cover first and sarangi stayed hidden until the sync ran.

Try these changes yourself.

1. Add a `sort=price` option that overrides relevance and keeps id as the tiebreaker.
2. Remove the boost from RANK and run the tanpura searches again.
3. Log every correction and print the most common ones as synonym candidates.

---

## 16. Common Mistakes

These come from treating search like a filter.

- Using LIKE with a leading wildcard.
- Passing raw user text to MATCH or to_tsquery.
- Ordering search results by id when q is present.
- Writing to the database and the engine from the handler instead of an outbox.
- Reading stock or price from the search index.
- Highlighting with unescaped HTML.
- Allowing one letter queries with no rate limit.

---

## 17. Interview Questions

Search questions mix API design with databases.

| Question | Short Answer |
|---|---|
| How is search different from filtering? | Filters match exact values. Search matches free text with typos and ranks by score. |
| Why not use LIKE with wildcards? | A leading wildcard skips normal indexes. It also misses typos and cannot rank. |
| What is an inverted index? | A map from each word to the rows that contain it. |
| When would you add a search engine? | For typo tolerance and facets at scale or to offload the main database. |
| How do you keep the index in sync? | An outbox or change data capture feeds an indexer. Fresh reads go to the database. |
| How would you handle Hinglish queries? | Index both names and normalise spellings. Add synonyms and typo tolerance. |
| How do you page search results? | Offset with a depth cap because scores move. |

---

## 18. Quick Revision

Here is the whole lesson in a few lines.

- Filters are exact while search is fuzzy and ranked.
- LIKE with a leading wildcard scans every row and misses typos.
- Start with database full text search and add an engine when needed.
- An engine copy lags so fresh reads go to the database.
- Rank by score and handle typos and prefixes and Hinglish.
- Escape highlights and guard length and rate and depth.

The next lesson **Dynamic Query Parameters** turns search and filters and sorting into one safe query builder.
