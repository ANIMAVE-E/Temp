# Response Caching

*API Design › API Performance*

Source: https://algorithmxlr8.io/api-design/response-caching

The fastest API call never reaches your server. Most GET responses are read far more often than they change so a saved copy can answer repeat readers.

![A request checks the browser copy then a CDN copy then a server side cache and reaches the database only when all three miss](../images/response-caching/layers.png)

*Each layer that hits saves every layer below it.*

This lesson covers where copies live and the directives that rule them. Then validation and Vary and cache busting and compression. The **HTTP Headers** lesson already introduced ETag and max-age.

---

## 1. Understanding the Words

Five terms carry this topic.

- **Fresh:** A copy still inside its allowed age that can be served without asking.
- **Stale:** A copy past its age that must be checked or refetched.
- **Revalidation:** Asking the origin whether a stale copy is still correct.
- **Shared cache:** A CDN or proxy that serves one copy to many users.
- **Origin:** Your real API server.

> 💡 **Think of It Like This**
> 
> A port office prints a weekly tide table with a revision number. The market notice board pins one copy for all boat owners and each owner keeps a pocket copy. When the week ends an owner asks the office if revision 14 still holds and hears a short yes.
> 
> **The port office is the origin and the notice board is the shared cache. A pocket copy is the browser cache and the revision number is the ETag. That short yes is a 304. A boat's own fuel permit never goes on the public board.**

---

## 2. Cache Control Directives

One header sets the rules for every layer.

| Directive | Meaning |
|---|---|
| max-age=60 | Any cache may reuse the copy for 60 seconds. |
| s-maxage=300 | Shared caches use 300 seconds and browsers keep max-age. |
| public | Shared caches may store it. |
| private | Only the user's own browser may store it. |
| no-cache | Store it but revalidate before every reuse. |
| no-store | Never write it anywhere. |
| stale-while-revalidate=30 | Serve the stale copy for 30 seconds while a fresh one loads in the background. |

> **Golden Rule**
> 
> A response built for one user must say `private` or `no-store`. A shared cache will otherwise hand it to the next person.

---

## 3. Validation With ETag

A stale copy does not have to be downloaded again.

![The app sends its saved tag in If-None-Match and gets 304 with no body when it matches or 200 with a fresh body and tag when the data changed](../images/response-caching/validate.png)

*Revalidation costs a round trip but almost no bytes.*

**Last-Modified** does the same with a date through `If-Modified-Since`. ETag is safer because dates stop at whole seconds.

**Vary** names request headers that change the body. `Vary: Accept-Encoding` keeps a gzip copy apart from a plain one.

---

## 4. Cache Busting and Compression

Two last tools finish the picture.

- **Versioned URLs**
- **Compression**

---

## 5. A Real Story: The Morning Rate Rush

An agritech firm in Washim in Maharashtra runs a grain market rates API for farmers.

> 💡 **Step by Step**
> 
> - Founder Shambhavi Kalbande saw 40,000 requests hit the database between 8 and 9 AM.
> - Developer Mayur Dhakne added `s-maxage=60` and stale while revalidate on the public rates route.
> - Origin traffic fell to about 70 requests an hour.
> - He marked the personal bids route `private` so no trader sees another trader's bids.

---

## 6. ETag and Gzip in Plain Node

A tiny server sets ETag and Cache-Control. Then zlib measures one JSON body.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHash } from "node:crypto";
import { gzipSync, brotliCompressSync } from "node:zlib";

let rates = { market: "Washim", cotton: 7120, tur: 9450, chana: 5880 };

const tagOf = (body) => `"${createHash("sha256").update(body).digest("hex").slice(0, 12)}"`;

const server = http.createServer((req, res) => {
  const body = JSON.stringify(rates);
  const etag = tagOf(body);
  res.setHeader("ETag", etag);
  res.setHeader("Cache-Control", "public, max-age=60, s-maxage=300, stale-while-revalidate=30");
  if (req.headers["if-none-match"] === etag) {
    res.statusCode = 304;
    return res.end();
  }
  res.setHeader("Content-Type", "application/json");
  res.end(body);
});

await new Promise((r) => server.listen(0, r));
const url = `http://localhost:${server.address().port}/rates`;

const show = async (label, headers = {}) => {
  const res = await fetch(url, { headers });
  const text = await res.text();
  console.log(`${label}: ${res.status} etag=${res.headers.get("etag")} body=${text.length} bytes`);
  return res;
};

const first = await show("First GET");
console.log(`Cache-Control: ${first.headers.get("cache-control")}`);
const saved = first.headers.get("etag");
await show("Revalidate", { "If-None-Match": saved });
rates = { ...rates, cotton: 7185 };
await show("After price change", { "If-None-Match": saved });
server.close();

const rows = Array.from({ length: 300 }, (_, i) => ({ lot: i + 1, crop: ["cotton", "tur", "chana"][i % 3], priceInr: 5000 + (i * 37) % 4000, unit: "quintal" }));
const raw = Buffer.from(JSON.stringify(rows));
console.log(`Raw JSON: ${raw.length} bytes`);
console.log(`gzip: ${gzipSync(raw).length} bytes`);
console.log(`brotli: ${brotliCompressSync(raw).length} bytes`);
```

Save the file as response_caching.mjs and run `node response_caching.mjs` in a terminal.

```plaintext
First GET: 200 etag="5afe85aaa14c" body=57 bytes
Cache-Control: public, max-age=60, s-maxage=300, stale-while-revalidate=30
Revalidate: 304 etag="5afe85aaa14c" body=0 bytes
After price change: 200 etag="f0f8e6b9dc27" body=57 bytes
Raw JSON: 17793 bytes
gzip: 1863 bytes
brotli: 1046 bytes
```

Here is what each part does.

1. **tagOf** hashes the body so equal data gives an equal ETag.
2. The handler sends 304 with no body when If-None-Match matches.
3. A new cotton price changes the body and so the tag.
4. **gzipSync** and **brotliCompressSync** shrink 300 repetitive rows.

Notice that the 304 still carries the ETag.

Try these changes yourself.

1. Add a weak tag with a W/ prefix and compare the header.
2. Send Last-Modified and answer If-Modified-Since.
3. Shrink rows to 3 and see compression barely help.

---

## 7. Interview Questions

These come up in performance rounds.

| Question | Short Answer |
|---|---|
| What is the difference between no-cache and no-store? | no-cache stores and revalidates every time. no-store never writes a copy. |
| When does an API return 304? | When If-None-Match matches the current ETag. The body stays empty. |
| How do you cache user specific data safely? | Mark it private so only the browser keeps it or use no-store. |

---

## 8. Quick Revision

Here is the lesson in five lines.

- Copies live in the browser and shared caches and on the server.
- max-age and s-maxage set freshness while public and private set who stores.
- ETag with If-None-Match turns a repeat download into a 304.
- Vary splits copies and versioned URLs make long caching safe.
- gzip and brotli shrink JSON through Accept-Encoding.

The next lesson **Redis Caching** moves the copy inside your own servers for data no CDN can hold.
