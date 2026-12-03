# Header Versioning

*API Design › API Versioning*

Source: https://algorithmxlr8.io/api-design/header-versioning

The previous lesson put the version in the path such as `/v2/parts`. **Header versioning** keeps every URL the same and moves the version into a request header. A client sends `Api-Version: 2026-04-06` or a versioned media type in `Accept` and the server shapes the reply to match. The URL names the resource and the header names the contract.

![Two apps send different Api-Version values to one part URL and one parts service gives each app the shape it requested](../images/header-versioning/overview.png)

*Same URL for both apps. The header picks the shape.*

This lesson covers the two header styles and the pinned dated model that Stripe made famous. You will handle a missing header and keep caches and logs honest and route on the header at a gateway. A story from a spare parts supplier in Bathinda shows how one missing header made 410 shops look empty.

---

## 1. Understanding the Words

These terms come up whenever the version leaves the URL.

- **Header versioning:** The API version travels in a request header and the URL stays the same.
- **Media type versioning:** The version sits inside a vendor media type in `Accept`.
- **Version pin:** The version an account gets when a request carries no version header.
- **Override:** A version header that beats the pin for one request only.
- **Echo:** A response header that names the version really served.
- **Vary:** A response header that tells caches which request headers changed the reply.

> 💡 **Think of It Like This**
> 
> Think about the optician on your street. The shop address never changes. On your first visit the optician writes your eye power on a card and files it. Every later pair of glasses uses that card.
> 
> One day you bring a fresh slip from the eye doctor. It counts for this pair only. A walk in customer with no card and no slip forces a choice. Guess the latest lens or use a plain standard one or send them for a test.
> 
> Each spectacle case has the power printed on it. A good delivery boy matches cases by name and power and not just by building.
> 
> **The shop address is the URL. Your filed card is the version pinned to your account and the doctor's slip is a version header on one request. A walk in customer is a request with no header. Power printed on the case is the echoed version. Matching by name and power is what Vary asks of a cache.**

---

## 2. Two Ways to Put the Version in a Header

Header versioning comes in two styles. Both leave the path untouched.

```plaintext
GET /parts/prt_6205 HTTP/1.1
Host: api.malwaparts.in
Api-Version: 2026-04-06

GET /parts/prt_6205 HTTP/1.1
Host: api.malwaparts.in
Accept: application/vnd.malwaparts.part+json;version=3
```

The first uses a custom header made only for versions. GitHub works this way with `X-GitHub-Api-Version: 2022-11-28`. The value can be a date or a whole number. RFC 6648 advises against the X prefix for new headers so plain `Api-Version` is the better name.

The second uses the content negotiation from the content types lesson. Here the version rides as a parameter on a vendor media type. The reply carries the same type in `Content-Type` or a 406 when that version is not on offer. Some teams write `vnd.malwaparts.part.v3+json` instead but the parameter keeps one type name.

| Style | Example | Best For |
|---|---|---|
| Custom header | Api-Version: 2026-04-06 | One version for the whole API that is simple to log and route |
| Media type parameter | Accept: application/vnd.malwaparts.part+json;version=3 | A version per resource. Parts can reach version 3 while orders stay at 1 |

---

## 3. Dated Versions Pinned to Each Account

Stripe built the best known header model. Its versions are dates such as 2024-06-20 sent in a `Stripe-Version` header while the path has said /v1 for years.

Here is the model from the caller's side.

1. Your first API call pins your account to the newest version of that day.
2. Every later call without the header gets that pin. Code written years ago keeps its original shapes.
3. A `Stripe-Version` header overrides the pin for one call. Teams use it to test an upgrade one code path at a time.
4. Webhooks carry no request header. Each event is built in the account pin or in the version set on that endpoint.
5. You upgrade the pin in the Dashboard when ready and can roll back within 72 hours.

Inside there is one set of handlers that always builds the newest shape. Each breaking change ships with a small module that turns the newer shape back into the older one. A request walks back through them until it reaches its version.

![Two undo steps turn the newest shape back into the fields a caller pinned to March 2025 expects](../images/header-versioning/transforms.png)

*Old versions are undo steps and not old copies of the code.*

Square works the same way with `Square-Version` and a version set per app. Dates suit the model because they sort as text and show how old a contract is. The cost is that one call returns different shapes for two accounts. Support must ask for the pin and every undo module stays until the last account moves on.

> **Golden Rule**
> 
> Pin each account on its first call and move a pin only when its owner asks. A request with no header must mean the same thing next year as today.

---

## 4. When the Version Header Is Missing

Many callers will forget the header. The rule you pick for them decides who breaks on release day.

![A sent header that names a real release is served and an unknown date gets 400. Without a header the key's pin decides and a caller with no key gets the oldest release](../images/header-versioning/resolve.png)

*Header first and then the pin and then a safe fallback.*

| Fallback When Missing | Who Does It | Risk |
|---|---|---|
| The account pin | Stripe and Square | Two accounts get different shapes from one URL |
| The oldest supported version | GitHub serves 2022-11-28 which was its first dated version | Callers miss new fields and that version can never retire |
| The newest version | Rare in public APIs | Every release breaks callers who never sent the header |
| Reject with 400 | Notion requires Notion-Version | Safe but every first curl fails until people read the docs |

Use the account pin when callers have keys. For calls with no key serve your oldest supported version or reject them. Never fall back to the newest because every release then breaks the callers who read the docs least.

An unknown value such as 2025-12-01 gets a 400 with the real list. Quietly serving the nearest version hides typos.

---

## 5. Vary and the Echoed Version

A reply now depends on a header and not only on the URL. Caches and logs must be told.

```plaintext
HTTP/1.1 200 OK
Content-Type: application/json
Api-Version: 2025-08-01
Vary: Api-Version, Authorization
Cache-Control: public, max-age=60

{"id":"prt_6205","name":"Ball bearing 6205","pack":{"units":10,"form":"piece"},"inStock":true}
```

- `Vary: Api-Version` makes caches keep one copy per version. Add Authorization when the pin decides because the key then changes the reply.
- Media type versioning needs `Vary: Accept` for the same reason.
- CDNs often key only on headers their settings name. CloudFront keeps a header out of the cache key unless its cache policy names it.
- Echo the served version in a response header. GitHub sends `X-GitHub-Api-Version-Selected` back.
- Log the served version and its source on every line. Default access logs show only the URL.
- Browser code can read the echo only after `Access-Control-Expose-Headers` lists it.

![The CDN files the old app reply under the URL and hands it to the new app until Vary splits the copies](../images/header-versioning/cache.png)

*A cache that only sees the URL cannot tell two versions apart.*

---

## 6. Routing on the Header at the Gateway

A gateway can read the version header and send each version to its own servers. This helps when a new version is a rewrite running as a separate service.

```plaintext
map $http_api_version $parts_upstream {
    default        parts_2025;
    "2026-04-06"   parts_2026;
}

server {
    location /parts/ {
        proxy_pass http://$parts_upstream;
    }
}
```

| Gateway | How It Matches the Header |
|---|---|
| Nginx | A map on $http_api_version picks the upstream |
| Kong | A route with a headers rule |
| AWS Application Load Balancer | A listener rule with an HTTP header condition |
| Envoy and Istio | A route match on an exact header value |

Watch two traps. Nginx ignores request headers whose names contain `_` unless `underscores_in_headers` is on so `Api_Version` never arrives. The gateway must also share the app's rule for a missing header.

---

## 7. Pros and Cons of Header Versioning

Header versioning trades visibility for clean URLs and finer control.

| Side | Point | Why |
|---|---|---|
| Pro | Stable URLs | Links and webhook settings never change when versions move |
| Pro | Finer control | Versions per account or per resource and many small dated releases |
| Con | Invisible | The address bar and default logs never show it |
| Con | Harder to try | A browser tab cannot send it so people need curl with -H |
| Con | Mixed caches | Without Vary a CDN can serve one shape to everyone |
| Con | Lost on the way | Some proxies and CDNs strip custom headers or never pass them on |
| Con | Browser preflight | A custom request header triggers a CORS preflight |

- **Version in the Path**: Easy to see and test and cache. Every URL changes on a major bump.
- **Version in a Header**: Stable URLs and per account pins. Hidden unless you echo and log it.

The query string is a third home such as `?api-version=2024-10-21` on Azure. Compatibility rules and retiring old versions come later in this module.

---

## 8. A Real Story: The Spare Parts That All Went Out of Stock

Bathinda sits in the Malwa belt of Punjab. In April the combines run day and night and one broken bearing can stop a harvester for a day.

A startup there supplied spare parts to 540 workshops and shops from one warehouse. Shops ordered through billing software from four vendors and mechanics used the startup's own app. Founder Rupinder Virk had run a parts counter for years and developer Jaskaran Brar built the API with header versioning.

A request without `Api-Version` got the newest version and a CDN cached each part for 60 seconds by URL. On 6 April 2026 Jaskaran released a version that replaced `inStock` with a `stock` object showing exact counts.

Three of the four billing vendors had never sent the header. Their software found no inStock field and showed every part as out of stock in about 410 shops. Mechanic app 4.2 did send its version. Yet the CDN served whichever shape came first each minute so stock flickered on and off.

Logs showed the same URLs and the same 200s but no version. Finding the cause took most of a day while orders fell from about 1,900 a day to 640.

![Before the fix 410 shops saw no stock and orders fell to 640. After it no shop was hit and orders recovered](../images/header-versioning/story.png)

*The stock was fine. The missing header and the cache changed the shape.*

Jaskaran rebuilt the version rules that evening.

> 💡 **Step by Step**
> 
> - He pinned every existing key to the version it first integrated with. The three vendors landed on 2025-03-01.
> - A request without the header now used its key's pin. Calls with no key got the oldest release.
> - Replies carried `Vary: Api-Version, Authorization` and the CDN cache policy gained both headers.
> - Every reply echoed `Api-Version` and the access log recorded it beside the key.
> - Vendors tried the new shape with an override on one counter before asking Rupinder for a new pin.
> - Order webhooks were built in each vendor's pinned version.

Stock showed correctly that night. Within six weeks all four vendors had moved to 2026-04-06 on their own schedule.

---

## 9. Resolve Versions From Headers in Node.js

This demo serves one part in three dated versions from one URL. It resolves each version from the header or the pin and then compares two caches and three fallback rules.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const RELEASES = ["2025-03-01", "2025-08-01", "2026-04-06"];
const CHANGES = [
  { version: "2026-04-06", down: ({ stock, ...rest }) => ({ ...rest, inStock: stock.units > 0 }) },
  { version: "2025-08-01", down: ({ pack, ...rest }) => ({ ...rest, packSize: `${pack.units} ${pack.form}s` }) },
];
const ACCOUNTS = {
  key_vendor_a: { name: "vendor A", pin: "2025-03-01" },
  key_mech_app: { name: "mechanic app", pin: "2026-04-06" },
};
const parts = new Map([
  ["prt_6205", { id: "prt_6205", name: "Ball bearing 6205", pack: { units: 10, form: "piece" }, stock: { level: "high", units: 340 } }],
]);
const log = [];

const render = (part, version) => CHANGES.filter((c) => c.version > version).reduce((shape, c) => c.down(shape), part);

const resolve = (headers) => {
  const asked = headers["api-version"];
  if (asked) return RELEASES.includes(asked) ? { version: asked, from: "header" } : { unknown: asked };
  const account = ACCOUNTS[(headers.authorization ?? "").replace("Bearer ", "")];
  if (account) return { version: account.pin, from: `pin of ${account.name}` };
  return { version: RELEASES[0], from: "oldest default" };
};

const server = http.createServer((req, res) => {
  const picked = resolve(req.headers);
  const vary = { Vary: "Api-Version, Authorization" };
  if (picked.unknown) {
    log.push(`rejected ${picked.unknown}`);
    res.writeHead(400, { "Content-Type": "application/problem+json", ...vary });
    return res.end(JSON.stringify({ status: 400, title: `Unknown API version ${picked.unknown}`, supported: RELEASES }));
  }
  log.push(`served ${picked.version} from ${picked.from}`);
  const part = parts.get(req.url.split("/")[2]);
  res.writeHead(200, { "Content-Type": "application/json", "Api-Version": picked.version, ...vary });
  res.end(JSON.stringify(render(part, picked.version)));
});
await new Promise((r) => server.listen(0, r));
const PATH = "/parts/prt_6205";
const url = `http://localhost:${server.address().port}${PATH}`;

const call = async (label, headers = {}) => {
  const res = await fetch(url, { headers });
  const body = await res.text();
  console.log(`${label.padEnd(34)} ${res.status}  echo ${(res.headers.get("api-version") ?? "none").padEnd(10)}  log: ${log.at(-1)}`);
  console.log(`  ${body}`);
  return res;
};

console.log(`GET ${PATH} with a different Api-Version each time`);
for (const version of RELEASES) await call(`Api-Version: ${version}`, { "Api-Version": version });

console.log("\nNo Api-Version header");
await call("vendor A key", { Authorization: "Bearer key_vendor_a" });
await call("mechanic app key", { Authorization: "Bearer key_mech_app" });
await call("no key at all");
const last = await call("vendor A key with override", { Authorization: "Bearer key_vendor_a", "Api-Version": "2026-04-06" });
console.log(`  Vary on every reply: ${last.headers.get("vary")}`);

console.log("\nA version that was never released");
await call("Api-Version: 2025-12-01", { "Api-Version": "2025-12-01" });

const makeCdn = (honourVary) => {
  const store = new Map();
  let vary = "";
  const keyFor = (h) => (honourVary ? `${PATH} ${vary.split(", ").map((name) => h[name] ?? "-").join(" ")}` : PATH);
  return async (label, headers) => {
    let entry = store.get(keyFor(headers));
    const result = entry ? "HIT " : "MISS";
    if (!entry) {
      const res = await fetch(url, { headers });
      vary = res.headers.get("vary");
      entry = { served: res.headers.get("api-version"), body: await res.text() };
      store.set(keyFor(headers), entry);
    }
    const wanted = headers["Api-Version"];
    const verdict = entry.served === wanted ? "right shape" : "WRONG SHAPE";
    console.log(`  ${result}  ${label.padEnd(12)} wants ${wanted}  gets ${entry.served}  ${verdict}`);
  };
};

const visits = [["old app", "2025-08-01"], ["new app", "2026-04-06"], ["old app", "2025-08-01"], ["new app", "2026-04-06"]];
for (const [title, honour] of [["CDN keyed by URL only", false], ["CDN that honours Vary", true]]) {
  console.log(`\n${title}`);
  const cdn = makeCdn(honour);
  for (const [label, version] of visits) await cdn(label, { "Api-Version": version });
}

console.log("\nWhat a caller with no header gets across the 2026-04-06 release");
const before = RELEASES.slice(0, 2);
const defaults = {
  oldest: (list) => list[0],
  newest: (list) => list.at(-1),
  "account pin": () => ACCOUNTS.key_vendor_a.pin,
};
for (const [policy, pick] of Object.entries(defaults)) {
  const a = pick(before);
  const b = pick(RELEASES);
  const fields = (v) => Object.keys(render(parts.get("prt_6205"), v)).join(",");
  const change = fields(a) === fields(b) ? "same fields" : `fields change from ${fields(a)} to ${fields(b)}`;
  console.log(`  ${policy.padEnd(12)} ${a} then ${b}  ${change}`);
}

server.closeAllConnections();
server.close();
```

Save the file as header_versioning.mjs and run `node header_versioning.mjs` in a terminal.

```plaintext
GET /parts/prt_6205 with a different Api-Version each time
Api-Version: 2025-03-01            200  echo 2025-03-01  log: served 2025-03-01 from header
  {"id":"prt_6205","name":"Ball bearing 6205","inStock":true,"packSize":"10 pieces"}
Api-Version: 2025-08-01            200  echo 2025-08-01  log: served 2025-08-01 from header
  {"id":"prt_6205","name":"Ball bearing 6205","pack":{"units":10,"form":"piece"},"inStock":true}
Api-Version: 2026-04-06            200  echo 2026-04-06  log: served 2026-04-06 from header
  {"id":"prt_6205","name":"Ball bearing 6205","pack":{"units":10,"form":"piece"},"stock":{"level":"high","units":340}}

No Api-Version header
vendor A key                       200  echo 2025-03-01  log: served 2025-03-01 from pin of vendor A
  {"id":"prt_6205","name":"Ball bearing 6205","inStock":true,"packSize":"10 pieces"}
mechanic app key                   200  echo 2026-04-06  log: served 2026-04-06 from pin of mechanic app
  {"id":"prt_6205","name":"Ball bearing 6205","pack":{"units":10,"form":"piece"},"stock":{"level":"high","units":340}}
no key at all                      200  echo 2025-03-01  log: served 2025-03-01 from oldest default
  {"id":"prt_6205","name":"Ball bearing 6205","inStock":true,"packSize":"10 pieces"}
vendor A key with override         200  echo 2026-04-06  log: served 2026-04-06 from header
  {"id":"prt_6205","name":"Ball bearing 6205","pack":{"units":10,"form":"piece"},"stock":{"level":"high","units":340}}
  Vary on every reply: Api-Version, Authorization

A version that was never released
Api-Version: 2025-12-01            400  echo none        log: rejected 2025-12-01
  {"status":400,"title":"Unknown API version 2025-12-01","supported":["2025-03-01","2025-08-01","2026-04-06"]}

CDN keyed by URL only
  MISS  old app      wants 2025-08-01  gets 2025-08-01  right shape
  HIT   new app      wants 2026-04-06  gets 2025-08-01  WRONG SHAPE
  HIT   old app      wants 2025-08-01  gets 2025-08-01  right shape
  HIT   new app      wants 2026-04-06  gets 2025-08-01  WRONG SHAPE

CDN that honours Vary
  MISS  old app      wants 2025-08-01  gets 2025-08-01  right shape
  MISS  new app      wants 2026-04-06  gets 2026-04-06  right shape
  HIT   old app      wants 2025-08-01  gets 2025-08-01  right shape
  HIT   new app      wants 2026-04-06  gets 2026-04-06  right shape

What a caller with no header gets across the 2026-04-06 release
  oldest       2025-03-01 then 2025-03-01  same fields
  newest       2025-08-01 then 2026-04-06  fields change from id,name,pack,inStock to id,name,pack,stock
  account pin  2025-03-01 then 2025-03-01  same fields
```

Here is what each part of the code does.

1. **RELEASES and CHANGES.** The dated versions plus one undo step per breaking change.
2. **render.** Applies every undo step newer than the requested version to the newest shape.
3. **resolve.** Tries the header and then the pin and then the oldest release. Unknown dates are rejected.
4. **The server.** Echoes Api-Version and sends Vary and logs where the version came from.
5. **makeCdn.** A tiny cache keyed by the URL alone or by the headers that Vary names.
6. **defaults.** Compares three fallback rules across the 2026-04-06 release.

Notice that vendor A and the mechanic app send no header to the same URL and still get different shapes. The override changes one call while the pin stays put. The URL keyed cache hands the new app the old shape twice. Only the newest rule changes fields under a caller who changed nothing.

Try these changes yourself.

1. Add a 2026-09-01 release that renames name to title with its undo step.
2. Read `Accept: application/vnd.malwaparts.part+json;version=2` and map the number to a release.
3. Reject callers with no key and see which output lines change.

---

## 10. Common Mistakes

These mistakes make header versioning hurt the very clients it should protect.

- Sending a missing header to the newest version.
- Forgetting Vary so a cache hands one version to everyone.
- Not echoing the served version and not logging it.
- Quietly serving something for an unknown version instead of a 400.
- Naming the header with `_` so Nginx drops it.
- Forgetting that webhooks need a version too.

---

## 11. Interview Questions

Interviewers ask these to check that you know where a version can live and what it costs.

| Question | Short Answer |
|---|---|
| What is header versioning? | The version travels in a request header or the Accept media type while the URL stays the same. |
| How does Stripe version its API? | Dated versions. Each account is pinned on its first call and a Stripe-Version header overrides that per request. |
| What should happen when no version header arrives? | Use the account pin. Without one serve the oldest live version or return 400. Never the newest. |
| Why send Vary: Api-Version? | So caches keep one copy per version and never hand one version's body to another client. |
| How is media type versioning different? | The version is a parameter on a vendor type in Accept. It allows a version per resource and needs Vary: Accept. |
| What are the downsides of header versioning? | Hidden from URLs and logs and harder to try in a browser. Proxies and CDNs can drop the header. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- Header versioning keeps the URL fixed and sends the version in a header or in Accept.
- Stripe pins each account to a dated version and lets one request override it.
- Build old versions as undo steps over one newest shape.
- A missing header means the pin or the oldest version and never the newest.
- Send Vary and echo the served version and log it.
- Gateways can route on the header but some proxies drop it.

The next lesson **Query Parameter Versioning** moves the version into the query string and weighs it against the path and the header.
