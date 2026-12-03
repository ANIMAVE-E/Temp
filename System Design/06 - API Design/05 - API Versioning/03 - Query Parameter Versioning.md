# Query Parameter Versioning

*API Design › API Versioning*

Source: https://algorithmxlr8.io/api-design/query-parameter-versioning

The last two lessons put the version in the path and then in a header. **Query parameter versioning** puts it in the query string beside filters and page numbers such as `GET /lots?grade=A&api-version=2026-06-01`. The path still names the resource and one extra parameter picks the contract. Microsoft Azure versions most of its cloud this way.

![A request to lots splits into three parts. The path names the resource while filters pick the rows and the page. A dated version picks the shape of the reply](../images/query-parameter-versioning/overview.png)

*One URL carries the resource and the rows and the contract.*

This lesson covers naming the parameter and the rule for a missing one. You will see how it lives beside paging and how caches treat it. Then you will compare all three homes for a version and mix them. A story from a tomato market in Kolar shows how one next link sent buyers the wrong version.

---

## 1. Understanding the Words

These terms come up whenever the version moves into the query string.

- **Query string:** The part after the question mark such as `?grade=A&page=2`.
- **Version parameter:** The query parameter that picks the contract such as `api-version`.
- **Default version:** What the server serves when an optional version is missing.
- **Cache key:** The text a cache uses to find a stored reply. It is usually the method plus the full URL.
- **Normalising:** Sorting and lowercasing parameter names so one request always makes one key.

> 💡 **Think of It Like This**
> 
> Think about a cyber cafe near the district office that prints forms all day. A student asks for the scholarship form and adds 2026 at the end because the format changed this year. Anyone who gives no year gets the old format that many offices still accept.
> 
> Everyone at the counter hears the year. A student who writes the request on a chit for a friend passes the year along too.
> 
> The owner keeps trays of ready prints labelled with each request as people said it. One evening there was a tray for scholarship form 2026 and another for 2026 scholarship form with the same paper inside. A new helper listened only for the form name and handed the old print to people who asked for 2026.
> 
> **The form name is the path and the year is the version parameter. The old format for no year is the default version. Everyone hearing it is the version in logs and the chit is a shared link. Two trays for one form is a cache split by parameter order. The helper who hears only the form name is a cache that ignores the query string.**

---

## 2. Putting the Version in the Query String

The version becomes one more parameter on every request.

```plaintext
GET https://management.azure.com/subscriptions/{id}/resourcegroups?api-version=2021-04-01
GET https://ec2.amazonaws.com/?Action=DescribeInstances&Version=2016-11-15
GET https://api.lotboard.in/lots?grade=A&page=1&api-version=2026-06-01
```

Azure asks for a dated `api-version` on its management calls and each service moves on its own dates. AWS Query APIs such as EC2 send `Version` beside the action name.

| Choice | Example | Trade Off |
|---|---|---|
| A clear name | api-version | Long but never clashes with a filter |
| A short name | v | Easy to type but v may one day mean variety |
| A plain name | version | Clashes with a resource that has its own version field |
| Dates or numbers | 2026-06-01 or 2 | Dates sort as text and show age. Numbers are shorter |

A few rules keep it clean.

- Use one lowercase name across the whole API.
- An unknown value gets a 400 that lists the real ones.
- Reject a request that sends the parameter twice.
- Echo the served version in a response header.

---

## 3. Required or Optional

Callers forget the parameter sooner or later. Your rule for them decides who breaks on release day.

| Rule When Missing | Who Does It | What Happens |
|---|---|---|
| Required with a 400 | Azure answers MissingApiVersionParameter | Every caller names a version so nothing shifts under them |
| Optional with the oldest release | Common when versions arrive late | Old callers keep working but that release can never retire |
| Optional with the newest release | Rare and risky | Each release quietly changes the shape for callers who sent nothing |

Required costs less here than for a header. Every example URL in the docs already carries it and a browser test is a few more characters. Make it optional only when the API already has callers that never sent a version.

```plaintext
HTTP/1.1 400 Bad Request
Content-Type: application/problem+json

{"title":"api-version is required","example":"/lots?grade=A&api-version=2026-06-01","supported":["2025-10-01","2026-06-01"]}
```

> **Golden Rule**
> 
> A new API should require its version parameter from day one. When it must stay optional a missing version means the oldest live one and never the newest.

---

## 4. Living Beside Filters and Paging

The version shares the query string with parameters that do a different job. Filters choose which rows come back and the version chooses what each row looks like.

```json
{
  "data": [
    { "id": "lot_704", "grade": "A", "crates": 85, "crateKg": 25, "ratePerKg": 36.5 },
    { "id": "lot_705", "grade": "A", "crates": 100, "crateKg": 15, "ratePerKg": 38 }
  ],
  "self": "/lots?grade=A&page=2&api-version=2026-06-01",
  "next": "/lots?grade=A&page=3&api-version=2026-06-01"
}
```

- Every link the server builds must carry the version. That means next and prev and self.
- Copy the incoming query and change only the page. Never rebuild links from a list of known filters.
- A typo such as `api_version` looks like an unknown filter. Reject unknown parameters so the typo cannot pass unnoticed.
- A GET form replaces the whole query in its action URL. Put the version in a hidden input.

---

## 5. How Caches Treat the Query

HTTP caches key a reply on the full URL including the query. Each version gets its own entry with no Vary header. The catch is that a cache compares text and not meaning.

![Three spellings of one request with a different parameter order or casing make three cache keys until sorting and lowercasing turn them into one](../images/query-parameter-versioning/cache.png)

*Same reply stored three times until the key is normalised.*

Fix it at both ends. Clients build the query in one fixed order and the edge sorts and lowercases names before building the key. Fastly has `querystring.sort` and Varnish has `std.querysort` to do exactly that.

The bigger danger is a cache that leaves the query out of the key. Cloudflare has an Ignore Query String caching level. The CloudFront managed policy CachingOptimized also keeps query strings out of the key. Behind either one every caller gets whichever version was cached first.

---

## 6. Pros and Cons of Query Parameter Versioning

The query string sits between the other two homes. It is as visible as the path and leaves the path alone like a header.

| Side | Point | Why |
|---|---|---|
| Pro | Easy to try | Paste the URL in a browser or curl with no headers |
| Pro | Visible | Logs and tickets and screenshots all show it |
| Pro | Path stays the same | Routes never change when versions move |
| Pro | Cache friendly | Caches keep versions apart with no Vary |
| Con | Easy to forget | Clients and link builders drop it |
| Con | Leaks into links | Bookmarks and shared links keep an old version alive |
| Con | Feels like a filter | It sits beside page and grade so people treat it as optional |
| Con | Fragile caches | Spelling differences split entries and some caches skip the query |

Old dates stuck in bookmarks are one reason to plan retirement early.

---

## 7. Path or Header or Query

All three carry the same idea. They differ in who can see the version and who can drop it.

| Concern | Path | Header | Query |
|---|---|---|---|
| Seen in logs and links | Always | Only if you log it | Always |
| Try in a browser | Yes | No. Needs curl with -H | Yes |
| Caching | Works as is | Needs Vary and a cache key change | Works once the key is normalised |
| Gateway routing | Prefix rule | Header rule | Query condition that some gateways lack |
| Per account pins | Awkward | Natural | Rare |
| Known users | Razorpay and Google Drive | GitHub and Stripe | Azure and AWS EC2 |

![Rewrites on their own servers use the path and per account pins use a header. Versions picked from a browser or link use the query and the path covers the rest](../images/query-parameter-versioning/decision.png)

*Three questions settle most choices.*

- **Choose the Path**: Public APIs with rare majors and prefix routing.
- **Choose a Header**: SDK callers and per account pins on stable URLs.
- **Choose the Query**: Services that move on their own dates and callers who test in a browser.

---

## 8. Mixing Strategies

Large APIs often use two homes for two levels of change. The firm rule is one home per level.

- **Path plus a header.** Stripe keeps `/v1` in the path and sends dated changes in `Stripe-Version`.
- **Path plus the query.** A URL like `/v2/lots?api-version=2026-06-01` lets a browser test pick both.
- **Header with a query fallback.** Code sends the header and a person in a browser adds the query. Document which wins and send Vary.

When two homes disagree the server answers 400. The Asp.Versioning library for ASP.NET Core reads `api-version` from the query out of the box and rejects conflicting values as an ambiguous version.

```js
const resolveVersion = (req) => {
  const major = req.path.match(/^\/v(\d+)\//)?.[1];
  const fromQuery = req.query["api-version"];
  const fromHeader = req.get("Api-Version");
  if (fromQuery && fromHeader && fromQuery !== fromHeader) {
    return { error: 400, title: "api-version in the query and the header disagree" };
  }
  const date = fromQuery ?? fromHeader ?? OLDEST_DATE[major];
  if (!RELEASES[major]?.includes(date)) return { error: 400, supported: RELEASES[major] };
  return { major, date };
};
```

---

## 9. A Real Story: The Tomato Rates That Vanished After Page One

Kolar in south east Karnataka runs one of the largest tomato markets in India. In season trucks leave its yard every evening for Chennai and Hyderabad.

A startup there put the morning lots on a web board for buyers in other states. Agents listed lots from an Android app and buyers ordered crates from a dashboard. Founder Anitha Muniraju grew up on a tomato farm and developer Hemanth Chikkanna built the API alone.

A missing `api-version` meant 2025-10-01 which sent `ratePerCrate` for a crate of about 15 kg. Some agents moved to 25 kg crates so the 2026-06-01 version sent `ratePerKg` and `crateKg` instead. The dashboard switched to it.

Page one looked perfect on release morning. But the server built each next link from the filters it knew and left out the version. Every later page came back in the old shape and the dashboard showed those rates blank. Only 25 of 612 lots had a rate and orders by 10 AM fell from about 380 to 90. Tests used a dozen lots so nothing ever reached page two.

![Page one is asked in the June version but the next link built from filters only has no version. Page two gets 2025-10-01 and its rates show blank](../images/query-parameter-versioning/paging.png)

*One missing parameter in one link changed every page after the first.*

Hemanth also found the dashboard and the Android app writing the same query in different orders. The CDN kept two copies of every page and its hit rate was only 41 percent.

> 💡 **Step by Step**
> 
> - He made the link builder copy the incoming query and replace only the page.
> - Every reply echoed the served version in an `Api-Version` header. The dashboard checked it on each page and showed an error on a mismatch.
> - Requests with no version were logged with the caller. Two old agent app builds and one buyer's script turned out to send none.
> - Both clients sorted parameter names in lowercase and the CDN sorted the query before building its key.
> - A contract test now walked four pages of a 90 lot sample in every version.
> - Anitha made the sandbox reject requests without `api-version` so new integrations always named one.

![Before the fix 25 of 612 lots showed a rate and orders fell to about 90. After it every lot showed a rate and the CDN hit rate rose to 88 percent](../images/query-parameter-versioning/story.png)

*The rates were right in the database. The links and cache keys were not.*

Rates came back before noon. Within a month the three callers without a version had moved to 2026-06-01.

---

## 10. Read the Version From the Query in Node.js

This demo serves tomato lots in two dated versions from one path. It tries both missing version rules and walks the pages with two link builders. Then it sends five calls through three caches.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const RELEASES = ["2025-10-01", "2026-06-01"];
const SHAPES = {
  "2025-10-01": (l) => ({ id: l.id, grade: l.grade, crates: l.crates, ratePerCrate: (l.crateKg * l.paisePerKg) / 100 }),
  "2026-06-01": (l) => ({ id: l.id, grade: l.grade, crates: l.crates, crateKg: l.crateKg, ratePerKg: l.paisePerKg / 100 }),
};
const LOTS = Array.from({ length: 7 }, (_, i) => ({
  id: `lot_${701 + i}`,
  grade: i % 3 === 2 ? "B" : "A",
  crates: 40 + i * 15,
  crateKg: i % 2 ? 25 : 15,
  paisePerKg: 3200 + i * 150,
}));
const PAGE_SIZE = 2;
const settings = { required: false, links: "the filters only" };
const log = [];

const nextLink = (query, page) => {
  if (settings.links === "the filters only") return `/lots?grade=${query.get("grade")}&page=${page}`;
  const copy = new URLSearchParams(query);
  copy.set("page", String(page));
  return `/lots?${copy}`;
};

const server = http.createServer((req, res) => {
  const query = new URL(req.url, "http://lots.local").searchParams;
  const send = (status, body, version) => {
    res.writeHead(status, { "Content-Type": "application/json", ...(version ? { "Api-Version": version } : {}) });
    res.end(JSON.stringify(body));
  };
  const names = [...query.keys()].filter((k) => k.toLowerCase() === "api-version");
  const values = names.flatMap((k) => query.getAll(k));
  if (values.length > 1) return send(400, { title: "api-version was sent more than once" });
  let version = values[0];
  if (!version && settings.required) {
    log.push("rejected missing");
    return send(400, { code: "MissingApiVersionParameter", supported: RELEASES });
  }
  if (!version) version = RELEASES[0];
  if (!RELEASES.includes(version)) {
    log.push(`rejected ${version}`);
    return send(400, { code: "UnknownApiVersion", supported: RELEASES });
  }
  log.push(`served ${version}${values[0] ? "" : " by default"}`);
  const page = Number(query.get("page") ?? 1);
  const rows = LOTS.filter((l) => !query.get("grade") || l.grade === query.get("grade"));
  const slice = rows.slice((page - 1) * PAGE_SIZE, page * PAGE_SIZE).map(SHAPES[version]);
  const next = page * PAGE_SIZE < rows.length ? nextLink(query, page + 1) : null;
  send(200, { data: slice, next }, version);
});
await new Promise((r) => server.listen(0, r));
const base = `http://localhost:${server.address().port}`;

const get = async (path) => {
  const res = await fetch(base + path);
  return { status: res.status, served: res.headers.get("api-version"), body: await res.json() };
};

console.log("One path and the version in the query");
for (const v of [...RELEASES, "2026-03-01"]) {
  const r = await get(`/lots?grade=A&api-version=${v}`);
  const shown = r.status === 200 ? JSON.stringify(r.body.data[0]) : JSON.stringify(r.body);
  console.log(`  api-version=${v}  ${r.status}  ${shown}`);
}

console.log("\nNo api-version in the query");
for (const required of [false, true]) {
  settings.required = required;
  const r = await get("/lots?grade=A");
  console.log(`  ${required ? "required" : "optional"}  ${r.status}  log: ${log.at(-1)}`);
}
settings.required = false;

const showRate = (lot) => (lot.ratePerKg === undefined ? "rate blank" : `₹${lot.ratePerKg}/kg`);
for (const links of ["the filters only", "the whole query"]) {
  settings.links = links;
  console.log(`\nDashboard walks the pages with next links built from ${links}`);
  let path = "/lots?grade=A&page=1&api-version=2026-06-01";
  while (path) {
    const r = await get(path);
    console.log(`  ${path.padEnd(44)} served ${r.served}  ${r.body.data.map((l) => `${l.id} ${showRate(l)}`).join("  ")}`);
    path = r.body.next;
  }
}

const sortedKey = (path) => {
  const u = new URL(path, "http://lots.local");
  const pairs = [...u.searchParams].map(([k, v]) => [k.toLowerCase(), v]);
  pairs.sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0));
  return `${u.pathname}?${new URLSearchParams(pairs)}`;
};
const CACHES = [
  ["CDN keyed by the raw URL", (path) => path],
  ["CDN that sorts and lowercases the query", sortedKey],
  ["CDN that ignores the query string", (path) => new URL(path, "http://lots.local").pathname],
];
const visits = [
  ["dashboard", "/lots?grade=A&page=1&api-version=2026-06-01"],
  ["android app", "/lots?api-version=2026-06-01&grade=A&page=1"],
  ["partner", "/lots?grade=A&page=1&API-Version=2026-06-01"],
  ["old agent app", "/lots?grade=A&page=1&api-version=2025-10-01"],
  ["dashboard", "/lots?grade=A&page=1&api-version=2026-06-01"],
];
for (const [title, keyOf] of CACHES) {
  console.log(`\n${title}`);
  const store = new Map();
  let originCalls = 0;
  for (const [who, path] of visits) {
    const key = keyOf(path);
    const hit = store.has(key);
    if (!hit) {
      originCalls++;
      store.set(key, await get(path));
    }
    const wanted = new URL(path, "http://lots.local").searchParams;
    const want = [...wanted].find(([k]) => k.toLowerCase() === "api-version")[1];
    const got = store.get(key).served;
    console.log(`  ${hit ? "HIT " : "MISS"}  ${who.padEnd(14)} wants ${want}  gets ${got}  ${want === got ? "right shape" : "WRONG SHAPE"}`);
  }
  console.log(`  origin calls: ${originCalls} of ${visits.length}`);
}

server.closeAllConnections();
server.close();
```

Save the file as query_versioning.mjs and run `node query_versioning.mjs` in a terminal.

```plaintext
One path and the version in the query
  api-version=2025-10-01  200  {"id":"lot_701","grade":"A","crates":40,"ratePerCrate":480}
  api-version=2026-06-01  200  {"id":"lot_701","grade":"A","crates":40,"crateKg":15,"ratePerKg":32}
  api-version=2026-03-01  400  {"code":"UnknownApiVersion","supported":["2025-10-01","2026-06-01"]}

No api-version in the query
  optional  200  log: served 2025-10-01 by default
  required  400  log: rejected missing

Dashboard walks the pages with next links built from the filters only
  /lots?grade=A&page=1&api-version=2026-06-01  served 2026-06-01  lot_701 ₹32/kg  lot_702 ₹33.5/kg
  /lots?grade=A&page=2                         served 2025-10-01  lot_704 rate blank  lot_705 rate blank
  /lots?grade=A&page=3                         served 2025-10-01  lot_707 rate blank

Dashboard walks the pages with next links built from the whole query
  /lots?grade=A&page=1&api-version=2026-06-01  served 2026-06-01  lot_701 ₹32/kg  lot_702 ₹33.5/kg
  /lots?grade=A&page=2&api-version=2026-06-01  served 2026-06-01  lot_704 ₹36.5/kg  lot_705 ₹38/kg
  /lots?grade=A&page=3&api-version=2026-06-01  served 2026-06-01  lot_707 ₹41/kg

CDN keyed by the raw URL
  MISS  dashboard      wants 2026-06-01  gets 2026-06-01  right shape
  MISS  android app    wants 2026-06-01  gets 2026-06-01  right shape
  MISS  partner        wants 2026-06-01  gets 2026-06-01  right shape
  MISS  old agent app  wants 2025-10-01  gets 2025-10-01  right shape
  HIT   dashboard      wants 2026-06-01  gets 2026-06-01  right shape
  origin calls: 4 of 5

CDN that sorts and lowercases the query
  MISS  dashboard      wants 2026-06-01  gets 2026-06-01  right shape
  HIT   android app    wants 2026-06-01  gets 2026-06-01  right shape
  HIT   partner        wants 2026-06-01  gets 2026-06-01  right shape
  MISS  old agent app  wants 2025-10-01  gets 2025-10-01  right shape
  HIT   dashboard      wants 2026-06-01  gets 2026-06-01  right shape
  origin calls: 2 of 5

CDN that ignores the query string
  MISS  dashboard      wants 2026-06-01  gets 2026-06-01  right shape
  HIT   android app    wants 2026-06-01  gets 2026-06-01  right shape
  HIT   partner        wants 2026-06-01  gets 2026-06-01  right shape
  HIT   old agent app  wants 2025-10-01  gets 2026-06-01  WRONG SHAPE
  HIT   dashboard      wants 2026-06-01  gets 2026-06-01  right shape
  origin calls: 1 of 5
```

Here is what each part of the code does.

1. **SHAPES.** One function per release that turns a stored lot into that version's JSON.
2. **The server.** Finds the version in the query and rejects repeats and unknown dates. It applies the missing version rule and echoes what it served.
3. **nextLink.** The buggy builder uses known filters. The fixed one copies the query and changes only the page.
4. **sortedKey.** Sorts parameters and lowercases names so one request makes one key.
5. **CACHES.** Three ways to build a cache key tried on the same five visits.

Notice that the optional rule quietly served 2025-10-01 while the required rule failed loudly. Pages two and three from the filters only builder lost the version. The raw URL cache made four origin calls for two distinct replies and the query blind cache sent the old agent app the new shape.

Try these changes yourself.

1. Make the server accept only the lowercase name and see what the partner visit gets.
2. Add a `prev` link and check that it keeps the version too.
3. Turn on the required rule and walk the pages with the buggy builder again.

---

## 11. Common Mistakes

These mistakes let a version slip out of a URL without anyone noticing.

- Making the parameter optional and defaulting to the newest version.
- Building next and prev links from a list of known filters.
- Choosing a short name like `v` that a filter later wants.
- Accepting any casing on the server while the cache keys on the raw URL.
- Putting the API behind a CDN rule that ignores query strings.

---

## 12. Interview Questions

Interviewers ask these to see whether you can compare versioning styles with real trade offs.

| Question | Short Answer |
|---|---|
| What is query parameter versioning? | The version travels as a query parameter such as api-version while the path stays the same. |
| Should the version parameter be required? | Yes for new APIs. If old callers never sent one fall back to the oldest release and never the newest. |
| Does it work with HTTP caches? | Yes because the full URL is the key. Normalise order and casing and avoid caches that ignore the query. |
| What breaks when it sits beside paging parameters? | Links rebuilt from known filters drop it so later pages get the default version. |
| How do you choose between path and header and query? | Path for rare majors. Header for per account pins. Query when browsers and links pick the version. |
| Can you mix strategies? | Yes with one home per level such as the major in the path and dates in a header. Conflicts get a 400. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- The version rides in the query string such as `?api-version=2026-06-01` and the path stays fixed.
- Pick a clear name and reject unknown values and repeats with a 400.
- Require it on new APIs and otherwise fall back only to the oldest release.
- Every link the server builds must copy the version along with the filters.
- Caches keep versions apart by URL but spelling differences split them further.
- Path suits rare majors and headers suit pins while the query suits browsers and links.

The next lesson **Backward Compatibility** shows which changes can ship inside one version so you need a new one far less often.
