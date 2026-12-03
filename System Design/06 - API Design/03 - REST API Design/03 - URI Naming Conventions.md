# URI Naming Conventions

*API Design › REST API Design*

Source: https://algorithmxlr8.io/api-design/uri-naming-conventions

A URI is the first part of your API that a developer sees and the hardest part to change later. Clients copy it into code that runs for years. Good URIs read like a short sentence about your resources. Bad ones mix capitals and verbs and file names until nobody can guess the next endpoint. A few naming rules fix most of this before the first client calls you.

![Base URL api.carvings.in on its own host. Version v1 once near the start. Collection products as a lowercase plural noun. Item prd_7Hq2Lx as a stable id. Query category_id equals 7 as a filter](../images/uri-naming-conventions/overview.png)

*Five parts of a clean URI and the rule for each one.*

This lesson covers the rules for clean URIs and where each value belongs. You will place the base path and version and encode special characters safely. You will see why URIs must stay stable and get a review checklist. A story from a wood carving marketplace in Saharanpur shows what one server move did to 42 resellers. Then you will run a route linter and a small API that follows every rule.

---

## 1. Understanding the Words

These terms come up whenever a team argues about URLs.

- **URI:** Uniform Resource Identifier. A string that names a resource. Most teams use URI and URL for the same thing.
- **Path:** The part after the host such as `/v1/products/prd_7Hq2Lx`. It names the resource.
- **Path parameter:** A segment of the path that changes per resource such as a product id.
- **Query parameter:** A name and value pair after the question mark.
- **Base URL:** The fixed start shared by every endpoint.
- **Percent encoding:** Writing a special character as a percent sign and two hex digits such as `%26` for an ampersand.
- **Canonical URI:** The one official spelling when several spellings reach the same resource.

> 💡 **Think of It Like This**
> 
> Think about directions in the old part of many Indian towns. Go past the Hanuman temple and take the lane after the tea stall and look for the green gate. When the tea stall shuts or the gate gets new paint the directions stop working.
> 
> A planned colony works another way. Every address follows one pattern such as Sector 9 House 214. A sector names a group of houses and the house number picks one. The address never says deliver because the job slip says that. Leaflets only for houses with a shop downstairs is a filter on top. Families come and go and House 214 stays.
> 
> **Landmark directions are messy URIs full of verbs and changing details. The colony pattern is a naming convention. A sector is a collection and the house number is an id in the path. The leaflet rule is a query parameter and the job slip is the HTTP method. A house number that outlives every owner is a stable URI.**

---

## 2. The Rules at a Glance

Most URI style guides agree on the same short list. Each rule below has a good and a bad example.

| Rule | Good | Bad |
|---|---|---|
| Plural noun for a collection | `/products` | `/productList` |
| An id picks one item | `/products/prd_7Hq2Lx` | `/product?id=4471` |
| Lowercase letters only | `/categories` | `/Categories` |
| Words joined by a hyphen character | `/price-lists` | `/price_lists` |
| Nouns and never verbs | `POST /orders` | `POST /createOrder` |
| No file extensions | `/categories` | `/categories.json` |
| No trailing slash | `/orders` | `/orders/` |
| One style for query names | `?category_id=7&sort=price` | `?CatID=7&sortBy=price` |

Some teams pick camel case or the `_` character and that works if it is used everywhere. Hyphens win in most public guides because people read them as spaces.

> **Golden Rule**
> 
> Write the URI rules down before the first route ships. A style that lives in one developer's head does not survive the third developer.

---

## 3. Plural Nouns and Ids

A collection and its items share one noun. The plural names the collection and an id after it picks one item.

```plaintext
GET /products                    every product
GET /products/prd_7Hq2Lx         one product
GET /products/prd_7Hq2Lx/stock   the stock of that product
GET /me                          the reseller who is logged in
```

Plural everywhere keeps the pattern easy to guess. A developer who knows `/orders` expects `/orders/{id}` without opening the docs. Mixing `/product/{id}` with `/orders/{id}` makes them check every route. Things that exist once such as the stock of a product or the caller stay singular.

Keep nesting shallow. The **Nested Resources** lesson covers how deep to go.

---

## 4. Lowercase Words With No Verbs or Extensions

The path is the part people type and read most. Small choices here decide whether clients guess right.

- **Lowercase only.** RFC 3986 treats the scheme and host as case insensitive but the path as case sensitive. So `/Products` and `/products` may be one resource on one server and two on another.
- **Words joined by a hyphen character.** Write `/shipping-rates` instead of `/shippingRates` or `/shipping_rates`. This style is known as kebab case and avoids capitals entirely.
- **No file extensions.** The `Accept` and `Content-Type` headers carry the format. An ending like `.php` leaks your stack and breaks the day you change it.
- **No trailing slash.** Treat `/orders/` as a typo for `/orders` on every route. Redirect it with 308 to keep the method and body or answer 404 everywhere.
- **No verbs.** The HTTP method is the verb so the path only names the thing.

```plaintext
Verbs in the path                 Method and noun
POST /createOrder                 POST /orders
GET  /getOrder?id=ord_7Kq2Mx      GET  /orders/ord_7Kq2Mx
POST /cancelOrder?id=ord_7Kq2Mx   POST /orders/ord_7Kq2Mx/cancellations
```

Cancelling becomes a resource as the last lesson showed. The full mapping of methods onto collections and items comes next.

---

## 5. Path Parameters or Query Parameters

Every value in a request needs a home. Ask whether it names a resource or shapes a view of one.

![Decision flow for one value. Picking one resource makes it a path parameter. Filtering or sorting or paging makes it a query parameter. Secrets and payloads go in a header or the body](../images/uri-naming-conventions/path-or-query.png)

*Identity goes in the path and options go in the query.*

| Value | Goes In | Example |
|---|---|---|
| Product id | Path | `/products/prd_7Hq2Lx` |
| Category filter | Query | `/products?category_id=7` |
| Sort order | Query | `/products?sort=price` |
| Search text | Query | `/products?q=jali` |
| API key or token | Header | `Authorization: Bearer ...` |

A quick test helps. If removing the value still leaves a valid list it belongs in the query. Module 6 covers filters and sorting and paging.

Query names need the same care as paths.

- Use one casing that matches the JSON fields. If the body says `category_id` the query says it too.
- Use one name for one idea on every endpoint. A `sort` on products and a `sort_by` on orders trips people up.
- Reject unknown names with 400. A typo like `categoryId` should fail loudly instead of returning every product.

---

## 6. The Base Path and the Version

Every endpoint starts with the same base. Decide it once.

- **Own Host**: Paths start right after api.carvings.in. The API can scale and cache apart from the website.
- **Shared Host**: The website and API share carvings.in so API paths start with /api. One load balancer rule routes that prefix.
- **Mixed**: Some routes sit under /api and others do not. Clients must remember which.

A version such as `/v1` usually sits right after the base and never in the middle of a path. Module 5 compares it with header and query versions.

---

## 7. Encoding Special Characters

Some characters have a job inside a URI. When they show up inside a value they must be percent encoded.

![Space becomes percent 20 or a plus sign. Ampersand becomes percent 26. Hash becomes percent 23 and slash becomes percent 2F. The rupee sign becomes three encoded bytes](../images/uri-naming-conventions/encoding.png)

*Each of these characters means something to the parser.*

Never build a URI by gluing strings together. Let the platform encode each part.

```js
const search = "rose & vine #4";
const sku = "SRE/TBL/22";

const query = new URLSearchParams({ q: search, sort: "price" });
const listUrl = `https://api.carvings.in/v1/products?${query}`;
const skuPath = `/v1/skus/${encodeURIComponent(sku)}`;
```

The query becomes `q=rose+%26+vine+%234&sort=price` and the path becomes `/v1/skus/SRE%2FTBL%2F22`.

- `encodeURIComponent` handles one value or one segment. Its cousin `encodeURI` leaves the slash and ampersand alone so it only suits a whole URI.
- `URLSearchParams` writes a space as a plus sign. That works in a query string but only `%20` means a space in a path.
- Decode once on the server. A `%2520` in your logs means a value was encoded twice.

---

## 8. Keeping URIs Stable

A URI is a promise. Clients store it in code and partner systems you will never see.

A W3C note from 1998 is titled Cool URIs don't change. Keep out of the path anything that might change.

- Technology such as `.php` or `/cgi-bin`.
- Server and team names such as `/mumbai-node2`.
- Names and titles. Put the id in the path and the name in the body.
- Status. Prefer `?status=pending` over `/pending-orders`.

When a URI must move anyway follow these steps.

1. Keep the old URI answering or redirect it with 308 so the method survives.
2. Log every call to it with the client that made it.
3. Tell each client and give them a date.
4. Switch it off only after the logs stay quiet for weeks.

> **Golden Rule**
> 
> Design every URI as if a partner will hard code it tomorrow. Someone will.

---

## 9. A Checklist for Reviewing URIs

Run this list on every new endpoint and on every pull request that adds routes.

1. Is every collection a plural noun in lowercase?
2. Does every item use an id that never changes?
3. Are words joined by a hyphen character with no capitals?
4. Is every verb in the method and none in the path?
5. Are file extensions and trailing slashes gone?
6. Is identity in the path and are options in the query?
7. Do query names share one casing with the JSON fields?
8. Does every route share one base path and one spot for the version?
9. Are values encoded by a library and decoded once?
10. Would the URI survive a new language or server or product name?

The demo below checks most of these with a short script.

---

## 10. A Real Story: The Server Move That Hid 3,100 Listings

Saharanpur in western Uttar Pradesh is known across India for hand carved wooden furniture.

Founder Nazia Kamal ran a startup there that sold pieces from 260 carving workshops to 42 showrooms and online resellers. Their systems synced stock every 15 minutes through an API that three freelancers had built over three years. Each named things his own way.

```plaintext
GET  /GetProducts.php?CatID=7
GET  /api/product_detail.php?productId=4471
GET  /Stock/Item/4471/
POST /orders/createOrder.php
GET  /api/v1/ShippingRates.json?PinCode=247001
```

The old Windows server ignored letter case in paths. So `/getproducts.php` and `/GETPRODUCTS.PHP` both worked and nobody noticed the mess.

Before the Diwali rush developer Kartik Chauhan moved the API to Node.js on Linux. He copied every route exactly as the old code spelled it. The next morning 27 of the 42 resellers got 404 errors. Their sync scripts read a failed stock call as zero stock and marked 3,100 listings out of stock. Kartik moved traffic back by evening but the day cost about ₹5.6 lakh in festival orders.

![Windows ignored letter case and Linux did not. Twenty seven of forty two resellers got 404 errors and 3,100 listings showed out of stock](../images/uri-naming-conventions/story.png)

*Paths that worked by accident failed the day the server changed.*

Nazia gave him three weeks to make sure it never happened again.

> 💡 **Step by Step**
> 
> - He wrote a one page URI rulebook based on the checklist above.
> - New routes went under `/v1` on `api.carvings.in` with opaque product ids.
> - Old paths were matched in any letter case and served by the new handlers with a `Content-Location` header.
> - Each call to an old path was logged with the reseller's key.
> - A linter checked every route against the rulebook on each build.
> - Old paths were switched off after six months and 30 quiet days in the logs.

Here is how the five old routes changed.

![Five old routes in red beside five clean routes in blue with no capitals or file endings or verbs](../images/uri-naming-conventions/before-after.png)

*Same data and same handlers with names a stranger could guess.*

All 42 resellers moved over in eleven weeks. A year later the team changed cloud providers and not one reseller saw a 404.

---

## 11. Lint and Serve Clean URIs in Node.js

This demo reviews the old Saharanpur routes with a linter. Then it runs a clean API with canonical redirects and old paths kept alive. It ends with encoding.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const VERBS = ["get", "fetch", "list", "create", "add", "update", "edit", "delete", "remove", "do", "make"];
const SNAKE = /^[a-z][a-z0-9]*(_[a-z0-9]+)*$/;

const lint = (route) => {
  const [, target] = route.split(" ");
  const [path, query = ""] = target.split("?");
  const found = [];
  const segments = path.split("/").slice(1);
  if (segments.length > 1 && segments.at(-1) === "") found.push("trailing slash");
  segments.forEach((seg, i) => {
    if (!seg || seg.startsWith("{")) return;
    const ext = seg.match(/\.([a-z]+)$/i);
    const words = seg.replace(/\.[a-z]+$/i, "").split(/(?=[A-Z])|[_-]/).map((w) => w.toLowerCase());
    if (/[A-Z]/.test(seg)) found.push(`uppercase letters in "${seg}"`);
    if (seg.includes("_")) found.push(`underscore in "${seg}"`);
    if (ext) found.push(`file extension .${ext[1]}`);
    if (VERBS.includes(words[0])) found.push(`verb "${words[0]}" in "${seg}"`);
    else if (segments[i + 1]?.startsWith("{") && !words.at(-1).endsWith("s")) found.push(`singular "${seg}" before an id`);
  });
  for (const name of new URLSearchParams(query).keys()) if (!SNAKE.test(name)) found.push(`query name "${name}" is not snake_case`);
  return found;
};

const review = (title, routes) => {
  console.log(title);
  let total = 0;
  for (const route of routes) {
    const found = lint(route);
    total += found.length;
    console.log(found.length ? route : `${route}   ok`);
    for (const f of found) console.log(`   ${f}`);
  }
  console.log(`Problems: ${total} in ${routes.length} routes`);
};

review("1. Reviewing the old routes", [
  "GET /GetProducts.php?CatID=7",
  "GET /api/product_detail.php?productId=4471",
  "GET /Stock/Item/{id}/",
  "POST /orders/createOrder.php",
  "GET /api/v1/ShippingRates.json?PinCode=247001",
]);

review("\n2. Reviewing the new routes", [
  "GET /v1/products?category_id=7&sort=price",
  "GET /v1/products/{id}",
  "GET /v1/products/{id}/stock",
  "POST /v1/orders",
  "GET /v1/shipping-rates?pin_code=247001",
]);

const products = [
  { id: "prd_7Hq2Lx", old: "4471", name: "Carved Sheesham Coffee Table", category_id: 7, price_inr: 18500, stock: 12 },
  { id: "prd_3Wc9Rn", old: "4486", name: "Jali Screen Rose & Vine #4", category_id: 7, price_inr: 26400, stock: 3 },
  { id: "prd_5Tb8Kd", old: "5108", name: "Mango Wood Wall Panel", category_id: 9, price_inr: 9800, stock: 20 },
];
const rates = { 247001: 300, 400001: 1450, 560001: 1650 };
const legacyLog = [];

const ROUTES = [
  ["/v1/products", (p, q) => {
    const unknown = [...q.keys()].find((k) => !["category_id", "q", "sort"].includes(k));
    if (unknown !== undefined) return [400, { error: `unknown query parameter [${unknown}]` }];
    let items = products.filter((x) => !q.has("category_id") || String(x.category_id) === q.get("category_id"));
    if (q.has("q")) items = items.filter((x) => x.name.toLowerCase().includes(q.get("q").toLowerCase()));
    if (q.get("sort") === "price") items = [...items].sort((a, b) => a.price_inr - b.price_inr);
    return [200, { filters: Object.fromEntries(q), count: items.length, items: items.map(({ id, name, price_inr }) => ({ id, name, price_inr })) }];
  }],
  ["/v1/products/{id}", (p) => {
    const x = products.find((item) => item.id === p.id);
    return x ? [200, { id: x.id, name: x.name, category_id: x.category_id, price_inr: x.price_inr }] : [404, { error: `no such product ${p.id}` }];
  }],
  ["/v1/products/{id}/stock", (p) => {
    const x = products.find((item) => item.id === p.id);
    return x ? [200, { product: x.id, in_stock: x.stock }] : [404, { error: `no such product ${p.id}` }];
  }],
  ["/v1/shipping-rates", (p, q) => {
    const pin = q.get("pin_code");
    return rates[pin] ? [200, { pin_code: pin, rate_inr: rates[pin] }] : [404, { error: `no rate for ${pin}` }];
  }],
];

const LEGACY = [
  [/^\/getproducts\.php$/i, (m, q) => `/v1/products?${new URLSearchParams({ category_id: q.get("catid") })}`],
  [/^\/stock\/item\/(\d+)\/?$/i, (m) => `/v1/products/${products.find((x) => x.old === m[1])?.id}/stock`],
];

const match = (path) => {
  const parts = path.split("/").filter(Boolean);
  for (const [pattern, run] of ROUTES) {
    const want = pattern.split("/").filter(Boolean);
    if (want.length !== parts.length) continue;
    const params = {};
    const ok = want.every((w, i) => {
      if (!w.startsWith("{")) return w === parts[i].toLowerCase();
      params[w.slice(1, -1)] = decodeURIComponent(parts[i]);
      return true;
    });
    if (ok) return { run, params, canonical: `/${want.map((w, i) => (w.startsWith("{") ? parts[i] : w)).join("/")}` };
  }
  return null;
};

const server = http.createServer((req, res) => {
  const send = (status, body, headers = {}) => {
    res.writeHead(status, { "Content-Type": "application/json", ...headers });
    res.end(body ? JSON.stringify(body) : "");
  };
  let url = new URL(req.url, "http://api.local");
  const headers = {};
  for (const [pattern, toNew] of LEGACY) {
    const m = url.pathname.match(pattern);
    if (!m) continue;
    const lower = new Map([...url.searchParams].map(([k, v]) => [k.toLowerCase(), v]));
    url = new URL(toNew(m, lower), url);
    headers["Content-Location"] = url.pathname + url.search;
    legacyLog.push(req.url);
    break;
  }
  const hit = match(url.pathname);
  if (!hit) return send(404, { error: "no such resource" });
  if (hit.canonical !== url.pathname) return send(308, null, { Location: hit.canonical + url.search });
  const [status, body] = hit.run(hit.params, url.searchParams);
  send(status, body, headers);
});

await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
const base = `http://127.0.0.1:${server.address().port}`;

const call = async (path, quiet = false) => {
  const res = await fetch(base + path, { redirect: "manual" });
  const text = await res.text();
  const loc = res.headers.get("location");
  const cloc = res.headers.get("content-location");
  console.log(`GET ${path} -> ${res.status}${loc ? ` Location ${loc}` : ""}${cloc ? ` Content-Location ${cloc}` : ""}`);
  if (text && !quiet) console.log(`   ${text}`);
  return text;
};

console.log("\n3. Calling the new API");
await call("/v1/products?category_id=7&sort=price");
await call("/v1/products/prd_7Hq2Lx");
await call("/v1/products/prd_7Hq2Lx/stock");
await call("/v1/shipping-rates?pin_code=560001");
await call("/v1/Products/prd_7Hq2Lx/");
await call("/v1/products/prd_7Hq2Lx.json");
await call("/v1/products?categoryId=7");

console.log("\n4. Old paths still answer");
const fresh = await (await fetch(`${base}/v1/products?category_id=7`)).text();
const a = await call("/GetProducts.php?CatID=7", true);
const b = await call("/getproducts.php?catid=7", true);
await call("/STOCK/ITEM/4471/");
console.log(`Same body as the new URI: ${a === fresh && b === fresh}`);
console.log(`Old path calls logged: ${legacyLog.length}`);

console.log("\n5. Encoding special characters");
const search = "rose & vine #4";
console.log(`Search text: ${search}`);
await call(`/v1/products?q=${search}`);
await call(`/v1/products?${new URLSearchParams({ q: search })}`);
console.log(`encodeURIComponent("SRE/TBL/22") = ${encodeURIComponent("SRE/TBL/22")}`);
console.log(`encodeURI("SRE/TBL/22") = ${encodeURI("SRE/TBL/22")}`);
console.log(`encodeURIComponent("under ₹20000") = ${encodeURIComponent("under ₹20000")}`);

server.close();
server.closeAllConnections?.();
```

Save the file as uri_rules.mjs and run `node uri_rules.mjs` in a terminal.

```plaintext
1. Reviewing the old routes
GET /GetProducts.php?CatID=7
   uppercase letters in "GetProducts.php"
   file extension .php
   verb "get" in "GetProducts.php"
   query name "CatID" is not snake_case
GET /api/product_detail.php?productId=4471
   underscore in "product_detail.php"
   file extension .php
   query name "productId" is not snake_case
GET /Stock/Item/{id}/
   trailing slash
   uppercase letters in "Stock"
   uppercase letters in "Item"
   singular "Item" before an id
POST /orders/createOrder.php
   uppercase letters in "createOrder.php"
   file extension .php
   verb "create" in "createOrder.php"
GET /api/v1/ShippingRates.json?PinCode=247001
   uppercase letters in "ShippingRates.json"
   file extension .json
   query name "PinCode" is not snake_case
Problems: 17 in 5 routes

2. Reviewing the new routes
GET /v1/products?category_id=7&sort=price   ok
GET /v1/products/{id}   ok
GET /v1/products/{id}/stock   ok
POST /v1/orders   ok
GET /v1/shipping-rates?pin_code=247001   ok
Problems: 0 in 5 routes

3. Calling the new API
GET /v1/products?category_id=7&sort=price -> 200
   {"filters":{"category_id":"7","sort":"price"},"count":2,"items":[{"id":"prd_7Hq2Lx","name":"Carved Sheesham Coffee Table","price_inr":18500},{"id":"prd_3Wc9Rn","name":"Jali Screen Rose & Vine #4","price_inr":26400}]}
GET /v1/products/prd_7Hq2Lx -> 200
   {"id":"prd_7Hq2Lx","name":"Carved Sheesham Coffee Table","category_id":7,"price_inr":18500}
GET /v1/products/prd_7Hq2Lx/stock -> 200
   {"product":"prd_7Hq2Lx","in_stock":12}
GET /v1/shipping-rates?pin_code=560001 -> 200
   {"pin_code":"560001","rate_inr":1650}
GET /v1/Products/prd_7Hq2Lx/ -> 308 Location /v1/products/prd_7Hq2Lx
GET /v1/products/prd_7Hq2Lx.json -> 404
   {"error":"no such product prd_7Hq2Lx.json"}
GET /v1/products?categoryId=7 -> 400
   {"error":"unknown query parameter [categoryId]"}

4. Old paths still answer
GET /GetProducts.php?CatID=7 -> 200 Content-Location /v1/products?category_id=7
GET /getproducts.php?catid=7 -> 200 Content-Location /v1/products?category_id=7
GET /STOCK/ITEM/4471/ -> 200 Content-Location /v1/products/prd_7Hq2Lx/stock
   {"product":"prd_7Hq2Lx","in_stock":12}
Same body as the new URI: true
Old path calls logged: 3

5. Encoding special characters
Search text: rose & vine #4
GET /v1/products?q=rose & vine #4 -> 400
   {"error":"unknown query parameter [ vine ]"}
GET /v1/products?q=rose+%26+vine+%234 -> 200
   {"filters":{"q":"rose & vine #4"},"count":1,"items":[{"id":"prd_3Wc9Rn","name":"Jali Screen Rose & Vine #4","price_inr":26400}]}
encodeURIComponent("SRE/TBL/22") = SRE%2FTBL%2F22
encodeURI("SRE/TBL/22") = SRE/TBL/22
encodeURIComponent("under ₹20000") = under%20%E2%82%B920000
```

Here is what each part of the code does.

1. **lint and review.** Split each route into segments and query names and print every broken rule.
2. **ROUTES and match.** Compare fixed words in any letter case and keep ids exactly as sent. The canonical path comes out too.
3. **LEGACY.** Maps old paths and query names onto new URIs and logs each call.
4. **The server.** Sends 308 for a path that is not canonical and 400 for an unknown query name.
5. **Part 5.** Sends one search text glued by hand and then built with URLSearchParams.

Notice that the old routes have 17 problems and the new ones have none. The 308 fixes `Products` but leaves the id `prd_7Hq2Lx` untouched. A `.json` ending finds no product. The glued search loses everything after the ampersand and `#4` never leaves the client.

Try these changes yourself.

1. Add a linter rule that flags paths nested more than two levels deep.
2. Answer 404 instead of 308 for mixed case paths and see which calls fail.
3. Add an old path for shipping rates that maps `PinCode` to `pin_code`.

---

## 12. Common Mistakes

These show up in APIs that grew without a rulebook.

- Verbs in paths such as `/getOrders` next to clean nouns elsewhere.
- Mixing `/product/{id}` and `/orders/{id}` in one API.
- Leaving `.php` or `.json` in public URIs.
- Three different casings for query names across endpoints.
- Tokens or phone numbers in the query string.
- Building URIs by joining strings without encoding.
- Renaming a path without keeping the old one alive.

---

## 13. Interview Questions

These come up in API design rounds and in code reviews.

| Question | Short Answer |
|---|---|
| Singular or plural collection names? | Plural such as /products. Staying consistent matters most. |
| Path parameter or query parameter? | Path when the value picks one resource. Query when it filters or sorts or pages. |
| Why avoid file extensions in URIs? | Format belongs in the Accept and Content Type headers. Extensions leak the stack. |
| Are URI paths case sensitive? | Yes. The scheme and host are not. Lowercase paths avoid confusion. |
| How do you handle a trailing slash? | Pick one canonical form. Redirect the other with 308 or reject it on every route. |
| How do you rename a URI safely? | Keep the old one working or redirect it. Remove it once the logs go quiet. |
| Where does the version usually go? | Right after the base such as /v1. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Collections are plural nouns and items are picked by stable ids.
- Paths are lowercase with words joined by a hyphen character.
- Methods carry verbs and headers carry formats so paths carry neither.
- No trailing slash and no file extension.
- Identity goes in the path and options go in the query.
- One base path and one spot for the version.
- Encode with a library and keep old URIs alive until the logs go quiet.

The next lesson **CRUD Operations** maps each HTTP method onto these collections and items.
