# Dynamic Query Parameters

*API Design › Pagination & Filtering*

Source: https://algorithmxlr8.io/api-design/dynamic-query-parameters

By now a list endpoint takes filters and a sort and a search box and a page size and a cursor. Parse all that by hand in nine endpoints and you get nine parsers that slowly drift apart. **Dynamic query parameters** means one generic layer that turns any allowed mix of these parameters into a single parameterised query. Each resource only declares what it allows.

![Client parameters become a query object checked against the parts config. An index check and timed SQL follow and the page returns with asked fields and includes](../images/dynamic-query-parameters/overview.png)

*Six steps from any query string to one safe query.*

This lesson builds the config and a parser that checks everything before the database. It covers placeholders and sparse fieldsets and includes without N plus 1. Then come cost guards and OpenAPI from the same config and a GraphQL comparison. A story from a foundry town in Punjab and a review checklist close it.

---

## 1. Understanding the Words

These terms appear throughout the lesson.

- **Query layer:** One shared module that turns the query string of any list into rows.
- **Resource config:** Plain data per resource that lists its fields and operators and sorts and includes and limits.
- **Sparse fieldset:** A parameter such as `fields=id,name,price` that asks for only some fields.
- **Include:** A parameter that embeds related resources in the response. Stripe calls it expand.
- **N plus 1:** One query for the list and then one more for each row.
- **Query shape:** The equality filters and sort of a request. It decides which index can serve it.
- **Statement timeout:** A database setting that cancels a query running past a limit.

> 💡 **Think of It Like This**
> 
> Think about a busy tailor near the bus stand. His order book has a printed page for each garment such as collar styles for shirts and neck shapes for blouses.
> 
> He checks your page before any cloth is cut and hands back every mistake at once. In the wedding season he takes five garments per order. Ask for only the kurta and you get only the kurta. Matching lining comes on request but only for garments in this order. Embroidery on every piece by Friday is refused because it would hold up every machine. His sample booklet comes from the same pages.
> 
> **The order book is the query layer and each page is a resource config. The printed choices are the allowed fields and operators and sorts. Checking before cutting is validation before the database. Five garments is the page size cap. Only the kurta is a sparse fieldset and the lining is a capped include. Refusing the embroidery is a cost guard. The booklet is OpenAPI built from the configs.**

---

## 2. Why One Layer Instead of Nine Parsers

The last four lessons each added rules for one kind of parameter. Copying those rules into every endpoint is where things go wrong.

| Concern | Parsing in Every Endpoint | One Query Layer |
|---|---|---|
| Unknown names | Some endpoints reject them and some ignore them | Always rejected with the full list of problems |
| SQL safety | Each endpoint must remember placeholders | Columns come from the config and values from placeholders |
| A new guard | Added in nine places or forgotten | Added once for every list |
| Docs | Written by hand and out of date | Built from the config |

Each endpoint then owns only what it allows. A new list becomes a config and a short route.

---

## 3. The Resource Config

The config is plain data with no SQL logic in it. Everything else reads from it.

```js
const PARTS = {
  table: "parts",
  fields: {
    id: { column: "id", type: "integer" },
    name: { column: "name", type: "string" },
    category: { column: "category", type: "string", values: ["disc", "tine", "gear", "blade"], ops: ["eq"] },
    material: { column: "material", type: "string", values: ["boron_steel", "spring_steel", "cast_iron", "mild_steel", "ductile_iron"], ops: ["eq"] },
    price: { column: "price_inr", type: "integer", ops: ["gte", "lte"], sort: true },
    weight_kg: { column: "weight_kg", type: "integer", ops: ["gte", "lte"], sort: true },
    stock: { column: "stock_qty", type: "integer", ops: ["gte"] },
    foundry_id: { column: "foundry_id", type: "integer", ops: ["eq"] },
    listed_at: { column: "listed_at", type: "string", sort: true },
  },
  search: "search",
  includes: {
    foundry: { table: "foundries", from: "foundry_id", to: "id", columns: ["id", "name", "town"] },
    reviews: { table: "reviews", from: "id", to: "part_id", columns: ["stars", "dealer"], perRow: 2 },
  },
  indexes: [["listed_at"], ["category", "listed_at"], ["category", "price"], ["category", "weight_kg"], ["foundry_id", "listed_at"]],
  defaults: { sort: "-listed_at", fields: ["id", "name", "price", "stock"], limit: 20 },
  limits: { page: 100, filters: 6, includes: 2 },
};
```

- **fields** maps public names to columns. A field without `ops` can be selected but not filtered.
- **indexes** lists the shapes the database serves fast while **defaults** and **limits** set the sort and page size and caps.
- **Hidden columns stay out.** `cost_inr` sits in the table but not in the config so no parameter reaches it.

![The parts config feeds the parser and the SQL builder and the OpenAPI parameters and the contract tests. Only the SQL builder talks to the database](../images/dynamic-query-parameters/config.png)

*One source of truth for code and docs and tests.*

> **Golden Rule**
> 
> The config is the contract. A column missing from it is out of reach for every parameter.

---

## 4. Parse and Validate Before the Database

The layer reads the whole query string into a query object first. No SQL is built until every part passes.

1. Reject repeated keys such as two `category` values.
2. Split each key such as `price[lte]` into a field and an operator and look both up.
3. Read each value by its type so enums match exactly and numbers are numbers.
4. Check the reserved names `q` and `sort` and `fields` and `include` and `limit` and `cursor`.
5. Collect every problem instead of stopping at the first one.

A good request becomes plain data.

```json
{
  "filters": [
    { "field": "category", "column": "category", "op": "eq", "value": "disc" },
    { "field": "price", "column": "price_inr", "op": "lte", "value": 900 }
  ],
  "sort": { "field": "price", "column": "price_inr", "desc": false },
  "fields": ["id", "name", "price"],
  "include": [],
  "limit": 3
}
```

A bad request gets a single 400 that lists every problem and the database is never called.

```json
{
  "error": {
    "code": "invalid_query",
    "details": [
      "unknown filter \"colour\". Allowed: category, material, price, weight_kg, stock, foundry_id",
      "price does not support [like]",
      "unknown field \"cost_price\" in fields",
      "limit must be 1 to 100"
    ]
  }
}
```

---

## 5. From Query Object to Parameterised SQL

The SQL builder walks the query object and never sees the raw query string.

```plaintext
GET /parts?category=disc&price[lte]=900&sort=price&fields=id,name,price&limit=3

SELECT id, name, price_inr FROM parts
WHERE category = $1 AND price_inr <= $2
ORDER BY price_inr ASC, id ASC
LIMIT $3
params ["disc", 900, 4]
```

- **Columns** come from the config and values become placeholders.
- **Scope comes first.** The tenant condition from the login goes in before client filters.
- **The id** joins every ORDER BY as the tiebreaker.
- **Extra columns** such as the sort column and `foundry_id` are selected for the cursor and includes.
- **The cursor** becomes a row comparison such as `(price_inr, id) > ($3, $4)`.

---

## 6. Sparse Fieldsets

Most screens need three or four of the nine fields on a part. `fields` lets each client name the ones it wants.

```plaintext
GET /parts?category=gear&limit=5&fields=id,name,price

{"data":[{"id":898,"name":"Thresher Gear 26 teeth","price":1026}, ...]}
```

- Each name must be in the config so `fields=cost_price` is rejected instead of selected.
- The id always comes back and each resource has default fields.
- JSON:API spells it per type as `fields[parts]=name,price` so included resources can be trimmed too.

In the demo five gears cost 1,667 bytes with every field and both includes. Three fields cut that to 405 bytes.

---

## 7. Include Related Resources Without N Plus 1

A dealer screen wants each part with its foundry and two recent reviews through `include=foundry,reviews`.

A simple loader runs one query per part for each relation. Twenty parts with two includes cost 41 queries. Collect the keys from the page and load each relation once instead.

![A loop per row runs 41 queries for 20 parts with two relations. Batched includes run 3 queries and cap reviews at 2 per part](../images/dynamic-query-parameters/n-plus-1.png)

*The query count grows with relations and not with rows.*

```sql
SELECT part_id, stars, dealer FROM (
  SELECT part_id, stars, dealer,
         ROW_NUMBER() OVER (PARTITION BY part_id ORDER BY created_at DESC) AS n
  FROM reviews
  WHERE part_id = ANY($1)
) r
WHERE n <= 2;
```

- **One level deep.** `include=foundry.owner` is refused.
- **Two includes** per request at most.
- **A cap per row** for one to many relations. Full review lists belong to their own paged endpoint.

- **Stripe expand**: `expand[]=customer` swaps an id for the full object. Nested paths use dots and stop at four levels.
- **JSON:API include**: `include=author` puts related resources in a top level `included` array so each appears once.

---

## 8. Guard Against Expensive Queries

A flexible list is also a flexible way to hurt the database. Each guard closes one door.

| Guard | Parts Value | Answer When Broken |
|---|---|---|
| Filters per request | 6 | 400 invalid_query |
| Page size | 20 by default and 100 at most | 400 invalid_query |
| Includes | 2 at one level | 400 invalid_query |
| Query shape | Must match a declared index | 400 query_not_indexed |
| Statement timeout | 2 seconds | 503 query_timeout |

The shape check matters most. A request passes when a declared index starts with its equality filters and ends with its sort field. Other filters run on the rows that index returns. So `category=disc&sort=-weight_kg` uses `(category, weight_kg)` while `material=cast_iron&sort=-weight_kg` is refused with the list of indexed shapes.

A filter that matches one row in a lakh still walks the whole index so a timeout backs up the shape rule.

```sql
BEGIN;
SET LOCAL statement_timeout = '2s';
SELECT id, name, price_inr FROM parts WHERE material = $1 AND price_inr >= $2
ORDER BY listed_at DESC, id DESC LIMIT $3;
COMMIT;
```

MySQL has the `MAX_EXECUTION_TIME` hint for the same job. Log each timeout with its shape. A test that runs EXPLAIN on every declared shape can fail the build on a full table scan.

![Config failures get 400 invalid_query and shapes without an index get 400 query_not_indexed. Slow SQL gets 503 query_timeout and the rest get 200](../images/dynamic-query-parameters/guards.png)

*Three gates stand between a query string and the page.*

> **Golden Rule**
> 
> Ship a filter or sort only together with the index that serves it.

---

## 9. OpenAPI From the Same Config

Hand written docs drift the day someone adds a filter. Build the parameter list from the config instead.

```plaintext
paths:
  /parts:
    get:
      parameters:
        - name: category
          in: query
          style: form
          explode: false
          schema:
            type: array
            items: { type: string, enum: [disc, tine, gear, blade] }
        - name: price[gte]
          in: query
          schema: { type: integer, minimum: 0 }
        - name: sort
          in: query
          schema:
            type: string
            enum: [price, -price, weight_kg, -weight_kg, listed_at, -listed_at]
            default: -listed_at
        - name: limit
          in: query
          schema: { type: integer, minimum: 1, maximum: 100, default: 20 }
```

Comma lists become arrays with `style: form` and `explode: false`. Sorts become an enum and the page size gets a maximum. A contract test sends every documented parameter with an example value and expects success. An undocumented name must fail. Module 12 covers OpenAPI in full.

---

## 10. How This Compares With GraphQL

GraphQL meets the same need from another angle.

| Need | Query Layer on REST | GraphQL |
|---|---|---|
| Choosing fields | `fields=id,name` | A selection set |
| Related data | `include` one level deep | Nested selections at any depth |
| Caching | Plain GET URLs a CDN can cache | Mostly POST unless queries are persisted |
| N plus 1 | One batched query per include | DataLoader batching per field |
| Cost control | Shapes and caps in the config | Depth and complexity limits |

Pick the query layer when lists dominate and HTTP caching matters. GraphQL suits many clients that want very different nested shapes and gets its own lesson in Module 11.

---

## 11. A Real Story: Nine Parsers and a Leaked Cost Price

Batala in Gurdaspur district of Punjab has been a foundry town for generations. Its workshops cast harrow discs and thresher gears for farm machines across north India.

A startup there lets 310 workshops list 4 lakh parts for 2,400 tractor dealers. Founder Amanpreet Kahlon grew up keeping accounts in her father's foundry. Developer Taranjit Cheema built nine list endpoints in a year and each had its own copied parser.

- **The leaked margin.** The orders list passed `fields` straight into SELECT. `fields=cost_price` showed dealers what workshops paid for metal.
- **The promised sort.** The docs showed `sort=-price` on quotes but the parser ignored it. A dealer chain's ERP took the first quote as the cheapest and overpaid ₹3.8 lakh in a month.
- **The heavy sync.** That ERP pulled 500 parts with two includes every 15 minutes. Each page ran 1,001 queries and returned 14 MB.
- **The slow sort.** A partner sorted by weight with a material filter and no index. Each call scanned for 8 seconds in the morning rush.

> 💡 **Step by Step**
> 
> - Taranjit wrote one query layer and turned each endpoint into a config of about 30 lines.
> - Unknown names and operators came back in one error that listed them all.
> - Fields and sorts and filters took only config names so cost price had no way in.
> - Includes became batched queries with caps and pages stopped at 100.
> - Configs declared their index shapes and a 2 second timeout caught the rest.
> - OpenAPI came from the configs with a contract test in the build.

![Before nine parsers drifted and dealers saw cost price. ERP pages ran 1,001 queries and a weight sort scanned for 8 seconds. After one layer serves nine configs and ERP pages run 3 queries. Cost price and unindexed shapes are refused](../images/dynamic-query-parameters/story.png)

*Five problems with one root cause.*

The partner added a category filter and the weight sort now takes 30 ms. Amanpreet now asks one thing of every new list. It ships as a config with an index behind each shape.

---

## 12. Build a Query Layer in Node.js

This demo runs one query layer for parts and foundries. Its fake database walks the chosen index at a fixed 2 ms per row.

The code needs Node.js 18 or newer and uses no packages.

```js
import { createServer } from "node:http";

const TIMEOUT_MS = 1000;
const MS_PER_ROW = 2;
const RESERVED = ["q", "sort", "fields", "include", "limit", "cursor"];
const OPS = { eq: "=", gte: ">=", lte: "<=" };

const CATEGORIES = ["disc", "tine", "gear", "blade"];
const MATERIALS = ["boron_steel", "spring_steel", "cast_iron", "mild_steel", "ductile_iron"];
const TOWNS = ["Batala", "Qadian", "Dhariwal"];

const RESOURCES = {
  parts: {
    table: "parts",
    fields: {
      id: { column: "id", type: "integer" },
      name: { column: "name", type: "string" },
      category: { column: "category", type: "string", values: CATEGORIES, ops: ["eq"] },
      material: { column: "material", type: "string", values: MATERIALS, ops: ["eq"] },
      price: { column: "price_inr", type: "integer", ops: ["gte", "lte"], sort: true },
      weight_kg: { column: "weight_kg", type: "integer", ops: ["gte", "lte"], sort: true },
      stock: { column: "stock_qty", type: "integer", ops: ["gte"] },
      foundry_id: { column: "foundry_id", type: "integer", ops: ["eq"] },
      listed_at: { column: "listed_at", type: "string", sort: true },
    },
    search: "search",
    includes: {
      foundry: { table: "foundries", from: "foundry_id", to: "id", columns: ["id", "name", "town"] },
      reviews: { table: "reviews", from: "id", to: "part_id", columns: ["stars", "dealer"], perRow: 2 },
    },
    indexes: [["listed_at"], ["category", "listed_at"], ["category", "price"], ["category", "weight_kg"], ["foundry_id", "listed_at"]],
    defaults: { sort: "-listed_at", fields: ["id", "name", "price", "stock"], limit: 20 },
    limits: { page: 100, filters: 6, includes: 2 },
  },
  foundries: {
    table: "foundries",
    fields: {
      id: { column: "id", type: "integer" },
      name: { column: "name", type: "string", sort: true },
      town: { column: "town", type: "string", values: TOWNS, ops: ["eq"] },
      rating: { column: "rating", type: "number", ops: ["gte"], sort: true },
    },
    includes: {},
    indexes: [["name"], ["town", "name"], ["rating"]],
    defaults: { sort: "name", fields: ["id", "name", "town", "rating"], limit: 20 },
    limits: { page: 50, filters: 3, includes: 0 },
  },
};

const UNITS = { disc: "Harrow Disc|inch", tine: "Cultivator Tine|mm", gear: "Thresher Gear|teeth", blade: "Rotavator Blade|mm" };
const TABLES = {
  foundries: ["Majha Castings", "Doaba Forge", "Beas Agro Works", "Ravi Implements", "Sutlej Discs", "Kartar Engineering"].map((name, i) => (
    { id: i + 1, name, town: TOWNS[i % 3], rating: [4.6, 4.1, 4.8, 3.9, 4.4, 4.2][i] }
  )),
  parts: Array.from({ length: 900 }, (_, i) => {
    const id = i + 1;
    const category = CATEGORIES[id % 4];
    const [label, unit] = UNITS[category].split("|");
    return {
      id, category, name: `${label} ${18 + 2 * (Math.floor(id / 4) % 5)} ${unit}`, material: MATERIALS[id % 5],
      price_inr: 200 + ((id * 37) % 1800), cost_inr: 150 + ((id * 29) % 1200), weight_kg: 2 + ((id * 13) % 60),
      stock_qty: (id * 11) % 400, foundry_id: 1 + (id % 6), listed_at: new Date(Date.UTC(2026, 0, 1) + id * 3600000).toISOString().slice(0, 16),
    };
  }),
  reviews: Array.from({ length: 1800 }, (_, i) => ({ id: i + 1, part_id: 1 + (i % 900), stars: 3 + (i % 3), dealer: `dealer_${10 + (i % 37)}` })).reverse(),
};

class QueryError extends Error {
  constructor(status, code, details) {
    super(code);
    Object.assign(this, { status, code, details });
  }
}

const has = (obj, key) => Object.hasOwn(obj, key);
const quote = (s) => JSON.stringify(s.slice(0, 30));
const makeCursor = (s, k) => Buffer.from(JSON.stringify({ s, k })).toString("base64url");

function readValue(name, spec, raw, bad) {
  if (spec.type === "integer" && !/^\d{1,9}$/.test(raw)) return bad(`${name} must be a whole number`);
  if (spec.type === "number" && !/^\d(\.\d)?$/.test(raw)) return bad(`${name} must be a number like 4.5`);
  if (spec.values && !spec.values.includes(raw)) return bad(`${name} must be one of ${spec.values.join(", ")}`);
  return spec.type === "string" ? raw : Number(raw);
}

function parseQuery(cfg, params) {
  const errors = [];
  const bad = (message) => {
    errors.push(message);
    return null;
  };
  const keys = [...params.keys()];
  const filterNames = Object.keys(cfg.fields).filter((f) => cfg.fields[f].ops);
  const sortNames = Object.keys(cfg.fields).filter((f) => cfg.fields[f].sort);
  const filters = [];
  for (const key of new Set(keys)) {
    if (keys.indexOf(key) !== keys.lastIndexOf(key)) bad(`${quote(key)} appears twice`);
    if (RESERVED.includes(key)) continue;
    const m = /^([a-z_]+)(?:\[([a-z]+)\])?$/.exec(key);
    const spec = m && has(cfg.fields, m[1]) ? cfg.fields[m[1]] : null;
    if (!spec?.ops) {
      bad(`unknown filter ${quote(key)}. Allowed: ${filterNames.join(", ")}`);
      continue;
    }
    const [, name, op = "eq"] = m;
    if (!spec.ops.includes(op)) {
      bad(`${name} does not support [${op}]`);
      continue;
    }
    const list = params.get(key).split(",");
    if (list.length > (op === "eq" ? 20 : 1)) {
      bad(`${key} takes ${op === "eq" ? "at most 20 values" : "one value"}`);
      continue;
    }
    const values = list.map((v) => readValue(name, spec, v, bad));
    if (values.includes(null)) continue;
    filters.push({ field: name, column: spec.column, op: values.length > 1 ? "in" : op, value: values.length > 1 ? values : values[0] });
  }
  if (filters.length > cfg.limits.filters) bad(`at most ${cfg.limits.filters} filters per request`);

  const sortText = params.get("sort") ?? cfg.defaults.sort;
  const sortName = sortText.replace(/^-/, "");
  if (!sortNames.includes(sortName)) bad(`cannot sort by ${quote(sortName)}. Allowed: ${sortNames.join(", ")}`);
  const sort = { field: sortName, column: cfg.fields[sortName]?.column, desc: sortText.startsWith("-") };

  const fields = params.has("fields") ? params.get("fields").split(",") : cfg.defaults.fields;
  for (const f of fields) if (!has(cfg.fields, f)) bad(`unknown field ${quote(f)} in fields`);

  const include = params.has("include") ? params.get("include").split(",") : [];
  for (const name of include) {
    if (name.includes(".")) bad(`include ${quote(name)} goes too deep. One level only`);
    else if (!has(cfg.includes, name)) bad(`cannot include ${quote(name)}. Allowed: ${Object.keys(cfg.includes).join(", ") || "nothing"}`);
  }
  if (cfg.limits.includes && include.length > cfg.limits.includes) bad(`at most ${cfg.limits.includes} includes per request`);

  const limitText = params.get("limit") ?? String(cfg.defaults.limit);
  const limit = /^\d{1,4}$/.test(limitText) ? Number(limitText) : 0;
  if (limit < 1 || limit > cfg.limits.page) bad(`limit must be 1 to ${cfg.limits.page}`);

  const q = params.get("q");
  if (q !== null && !cfg.search) bad("q is not supported on this list");
  else if (q !== null && (q.length < 2 || q.length > 60)) bad("q must be 2 to 60 characters");

  let after = null;
  if (params.has("cursor")) {
    try {
      after = JSON.parse(Buffer.from(params.get("cursor"), "base64url").toString("utf8"));
    } catch {
      after = null;
    }
    if (!Array.isArray(after?.k) || after.s !== sortText) bad("cursor does not belong to this sort");
  }

  if (errors.length) throw new QueryError(400, "invalid_query", errors);
  return { filters, sort, sortText, fields, include, limit, q, after };
}

function pickIndex(cfg, query) {
  const eq = new Set(query.filters.filter((f) => f.op === "eq" || f.op === "in").map((f) => f.field));
  const fits = cfg.indexes.filter((idx) => idx.at(-1) === query.sort.field && idx.slice(0, -1).every((c) => eq.has(c)));
  if (fits.length) return fits.sort((a, b) => b.length - a.length)[0];
  throw new QueryError(400, "query_not_indexed", [
    `no index for filters [${[...eq].join(", ")}] with sort ${query.sort.field}`,
    `indexed shapes: ${cfg.indexes.map((i) => i.join("+")).join(", ")}`,
  ]);
}

function toSql(cfg, query) {
  const params = [];
  const ph = (value) => {
    params.push(value);
    return `$${params.length}`;
  };
  const where = query.filters.map((f) => (f.op === "in" ? `${f.column} = ANY(${ph(f.value)})` : `${f.column} ${OPS[f.op]} ${ph(f.value)}`));
  if (query.q) where.push(`${cfg.search} @@ websearch_to_tsquery('english', ${ph(query.q)})`);
  const dir = query.sort.desc ? "DESC" : "ASC";
  if (query.after) where.push(`(${query.sort.column}, id) ${query.sort.desc ? "<" : ">"} (${ph(query.after.k[0])}, ${ph(query.after.k[1])})`);
  const columns = [...new Set(["id", ...query.fields.map((f) => cfg.fields[f].column), query.sort.column, ...query.include.map((i) => cfg.includes[i].from)])];
  const sql = `SELECT ${columns.join(", ")} FROM ${cfg.table}${where.length ? ` WHERE ${where.join(" AND ")}` : ""} ORDER BY ${query.sort.column} ${dir}, id ${dir} LIMIT ${ph(query.limit + 1)}`;
  return { sql, params };
}

const TESTS = { eq: (a, b) => a === b, in: (a, b) => b.includes(a), gte: (a, b) => a >= b, lte: (a, b) => a <= b };

function runQuery(cfg, query, index) {
  const col = query.sort.column;
  const cmp = (a, b) => (a[col] < b[col] ? -1 : a[col] > b[col] ? 1 : a.id - b.id) * (query.sort.desc ? -1 : 1);
  const lead = index.slice(0, -1);
  const seek = query.filters.filter((f) => lead.includes(f.field));
  const rest = query.filters.filter((f) => !lead.includes(f.field));
  const words = query.q ? query.q.toLowerCase().split(" ") : [];
  const start = query.after && { [col]: query.after.k[0], id: query.after.k[1] };
  const walk = TABLES[cfg.table].filter((r) => seek.every((f) => TESTS[f.op](r[f.column], f.value)) && (!start || cmp(r, start) > 0)).sort(cmp);
  const rows = [];
  let read = 0;
  for (const row of walk) {
    if (rows.length > query.limit) break;
    read++;
    if (read * MS_PER_ROW > TIMEOUT_MS) throw new QueryError(503, "query_timeout", [`cancelled after ${TIMEOUT_MS} ms with ${read} rows read. Add a category or foundry_id filter`]);
    const name = row.name?.toLowerCase().split(" ") ?? [];
    if (rest.every((f) => TESTS[f.op](row[f.column], f.value)) && words.every((w) => name.includes(w))) rows.push(row);
  }
  return { rows, read };
}

function loadIncludes(cfg, query, rows, log) {
  for (const name of query.include) {
    const inc = cfg.includes[name];
    const keys = [...new Set(rows.map((r) => r[inc.from]))];
    log.push(`SELECT ${[inc.to, ...inc.columns].filter((c, i, a) => a.indexOf(c) === i).join(", ")} FROM ${inc.table} WHERE ${inc.to} = ANY($1)  ${JSON.stringify(keys)}`);
    const found = TABLES[inc.table].filter((x) => keys.includes(x[inc.to]));
    for (const r of rows) {
      const mine = found.filter((x) => x[inc.to] === r[inc.from]).map((x) => Object.fromEntries(inc.columns.map((c) => [c, x[c]])));
      r[`_${name}`] = inc.perRow ? mine.slice(0, inc.perRow) : mine[0] ?? null;
    }
  }
}

function list(cfg, params) {
  const query = parseQuery(cfg, params);
  const index = pickIndex(cfg, query);
  const { sql, params: values } = toSql(cfg, query);
  console.log(`  index (${index.join(", ")})`);
  console.log(`  SQL ${sql}`);
  console.log(`  params ${JSON.stringify(values)}`);
  const { rows, read } = runQuery(cfg, query, index);
  const page = rows.slice(0, query.limit).map((r) => ({ ...r }));
  const log = [];
  loadIncludes(cfg, query, page, log);
  for (const line of log) console.log(`  SQL ${line}`);
  console.log(`  ${log.length ? `${1 + log.length} queries` : "1 query"}  ${read} rows read  ${read * MS_PER_ROW} ms`);
  const data = page.map((r) => {
    const out = { id: r.id };
    for (const f of query.fields) out[f] = r[cfg.fields[f].column];
    for (const i of query.include) out[i] = r[`_${i}`];
    return out;
  });
  const last = page.at(-1);
  const more = rows.length > query.limit;
  return { data, meta: { sort: query.sortText, limit: query.limit, next_cursor: more ? makeCursor(query.sortText, [last[query.sort.column], last.id]) : null } };
}

const server = createServer((req, res) => {
  const url = new URL(req.url, "http://localhost");
  const name = url.pathname.slice(1);
  const send = (status, body) => {
    res.writeHead(status, { "Content-Type": "application/json" });
    res.end(JSON.stringify(body));
  };
  if (!has(RESOURCES, name)) return send(404, { error: { code: "not_found", details: [] } });
  try {
    return send(200, list(RESOURCES[name], url.searchParams));
  } catch (err) {
    if (!(err instanceof QueryError)) throw err;
    return send(err.status, { error: { code: err.code, details: err.details } });
  }
});

await new Promise((resolve) => server.listen(0, resolve));
const base = `http://localhost:${server.address().port}`;

async function show(path, { rows = 3, bytes = false } = {}) {
  console.log(`GET ${path}`);
  const res = await fetch(base + path);
  const text = await res.text();
  const body = JSON.parse(text);
  if (res.status !== 200) {
    console.log(`  ${res.status} ${body.error.code}`);
    for (const d of body.error.details) console.log(`    ${d}`);
    return body;
  }
  console.log(`  200 rows=${body.data.length}${bytes ? `  body ${Buffer.byteLength(text).toLocaleString("en-IN")} bytes` : ""}`);
  for (const r of body.data.slice(0, rows)) console.log(`  ${JSON.stringify(r)}`);
  return body;
}

console.log("1. One config turns query strings into SQL");
const first = await show("/parts?category=disc&price[lte]=900&sort=price&fields=id,name,price&limit=3");
console.log(`  next_cursor ${first.meta.next_cursor}`);
await show(`/parts?category=disc&price[lte]=900&sort=price&fields=id,name,price&limit=3&cursor=${first.meta.next_cursor}`, { rows: 1 });
await show("/parts?material=boron_steel,spring_steel&stock[gte]=300&q=tine&limit=2");

console.log("\n2. Every parameter is checked before the database");
await show("/parts?colour=red&price[like]=9&sort=cost&fields=name,cost_price&include=foundry.owner&limit=500");
await show("/parts?category=disc&category=gear");

console.log("\n3. Sparse fieldsets and includes");
const all = "id,name,category,material,price,weight_kg,stock,foundry_id,listed_at";
await show(`/parts?category=gear&limit=5&fields=${all}&include=foundry,reviews`, { rows: 1, bytes: true });
console.log("  a loop per row would run 1 + 5 x 2 = 11 queries");
await show("/parts?category=gear&limit=5&fields=id,name,price", { rows: 0, bytes: true });

console.log("\n4. Guards against expensive queries");
await show("/parts?material=cast_iron&sort=-weight_kg");
await show("/parts?category=disc&material=cast_iron&sort=-weight_kg&fields=id,name,weight_kg&limit=2");
await show("/parts?material=cast_iron&price[gte]=1990");
await show("/parts?category=disc&material=mild_steel&price[gte]=300&price[lte]=900&weight_kg[gte]=10&weight_kg[lte]=40&stock[gte]=5");

console.log("\n5. The same layer serves foundries");
await show("/foundries?town=Batala&sort=-rating");
await show("/foundries?include=parts&q=forge");

console.log("\n6. OpenAPI parameters built from the same config");
function openApiParams(cfg) {
  const out = [];
  const csv = (items, extra = {}) => ({ style: "form", explode: false, schema: { type: "array", ...extra, items: { type: "string", enum: items } } });
  for (const [name, spec] of Object.entries(cfg.fields)) {
    for (const op of spec.ops ?? []) {
      const one = spec.values ? { type: "string", enum: spec.values } : { type: spec.type, minimum: 0 };
      out.push(op === "eq" && spec.values ? { name, in: "query", ...csv(spec.values) } : { name: op === "eq" ? name : `${name}[${op}]`, in: "query", schema: one });
    }
  }
  if (cfg.search) out.push({ name: "q", in: "query", schema: { type: "string", minLength: 2, maxLength: 60 } });
  const sorts = Object.keys(cfg.fields).filter((f) => cfg.fields[f].sort).flatMap((f) => [f, `-${f}`]);
  out.push({ name: "sort", in: "query", schema: { type: "string", enum: sorts, default: cfg.defaults.sort } });
  out.push({ name: "fields", in: "query", ...csv(Object.keys(cfg.fields)) });
  if (cfg.limits.includes) out.push({ name: "include", in: "query", ...csv(Object.keys(cfg.includes), { maxItems: cfg.limits.includes }) });
  out.push({ name: "limit", in: "query", schema: { type: "integer", minimum: 1, maximum: cfg.limits.page, default: cfg.defaults.limit } });
  out.push({ name: "cursor", in: "query", schema: { type: "string" } });
  return out;
}
const docs = openApiParams(RESOURCES.parts);
console.log(`parts has ${docs.length} query parameters: ${docs.map((d) => d.name).join(" ")}`);
for (const name of ["category", "price[gte]", "sort", "limit"]) console.log(JSON.stringify(docs.find((d) => d.name === name)));
const example = (d) => {
  if (d.name === "cursor") return makeCursor(RESOURCES.parts.defaults.sort, ["2026-01-01T00:00", 1]);
  const s = d.schema.items ?? d.schema;
  return s.enum?.[0] ?? (s.type === "integer" ? String(s.minimum) : "tine");
};
const clean = docs.filter((d) => {
  try {
    parseQuery(RESOURCES.parts, new URLSearchParams([[d.name, example(d)]]));
    return true;
  } catch {
    return false;
  }
});
console.log(`contract test: ${clean.length} of ${docs.length} documented parameters parse with their example value`);
try {
  parseQuery(RESOURCES.parts, new URLSearchParams("colour=red"));
} catch (err) {
  console.log(`contract test: undocumented colour gets ${err.status} ${err.code}`);
}

server.close();
```

Save the file as query_layer.mjs and run `node query_layer.mjs` in a terminal.

```plaintext
1. One config turns query strings into SQL
GET /parts?category=disc&price[lte]=900&sort=price&fields=id,name,price&limit=3
  index (category, price)
  SQL SELECT id, name, price_inr FROM parts WHERE category = $1 AND price_inr <= $2 ORDER BY price_inr ASC, id ASC LIMIT $3
  params ["disc",900,4]
  1 query  4 rows read  8 ms
  200 rows=3
  {"id":292,"name":"Harrow Disc 24 inch","price":204}
  {"id":584,"name":"Harrow Disc 20 inch","price":208}
  {"id":876,"name":"Harrow Disc 26 inch","price":212}
  next_cursor eyJzIjoicHJpY2UiLCJrIjpbMjEyLDg3Nl19
GET /parts?category=disc&price[lte]=900&sort=price&fields=id,name,price&limit=3&cursor=eyJzIjoicHJpY2UiLCJrIjpbMjEyLDg3Nl19
  index (category, price)
  SQL SELECT id, name, price_inr FROM parts WHERE category = $1 AND price_inr <= $2 AND (price_inr, id) > ($3, $4) ORDER BY price_inr ASC, id ASC LIMIT $5
  params ["disc",900,212,876,4]
  1 query  4 rows read  8 ms
  200 rows=3
  {"id":244,"name":"Harrow Disc 20 inch","price":228}
GET /parts?material=boron_steel,spring_steel&stock[gte]=300&q=tine&limit=2
  index (listed_at)
  SQL SELECT id, name, price_inr, stock_qty, listed_at FROM parts WHERE material = ANY($1) AND stock_qty >= $2 AND search @@ websearch_to_tsquery('english', $3) ORDER BY listed_at DESC, id DESC LIMIT $4
  params [["boron_steel","spring_steel"],300,"tine",3]
  1 query  176 rows read  352 ms
  200 rows=2
  {"id":865,"name":"Cultivator Tine 20 mm","price":1605,"stock":315}
  {"id":761,"name":"Cultivator Tine 18 mm","price":1357,"stock":371}

2. Every parameter is checked before the database
GET /parts?colour=red&price[like]=9&sort=cost&fields=name,cost_price&include=foundry.owner&limit=500
  400 invalid_query
    unknown filter "colour". Allowed: category, material, price, weight_kg, stock, foundry_id
    price does not support [like]
    cannot sort by "cost". Allowed: price, weight_kg, listed_at
    unknown field "cost_price" in fields
    include "foundry.owner" goes too deep. One level only
    limit must be 1 to 100
GET /parts?category=disc&category=gear
  400 invalid_query
    "category" appears twice

3. Sparse fieldsets and includes
GET /parts?category=gear&limit=5&fields=id,name,category,material,price,weight_kg,stock,foundry_id,listed_at&include=foundry,reviews
  index (category, listed_at)
  SQL SELECT id, name, category, material, price_inr, weight_kg, stock_qty, foundry_id, listed_at FROM parts WHERE category = $1 ORDER BY listed_at DESC, id DESC LIMIT $2
  params ["gear",6]
  SQL SELECT id, name, town FROM foundries WHERE id = ANY($1)  [5,1,3]
  SQL SELECT part_id, stars, dealer FROM reviews WHERE part_id = ANY($1)  [898,894,890,886,882]
  3 queries  6 rows read  12 ms
  200 rows=5  body 1,667 bytes
  {"id":898,"name":"Thresher Gear 26 teeth","category":"gear","material":"mild_steel","price":1026,"weight_kg":36,"stock":278,"foundry_id":5,"listed_at":"2026-02-07T10:00","foundry":{"id":5,"name":"Sutlej Discs","town":"Qadian"},"reviews":[{"stars":3,"dealer":"dealer_31"},{"stars":3,"dealer":"dealer_19"}]}
  a loop per row would run 1 + 5 x 2 = 11 queries
GET /parts?category=gear&limit=5&fields=id,name,price
  index (category, listed_at)
  SQL SELECT id, name, price_inr, listed_at FROM parts WHERE category = $1 ORDER BY listed_at DESC, id DESC LIMIT $2
  params ["gear",6]
  1 query  6 rows read  12 ms
  200 rows=5  body 405 bytes

4. Guards against expensive queries
GET /parts?material=cast_iron&sort=-weight_kg
  400 query_not_indexed
    no index for filters [material] with sort weight_kg
    indexed shapes: listed_at, category+listed_at, category+price, category+weight_kg, foundry_id+listed_at
GET /parts?category=disc&material=cast_iron&sort=-weight_kg&fields=id,name,weight_kg&limit=2
  index (category, weight_kg)
  SQL SELECT id, name, weight_kg FROM parts WHERE category = $1 AND material = $2 ORDER BY weight_kg DESC, id DESC LIMIT $3
  params ["disc","cast_iron",3]
  1 query  3 rows read  6 ms
  200 rows=2
  {"id":872,"name":"Harrow Disc 24 inch","weight_kg":58}
  {"id":812,"name":"Harrow Disc 24 inch","weight_kg":58}
GET /parts?material=cast_iron&price[gte]=1990
  index (listed_at)
  SQL SELECT id, name, price_inr, stock_qty, listed_at FROM parts WHERE material = $1 AND price_inr >= $2 ORDER BY listed_at DESC, id DESC LIMIT $3
  params ["cast_iron",1990,21]
  503 query_timeout
    cancelled after 1000 ms with 501 rows read. Add a category or foundry_id filter
GET /parts?category=disc&material=mild_steel&price[gte]=300&price[lte]=900&weight_kg[gte]=10&weight_kg[lte]=40&stock[gte]=5
  400 invalid_query
    at most 6 filters per request

5. The same layer serves foundries
GET /foundries?town=Batala&sort=-rating
  index (rating)
  SQL SELECT id, name, town, rating FROM foundries WHERE town = $1 ORDER BY rating DESC, id DESC LIMIT $2
  params ["Batala",21]
  1 query  6 rows read  12 ms
  200 rows=2
  {"id":1,"name":"Majha Castings","town":"Batala","rating":4.6}
  {"id":4,"name":"Ravi Implements","town":"Batala","rating":3.9}
GET /foundries?include=parts&q=forge
  400 invalid_query
    cannot include "parts". Allowed: nothing
    q is not supported on this list

6. OpenAPI parameters built from the same config
parts has 14 query parameters: category material price[gte] price[lte] weight_kg[gte] weight_kg[lte] stock[gte] foundry_id q sort fields include limit cursor
{"name":"category","in":"query","style":"form","explode":false,"schema":{"type":"array","items":{"type":"string","enum":["disc","tine","gear","blade"]}}}
{"name":"price[gte]","in":"query","schema":{"type":"integer","minimum":0}}
{"name":"sort","in":"query","schema":{"type":"string","enum":["price","-price","weight_kg","-weight_kg","listed_at","-listed_at"],"default":"-listed_at"}}
{"name":"limit","in":"query","schema":{"type":"integer","minimum":1,"maximum":100,"default":20}}
contract test: 14 of 14 documented parameters parse with their example value
contract test: undocumented colour gets 400 invalid_query
```

Here is what each part of the code does.

1. **RESOURCES.** The two configs. Nothing else knows a column name.
2. **parseQuery.** Builds the query object and collects every problem.
3. **pickIndex.** Finds a declared index for the shape or refuses the request.
4. **toSql.** Writes SQL with placeholders plus the cursor condition.
5. **runQuery.** Walks rows in index order and cancels past 1000 ms.
6. **loadIncludes.** Runs one ANY query per relation.
7. **openApiParams.** Builds the docs that the contract test checks.

Notice that the bad request listed six problems and touched no data. Includes took 3 queries instead of 11. The cast iron request passed the shape check but timed out after 501 rows. Foundries reused every line with another config.

Try these changes yourself.

1. Add `["material", "weight_kg"]` to the parts indexes and send the blocked request again.
2. Support `fields[foundry]=name` so includes take their own sparse fieldset.
3. Add a dealer token and put its scope ahead of every client filter.

---

## 13. Review Checklist for Every List Endpoint

Run this list in code review before any list endpoint ships.

1. Every filter and sort and field and include comes from the config.
2. Unknown or repeated names come back together in one 400.
3. The login scope goes in before client filters.
4. Values travel as placeholders.
5. Every sort ends with a unique tiebreaker and the cursor carries its sort.
6. Page size and filter count and includes have caps.
7. Every allowed shape has an index and a statement timeout backs it up.
8. Internal columns never appear in the config.
9. OpenAPI comes from the config and a contract test runs in the build.

---

## 14. Common Mistakes

These come from treating query parameters as a quick add on.

- Copying parser code into each endpoint.
- Passing `fields` or `sort` names straight into SQL.
- Stopping at the first error so clients fix one problem per release.
- Loading includes in a loop over rows.
- Offering a sort or filter without its index.
- Writing parameter docs by hand.

---

## 15. Interview Questions

These questions test whether you can design list endpoints at scale.

| Question | Short Answer |
|---|---|
| How would you build filters and sorts and pages for twenty endpoints? | One query layer with a declarative config per resource. |
| Why parse into a query object before building SQL? | Every check runs on plain data so a bad request never reaches the database. |
| How do you stop SQL injection when clients pick fields and sorts? | Names are looked up in the config and values go in placeholders. |
| What can go wrong with sparse fieldsets? | Without an allow list they can expose internal columns. |
| How do you avoid N plus 1 with includes? | Load each relation once for the whole page with ANY and cap depth and rows. |
| How do you stop expensive list queries? | Caps on filters and page size plus indexed shapes and a statement timeout. |
| When would you choose GraphQL instead? | When many clients need very different nested shapes. |

---

## 16. Quick Revision

Here is the whole lesson in a few lines.

- One query layer serves every list and each resource declares a config.
- Everything is checked before the database and all problems return together.
- Sparse fieldsets trim payloads and batched includes avoid N plus 1.
- Caps and index shapes and a timeout guard the database.
- OpenAPI and contract tests come from the same config.

This completes Module 6. The next lesson **Basic Authentication** starts Module 7 with the simplest way an API learns who is calling.
