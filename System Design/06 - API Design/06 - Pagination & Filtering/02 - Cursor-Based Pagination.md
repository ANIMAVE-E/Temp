# Cursor-Based Pagination

*API Design › Pagination & Filtering*

Source: https://algorithmxlr8.io/api-design/cursor-based-pagination

Offsets count rows and counts go wrong when rows move. **Cursor pagination** marks a place instead. Each reply carries a token called `nextCursor` that means start right after the last item I sent you. The client keeps it and sends it back for the next page. New and deleted rows no longer push items onto the wrong page.

![The app asks for the first page and gets rows plus a nextCursor. It sends the token back unchanged. After checking the signature and filters the API reads rows past that position and replies with a fresh cursor](../images/cursor-based-pagination/overview.png)

*One loop repeats for every page.*

This lesson covers what a cursor holds and why clients must never read it. You will see signing and filter binding and expiry and prev cursors. A story from a borewell rig billing app in Tiruchengode shows what an editable cursor costs.

---

## 1. Understanding the Words

These words come up whenever a team discusses cursors.

- **Cursor:** A token that marks a position in a sorted list.
- **Opaque:** Meant to be stored and returned but never built or read by the client.
- **nextCursor and prevCursor:** Reply fields holding the tokens for the pages after and before this one.
- **Tiebreaker:** A unique column such as id added so no two rows share a position.
- **base64url:** An encoding that turns bytes into letters and digits that are safe inside a URL.
- **HMAC:** A signature made from the data and a server secret. One changed byte breaks it.
- **Filter hash:** A short fingerprint of the filters and sort order behind a cursor.

> 💡 **Think of It Like This**
> 
> Think about a census worker covering a long lane over several evenings. She never writes that she finished 37 houses because a house may come up or be pulled down by tomorrow. She notes the last house she finished such as 14/2 and starts right after it. Two buildings share number 14 so the part after the slash keeps them apart.
> 
> Her supervisor writes that note on a slip in the office short code and signs it with Ward 12 and Valid till Sunday. She never reads the code. A slip copied by hand has no signature and is refused. A Ward 12 slip is useless in Ward 9.
> 
> **The slip is the cursor. House 14 is the sort value and the /2 is the tiebreaker. The short code is the opaque encoding and the signature is the HMAC. Ward 12 is the bound filter and Valid till Sunday is the expiry.**

---

## 2. How a Cursor Moves Between Client and Server

The first request has no cursor. Every reply after that hands one back.

```json
{
  "data": [
    { "id": 1012, "issuedAt": 730, "status": "unpaid" },
    { "id": 1011, "issuedAt": 715, "status": "paid" }
  ],
  "meta": {
    "limit": 2,
    "hasMore": true,
    "nextCursor": "eyJ2IjoxLCJkIjoibmV4dCIs...axCdtnXc63h9ffsp",
    "prevCursor": null
  },
  "links": { "next": "/invoices?limit=2&cursor=eyJ2IjoxLCJkIjoibmV4dCIs...", "prev": null }
}
```

1. The first call `GET /invoices?limit=20` has no cursor and nextCursor comes from its last row.
2. Each later call adds `cursor=<token>` with the same filters.
3. On the last page hasMore turns false and nextCursor becomes `null`.

This keeps the data and meta and links shape from the offset lesson without the offset field. hasMore still comes from fetching one extra row.

---

## 3. Why the Cursor Must Stay Opaque

A cursor promises a place in the list and nothing more. Once clients depend on its inside the server can no longer change it.

- **Readable Cursor**: Clients decode it and build their own. Changing the sort or adding a field breaks them all.
- **Opaque Cursor**: Clients only store and return it. The server can change its inside or rotate the secret with no client release.

Encoding alone does not make a cursor opaque because anyone can base64 decode it. Opaque is a contract in the docs that a signature enforces.

> **Golden Rule**
> 
> Treat a cursor as an opaque string. Clients store it and send it back unchanged and never build or parse one.

---

## 4. What Goes Inside a Cursor

The core is the last item's sort values plus the tiebreaker id. A few extra fields keep it safe.

![The body has a version and a direction and k with sort value 685 and id 1009. It also has a filter hash and an expiry. An HMAC signature follows the dot](../images/cursor-based-pagination/token.png)

*Five short keys and a signature.*

The server writes these fields as JSON and encodes them with base64url. Then it signs the body with a secret that never leaves the server.

```js
import { createHmac, timingSafeEqual } from "node:crypto";

const signBody = (body) => createHmac("sha256", CURSOR_SECRET).update(body).digest("base64url");

function makeCursor(lastRow, filterHash, nowSeconds) {
  const inside = { v: 1, d: "next", k: [lastRow.issuedAt, lastRow.id], f: filterHash, exp: nowSeconds + 86400 };
  const body = Buffer.from(JSON.stringify(inside)).toString("base64url");
  return `${body}.${signBody(body)}`;
}

function readCursor(token) {
  const [body, sig = ""] = token.split(".");
  const expected = signBody(body);
  if (sig.length !== expected.length || !timingSafeEqual(Buffer.from(sig), Buffer.from(expected))) {
    throw new BadRequestError("invalid_cursor");
  }
  return JSON.parse(Buffer.from(body, "base64url").toString("utf8"));
}
```

- **Short keys** keep the token small for every URL.
- **timingSafeEqual** compares signatures without leaking how many characters matched.
- **Signing** stops edits but the body stays readable. Hide private values like an internal score with AES GCM encryption.
- **Never trust a page size or user id from inside.** The limit comes from the query and access from the auth token.

---

## 5. Why Pages Stay Stable While Rows Change

An offset says skip 40 rows. A cursor says start after this exact sort value and id. Inserts and deletes change how many rows sit above a reader but never where a known value sits.

![After two new invoices and one cancellation the offset page 2 repeats 1010. The cursor page 2 asks for rows older than 685 and 1009 and shows each invoice once](../images/cursor-based-pagination/stable.png)

*The same data change breaks one style and not the other.*

Even the deleted row does not hurt because the cursor holds values and not a pointer to the row. Under the hood the next page is one query.

```sql
SELECT id, issued_at, status
FROM invoices
WHERE (issued_at, id) < (685, 1009)
ORDER BY issued_at DESC, id DESC
LIMIT 21;
```

The next lesson covers this WHERE clause and its index in depth. The cursor simply carries the two values it needs.

---

## 6. Forward Only or Both Directions

Many feeds only move forward. Others need a way back.

- **Forward only:** Only nextCursor. Infinite scroll and nightly sync jobs need nothing more.
- **Both ways:** prevCursor is built from the first row of the page with direction prev.
- **Reading backwards:** The server looks for rows newer than the cursor in ascending order and reverses them before replying.
- **Ends of the list:** prevCursor is `null` on the first page and nextCursor is `null` on the last.

A page reached by going back is rebuilt from current data so a row added meanwhile can appear there. That is correct because the list changed.

---

## 7. Bind the Cursor to Its List

A position only means something inside the list that produced it. A position from the full list quietly skips rows in the unpaid list.

| Parameter | Can Change With a Cursor? | Why |
|---|---|---|
| limit | Yes | Page size does not move the position |
| status and other filters | No | The position belongs to the old filtered list |
| sort | No | The stored values match the old sort columns |
| search text | No | The matching rows are different |

Store a hash of the filters and sort in the cursor and compare it with a hash of the current parameters. A mismatch gets a clear 400.

```json
{ "error": { "code": "cursor_mismatch", "message": "cursor belongs to a list with other filters or sort" } }
```

Clients should drop a saved cursor on every filter change and start over.

> **Golden Rule**
> 
> A cursor marks a position and never grants access. Check the caller's permissions on every page as if no cursor were sent.

---

## 8. Let Cursors Expire

A token that lives forever is a promise you cannot keep. Releases change the format and secrets rotate.

- Put an expiry inside and reject old tokens with 400 and `cursor_expired`.
- A few hours suits screens and a day suits sync jobs.
- Clients treat this error as a signal to restart from the first page.
- A version field lets the old format live through a short migration window.

The checks run in order before any row is read.

![A bad signature gets invalid_cursor and an old token gets cursor_expired. Other filters or sort get cursor_mismatch. Only a cursor passing all three reaches the rows](../images/cursor-based-pagination/checks.png)

*Three cheap checks guard the query.*

---

## 9. The Trade Offs

Cursors fix shifting rows and deep pages but give up things offsets do easily.

| Trade Off | Why It Happens | What Teams Do |
|---|---|---|
| No jump to page 37 | A cursor only knows the place it marks | Offer filters such as a date range to jump |
| No total count | Counting still reads every matching row | Show hasMore or a cached estimate |
| Harder to cache | Every token differs and holds its own expiry | Cache the first page and skip the rest |
| Links go stale | Tokens expire | Share filter URLs and not cursor URLs |

- **Where Cursors Fit**: Infinite feeds and chat history and sync jobs over huge tables.
- **Where Offsets Still Fit**: Admin tables with numbered pages and small lists that need a total.

---

## 10. Cursors in Real APIs

The big public APIs all page this way and each one names the parts a little differently.

| API | Request | Reply |
|---|---|---|
| Stripe | limit with starting_after or ending_before set to an object id | data and has_more |
| Slack Web API | limit and cursor | response_metadata.next_cursor which is empty at the end |
| GraphQL Relay connections | first and after or last and before | edges with a cursor each and pageInfo |

Stripe uses the id of the last object as its cursor. That works because its lists run newest first and ids are unique. A GraphQL API that follows the Relay connection spec reads like the query below.

```plaintext
query {
  invoices(first: 20, after: "eyJ2IjoxLCJkIjoibmV4dCIs...") {
    edges { cursor node { id status } }
    pageInfo { hasNextPage endCursor }
  }
}
```

The client passes endCursor as after on the next call and the spec calls cursors opaque strings.

---

## 11. A Real Story: The Cursors a Vendor Built by Hand

Tiruchengode in western Tamil Nadu sends borewell drilling rigs to farms all over India.

A startup there sells billing software to about 1,900 rig owners. Each finished borewell becomes an invoice priced by depth in feet. Founder Mythili Sengottaiyan grew up watching her father chase rig dues in a notebook. Developer Manikandan Duraisamy built the API.

Accounting firms pull every invoice each night through `GET /invoices` for GST returns. The team had moved from offsets to cursors but the cursor was plain base64 of `{"id":88123,"limit":100}`. In one quarter that caused three problems.

- **Hand built cursors.** One accounting software vendor decoded the token and built its own to start each month from a known id. When crews began billing offline and syncing days later Manikandan sorted by issued time then id. The new code read the missing time as zero so each vendor sync stopped after one page. Accountants found 9,800 invoices missing two days before the return deadline.
- **A changed filter.** The owner app cleared the screen when an owner tapped Unpaid but kept the old nextCursor. The newest unpaid invoices never showed and one owner did not chase ₹2.4 lakh from four farmers for a month.
- **An edited page size.** A partner script raised the limit inside the cursor from 100 to 20,000. The server trusted it and database CPU hit 95 percent every night at 1 AM.

> 💡 **Step by Step**
> 
> - Manikandan moved to a v2 cursor with a version and issued time and id and a filter hash and an expiry.
> - An HMAC signature made hand built and edited tokens fail with 400 invalid_cursor.
> - Page size came only from the limit parameter with a maximum of 100.
> - Other filters now get 400 cursor_mismatch and the app drops its cursor on every filter change.
> - Cursors expire after 24 hours and v1 tokens were accepted for two more weeks.
> - The docs called the cursor opaque and the vendor got an issuedFrom filter to start a month.

![Before a plain cursor let vendors build tokens and reuse old positions and raise the page size while CPU hit 95 percent. After a signed cursor refused all three and CPU settled near 30 percent](../images/cursor-based-pagination/story.png)

*One signature and one hash closed all three gaps.*

The next two GST cycles had no missing invoices. Mythili now asks one question in every API review. Could a client depend on this by accident?

---

## 12. Build Signed Cursors in Node.js

This demo serves rig invoices with signed cursors and a fake clock. It changes rows between pages and walks back with prevCursor before sending four bad cursors.

The code needs Node.js 18 or newer and uses no packages.

```js
import { createServer } from "node:http";
import { createHash, createHmac, timingSafeEqual } from "node:crypto";

const SECRET = "rig-billing-cursor-secret";
const CURSOR_TTL = 24 * 60 * 60;
const DEFAULT_LIMIT = 20;
const MAX_LIMIT = 100;
const clock = { now: 1000000 };

const invoices = [];
const bill = (id, issuedAt, status) => invoices.push({ id, issuedAt, status });
[
  [1001, 600, "paid"], [1002, 610, "unpaid"], [1003, 610, "paid"], [1004, 625, "unpaid"],
  [1005, 640, "paid"], [1006, 640, "unpaid"], [1007, 655, "paid"], [1008, 670, "unpaid"],
  [1009, 685, "paid"], [1010, 700, "unpaid"], [1011, 715, "paid"], [1012, 730, "unpaid"],
].forEach((row) => bill(...row));

const newestFirst = (a, b) => b.issuedAt - a.issuedAt || b.id - a.id;
const olderThan = (row, [t, id]) => row.issuedAt < t || (row.issuedAt === t && row.id < id);
const newerThan = (row, [t, id]) => row.issuedAt > t || (row.issuedAt === t && row.id > id);

const filterKey = (status) => createHash("sha256").update(`status=${status ?? "all"};sort=-issuedAt,-id`).digest("hex").slice(0, 8);
const sign = (body) => createHmac("sha256", SECRET).update(body).digest("base64url").slice(0, 16);

function makeCursor(direction, row, status) {
  const inside = { v: 1, d: direction, k: [row.issuedAt, row.id], f: filterKey(status), exp: clock.now + CURSOR_TTL };
  const body = Buffer.from(JSON.stringify(inside)).toString("base64url");
  return `${body}.${sign(body)}`;
}

function readCursor(token, status) {
  const [body, mac] = token.split(".");
  const expected = Buffer.from(sign(body ?? ""));
  const given = Buffer.from(mac ?? "");
  if (!body || given.length !== expected.length || !timingSafeEqual(given, expected)) {
    return { fail: ["invalid_cursor", "cursor was not issued by this API"] };
  }
  const inside = JSON.parse(Buffer.from(body, "base64url").toString("utf8"));
  if (inside.v !== 1) return { fail: ["invalid_cursor", "cursor version is no longer supported"] };
  if (inside.exp < clock.now) return { fail: ["cursor_expired", "cursor expired so start again from the first page"] };
  if (inside.f !== filterKey(status)) return { fail: ["cursor_mismatch", "cursor belongs to a list with other filters or sort"] };
  return { inside };
}

function findPage(status, limit, inside) {
  const rows = invoices.filter((row) => !status || row.status === status).sort(newestFirst);
  if (!inside) {
    const data = rows.slice(0, limit);
    return { data, hasMore: rows.length > limit, hasBefore: false };
  }
  if (inside.d === "next") {
    const rest = rows.filter((row) => olderThan(row, inside.k));
    return { data: rest.slice(0, limit), hasMore: rest.length > limit, hasBefore: true };
  }
  const newer = rows.filter((row) => newerThan(row, inside.k));
  return { data: newer.slice(-limit), hasMore: true, hasBefore: newer.length > limit };
}

const server = createServer((req, res) => {
  const url = new URL(req.url, "http://localhost");
  const status = url.searchParams.get("status") ?? undefined;
  const limit = url.searchParams.has("limit") ? Number(url.searchParams.get("limit")) : DEFAULT_LIMIT;
  res.setHeader("Content-Type", "application/json");
  const reject = ([code, message]) => {
    res.statusCode = 400;
    res.end(JSON.stringify({ error: { code, message } }));
  };
  if (!Number.isInteger(limit) || limit < 1 || limit > MAX_LIMIT) return reject(["invalid_limit", `limit must be a whole number from 1 to ${MAX_LIMIT}`]);
  let inside = null;
  if (url.searchParams.has("cursor")) {
    const read = readCursor(url.searchParams.get("cursor"), status);
    if (read.fail) return reject(read.fail);
    inside = read.inside;
  }
  const { data, hasMore, hasBefore } = findPage(status, limit, inside);
  const nextCursor = hasMore && data.length ? makeCursor("next", data.at(-1), status) : null;
  const prevCursor = hasBefore && data.length ? makeCursor("prev", data[0], status) : null;
  const link = (cursor) => {
    if (!cursor) return null;
    const params = new URLSearchParams({ ...(status ? { status } : {}), limit: String(limit), cursor });
    return `/invoices?${params}`;
  };
  res.end(JSON.stringify({ data, meta: { limit, hasMore, nextCursor, prevCursor }, links: { next: link(nextCursor), prev: link(prevCursor) } }));
});

await new Promise((resolve) => server.listen(0, resolve));
const base = `http://localhost:${server.address().port}`;

async function call(path) {
  const res = await fetch(base + path);
  return { status: res.status, body: await res.json() };
}

const ids = (body) => body.data.map((row) => row.id).join(" ");
const peek = (token) => Buffer.from(token.split(".")[0], "base64url").toString("utf8");
const withCursor = (cursor, extra = "") => `/invoices?limit=4${extra}&cursor=${encodeURIComponent(cursor)}`;

console.log("1. First page of four");
const first = await call("/invoices?limit=4");
console.log(`GET /invoices?limit=4 -> ${first.status}`);
console.log(`  data        ${ids(first.body)}`);
console.log(`  hasMore     ${first.body.meta.hasMore}`);
console.log(`  nextCursor  ${first.body.meta.nextCursor}`);
console.log(`  inside      ${peek(first.body.meta.nextCursor)}`);
console.log(`  prevCursor  ${first.body.meta.prevCursor}`);

console.log("\n2. Rows change before the next tap");
bill(1013, 745, "unpaid");
bill(1014, 760, "paid");
bill(1015, 620, "unpaid");
invoices.splice(invoices.findIndex((row) => row.id === 1009), 1);
console.log("  billed 1013 and 1014 at the top, synced 1015 late at 620 and cancelled 1009");
const second = await call(withCursor(first.body.meta.nextCursor));
console.log(`GET next page -> ${second.status}`);
console.log(`  data        ${ids(second.body)}`);
const offsetView = invoices.slice().sort(newestFirst).slice(4, 8).map((row) => row.id).join(" ");
console.log(`  offset=4 would have sent ${offsetView}`);

console.log("\n3. Back one page with prevCursor");
const back = await call(withCursor(second.body.meta.prevCursor));
console.log(`GET prev page -> ${back.status}`);
console.log(`  data        ${ids(back.body)}`);
console.log(`  prevCursor  ${back.body.meta.prevCursor ? "present because 1014 is still newer" : "null"}`);

console.log("\n4. Walk forward to the end");
let cursor = second.body.meta.nextCursor;
let pageNo = 3;
while (cursor) {
  const next = await call(withCursor(cursor));
  console.log(`  page ${pageNo}  ${ids(next.body).padEnd(20)} hasMore ${next.body.meta.hasMore}`);
  cursor = next.body.meta.nextCursor;
  pageNo++;
}

console.log("\n5. A filtered list has its own cursors");
const unpaid = await call("/invoices?status=unpaid&limit=3");
console.log(`GET /invoices?status=unpaid&limit=3 -> ${unpaid.status}`);
console.log(`  data        ${ids(unpaid.body)}`);
console.log(`  inside      ${peek(unpaid.body.meta.nextCursor)}`);
const unpaidNext = await call(`/invoices?status=unpaid&limit=3&cursor=${encodeURIComponent(unpaid.body.meta.nextCursor)}`);
console.log(`  next page   ${ids(unpaidNext.body)}`);

console.log("\n6. What the server accepts and refuses");
const saved = second.body.meta.nextCursor;
const smaller = await call(`/invoices?limit=2&cursor=${encodeURIComponent(saved)}`);
console.log(`  same cursor with limit=2       -> ${smaller.status} ${ids(smaller.body)}`);
const handMade = Buffer.from(JSON.stringify({ v: 1, d: "next", k: [625, 1004] })).toString("base64url");
const edited = `${Buffer.from(peek(saved).replace("1005", "1002")).toString("base64url")}.${saved.split(".")[1]}`;
const cases = [
  ["hand made cursor", withCursor(handMade)],
  ["edited id inside a cursor", withCursor(edited)],
  ["same cursor with status=unpaid", withCursor(saved, "&status=unpaid")],
];
for (const [label, path] of cases) {
  const out = await call(path);
  console.log(`  ${label.padEnd(30)} -> ${out.status} ${out.body.error.code}`);
}
clock.now += 25 * 60 * 60;
const late = await call(withCursor(saved));
console.log(`  ${"same cursor 25 hours later".padEnd(30)} -> ${late.status} ${late.body.error.code}`);
console.log(`  message: ${late.body.error.message}`);
server.close();
```

Save the file as cursor_pagination.mjs and run `node cursor_pagination.mjs` in a terminal.

```plaintext
1. First page of four
GET /invoices?limit=4 -> 200
  data        1012 1011 1010 1009
  hasMore     true
  nextCursor  eyJ2IjoxLCJkIjoibmV4dCIsImsiOls2ODUsMTAwOV0sImYiOiJhNzA1ZmZkNiIsImV4cCI6MTA4NjQwMH0.axCdtnXc63h9ffsp
  inside      {"v":1,"d":"next","k":[685,1009],"f":"a705ffd6","exp":1086400}
  prevCursor  null

2. Rows change before the next tap
  billed 1013 and 1014 at the top, synced 1015 late at 620 and cancelled 1009
GET next page -> 200
  data        1008 1007 1006 1005
  offset=4 would have sent 1010 1008 1007 1006

3. Back one page with prevCursor
GET prev page -> 200
  data        1013 1012 1011 1010
  prevCursor  present because 1014 is still newer

4. Walk forward to the end
  page 3  1004 1015 1003 1002  hasMore true
  page 4  1001                 hasMore false

5. A filtered list has its own cursors
GET /invoices?status=unpaid&limit=3 -> 200
  data        1013 1012 1010
  inside      {"v":1,"d":"next","k":[700,1010],"f":"d5a2366d","exp":1086400}
  next page   1008 1006 1004

6. What the server accepts and refuses
  same cursor with limit=2       -> 200 1004 1015
  hand made cursor               -> 400 invalid_cursor
  edited id inside a cursor      -> 400 invalid_cursor
  same cursor with status=unpaid -> 400 cursor_mismatch
  same cursor 25 hours later     -> 400 cursor_expired
  message: cursor expired so start again from the first page
```

Here is what each part of the code does.

1. **invoices.** Twelve rows with a small issuedAt number in place of a timestamp. Two pairs share a time so id breaks the tie.
2. **makeCursor and readCursor.** Sign the base64url body and check signature and expiry and filter hash in order.
3. **findPage.** Reads rows older than the cursor going forward and newer going back.
4. **The server.** Validates the limit and returns data and meta and links.
5. **Parts 2 to 6.** Change rows and walk the list and try cursors the server must refuse.

Notice that 1009 sat inside the first cursor and was cancelled before page 2 yet nothing broke. Late invoice 1015 landed on page 3 where its time belongs. The unpaid list has its own f value so its cursors cannot leak into the full list.

Try these changes yourself.

1. Add a sort parameter for oldest first and include it in the filter hash.
2. Change SECRET between two calls and watch every saved cursor fail.
3. Make version 2 cursors and keep accepting version 1 until a fixed clock value.

---

## 13. Common Mistakes

These turn up in first versions of cursor APIs.

- Calling plain base64 JSON opaque without signing it.
- Letting clients build or decode cursors.
- Trusting a page size or user id read from inside a cursor.
- Reusing a cursor after the filters or sort change.
- Leaving the tiebreaker id out of the cursor.
- Issuing cursors that never expire.

---

## 14. Interview Questions

Cursor questions usually follow straight after offset ones.

| Question | Short Answer |
|---|---|
| What is a pagination cursor? | An opaque token marking the spot after the last item returned. The client sends it back for the next page. |
| Why keep cursors opaque? | Clients cannot depend on the format so the server can change it freely. |
| What goes inside a cursor? | The last item's sort values and a unique id plus often a version and filter hash and expiry. |
| How do you stop cursor tampering? | Sign it with HMAC and a server secret and reject tokens that fail. |
| Why do cursor pages stay stable? | Each page starts after a known value and not after a count of rows. |
| What if a client changes filters but keeps the cursor? | Reject it with 400 because the position belongs to another list. |
| How does GraphQL page with cursors? | Relay connections use first and after with edges and pageInfo holding endCursor. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- A cursor marks a place in a sorted list and the client returns it unchanged.
- Inside sit the last sort values and a tiebreaker id as base64url JSON.
- An HMAC signature stops forged and edited cursors.
- Bind filters and sort with a hash and let the limit vary.
- Expire cursors and keep a version field for format changes.
- Cursors give up page jumps and totals and easy caching.

The next lesson **Keyset Pagination** opens up the WHERE clause behind a cursor and the index that makes every page equally fast.
