# API Deprecation

*API Design › API Versioning*

Source: https://algorithmxlr8.io/api-design/api-deprecation

Every API version grows old. A field gets a bad name or a whole version carries a design you regret. You cannot just delete it because real code still calls it every minute. **API deprecation** is the planned way to say that something works today but stops on a known date.

![v1 is marked deprecated and a policy sets a sunset date. Headers and emails reach every client and calls are counted per key. Brownouts wake silent clients and on sunset day v1 answers 410 Gone](../images/api-deprecation/overview.png)

*Six steps take an old version from deprecated to gone.*

This lesson covers deprecation versus removal and the policy behind it. You will send the Deprecation and Sunset headers and flag old parts in OpenAPI. Then you will count callers per key and run brownouts and answer 410 Gone. A story from Dhule shows how a one line changelog note left 23 trucks waiting.

---

## 1. Understanding the Words

These words come up every time a team retires part of an API.

- **Deprecated:** Works and is supported but has an announced end. New code should avoid it.
- **Sunset:** The moment a deprecated part stops working.
- **Removed:** Gone for good. Calls fail with a clear error.
- **Deprecation policy:** A published page that says how much notice each kind of client gets.
- **Successor:** The endpoint or version that replaces the old one.
- **Brownout:** A short planned outage of the old version so silent clients notice early.
- **Exception:** A written extension with an end date for one slow client.

> 💡 **Think of It Like This**
> 
> Think about a housing society closing its back gate because the lane behind it is being widened. The committee pins a notice on every lift door and posts in the residents' group. A board at the gate shows the closing date.
> 
> The guard reminds each walker and the secretary counts them every morning. On two Sundays the gate stays locked for an hour so regulars find the main gate. On the last day a board on the locked gate points the way. One elderly resident gets a key for one more month.
> 
> **The open gate with a notice is a deprecated API and the closing date is its sunset. Lift notices are the changelog and emails. The guard's reminder is a response header and the morning count is usage per key. Each locked Sunday hour is a brownout. The board on the locked gate is 410 Gone and the spare key is a partner exception.**

---

## 2. Deprecated Is Not Removed

Teams mix these two words up and their clients pay for it.

Deprecated is a warning and removed is the end. During the notice period between them the old part works exactly as before and still gets security fixes.

- **Deprecated**: Answers 200 as before with two warning headers on every reply. The docs show a warning and a link to its successor.
- **Removed**: Answers 410 Gone with a body that names the replacement. The docs say when it went and where to go.

You can deprecate a field or an endpoint or a whole version. A deprecated field usually stays until the next major version because removing it breaks clients.

> **Golden Rule**
> 
> Deprecated means it still works. If a deprecated endpoint starts failing or slowing down before its sunset you broke your own promise.

---

## 3. Write the Policy Down

Clients plan their work around your promises. A policy lets them read those promises before they build.

| Audience | Minimum Notice | Who Gets Told |
|---|---|---|
| Public API | 6 to 12 months | Every key owner who called it and the changelog |
| Partner API | What the contract says and often 12 months | A named contact by email and a call |
| Internal API | 1 to 3 months | The team behind every calling service |

Large cloud providers often promise a year for public features. Internal notice can be shorter because you can see every caller. Partner terms belong in the contract so nobody argues later.

The page should also say where notices appear and promise a successor and a migration guide every time. Publish it beside the docs and link it from every notice.

---

## 4. Warn the Code With Headers

People read emails but code reads headers. Two small standards let your API warn the calling code on every deprecated reply.

![Deprecation @1768415400 means deprecated since 15 January 2026. Sunset at 18:30 GMT on 30 September means midnight in India. One Link points to a page about the change and another to the new version](../images/api-deprecation/headers.png)

*Four short lines say what changed and when and where to go.*

Here is a full v1 reply.

```plaintext
HTTP/1.1 200 OK
Content-Type: application/json
Deprecation: @1768415400
Sunset: Wed, 30 Sep 2026 18:30:00 GMT
Link: <https://docs.dhuleloads.in/migrate/v1-to-v2>; rel="deprecation"; type="text/html", <https://api.dhuleloads.in/v2/loads>; rel="successor-version"
```

- **Deprecation** comes from RFC 9745 of 2025. Its value is @ and then Unix seconds.
- **Sunset** comes from RFC 8594. Its value is an HTTP date and HTTP dates are always in GMT.
- The sunset should never come before the deprecation date.
- `rel="deprecation"` points to a page for humans. `rel="successor-version"` from RFC 5829 points to the replacement.
- Send them on every reply of the deprecated resource and not only on errors.
- Skip the old `Warning` header because RFC 9111 made it obsolete.

---

## 5. Flag It in the Contract

Your OpenAPI file is what docs tools and SDK generators read. Mark the old parts there too.

```plaintext
paths:
  /v1/loads:
    get:
      deprecated: true
      summary: List open loads. Use GET /v2/loads instead.
      description: Sunset on 1 October 2026 IST. Guide at https://docs.dhuleloads.in/migrate/v1-to-v2
      x-sunset: "2026-10-01T00:00:00+05:30"
  /v2/loads:
    get:
      parameters:
        - name: city
          in: query
          deprecated: true
          description: Use fromCity.
          schema:
            type: string
components:
  schemas:
    Load:
      properties:
        truckType:
          type: string
          deprecated: true
          description: Use vehicle.code instead.
```

OpenAPI 3 allows `deprecated: true` on an operation or a parameter or a schema property. Swagger UI strikes the item through and many generated SDKs mark the method as deprecated. The flag carries no date. So put the date and the replacement in the description or in a custom field such as `x-sunset`.

GraphQL has the `@deprecated(reason: "Use vehicle")` directive and Protocol Buffers has `[deprecated = true]` on a field.

---

## 6. Tell Clients Through Every Channel

No single channel reaches everyone. The person who wrote the integration may have left and the code may run on a PC nobody opens.

| Channel | Who It Reaches |
|---|---|
| Changelog and docs | Developers who read your docs |
| Email to owners of active keys | The account behind each key that called |
| Dashboard banner | Anyone who logs in to your portal |
| SDK warning | Developers who read their logs |
| Response headers | Code and gateways and monitoring |
| Phone call | Partners and big accounts |

Email only owners of keys that called the old version. A blast to every user teaches people to ignore you. Each bounced email is a client you still have to find.

```js
const warned = new Set();

export async function request(path, init) {
  const res = await fetch(BASE_URL + path, init);
  const sunset = res.headers.get("sunset");
  if (sunset && !warned.has(path)) {
    warned.add(path);
    process.emitWarning(`${path} is deprecated and stops on ${sunset}`, {
      type: "DeprecationWarning",
      code: "DHULELOADS_V1",
    });
  }
  return res;
}
```

Warn once per process. A warning in every log line gets filtered out within a day.

---

## 7. Count Who Still Calls Before You Switch Off

An announcement does not prove that anyone moved. Only your logs can tell you that.

![Near the sunset date the team reports v1 calls for each key. With no calls in 45 days it is safe to switch off. Otherwise it reaches the owner and runs a brownout and checks again](../images/api-deprecation/readiness.png)

*The report says when it is safe. The calendar does not.*

- Log the API key and version and endpoint for every call.
- Count keys and not requests. One call a month can be a billing run that matters a lot.
- Look back 30 to 45 days at least. Monthly jobs hide in a 7 day window.
- Map each key to an owner so the report becomes a call list.

> **Golden Rule**
> 
> Never switch off anything you have not measured. The sunset date is the plan and the report per key is the proof.

---

## 8. Brownouts Wake Silent Clients

Some clients never read email or logs and notice only a failure. A brownout gives them that failure early and briefly while you can still help.

1. Announce the brownout dates a few weeks ahead.
2. Start with one hour on a weekday morning when people are at work to notice.
3. Make each one longer such as four hours and then a full day.
4. Answer 410 with a body that says it is a brownout and gives the last date.
5. Send `Cache-Control: no-store` because caches may keep a 410 even without cache headers.
6. Skip keys with a written exception and watch support during each window.

GitHub ran planned brownouts before it stopped accepting account passwords for Git operations in 2021. Each short outage pushed more people to tokens before the real cut.

---

## 9. What Happens on the Sunset Date

On the sunset date the old part stops working. How it stops matters as much as when.

```plaintext
HTTP/1.1 410 Gone
Content-Type: application/problem+json
Link: <https://api.dhuleloads.in/v2/loads>; rel="successor-version"

{
  "type": "https://docs.dhuleloads.in/problems/version-removed",
  "title": "API v1 has been removed",
  "status": 410,
  "detail": "v1 stopped on Wed, 30 Sep 2026 18:30:00 GMT. Call https://api.dhuleloads.in/v2/loads instead.",
  "migrationGuide": "https://docs.dhuleloads.in/migrate/v1-to-v2"
}
```

- **410 Gone** says the resource existed and will not come back. A 404 sends developers hunting for a typo and a 500 makes them retry.
- The Problem Details body from RFC 9457 names the successor and the guide.
- Keep answering 410 for months so your logs show who still knocks.
- Never send old calls to v2 on the quiet or reuse the old path.

---

## 10. Exceptions for Big Partners

Sometimes a big partner cannot finish in time. Saying no can cost you the account and saying yes to everyone makes the sunset meaningless.

- **A Good Exception**: Written down with one end date for named keys only. Comes with a plan and weekly check ins and often a fee.
- **A Bad Exception**: A spoken promise to keep v1 a bit longer. Soon the date slips for everyone and the old code lives for years.

Keep the exception list in config and apply it per key. Everyone else keeps the original date.

---

## 11. A Real Story: The Switch Off That Lasted 80 Minutes

Dhule sits where the old Mumbai Agra highway meets the road from Surat to Nagpur. Thousands of trucks pass through daily.

A startup there matched loads with empty trucks for about 300 transporters and eight partners who called its API. Founder Ujwala Bagul had run her father's transport office for ten years. Developer Swapnil Deore built the API.

In January Swapnil launched v2 with weights in kilograms and proper paging. Ujwala added one line to the changelog saying v1 would end on 31 March. At 6 AM that day Swapnil switched v1 off.

Fifty two keys were still calling v1. One belonged to an onion exporter and another to a weighbridge PC at a yard in Sakri. Nobody there read changelogs. In 80 minutes 286 bookings failed and 23 loaded trucks stood waiting before Swapnil turned v1 back on.

Nine owner emails bounced because those people had left. Ujwala set a new sunset of 1 October and this time they followed a plan.

> 💡 **Step by Step**
> 
> - She published six months of notice for public and partner keys.
> - Every v1 reply carried both headers and a Link to the guide.
> - Swapnil built a 45 day report per key. His first 7 day version missed a cold storage that billed through v1 monthly.
> - Each owner on that report got monthly emails and a dashboard banner.
> - Ujwala phoned every company whose email bounced.
> - Brownouts ran for one hour on 12 August and four hours on 2 September and a full day on 16 September.
> - The exporter was mid ERP upgrade so its key got a written exception until 1 December.
> - On 1 October every other v1 call got 410 Gone.

The brownouts did what the emails could not.

![52 keys called v1 on 1 April and 14 were left on 1 August. A one hour brownout left 6 and a four hour one left 2. A full day brownout left 1 key with an exception](../images/api-deprecation/brownouts.png)

*Each brownout found clients that no email had reached.*

The Sakri yard manager phoned support twenty minutes into the first brownout. His nephew had written the weighbridge script and nobody there had heard of v2.

![On 31 March 286 bookings failed and 23 trucks waited until the team rolled back. On 1 October only the exception was left and nothing failed](../images/api-deprecation/results.png)

*Same API and the same kind of date. This time every caller knew.*

The exporter moved on 18 November and Swapnil deleted the v1 code.

---

## 12. Run a Deprecation Lifecycle in Node.js

This demo runs a small loads API with a deprecated v1 and a current v2. A fake clock moves through the story so the output never changes.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";

const API = "https://api.dhuleloads.in";
const GUIDE = "https://docs.dhuleloads.in/migrate/v1-to-v2";
const HOUR = 3600000;
const DAY = 24 * HOUR;
const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

const ist = (s) => Date.parse(`${s}+05:30`);
const httpDate = (t) => new Date(t).toUTCString();
const shortDate = (t) => {
  const d = new Date(t + 5.5 * HOUR);
  return `${d.getUTCDate()} ${MONTHS[d.getUTCMonth()]}`;
};

const policy = {
  deprecatedAt: ist("2026-01-15T00:00:00"),
  sunsetAt: ist("2026-10-01T00:00:00"),
  brownouts: [
    { from: ist("2026-08-12T10:00:00"), hours: 1 },
    { from: ist("2026-09-02T10:00:00"), hours: 4 },
    { from: ist("2026-09-16T00:00:00"), hours: 24 },
  ],
  exceptions: { key_exporter: ist("2026-12-01T00:00:00") },
};

const owners = {
  key_cold: "cold storage billing (public)",
  key_driver: "driver app (internal)",
  key_exporter: "onion exporter (partner)",
  key_sakri: "Sakri yard weighbridge (public)",
};

const loads = [
  { id: "LD101", from: "Dhule", to: "Indore", kg: 9000 },
  { id: "LD102", from: "Sakri", to: "Surat", kg: 12000 },
];

let now = 0;
const calls = [];

const sunsetFor = (key) => policy.exceptions[key] ?? policy.sunsetAt;
const brownoutAt = (t) => policy.brownouts.find((b) => t >= b.from && t < b.from + b.hours * HOUR);

const gone = (res, type, title, detail, extra = {}) => {
  res.writeHead(410, {
    "Content-Type": "application/problem+json",
    Link: `<${API}/v2/loads>; rel="successor-version"`,
    ...extra,
  });
  res.end(JSON.stringify({ type, title, status: 410, detail, migrationGuide: GUIDE }));
};

const server = http.createServer((req, res) => {
  const key = req.headers["x-api-key"];
  const path = new URL(req.url, "http://local").pathname;
  const at = now;
  res.on("finish", () => calls.push({ key, path, at, status: res.statusCode }));

  if (path === "/v2/loads") {
    res.writeHead(200, { "Content-Type": "application/json" });
    return res.end(JSON.stringify({ data: loads.map(({ id, from, to, kg }) => ({ id, from, to, weightKg: kg })) }));
  }
  if (path !== "/v1/loads") {
    res.writeHead(404);
    return res.end();
  }

  const sunset = sunsetFor(key);
  if (now >= sunset) {
    return gone(res,
      "https://docs.dhuleloads.in/problems/version-removed",
      "API v1 has been removed",
      `v1 stopped on ${httpDate(sunset)}. Call ${API}/v2/loads instead.`);
  }
  const brownout = policy.exceptions[key] ? null : brownoutAt(now);
  if (brownout) {
    return gone(res,
      "https://docs.dhuleloads.in/problems/v1-brownout",
      "Planned brownout of API v1",
      `v1 is off for ${brownout.hours} ${brownout.hours === 1 ? "hour" : "hours"} as a warning. It stops for good on ${httpDate(sunset)}.`,
      { "Cache-Control": "no-store" });
  }

  res.writeHead(200, {
    "Content-Type": "application/json",
    Deprecation: `@${policy.deprecatedAt / 1000}`,
    Sunset: httpDate(sunset),
    Link: `<${GUIDE}>; rel="deprecation"; type="text/html", <${API}/v2/loads>; rel="successor-version"`,
  });
  res.end(JSON.stringify(loads.map(({ id, from, to, kg }) => ({ id, from, to, weight: `${kg / 100} quintal` }))));
});

await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
const base = `http://127.0.0.1:${server.address().port}`;

const warned = new Set();
const sdkGet = async (key, path) => {
  const res = await fetch(base + path, { headers: { "X-Api-Key": key } });
  const sunset = res.headers.get("sunset");
  let warning = null;
  if (sunset && res.headers.get("deprecation") && !warned.has(path)) {
    warned.add(path);
    warning = `sdk warning: ${path} is deprecated and stops on ${sunset}`;
  }
  return { status: res.status, headers: res.headers, body: await res.json(), warning };
};

const show = async (key, path, headers = []) => {
  const r = await sdkGet(key, path);
  console.log(`${key.padEnd(13)} GET ${path}  ${r.status}`);
  const found = headers.filter((h) => r.headers.get(h));
  for (const h of found) console.log(`  ${h}: ${r.headers.get(h)}`);
  if (headers.length && !found.length) console.log(`  no ${headers.join(" or ")} header`);
  if (r.warning) console.log(`  ${r.warning}`);
  return r;
};

console.log("== 2 Apr: v1 is deprecated and still works");
now = ist("2026-04-02T09:00:00");
await show("key_sakri", "/v1/loads", ["Deprecation", "Sunset", "Link"]);
await show("key_sakri", "/v1/loads");
await show("key_driver", "/v2/loads", ["Deprecation", "Sunset"]);

const quiet = async (key, path) => fetch(base + path, { headers: { "X-Api-Key": key } }).then((r) => r.arrayBuffer());
calls.length = 0;
for (let t = ist("2026-06-17T09:00:00"); t <= ist("2026-07-31T09:00:00"); t += DAY) {
  now = t;
  await quiet("key_driver", "/v2/loads");
  await quiet("key_exporter", "/v1/loads");
  await quiet("key_sakri", "/v1/loads");
  if (shortDate(t).startsWith("1 ")) await quiet("key_cold", "/v1/loads");
}

const report = (asOf, days) => {
  const rows = new Map();
  for (const c of calls) {
    if (c.path !== "/v1/loads" || c.at < asOf - days * DAY || c.at > asOf) continue;
    const row = rows.get(c.key) ?? { count: 0, last: 0 };
    row.count += 1;
    row.last = Math.max(row.last, c.at);
    rows.set(c.key, row);
  }
  return [...rows].sort(([a], [b]) => a.localeCompare(b));
};

console.log("\n== 1 Aug: who still calls v1");
const asOf = ist("2026-08-01T00:00:00");
for (const days of [7, 45]) console.log(`last ${String(days).padStart(2)} days: ${report(asOf, days).map(([k]) => k).join(" ")}`);
console.log("key           owner                            v1 calls  last call");
for (const [key, row] of report(asOf, 45)) {
  console.log(`${key.padEnd(13)} ${owners[key].padEnd(32)} ${String(row.count).padEnd(9)} ${shortDate(row.last)}`);
}

console.log("\n== 12 Aug 10:30: brownout window");
now = ist("2026-08-12T10:30:00");
const b = await show("key_sakri", "/v1/loads", ["Cache-Control"]);
console.log(`  ${b.body.title}. ${b.body.detail}`);
await show("key_exporter", "/v1/loads", ["Sunset"]);
now = ist("2026-08-12T11:30:00");
await show("key_sakri", "/v1/loads");

console.log("\n== 1 Oct: sunset day");
now = ist("2026-10-01T09:00:00");
const g = await show("key_sakri", "/v1/loads", ["Content-Type", "Link"]);
console.log(JSON.stringify(g.body, null, 2));
await show("key_exporter", "/v1/loads", ["Sunset"]);
await show("key_driver", "/v2/loads");

console.log("\n== 1 Dec: the partner exception ends");
now = ist("2026-12-01T09:00:00");
const e = await show("key_exporter", "/v1/loads");
console.log(`  ${e.body.title}`);

const knocking = [...new Set(calls.filter((c) => c.status === 410 && c.at >= policy.sunsetAt).map((c) => c.key))].sort();
console.log(`keys that got 410 Gone after sunset: ${knocking.join(" ")}`);

server.close();
```

Save the file as api_deprecation.mjs and run `node api_deprecation.mjs` in a terminal.

```plaintext
== 2 Apr: v1 is deprecated and still works
key_sakri     GET /v1/loads  200
  Deprecation: @1768415400
  Sunset: Wed, 30 Sep 2026 18:30:00 GMT
  Link: <https://docs.dhuleloads.in/migrate/v1-to-v2>; rel="deprecation"; type="text/html", <https://api.dhuleloads.in/v2/loads>; rel="successor-version"
  sdk warning: /v1/loads is deprecated and stops on Wed, 30 Sep 2026 18:30:00 GMT
key_sakri     GET /v1/loads  200
key_driver    GET /v2/loads  200
  no Deprecation or Sunset header

== 1 Aug: who still calls v1
last  7 days: key_exporter key_sakri
last 45 days: key_cold key_exporter key_sakri
key           owner                            v1 calls  last call
key_cold      cold storage billing (public)    1         1 Jul
key_exporter  onion exporter (partner)         45        31 Jul
key_sakri     Sakri yard weighbridge (public)  45        31 Jul

== 12 Aug 10:30: brownout window
key_sakri     GET /v1/loads  410
  Cache-Control: no-store
  Planned brownout of API v1. v1 is off for 1 hour as a warning. It stops for good on Wed, 30 Sep 2026 18:30:00 GMT.
key_exporter  GET /v1/loads  200
  Sunset: Mon, 30 Nov 2026 18:30:00 GMT
key_sakri     GET /v1/loads  200

== 1 Oct: sunset day
key_sakri     GET /v1/loads  410
  Content-Type: application/problem+json
  Link: <https://api.dhuleloads.in/v2/loads>; rel="successor-version"
{
  "type": "https://docs.dhuleloads.in/problems/version-removed",
  "title": "API v1 has been removed",
  "status": 410,
  "detail": "v1 stopped on Wed, 30 Sep 2026 18:30:00 GMT. Call https://api.dhuleloads.in/v2/loads instead.",
  "migrationGuide": "https://docs.dhuleloads.in/migrate/v1-to-v2"
}
key_exporter  GET /v1/loads  200
  Sunset: Mon, 30 Nov 2026 18:30:00 GMT
key_driver    GET /v2/loads  200

== 1 Dec: the partner exception ends
key_exporter  GET /v1/loads  410
  API v1 has been removed
keys that got 410 Gone after sunset: key_exporter key_sakri
```

Here is what each part of the code does.

1. **policy.** Holds the dates and three brownout windows and one partner exception.
2. **The server.** Logs each call with its key and status. It answers 410 after that key's sunset or inside a brownout and adds the headers otherwise.
3. **gone.** Builds the error body with the successor and the guide.
4. **sdkGet.** Plays the SDK and returns one warning per path.
5. **report.** Lists keys that called v1 inside a window.

Notice that only the 45 day report catches the cold storage key. The brownout returns 410 with `no-store` and an hour later the same call works. The exporter sees its own later Sunset date.

Try these changes yourself.

1. Add a second exception and check that brownouts skip it.
2. Print a call list of owners whose keys got a 410 during a brownout.
3. Add a `city` query parameter to v2 and count which keys still send it after you deprecate it.

---

## 13. Common Mistakes

These mistakes turn a planned retirement into an outage.

- Announcing a removal in the changelog alone.
- Switching off on the calendar date without a report per key.
- Measuring over one week and missing monthly jobs.
- Answering 404 or 500 on the sunset date instead of 410 with a pointer.
- Running brownouts without notice or at night.
- Letting one partner's extension move the date for everyone.

---

## 14. Interview Questions

These questions test whether you can retire an API without hurting the people who use it.

| Question | Short Answer |
|---|---|
| How is deprecated different from removed? | Deprecated still answers but has an end date. Removed fails with 410. |
| How much notice should clients get? | Often 6 to 12 months for public APIs and the contract terms for partners. |
| Which headers announce a deprecation? | Deprecation from RFC 9745 and Sunset from RFC 8594 with a Link to the guide. |
| How do you mark a field deprecated in OpenAPI? | Set deprecated to true on it and describe the replacement. |
| What is a brownout? | A short planned outage of the old version that wakes up silent clients. |
| What should the old endpoint return after sunset? | 410 Gone with a body naming the new version. |
| How do you handle a big partner that needs more time? | A written exception with an end date for its keys only. |

---

## 15. Quick Revision

Here is the whole lesson in a few lines.

- Deprecated parts still answer while removed parts return 410.
- Publish notice periods for public and partner and internal clients.
- Send Deprecation and Sunset headers with links to the guide and successor.
- Flag old operations and fields in OpenAPI.
- Tell clients through every channel.
- Count callers per key and run brownouts before the last date.
- Keep partner exceptions written and short.

The next lesson **Version Migration Strategy** plans the whole move from one version to the next so clients cross over in small and safe steps.
