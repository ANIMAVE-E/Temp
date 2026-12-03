# Session-Based Authentication

*API Design › Authentication*

Source: https://algorithmxlr8.io/api-design/session-based-authentication

So far in this module the client carried its own proof such as a password or a key or a JWT. **Session based authentication** turns that around. The browser holds one random id in a cookie and the server keeps the login in a session record. This design still runs most bank portals and admin panels. Done well it gives instant logout. Done badly it leaves accounts open on shared computers.

![The browser posts a password and the server stores a fresh id with a record in Redis. Set-Cookie carries only the id and each request loads the record until logout or a timeout](../images/session-based-authentication/overview.png)

*The cookie points to a record and the record holds the login.*

This lesson builds a full login on the cookies from Module 2. It covers the login endpoint and the record and the per request gate. Then come step up and CSRF and revocation and an honest match against JWTs and the BFF pattern. A story from Kondapalli shows a shared computer that sent artisans' payouts to a stranger.

---

## 1. Understanding the Words

These terms appear in every session login design.

- **Session record:** The server side entry that says who logged in and when and how.
- **Opaque id:** A random value that only points to a record.
- **Authentication level:** How strongly the user proved identity such as password only or password plus OTP.
- **Step up:** A fresh password or OTP asked for inside a valid session before a risky action.
- **CSRF:** A forged request from another site riding on your cookie.
- **BFF:** A backend for frontend that keeps OAuth tokens on the server and gives the browser a cookie.

> 💡 **Think of It Like This**
> 
> Think about the tool room of a big engineering factory. A machinist shows his ID card at the window and the storekeeper writes his number and the time in the register. Then he hands over brass tag 37.
> 
> The storekeeper checks that line whenever tag 37 asks for a drill. The diamond cutter also needs a fresh slip from the supervisor. Tags die after two unused hours and at shift change. A stolen ID card ends every tag issued against it.
> 
> **Tag 37 is the cookie and the ID check is the login endpoint. The register line is the session record. The supervisor's slip is step up. Two quiet hours is the idle timeout and shift change is the absolute lifetime. A stolen card ending every tag is revoking all sessions on a password change.**

---

## 2. The Login Endpoint

Login is one POST that turns a password into a session. Each step closes a known hole.

1. Check Origin so another site cannot log a victim into the attacker's account.
2. Verify the password with a slow hash such as Argon2id or bcrypt or scrypt.
3. Give an unknown user and a wrong password the same 401. Hash a dummy password for unknown users so timing reveals nothing.
4. Drop any id the browser brought and make a fresh one from 32 random bytes.
5. Save the record and list its key under the user.
6. Send the id only in Set-Cookie and the CSRF token in the body.

```plaintext
POST /login HTTP/1.1
Host: pay.artisanpay.example
Origin: https://pay.artisanpay.example
Content-Type: application/json

{"user":"KP-117","password":"bommala#2026"}

HTTP/1.1 200 OK
Set-Cookie: __Host-sid=Jx3vR8...kQ8; Path=/; Max-Age=43200; Secure; HttpOnly; SameSite=Lax
Cache-Control: no-store
Content-Type: application/json

{"user":"KP-117","csrf":"p9TqL2...w4"}
```

Rate limits on failed logins belong to Module 9.

---

## 3. What Goes in the Session Record

The record answers three questions on every request. Who is this and since when and with what proof?

| Field | Example | Why It Is There |
|---|---|---|
| userId | KP-117 | Whose session this is |
| createdAt | 09:02 | Absolute lifetime |
| lastSeenAt | 09:40 | Idle timeout and the devices screen |
| device | Chrome on Android | Helps a user spot a stranger |
| ip | 203.0.113.24 | Rough place and sudden jumps |
| mfa | true | A second factor was proved |
| authLevel and steppedUpAt | 2 at 09:38 | Gate sensitive actions |
| csrfToken | 32 random bytes | Checked on unsafe requests |

- **Key by hash:** Store the record under the SHA256 of the id so a leaked Redis dump holds nothing a browser can send.
- **Per user set:** A set like `user_sessions:KP-117` lists one user's sessions so revoking them needs no scan.
- **Leave out:** Passwords and bank numbers and permission lists. Module 8 reads roles fresh.

---

## 4. The Check on Every Request

The same short gate runs before any handler code.

![A missing or expired record gives 401. Unsafe methods need a matching Origin and CSRF token and sensitive ones need a recent step up before the handler runs](../images/session-based-authentication/check.png)

*Four quick questions and one Redis read.*

Update last seen at most once a minute rather than on every hit. Read a blocked flag on the user too so an admin can lock someone out at once.

---

## 5. Step Up for Sensitive Actions

A valid session proves someone logged in once. It does not prove the same person sits at the keyboard now.

| Action | What It Asks For | Window |
|---|---|---|
| See orders and payouts | The session alone | Whole session |
| Change bank account or UPI ID | OTP to the registered phone | 5 minutes |
| Change password | The current password | That request |
| Change phone or delete account | OTP or password | 5 minutes |

![A bank change gets 403 step_up_required. After the SMS OTP the record gets level 2 and a new id and the retry gets 200](../images/session-based-authentication/step-up.png)

*One extra round trip guards the money.*

A good step up sets mfa and level 2 and steppedUpAt and rotates the id because the session gained power. RFC 9470 defines the same idea for OAuth APIs with 401 and `insufficient_user_authentication`.

> **Golden Rule**
> 
> Before any risky action ask how recently and how strongly the user proved identity. A session that merely exists is not enough.

---

## 6. CSRF Protection for Cookie Sessions

The browser attaches the session cookie by itself so a form on another site can send it. Bearer tokens avoid this because another site cannot attach a token it never sees.

- **SameSite=Lax:** Keeps the cookie off cross site POSTs and fetches. A hacked subdomain still counts as the same site so it cannot stand alone.
- **CSRF token:** A random value from the record that your page sends in an `X-CSRF-Token` header on every unsafe request. Another site cannot read it.
- **Origin check:** Refuse unsafe requests whose Origin is not your site. `Sec-Fetch-Site` gives the same signal in current browsers.
- **Safe GETs:** A GET that changes state skips every layer above.

Use SameSite plus at least one of the other two. Module 9 covers the attack in depth.

---

## 7. Active Sessions and Revocation

Users need to see where they are logged in and end what they do not recognise.

```json
[
  { "handle": "h2", "device": "Chrome on Android", "place": "Vijayawada", "lastSeen": "just now", "current": true },
  { "handle": "h3", "device": "Chrome on Windows", "place": "Kondapalli", "lastSeen": "4 min ago", "current": false }
]
```

Each row carries a handle and never the real id. `DELETE /sessions/h3` removes that record and the other device gets 401 on its next click.

| Event | Server Action |
|---|---|
| Logout | Delete this record and clear the cookie |
| One device | Delete the record behind that handle |
| Everywhere else | Delete every record in the user's set but this one |
| Password change | Delete every other record and rotate this id |

- **Idle timeout:** 15 to 30 minutes for apps that move money. A Redis TTL pushed on each request does it.
- **Absolute lifetime:** 8 to 12 hours from createdAt and never pushed.
- **Remember me:** A 30 day session at level 1 that must step up before money moves.

---

## 8. Sessions or JWT Access Tokens

Neither design wins everywhere.

| Point | Server Session | JWT Access Token |
|---|---|---|
| Revoking | Delete the record and the next request fails | Lives until exp unless APIs check a deny list |
| Size per request | A 43 character id | Often 300 bytes to over 1 KB |
| Cost per request | One store lookup of about 1 ms | A signature check and no lookup |
| Cross domain and mobile | Tied to one site and awkward in apps | Works anywhere |
| CSRF | Needs SameSite plus a token or Origin check | None when sent in a header |
| Many services | Each needs the store or a gateway | Each verifies alone with a public key |

Large sites often mix them. A gateway checks the session once and passes a short internal JWT to the services behind it.

---

## 9. The BFF Pattern and When to Choose Each

A single page app that signs in through OAuth or OpenID Connect can still use a plain cookie.

![The browser sends only a session cookie to a BFF on the same site which runs the code flow and calls the APIs with tokens from its session record](../images/session-based-authentication/bff.png)

*Tokens stay on the server.*

1. The BFF acts as a confidential client with a secret and runs the code flow.
2. Access and refresh tokens live in the session record.
3. The browser gets only `__Host-sid`.
4. The BFF adds the access token to each call and refreshes it when needed.

No token reaches JavaScript so an XSS bug cannot steal one. The IETF draft on OAuth for browser based apps recommends this for business and sensitive apps. Module 11 covers BFF as an architecture pattern.

- **Server Sessions**: One site with its own backend like a bank portal or admin panel that needs instant logout.
- **JWT Access Tokens**: Mobile apps and partner clients and services that verify alone. Pair them with refresh tokens.
- **A BFF**: A single page app that signs in through OAuth or OIDC and must keep tokens out of the browser.
- **Both**: Sessions for the website and tokens for the mobile app with one devices screen.

---

## 10. A Real Story: The Payouts That Went to a Stranger

Kondapalli near Vijayawada is famous for light wooden toys painted by hand. Families set them on doll steps during Dasara and Sankranti.

A startup there sold toys from about 180 artisan families to gift shops across India and paid each family every Friday. Founder Lalitha Kodali grew up painting toys in her grandfather's workshop. Developer Phanindra Tummala built the seller dashboard with sessions in Redis.

Many artisans used two shared computers at the cooperative office. Sessions lasted 30 days with no idle timeout. A bank change needed only the session and a password change ended nothing.

Two weeks before Dasara a man helping at the office found 11 artisans still logged in. He moved their payouts to two accounts he controlled. One artisan spotted a strange number and changed her password from her phone. An hour later the shared computer put the stranger's account back. That Friday ₹1.9 lakh went to the wrong accounts.

![A 30 day cookie with no idle limit leaves 11 sessions open on the shared computer. Bank accounts change with no step up and a password change ends nothing](../images/session-based-authentication/story.png)

*Each missing piece cost money that Friday.*

The bank froze one account and returned ₹74,000. Lalitha paid the families the rest herself and Phanindra rebuilt login that weekend.

> 💡 **Step by Step**
> 
> - Sessions got a 30 minute idle limit and a 12 hour absolute lifetime.
> - A shared computer box gave a cookie with no Max-Age and a 10 minute idle limit.
> - Bank changes needed an OTP from the last five minutes.
> - New bank accounts waited 24 hours for a first payout and the old number got an SMS.
> - A devices screen listed every session with its place and last seen time.
> - Password changes ended every other session and ids rotated at login and step up.

In the Sankranti rush the office computers saw about 1,400 logins and none outlived ten quiet minutes. Lalitha now asks of every screen what a stranger could do with a forgotten session.

---

## 11. Build a Session Login in Node.js

This demo runs a payout dashboard API with `node:http` and `node:crypto` and a fake clock.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHash, randomBytes, scryptSync, timingSafeEqual } from "node:crypto";

let minute = 0;
const IDLE = 30;
const ABSOLUTE = 720;
const STEP_UP_WINDOW = 5;
const SITE = "https://pay.artisanpay.example";

const labels = new Map();
const tag = (id) => {
  if (!labels.has(id)) labels.set(id, `S${labels.size + 1}`);
  return labels.get(id);
};
const mask = (text) => text.replace(/[A-Za-z0-9_-]{43}/g, tag);
const row = (left, right) => console.log(`  ${left.padEnd(36)}${right}`.trimEnd());
const sha = (value) => createHash("sha256").update(value).digest("hex");

const salt = Buffer.from("kp-117-salt");
const hashPassword = (text) => scryptSync(text, salt, 32);
const users = new Map([["KP-117", { pass: hashPassword("bommala#2026"), otp: "482913", bank: "XXXX4410" }]]);
const dummy = hashPassword("no such user");
const sameBytes = (a, b) => a.length === b.length && timingSafeEqual(a, b);

const store = new Map();
const counters = new Map();

const open = (user, req) => {
  const sid = randomBytes(32).toString("base64url");
  const n = (counters.get(user) ?? 0) + 1;
  counters.set(user, n);
  store.set(sha(sid), {
    handle: `h${n}`,
    user,
    created: minute,
    lastSeen: minute,
    device: req.headers["user-agent"],
    ip: req.headers["x-forwarded-for"],
    mfa: false,
    level: 1,
    steppedUp: null,
    csrf: randomBytes(32).toString("base64url"),
  });
  return sid;
};

const rotate = (oldKey) => {
  const record = store.get(oldKey);
  const sid = randomBytes(32).toString("base64url");
  store.delete(oldKey);
  store.set(sha(sid), record);
  return sid;
};

const cookieFor = (sid, created) => `__Host-sid=${sid}; Path=/; Max-Age=${(ABSOLUTE - (minute - created)) * 60}; Secure; HttpOnly; SameSite=Lax`;
const sidOf = (req) => (req.headers.cookie ?? "").split("; ").find((c) => c.startsWith("__Host-sid="))?.slice(11);

const load = (req) => {
  const sid = sidOf(req);
  const key = sid ? sha(sid) : null;
  const s = key ? store.get(key) : null;
  if (!s) return { error: "no_session" };
  if (minute - s.lastSeen >= IDLE || minute - s.created >= ABSOLUTE) {
    store.delete(key);
    return { error: "session_expired" };
  }
  s.lastSeen = minute;
  return { s, key };
};

const server = http.createServer(async (req, res) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const body = raw ? JSON.parse(raw) : {};
  const send = (status, data, cookie) => {
    res.writeHead(status, { "Content-Type": "application/json", ...(cookie ? { "Set-Cookie": cookie } : {}) });
    res.end(data ? JSON.stringify(data) : "");
  };
  const unsafe = req.method !== "GET" && req.method !== "HEAD";
  if (unsafe && req.headers.origin && req.headers.origin !== SITE) return send(403, { error: "bad_origin" });

  if (req.url === "/login") {
    const user = users.get(body.user);
    const ok = sameBytes(hashPassword(body.password ?? ""), user ? user.pass : dummy);
    if (!user || !ok) return send(401, { error: "invalid_credentials" });
    const old = sidOf(req);
    if (old) store.delete(sha(old));
    const sid = open(body.user, req);
    return send(200, { user: body.user, csrf: store.get(sha(sid)).csrf }, cookieFor(sid, minute));
  }

  const { s, key, error } = load(req);
  if (!s) return send(401, { error });
  if (unsafe && !sameBytes(Buffer.from(req.headers["x-csrf-token"] ?? ""), Buffer.from(s.csrf))) return send(403, { error: "bad_csrf_token" });
  const user = users.get(s.user);

  if (req.url === "/payouts") return send(200, { week: "₹18,400", bank: user.bank });
  if (req.url === "/listings") return send(201, { id: "L-1" });
  if (req.url === "/step-up") {
    if (body.otp !== user.otp) return send(400, { error: "wrong_otp" });
    Object.assign(s, { mfa: true, level: 2, steppedUp: minute });
    return send(200, { level: 2 }, cookieFor(rotate(key), s.created));
  }
  if (req.url === "/bank-account") {
    const fresh = s.steppedUp !== null && minute - s.steppedUp <= STEP_UP_WINDOW;
    if (!fresh) return send(403, { error: "step_up_required", methods: ["otp", "password"] });
    user.bank = body.account;
    return send(200, { bank: user.bank });
  }
  if (req.url === "/sessions" && req.method === "GET") {
    const list = [...store.values()].filter((x) => x.user === s.user).map((x) => ({ handle: x.handle, device: x.device, ip: x.ip, seen: minute - x.lastSeen, current: x === s }));
    return send(200, list);
  }
  if (req.url.startsWith("/sessions/") && req.method === "DELETE") {
    const found = [...store.entries()].find(([, x]) => x.user === s.user && x.handle === req.url.slice(10));
    if (!found) return send(404, { error: "not_found" });
    store.delete(found[0]);
    return send(204);
  }
  if (req.url === "/password") {
    if (!sameBytes(hashPassword(body.current ?? ""), user.pass)) return send(403, { error: "wrong_password" });
    user.pass = hashPassword(body.next);
    let revoked = 0;
    for (const [k, x] of store) if (x.user === s.user && k !== key) revoked += store.delete(k) ? 1 : 0;
    return send(200, { revoked }, cookieFor(rotate(key), s.created));
  }
  send(404, { error: "not_found" });
});

await new Promise((r) => server.listen(0, "127.0.0.1", r));
const base = `http://127.0.0.1:${server.address().port}`;

const device = (ua, ip) => ({ ua, ip, sid: null, csrf: null });
const call = async (dev, method, path, body, opts = {}) => {
  const headers = { "User-Agent": dev.ua, "X-Forwarded-For": dev.ip, Origin: opts.origin ?? SITE };
  const sid = opts.sid ?? dev.sid;
  if (sid && !opts.noCookie) headers.Cookie = `__Host-sid=${sid}`;
  if (dev.csrf && !opts.noToken) headers["X-CSRF-Token"] = dev.csrf;
  if (body) headers["Content-Type"] = "application/json";
  const res = await fetch(base + path, { method, headers, body: body && JSON.stringify(body) });
  const setCookie = res.headers.get("set-cookie");
  const newSid = setCookie?.match(/^__Host-sid=([^;]+)/)?.[1];
  if (newSid) dev.sid = newSid;
  const text = await res.text();
  const data = text ? JSON.parse(text) : {};
  if (data.csrf) dev.csrf = data.csrf;
  return { status: res.status, data, setCookie, sid: newSid };
};
const short = (r) => `${r.status} ${r.data.error ?? ""}`.trimEnd();
const login = (dev, password = "bommala#2026") => call(dev, "POST", "/login", { user: "KP-117", password });

const phone = device("Chrome on Android", "203.0.113.24");
const shared = device("Chrome on Windows", "198.51.100.7");
const laptop = device("Firefox on Linux", "203.0.113.90");

console.log("1. The login endpoint");
row("wrong password", short(await login(phone, "bommala#2025")));
row("unknown user", short(await call(phone, "POST", "/login", { user: "KP-999", password: "bommala#2026" })));
let r = await login(phone);
const first = r.sid;
row("right password", `${r.status} Set-Cookie: ${mask(r.setCookie)}`);
r = await login(phone);
row("login again with that cookie", `${r.status} new id ${tag(r.sid)}`);
row(`old id ${tag(first)} after the new login`, short(await call(phone, "GET", "/payouts", null, { sid: first })));
const record = [...store.values()][0];
row("store key", `${[...store.keys()][0].length} hex characters of SHA256 and never the raw id`);
row("session record", "");
for (const field of ["user", "created", "lastSeen", "device", "ip", "mfa", "level"]) row(`  ${field}`, typeof record[field] === "number" && field !== "level" ? `minute ${record[field]}` : JSON.stringify(record[field]));

console.log("\n2. The check on every request");
r = await call(phone, "GET", "/payouts");
row("GET /payouts with the cookie", `${r.status} this week ${r.data.week} to ${r.data.bank}`);
row("GET /payouts with no cookie", short(await call(phone, "GET", "/payouts", null, { noCookie: true })));
row("GET /payouts with a made up id", short(await call(phone, "GET", "/payouts", null, { sid: "A".repeat(43) })));

console.log("\n3. CSRF checks on unsafe methods");
row("POST /listings from evil.example", short(await call(phone, "POST", "/listings", { toy: "elephant" }, { origin: "https://evil.example" })));
row("POST /listings without the token", short(await call(phone, "POST", "/listings", { toy: "elephant" }, { noToken: true })));
r = await call(phone, "POST", "/listings", { toy: "elephant" });
row("POST /listings with the token", `${r.status} listing ${r.data.id} created`);

console.log("\n4. Step up before a bank change");
row("PUT /bank-account", short(await call(phone, "PUT", "/bank-account", { account: "XXXX9921" })));
row("POST /step-up with a wrong OTP", short(await call(phone, "POST", "/step-up", { otp: "111111" })));
r = await call(phone, "POST", "/step-up", { otp: "482913" });
row("POST /step-up with the right OTP", `${r.status} level ${r.data.level} with mfa true and new id ${tag(r.sid)}`);
r = await call(phone, "PUT", "/bank-account", { account: "XXXX9921" });
row("PUT /bank-account", `${r.status} payouts now go to ${r.data.bank}`);
minute += 6;
row("another change 6 minutes later", short(await call(phone, "PUT", "/bank-account", { account: "XXXX0057" })));

console.log("\n5. Active sessions and remote logout");
r = await login(shared);
row("shared computer logs in", `${r.status} as ${tag(r.sid)}`);
minute += 4;
r = await call(phone, "GET", "/sessions");
row("GET /sessions from the phone", "");
for (const x of r.data) row(`  ${x.handle}`, `${x.device.padEnd(19)}${x.ip.padEnd(14)}seen ${x.seen} min ago${x.current ? " (this device)" : ""}`);
const other = r.data.find((x) => !x.current).handle;
row(`DELETE /sessions/${other}`, String((await call(phone, "DELETE", `/sessions/${other}`)).status));
row("shared computer GET /payouts", short(await call(shared, "GET", "/payouts")));

console.log("\n6. Idle timeout and absolute lifetime");
for (const gap of [29, 29, 31]) {
  minute += gap;
  row(`quiet for ${gap} minutes`, short(await call(phone, "GET", "/payouts")));
}
await login(phone);
const born = minute;
let status = 200;
while (status === 200) {
  minute += 20;
  status = (await call(phone, "GET", "/payouts")).status;
}
row("active every 20 minutes", `${status} at minute ${minute - born} after login`);

console.log("\n7. Password change ends every other session");
await login(phone);
await login(laptop);
await login(shared);
row("sessions before", String([...store.values()].filter((x) => x.user === "KP-117").length));
r = await call(phone, "POST", "/password", { current: "bommala#2026", next: "kondapalli@77" });
row("POST /password from the phone", `${r.status} revoked ${r.data.revoked} others and new id ${tag(r.sid)}`);
row("laptop GET /payouts", short(await call(laptop, "GET", "/payouts")));
row("shared computer GET /payouts", short(await call(shared, "GET", "/payouts")));
row("phone GET /payouts", short(await call(phone, "GET", "/payouts")));
row("old password on a new login", short(await login(laptop)));

server.close();
```

Save the file as session_auth.mjs and run `node session_auth.mjs` in a terminal. Real ids are 43 random characters so the output shows labels like S1.

```plaintext
1. The login endpoint
  wrong password                      401 invalid_credentials
  unknown user                        401 invalid_credentials
  right password                      200 Set-Cookie: __Host-sid=S1; Path=/; Max-Age=43200; Secure; HttpOnly; SameSite=Lax
  login again with that cookie        200 new id S2
  old id S1 after the new login       401 no_session
  store key                           64 hex characters of SHA256 and never the raw id
  session record
    user                              "KP-117"
    created                           minute 0
    lastSeen                          minute 0
    device                            "Chrome on Android"
    ip                                "203.0.113.24"
    mfa                               false
    level                             1

2. The check on every request
  GET /payouts with the cookie        200 this week ₹18,400 to XXXX4410
  GET /payouts with no cookie         401 no_session
  GET /payouts with a made up id      401 no_session

3. CSRF checks on unsafe methods
  POST /listings from evil.example    403 bad_origin
  POST /listings without the token    403 bad_csrf_token
  POST /listings with the token       201 listing L-1 created

4. Step up before a bank change
  PUT /bank-account                   403 step_up_required
  POST /step-up with a wrong OTP      400 wrong_otp
  POST /step-up with the right OTP    200 level 2 with mfa true and new id S3
  PUT /bank-account                   200 payouts now go to XXXX9921
  another change 6 minutes later      403 step_up_required

5. Active sessions and remote logout
  shared computer logs in             200 as S4
  GET /sessions from the phone
    h2                                Chrome on Android  203.0.113.24  seen 0 min ago (this device)
    h3                                Chrome on Windows  198.51.100.7  seen 4 min ago
  DELETE /sessions/h3                 204
  shared computer GET /payouts        401 no_session

6. Idle timeout and absolute lifetime
  quiet for 29 minutes                200
  quiet for 29 minutes                200
  quiet for 31 minutes                401 session_expired
  active every 20 minutes             401 at minute 720 after login

7. Password change ends every other session
  sessions before                     3
  POST /password from the phone       200 revoked 2 others and new id S5
  laptop GET /payouts                 401 no_session
  shared computer GET /payouts        401 no_session
  phone GET /payouts                  200
  old password on a new login         401 invalid_credentials
```

Here is what each part of the code does.

1. **open.** Makes a 32 byte id and stores the record under its SHA256.
2. **load.** Runs before every route but login and enforces 30 idle minutes and 720 in total.
3. **The login route.** Uses scrypt and a dummy hash and one 401 for both failures. It drops any old id first.
4. **The unsafe checks.** Origin first and then the CSRF header through `timingSafeEqual`.
5. **The step up and bank routes.** A right OTP raises the level and rotates the id. Bank changes need a step up from the last 5 minutes.
6. **The sessions and password routes.** List and remove by handle. A password change removes every other record.

Notice that S1 died at the next login and the store never held a raw id. The bank change failed before the OTP and again six minutes later. Deleting h3 logged out the shared computer and one password change ended two sessions. The OTP is fixed so the output never changes.

Try these changes yourself.

1. Add a 30 day remember me login at level 1 and confirm bank changes still ask for an OTP.
2. Write a route that logs out every device except the current one.
3. Give users a blocked flag and make `load` refuse them at once.

---

## 12. Common Mistakes

These mistakes turn a simple design into an open door.

- Keeping the same id after login or after a step up.
- Long sessions with no idle timeout on shared computers.
- Letting a plain session change bank details or the password.
- Password changes that leave other sessions alive.
- Trusting SameSite alone or changing state on GET.
- Different errors for an unknown user and a wrong password.

---

## 13. Interview Questions

These test login design beyond setting a cookie.

| Question | Short Answer |
|---|---|
| Walk through a session based login. | Verify the password hash and store a record under a fresh random id sent in a Secure HttpOnly SameSite cookie. |
| What goes in a session record? | User id and timestamps and device and IP and MFA state and auth level and a CSRF token. |
| What is step up authentication? | A fresh OTP or password before a sensitive action inside a valid session. |
| How do cookie sessions stop CSRF? | SameSite plus a CSRF token or an Origin check on unsafe methods. |
| What happens on a password change? | Delete every other session and rotate the current id. |
| Sessions or JWT access tokens? | Sessions revoke at once but need a lookup. JWTs skip the lookup but are hard to revoke. |
| What is the BFF pattern for login? | A server side client holds the OAuth tokens while the browser holds a cookie. |

---

## 14. Quick Revision

Here is the lesson in short.

- Login checks a slow hash and sets a fresh id in a safe cookie.
- The record holds who and since when and with what proof.
- Risky actions need a recent step up.
- Cookie sessions need SameSite plus a CSRF token or an Origin check.
- Logout and password changes delete records on the server.
- Sessions revoke at once and JWTs skip the lookup. A BFF keeps tokens off the browser.

This completes Module 7. The next lesson **RBAC** starts Module 8 by giving each logged in user a role that decides which actions they may take.
