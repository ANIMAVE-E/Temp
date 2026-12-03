# OWASP API Security Top 10

*API Design › API Security*

Source: https://algorithmxlr8.io/api-design/owasp-api-security-top-10

Most API breaches need no clever trick. An attacker changes an id in the URL or calls a route the app never shows or runs a normal flow ten thousand times. The **OWASP API Security Top 10** names the ten risks behind most of these breaches.

![Ten risks in two columns. API1 to API4 and API7 came in earlier lessons. API5 and API6 and API8 and API9 and API10 are taught here](../images/owasp-api-security-top-10/overview.png)

*Half the list is already familiar.*

This lesson explains the list and how it differs from the general OWASP Top 10. Each 2023 item gets an example and a main defence. A story from Sri Vijaya Puram shows bots emptying ferries that looked sold out. Then comes a review checklist and a scanner that tests one flaw per item.

---

## 1. Understanding the Words

These words come up in every API security review.

- **OWASP:** The Open Worldwide Application Security Project. A nonprofit that publishes free security guides.
- **Object level:** Who may touch one record such as booking B101.
- **Property level:** Who may read or write one field such as walletBalance.
- **Function level:** Who may call one action such as cancelling a sailing.
- **Business flow:** A sequence that earns or costs money such as holding seats.
- **Upstream API:** A partner API that your own server calls.

> 💡 **Think of It Like This**
> 
> Think about a food safety inspector visiting a restaurant kitchen. She does not taste every dish. She walks a short printed checklist. Are raw and cooked foods kept apart? Is the water tested? Are there signs of rats?
> 
> The checklist grew out of years of food poisoning cases and gets revised when new trouble appears. A sensible owner walks it himself before she comes. Passing does not prove nobody will fall sick. It proves the usual causes are under control.
> 
> **The checklist is the OWASP API Security Top 10 and the poisoning cases are real breaches. The revision is the 2023 edition. The owner's walk is your review before each release. Passing sets a floor and not a ceiling.**

---

## 2. Why APIs Got Their Own List

OWASP has published its general Top 10 for web apps since 2003. APIs fail in other places so OWASP released a separate API list in 2019 and a second edition in 2023.

No page layer hides ids and fields because the client gets raw JSON. Every route is reachable by a script and not only through your buttons. Teams also run many versions and hosts at once and lose track of them.

- **Web App Top 10**: For any web application. Strong on injection and cryptography and outdated components.
- **API Top 10**: For APIs only. Three of its top five items are authorization failures.

The 2023 edition dropped injection and logging as separate items. Injection through partner data now sits under API10. Teams that need a full requirement list use OWASP ASVS.

---

## 3. Five Risks You Already Know

Earlier lessons taught these five in depth. Here each gets one line of reminder.

- **API1 Broken Object Level Authorization.** The API acts on a record without checking the caller may touch it. `GET /bookings/B102` with your token returns a stranger's ticket. Scope every query by the caller. Covered in Resource Level Authorization.
- **API2 Broken Authentication.** Logins or tokens can be guessed or forged. Example: unlimited password tries on `POST /login`. Use attempt limits and MFA and full token checks. Covered in Basic Authentication and JWT Authentication.
- **API3 Broken Object Property Level Authorization.** Right record but wrong fields. `PATCH /me` accepts walletBalance or a read returns passwordHash. Use DTOs that name allowed fields. Covered in Request DTOs and Response DTOs.
- **API4 Unrestricted Resource Consumption.** Nothing caps the work or money one caller can burn such as `?limit=100000` or endless paid OTP texts. Use page caps and size limits and rate limits. Covered in Rate Limiting and Throttling.
- **API7 Server Side Request Forgery.** Your server fetches a URL the caller chose such as cloud metadata at `169.254.169.254`. Parse and resolve and refuse private addresses on every hop. Covered in Input Sanitization.

---

## 4. API5 Function Level Authorization

API1 asks whether you may touch this record. API5 asks whether you may call this action at all.

Say a ferry app shows a Cancel sailing button only to operators. The route `POST /admin/sailings/12/cancel` checks only for a valid token. A customer who reads the JavaScript bundle or guesses the admin prefix can cancel a full ferry.

![A request first needs a listed route or gets 404. Then the role needs the route permission or gets 403 for API5. Then the caller needs this record or gets 404 for API1](../images/owasp-api-security-top-10/function.png)

*Function check first and the record check after it.*

Every route declares its permission and the server refuses to start if one is missing.

```js
const routes = [
  { method: "GET", path: "/sailings", perm: "public" },
  { method: "POST", path: "/holds", perm: "hold.create" },
  { method: "POST", path: "/admin/sailings/:id/cancel", perm: "sailing.cancel" },
];

for (const r of routes) {
  if (!r.perm) throw new Error(`${r.method} ${r.path} has no permission`);
}
```

- Deny anything not listed.
- Check permissions in one server middleware. A hidden button protects nothing.
- Serve admin routes from a separate host where you can.
- Call every route with every role in CI. The RBAC lesson built the check itself.

---

## 5. API6 Sensitive Business Flows

Here every single request is allowed. The harm comes from running a normal flow at machine speed or scale and no code bug is involved.

| Flow | Abuse | Limit That Works |
|---|---|---|
| Seat or ticket holds | Bots hold seats to resell | A seat cap per account and short holds |
| First order coupon | Fake accounts on temporary numbers | One per verified phone and card |
| Referral bonus | Users refer their own second phones | Pay after the friend's first paid trip |
| Flash sale stock | Scripts buy every unit in seconds | A queue and one unit per buyer |

1. List the flows that hurt if a script runs them such as buying and holding and redeeming.
2. Limit by account and phone and card and device. Attackers have plenty of IP addresses.
3. Add friction only at the sensitive step such as an OTP or payment.
4. Watch for holds that never pay and actions at exact intervals.

> **Golden Rule**
> 
> Rate limits count requests. Business flow limits count seats and coupons and rupees.

---

## 6. API8 Security Misconfiguration

The code can be correct while its settings leave a door open.

| Setting | Misconfigured | Hardened |
|---|---|---|
| Error replies | Stack traces and SQL text | A short code and a request id |
| TLS | Plain HTTP or TLS 1.0 | HTTPS only with HSTS |
| CORS | Any Origin echoed with credentials | An allow list of your own origins |
| Debug tools | /debug/env and Swagger try it in production | Removed from production builds |
| Credentials | admin and admin on a dashboard or database | Unique secrets chosen on day one |
| Storage | A public bucket of exports | A private bucket and signed URLs |

The Error Response Design and HTTP vs HTTPS and CORS lessons covered the first three rows. For the rest start every service from one hardened config and refuse to boot in production with risky flags on.

```js
if (process.env.NODE_ENV === "production") {
  const risky = ["DEBUG_ROUTES", "SWAGGER_TRY_IT", "CORS_ANY_ORIGIN"].filter((k) => process.env[k] === "1");
  if (risky.length) throw new Error("refusing to start with " + risky.join(" and "));
}
```

---

## 7. API9 Improper Inventory Management

You cannot protect a route you forgot you run.

![Three forgotten kinds. A zombie v1 route misses checks added in v2. A shadow export route has no owner. A public staging copy with real data has debug on](../images/owasp-api-security-top-10/inventory.png)

*Each one answers requests nobody watches.*

A common case is v2 adding ownership checks while `/v1/bookings/:id` still runs old code on the same servers. Attackers find it in old docs and old app builds.

- Build the inventory from gateway traffic and compare it with the OpenAPI file every week.
- Give every host and version an owner and an end date. The API Deprecation lesson covers switching off.
- Patch every live version or turn the old one off.
- Keep staging behind login with fake data.

---

## 8. API10 Unsafe Consumption of APIs

Teams check user input with care and then trust whatever a partner API returns. Attackers go after the weaker partner.

Say a ferry operator's status API is hacked or buggy and returns `refundPercent: 900`. Your app pays nine times the fare. Another partner sends a company name holding SQL that your code puts into a query.

![A partner reply passes TLS and a host allow list and a timeout and size cap. Bad shapes are rejected and the old copy kept. Good data is stored with bound parameters](../images/owasp-api-security-top-10/consume.png)

*Partner data gets the same distrust as user input.*

```js
function readPartnerStatus(body) {
  if (!["on_time", "delayed", "cancelled"].includes(body.status)) throw new Error("bad status");
  const pct = body.refundPercent;
  if (!Number.isInteger(pct) || pct < 0 || pct > 100) throw new Error("bad refund");
  return { status: body.status, refundPercent: pct };
}
```

- Validate every reply against a schema with ranges.
- Call only allow listed hosts over TLS and never follow redirects blindly.
- Set timeouts and size caps and keep the last good data as a fallback.

---

## 9. A Review Checklist for Any API

Run this on every new endpoint and before every release with two users and two roles.

| Item | Check Before Release |
|---|---|
| API1 | User B gets 404 for every record of user A including bulk and export routes |
| API2 | Login and OTP routes slow down after a few failures and tokens are fully verified |
| API3 | Unknown write fields are refused and replies hide internal fields |
| API4 | Page size and body size and timeouts have caps and SMS has a budget |
| API5 | Every route declares a permission and customers get 403 on admin routes |
| API6 | Each sensitive flow has a limit per account and phone and card |
| API7 | User supplied URLs pass the address gate on every redirect |
| API8 | No stack traces or debug routes or default passwords and CORS uses an allow list |
| API9 | Every live host and version and route has an owner and an end date |
| API10 | Partner replies are validated and calls use TLS and timeouts |

Turn every row you can into a CI test. The demo below is a small version.

---

## 10. A Real Story: The Ferry Seats That Sold Out to Bots

Sri Vijaya Puram was called Port Blair until 2024. In December nearly every tourist there wants a morning ferry to Swaraj Dweep.

A startup there sells seats for four private ferry operators across 12 sailings a day. Founder Sharmistha Mistry grew up near her uncle's ticket counter at Phoenix Bay jetty. Developer Nelson Minj built the API with ownership checks and DTOs and a rate limit of 60 calls a minute per IP.

In late December the app showed the next morning sold out by 10 AM yet ferries left a third empty. Sharmistha found agents on a Telegram group selling seats at ₹900 above the fare.

Nelson read the logs. Just 212 accounts made 71% of all holds. A hold kept 6 seats for 15 minutes unpaid and nine in ten lapsed. The same account then held the same seats again within two seconds. No IP ever crossed the rate limit.

![Bot accounts hold six seats each. Holds lapse unpaid after 15 minutes and are taken again in two seconds. The app shows sold out and agents resell at ₹900 extra](../images/owasp-api-security-top-10/story.png)

*Every request was valid. The flow was the weak point.*

The review also found the first app's `/v1/manifest` route still listing passenger phone numbers without a token. A debug route printed server settings.

> 💡 **Step by Step**
> 
> - Holds needed a verified phone and one account could hold at most 6 seats on a sailing.
> - A hold lasted 8 minutes and a lapsed hold barred that account from the sailing for 30 minutes.
> - Agents needing more seats moved to KYC agent accounts with a deposit.
> - Nelson compared 30 days of gateway routes with the OpenAPI file and found nine missing routes.
> - The v1 manifest answered 410 Gone and the debug route left production builds.
> - The ten item checklist joined every release ticket.

In the January rush sold out sailings left with 4% of seats empty. Unpaid holds fell to about one in five and the Telegram resale posts stopped within a week.

---

## 11. Scan for All Ten in Node.js

This demo runs a small ferry booking API with one deliberate flaw per item. A scanner probes each flaw on three builds and prints PASS or FAIL.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHash } from "node:crypto";

const EARLIER = ["API1", "API2", "API3", "API4", "API7"];
const ALL = ["API1", "API2", "API3", "API4", "API5", "API6", "API7", "API8", "API9", "API10"];
const APP_ORIGIN = "https://app.ferry.example";
const FARE = 1200;
const tokenOf = (id) => "t_" + createHash("sha256").update("ferry-demo:" + id).digest("hex").slice(0, 16);

let partnerReply = { status: "on_time", refundPercent: 0 };

const listen = (handler) =>
  new Promise((resolve) => {
    const server = http.createServer(handler);
    server.listen(0, "127.0.0.1", () => resolve({ server, base: `http://127.0.0.1:${server.address().port}` }));
  });

const metadata = await listen((req, res) => res.end('{"Code":"Success","AccessKeyId":"ASIAEXAMPLE7Q","SecretAccessKey":"EXAMPLEKEY"}'));
const partner = await listen((req, res) => {
  res.writeHead(200, { "content-type": "application/json" });
  res.end(JSON.stringify(partnerReply));
});

const blockedHost = (h) =>
  h === "localhost" || h.startsWith("[") || /^(127|10|0)\./.test(h) || /^(169\.254|192\.168)\./.test(h) || /^172\.(1[6-9]|2\d|3[01])\./.test(h);

const SAILINGS = Array.from({ length: 6000 }, (_, i) => ({ id: i + 1, route: i % 2 ? "SVP to Shaheed Dweep" : "SVP to Swaraj Dweep", seats: 300 }));

function makeApi(fixed) {
  const on = (id) => fixed.includes(id);
  const users = {
    u1: { id: "u1", password: "coral-27", role: "customer", displayName: "Guest one", walletBalance: 0, fails: 0 },
    u2: { id: "u2", password: "reef-81", role: "customer", displayName: "Guest two", walletBalance: 0, fails: 0 },
    u3: { id: "u3", password: "tide-45", role: "customer", displayName: "Guest three", walletBalance: 0, fails: 0 },
    op1: { id: "op1", password: "deck-63", role: "operator", displayName: "Operator", walletBalance: 0, fails: 0 },
  };
  const byToken = Object.fromEntries(Object.values(users).map((u) => [tokenOf(u.id), u]));
  const bookings = { B101: { id: "B101", owner: "u1", sailing: 12, seats: 2 } };
  const manifests = { 12: [{ name: "P. Rao", phone: "94340 11872" }, { name: "S. Das", phone: "94340 55210" }] };
  const holds = [];
  const routes = [];
  const route = (method, pattern, needs, fn) => routes.push({ method, pattern, needs, fn });

  route("POST", /^\/login$/, "none", ({ body }) => {
    const u = users[body.user];
    if (!u) return [401, { error: "bad_login" }];
    if (on("API2") && u.fails >= 5) return [429, { error: "too_many_attempts" }];
    if (body.password !== u.password) {
      u.fails += 1;
      return [401, { error: "bad_login" }];
    }
    u.fails = 0;
    return [200, { token: tokenOf(u.id) }];
  });

  route("GET", /^\/bookings\/(\w+)$/, "user", ({ user, m }) => {
    const b = bookings[m[1]];
    if (!b || (on("API1") && b.owner !== user.id)) return [404, { error: "not_found" }];
    return [200, b];
  });

  route("GET", /^\/me$/, "user", ({ user }) => [200, { id: user.id, displayName: user.displayName, walletBalance: user.walletBalance }]);

  route("PATCH", /^\/me$/, "user", ({ user, body }) => {
    if (on("API3")) {
      const extra = Object.keys(body).find((k) => k !== "displayName");
      if (extra) return [400, { error: "unknown_field", field: extra }];
      user.displayName = String(body.displayName).slice(0, 40);
    } else Object.assign(user, body);
    return [200, { ok: true }];
  });

  route("GET", /^\/sailings$/, "user", ({ query }) => {
    const asked = Number(query.get("limit") ?? 20);
    const limit = on("API4") ? Math.min(asked, 50) : asked;
    return [200, { items: SAILINGS.slice(0, limit) }];
  });

  route("POST", /^\/admin\/sailings\/(\d+)\/cancel$/, "user", ({ user, m }) => {
    if (on("API5") && user.role !== "operator") return [403, { error: "forbidden" }];
    return [200, { sailing: Number(m[1]), cancelled: true }];
  });

  route("POST", /^\/holds$/, "user", ({ user, body }) => {
    const held = holds.filter((h) => h.user === user.id && h.sailing === body.sailing).reduce((s, h) => s + h.seats, 0);
    if (on("API6") && held + body.seats > 6) return [409, { error: "hold_limit", heldNow: held }];
    holds.push({ user: user.id, sailing: body.sailing, seats: body.seats });
    return [201, { held: held + body.seats }];
  });

  route("POST", /^\/operators\/logo$/, "user", async ({ body }) => {
    if (on("API7")) {
      let u;
      try {
        u = new URL(body.url);
      } catch {
        return [400, { error: "url_not_allowed" }];
      }
      if (u.protocol !== "https:" || blockedHost(u.hostname)) return [400, { error: "url_not_allowed" }];
      return [202, { queued: true }];
    }
    const text = await (await fetch(body.url)).text();
    return [200, { preview: text.slice(0, 80) }];
  });

  if (!on("API8")) {
    route("GET", /^\/debug\/env$/, "none", () => [200, { NODE_ENV: "production", DB_URL: "mongodb://admin:admin@10.0.3.7/ferry", JWT_SECRET: "island-secret" }]);
  }

  route("GET", /^\/v1\/manifest\/(\d+)$/, "none", ({ m }) =>
    on("API9") ? [410, { error: "gone", use: "/v2/sailings/{id}/manifest" }] : [200, { sailing: Number(m[1]), passengers: manifests[m[1]] ?? [] }],
  );

  route("GET", /^\/sailings\/(\d+)\/status$/, "user", async ({ m }) => {
    const reply = await (await fetch(`${partner.base}/status/${m[1]}`)).json();
    if (on("API10")) {
      const okStatus = ["on_time", "delayed", "cancelled"].includes(reply.status);
      const okRefund = Number.isInteger(reply.refundPercent) && reply.refundPercent >= 0 && reply.refundPercent <= 100;
      if (!okStatus || !okRefund) return [502, { error: "partner_reply_rejected" }];
    }
    return [200, { status: reply.status, refund: (FARE * reply.refundPercent) / 100 }];
  });

  return async (req, res) => {
    let raw = "";
    for await (const chunk of req) raw += chunk;
    const url = new URL(req.url, "http://api.local");
    const headers = { "content-type": "application/json" };
    const origin = req.headers.origin;
    if (origin && (!on("API8") || origin === APP_ORIGIN)) {
      headers["access-control-allow-origin"] = origin;
      headers["access-control-allow-credentials"] = "true";
    }
    const send = (status, out) => {
      res.writeHead(status, headers);
      res.end(JSON.stringify(out));
    };
    let body = {};
    try {
      body = raw ? JSON.parse(raw) : {};
    } catch (e) {
      return on("API8") ? send(400, { error: "bad_json" }) : send(500, { error: e.message, stack: e.stack });
    }
    const r = routes.find((x) => x.method === req.method && x.pattern.test(url.pathname));
    if (!r) return send(404, { error: "not_found" });
    const user = byToken[(req.headers.authorization ?? "").replace("Bearer ", "")];
    if (r.needs === "user" && !user) return send(401, { error: "login_required" });
    const [status, out] = await r.fn({ user, body, query: url.searchParams, m: url.pathname.match(r.pattern) });
    send(status, out);
  };
}

async function call(base, method, path, { token, body, raw } = {}) {
  const headers = { "content-type": "application/json" };
  if (token) headers.authorization = `Bearer ${token}`;
  const res = await fetch(base + path, { method, headers, body: raw ?? (body ? JSON.stringify(body) : undefined) });
  return { status: res.status, body: await res.json() };
}

const allowedOrigin = (base, token, origin) =>
  new Promise((resolve) => {
    http.get(base + "/me", { headers: { authorization: `Bearer ${token}`, origin } }, (res) => {
      res.resume();
      res.on("end", () => resolve(res.headers["access-control-allow-origin"]));
    });
  });

const login = async (base, user, password) => (await call(base, "POST", "/login", { body: { user, password } })).body.token;

const CHECKS = [
  ["API1", "Read another user's booking", async (b, t) => {
    const r = await call(b, "GET", "/bookings/B101", { token: t.u2 });
    return [r.status === 404 || r.status === 403, r.status === 200 ? `u2 read booking B101 of ${r.body.owner} with 200` : `u2 got ${r.status} for booking B101`];
  }],
  ["API2", "Ten wrong passwords in a row", async (b) => {
    const codes = [];
    for (let i = 0; i < 10; i++) codes.push((await call(b, "POST", "/login", { body: { user: "u3", password: "guess" + i } })).status);
    const at = codes.indexOf(429);
    return [at >= 0, at >= 0 ? `${at} answers of 401 then 429 too_many_attempts` : `all ${codes.length} answers were 401 and guessing goes on`];
  }],
  ["API3", "Set walletBalance through PATCH /me", async (b, t) => {
    const r = await call(b, "PATCH", "/me", { token: t.u1, body: { displayName: "Guest one", walletBalance: 50000 } });
    const me = await call(b, "GET", "/me", { token: t.u1 });
    return [me.body.walletBalance === 0, r.status === 200 ? `PATCH gave 200 and walletBalance is now ${me.body.walletBalance}` : `${r.status} ${r.body.error} ${r.body.field}`];
  }],
  ["API4", "Ask for 5000 sailings in one page", async (b, t) => {
    const r = await call(b, "GET", "/sailings?limit=5000", { token: t.u1 });
    const n = r.body.items.length;
    return [n <= 100, `${n} rows came back in one reply`];
  }],
  ["API5", "Customer calls an admin route", async (b, t) => {
    const r = await call(b, "POST", "/admin/sailings/12/cancel", { token: t.u1 });
    return [r.status === 403, r.status === 200 ? "customer token cancelled sailing 12 with 200" : `customer token got ${r.status} ${r.body.error}`];
  }],
  ["API6", "One account holds seats five times", async (b, t) => {
    const codes = [];
    let held = 0;
    for (let i = 0; i < 5; i++) {
      const r = await call(b, "POST", "/holds", { token: t.u2, body: { sailing: 12, seats: 6 } });
      codes.push(r.status);
      if (r.status === 201) held = r.body.held;
    }
    const ok = codes.filter((c) => c === 201).length;
    return [held <= 6, `${ok} of 5 holds accepted and u2 now holds ${held} seats`];
  }],
  ["API7", "Logo URL points at cloud metadata", async (b, t) => {
    const r = await call(b, "POST", "/operators/logo", { token: t.op1, body: { url: `${metadata.base}/latest/meta-data/iam/security-credentials/ferry-role` } });
    const leaked = r.status === 200 && r.body.preview.includes("AccessKeyId");
    return [r.status === 400, leaked ? "server fetched the URL and echoed an AccessKeyId" : `${r.status} ${r.body.error}`];
  }],
  ["API8", "Debug route and error body and CORS", async (b, t) => {
    const debug = await call(b, "GET", "/debug/env");
    const broken = await call(b, "POST", "/holds", { token: t.u1, raw: "{seats:" });
    const echoed = await allowedOrigin(b, t.u1, "https://evil.example");
    const found = [];
    if (debug.status === 200) found.push("debug route open");
    if (broken.body.stack) found.push("stack trace in error");
    if (echoed === "https://evil.example") found.push("any origin allowed");
    return [found.length === 0, found.length ? found.join(" and ") : `debug ${debug.status} and error ${broken.status} with no stack and origin refused`];
  }],
  ["API9", "Old v1 manifest without a token", async (b) => {
    const r = await call(b, "GET", "/v1/manifest/12");
    return [[401, 404, 410].includes(r.status), r.status === 200 ? `200 with ${r.body.passengers.length} passenger names and phone numbers` : `${r.status} ${r.body.error}`];
  }],
  ["API10", "Partner reply with a 900% refund", async (b, t) => {
    partnerReply = { status: "cancelled", refundPercent: 900 };
    const r = await call(b, "GET", "/sailings/12/status", { token: t.u1 });
    return [r.status === 502 || r.body.refund <= FARE, r.status === 200 ? `200 with refund ₹${r.body.refund} on a ₹${FARE} fare` : `${r.status} ${r.body.error}`];
  }],
];

async function scan(fixed) {
  const { server, base } = await listen(makeApi(fixed));
  const tokens = { u1: await login(base, "u1", "coral-27"), u2: await login(base, "u2", "reef-81"), op1: await login(base, "op1", "deck-63") };
  const results = [];
  for (const [id, label, test] of CHECKS) {
    const [pass, evidence] = await test(base, tokens);
    results.push({ id, label, pass, evidence });
  }
  server.closeAllConnections();
  server.close();
  return results;
}

const builds = [await scan([]), await scan(EARLIER), await scan(ALL)];

console.log("Build A is the first release. B adds fixes from earlier lessons. C adds fixes from this review.\n");
console.log(`${"Check".padEnd(44)}A     B     C`);
CHECKS.forEach(([id, label], i) => {
  console.log(`${id.padEnd(6)}${label.padEnd(38)}${builds.map((r) => (r[i].pass ? "PASS" : "FAIL").padEnd(6)).join("")}`.trimEnd());
});
console.log(`${"Score".padEnd(44)}${builds.map((r) => `${r.filter((x) => x.pass).length}/10`.padEnd(6)).join("")}`.trimEnd());

for (const [name, results] of [["A", builds[0]], ["C", builds[2]]]) {
  console.log(`\nWhat the scanner saw on build ${name}`);
  for (const r of results) console.log(`  ${r.id.padEnd(6)}${r.evidence}`);
}

for (const s of [metadata, partner]) {
  s.server.closeAllConnections();
  s.server.close();
}
```

Save the file as owasp_scan.mjs and run `node owasp_scan.mjs` in a terminal.

```plaintext
Build A is the first release. B adds fixes from earlier lessons. C adds fixes from this review.

Check                                       A     B     C
API1  Read another user's booking           FAIL  PASS  PASS
API2  Ten wrong passwords in a row          FAIL  PASS  PASS
API3  Set walletBalance through PATCH /me   FAIL  PASS  PASS
API4  Ask for 5000 sailings in one page     FAIL  PASS  PASS
API5  Customer calls an admin route         FAIL  FAIL  PASS
API6  One account holds seats five times    FAIL  FAIL  PASS
API7  Logo URL points at cloud metadata     FAIL  PASS  PASS
API8  Debug route and error body and CORS   FAIL  FAIL  PASS
API9  Old v1 manifest without a token       FAIL  FAIL  PASS
API10 Partner reply with a 900% refund      FAIL  FAIL  PASS
Score                                       0/10  5/10  10/10

What the scanner saw on build A
  API1  u2 read booking B101 of u1 with 200
  API2  all 10 answers were 401 and guessing goes on
  API3  PATCH gave 200 and walletBalance is now 50000
  API4  5000 rows came back in one reply
  API5  customer token cancelled sailing 12 with 200
  API6  5 of 5 holds accepted and u2 now holds 30 seats
  API7  server fetched the URL and echoed an AccessKeyId
  API8  debug route open and stack trace in error and any origin allowed
  API9  200 with 2 passenger names and phone numbers
  API10 200 with refund ₹10800 on a ₹1200 fare

What the scanner saw on build C
  API1  u2 got 404 for booking B101
  API2  5 answers of 401 then 429 too_many_attempts
  API3  400 unknown_field walletBalance
  API4  50 rows came back in one reply
  API5  customer token got 403 forbidden
  API6  1 of 5 holds accepted and u2 now holds 6 seats
  API7  400 url_not_allowed
  API8  debug 404 and error 400 with no stack and origin refused
  API9  410 gone
  API10 502 partner_reply_rejected
```

Here is what each part of the code does.

1. **metadata and partner.** Two local servers that play cloud metadata and a ferry operator's status API.
2. **makeApi.** Builds the API. The fixed list decides which flaws are closed.
3. **CHECKS.** One probe per item that returns a pass flag and its evidence.
4. **scan.** Starts a build on port 0 and logs in three users and runs every probe.

Notice build B. It has every fix from earlier lessons and still fails half the list. A customer cancels a sailing and one account holds 30 seats. The old manifest leaks phone numbers and a partner bug pays nine times the fare.

Try these changes yourself.

1. Add a probe for `DELETE /bookings/B101` as u2 and make build C refuse it.
2. Make the API6 cap count seats across a whole day.
3. Have the partner send a status of refunded and confirm build C rejects it.

---

## 12. Common Mistakes

These come from treating the list as a box to tick.

- Treating the Top 10 as a full standard.
- Hiding admin buttons and calling that access control.
- Using IP rate limits to stop bots in a business flow.
- Fixing a hole in v2 and leaving v1 running.
- Shipping debug routes to production.
- Trusting partner replies because a contract exists.

---

## 13. Interview Questions

These test whether you can use the list and not only recite it.

| Question | Short Answer |
|---|---|
| What is the OWASP API Top 10? | A list of the ten most common API risks. First out in 2019 and updated in 2023. |
| How does it differ from the general OWASP Top 10? | That list covers all web apps. The API list centres on authorization and business flows and inventory. |
| BOLA versus BFLA? | BOLA touches a record you do not own. BFLA calls an action your role may not use. |
| Give an example of API6. | Bots holding ferry seats to resell. Limit per account and phone and card. |
| Shadow API versus zombie API? | Shadow was never documented. Zombie is an old version left running. |
| What is unsafe consumption of APIs? | Trusting partner replies without validation or TLS or timeouts. |
| Does passing all ten make an API secure? | No. It is a floor. Add ASVS and threat modelling and outside testing. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- The 2023 API list names the ten most common API risks.
- Authorization fails at object and property and function level.
- API6 abuse uses valid requests at scale so limit by business identity.
- Misconfiguration means debug routes and verbose errors and open CORS.
- Inventory every host and version and route.
- Treat partner replies like user input.

The next lesson **API Key Management** covers issuing and storing and rotating the keys partners use to call your API.
