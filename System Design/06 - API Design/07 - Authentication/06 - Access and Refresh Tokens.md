# Access and Refresh Tokens

*API Design › Authentication*

Source: https://algorithmxlr8.io/api-design/access-and-refresh-tokens

A token that works for whoever holds it should die quickly. Users also hate typing an OTP every fifteen minutes. One token cannot meet both needs so most APIs hand out two. A short lived **access token** rides on each API request. A long lived **refresh token** stays hidden until a fresh pair is needed.

![Login returns a 15 minute access token for each call and a refresh token with 14 idle days. After a 401 the refresh route issues a new pair and kills the old refresh token](../images/access-and-refresh-tokens/overview.png)

*Short tokens for calls and one hidden token for renewal.*

This lesson covers lifetimes and the refresh checks. Then come rotation and reuse detection and safe storage and parallel refreshes and logout. A story from Silchar shows logouts that changed nothing.

---

## 1. Understanding the Words

These terms come up in every design review about lasting logins.

- **Access token:** A short lived credential sent with each API request as a Bearer header.
- **Refresh token:** A long lived credential used only at the token endpoint to get new access tokens.
- **Token endpoint:** The auth route that swaps a refresh token for a fresh pair.
- **Rotation:** Issuing a fresh refresh token on every use and retiring the old one.
- **Token family:** Every refresh token that descends from one login on one device.
- **Reuse detection:** Treating a used refresh token that comes back as theft.
- **Sliding idle expiry:** A deadline that moves forward with each use.
- **Absolute lifetime:** A hard end counted from login that never moves.

> 💡 **Think of It Like This**
> 
> Think about the members' swimming pool at a sports club. At the counter you show your membership card and get a paper wristband in the colour of the day. The lifeguard at the pool gate only looks at the wristband. Tomorrow that colour is useless.
> 
> Each visit the clerk swaps your card for a fresh one with a new number. If an old number ever shows up she knows someone made a copy. She cancels every card in that chain and asks you to return with ID proof. Unused cards lapse after two weeks and every membership ends after a year.
> 
> **The wristband is the access token and the lifeguard is your API. The card is the refresh token and the counter is the token endpoint. A fresh card each visit is rotation and an old number is reuse detection. Cancelling the chain revokes the family. The two week lapse is sliding idle expiry and the one year end is the absolute lifetime.**

---

## 2. Why Two Tokens Beat One

A single token cannot be short and long at once.

- **One Token That Lives 30 Days**: Users stay logged in for a month. A copy taken from a log or a backup also works for a month and no server can tell.
- **One Token That Lives 15 Minutes**: A stolen copy dies fast. The user also meets a login screen thirty times on a busy day.

Splitting the job gives each token one property. Every API server checks the access token locally with no database call so it must die fast. The refresh token visits one auth server that owns a row for it and can check or revoke it on every use.

![The access token goes with every API call and lives minutes and any server checks it with no lookup. The refresh token goes only to the token endpoint and lives days or weeks while the auth server checks it against a row](../images/access-and-refresh-tokens/two-tokens.png)

*Two tokens with opposite jobs.*

> **Golden Rule**
> 
> A token that travels everywhere must die fast. A token that travels to one place gets checked there every time.

Server side sessions do a similar job with one opaque id and a lookup on every request. The next lesson covers them.

---

## 3. Choosing Lifetimes

Every lifetime trades how long a thief keeps access against how often a real user logs in again.

| App | Access Token | Refresh Idle Expiry | Absolute Limit |
|---|---|---|---|
| Banking or payments | 5 minutes | 15 to 30 minutes | 12 hours |
| Shopping or wholesale ordering | 15 minutes | 14 to 30 days | 60 to 90 days |
| Staff admin panel | 10 minutes | 8 hours | 12 hours |
| Smart TV or shop billing device | 30 to 60 minutes | 90 days | 1 year |

Google issues OAuth access tokens that last one hour and many teams pick 15 minutes or less. That number is also how long a blocked user keeps access because APIs check it locally.

---

## 4. The Refresh Flow and What the Server Checks

When a call fails with 401 and `invalid_token` the client posts its refresh token and retries with the new access token.

```plaintext
POST /auth/refresh HTTP/1.1
Host: api.barakmart.example
Content-Type: application/json

{"refresh_token":"x7Qe0vLm...k2"}

HTTP/1.1 200 OK
Content-Type: application/json
Cache-Control: no-store

{"access_token":"eyJhbGciOi...","token_type":"Bearer","expires_in":900,"refresh_token":"9fLpTz4c...w1"}
```

The `no-store` header keeps tokens out of caches. In OAuth the call goes to `/token` with `grant_type=refresh_token` and a bad token gets 400 with `invalid_grant`.

![An unknown hash or revoked family gets 400. A used token within 15 seconds gets the same pair and a later repeat revokes the family. Idle and absolute limits must hold before a new pair](../images/access-and-refresh-tokens/checks.png)

*Every refresh walks the same short list.*

1. Hash the incoming token and find its row.
2. Refuse it when the family is revoked.
3. If the row is already used decide between an honest race and theft.
4. Check the idle expiry on the row and the absolute end on the family.
5. Check that the client id matches and the user is still active.
6. Mark the row used and save the new row linked to it.

Steps 3 and 6 must not race. A conditional write lets only one request claim a token.

```sql
UPDATE refresh_tokens
SET used_at = now()
WHERE token_hash = $1 AND used_at IS NULL
RETURNING family_id;
```

Only one racing request gets a row back.

---

## 5. Rotation and Reuse Detection

Each successful refresh returns a new refresh token and marks the old one used. All tokens from one login form a **family**.

![Login starts family f1 and R1 is replaced by R2 and then R3. An attacker sends a copied R1 and the server revokes f1 so R3 dies too](../images/access-and-refresh-tokens/rotation.png)

*One replayed copy ends the whole chain.*

Once a token is copied two parties hold it. Whoever uses it first gets the next token. When the other sends the old copy the server sees a used token. It cannot tell thief from owner so it revokes the family. The owner logs in again with an OTP and the thief has nothing.

RFC 9700 says refresh tokens for public clients such as mobile and browser apps must rotate or be sender constrained through DPoP or mutual TLS.

---

## 6. Storing Refresh Tokens on the Server

Treat refresh tokens like passwords and store only a hash.

```sql
CREATE TABLE token_families (
  id             UUID PRIMARY KEY,
  user_id        BIGINT NOT NULL,
  device_name    TEXT NOT NULL,
  created_at     TIMESTAMPTZ NOT NULL,
  absolute_end   TIMESTAMPTZ NOT NULL,
  revoked_at     TIMESTAMPTZ,
  revoked_reason TEXT
);

CREATE TABLE refresh_tokens (
  id          BIGSERIAL PRIMARY KEY,
  token_hash  CHAR(64) NOT NULL UNIQUE,
  family_id   UUID NOT NULL REFERENCES token_families(id),
  expires_at  TIMESTAMPTZ NOT NULL,
  used_at     TIMESTAMPTZ,
  replaced_by BIGINT REFERENCES refresh_tokens(id)
);
```

- **SHA256 is enough:** The token is 32 random bytes so nobody can work back from the hash. Slow hashes like bcrypt are for passwords people choose.
- **Harmless backups:** A leaked dump holds hashes that no client can send.
- **Device name:** Feeds a sessions screen where users end one phone or browser.
- **Absolute end:** Lives on the family. Rotation carries it forward and never resets it.

---

## 7. Where Clients Keep Them

The refresh token is the most valuable secret on the device.

- **Mobile Apps**: Keep the refresh token in the iOS Keychain or Android Keystore storage. Keep the access token in memory and never use plain AsyncStorage.
- **Web Apps**: Keep the refresh token in an HttpOnly cookie that scripts cannot read and the access token in a JavaScript variable. A page reload calls the refresh route.

```plaintext
Set-Cookie: __Secure-rt=9fLpTz4c...w1; Path=/auth/refresh; Max-Age=1209600; HttpOnly; Secure; SameSite=Strict
```

- **HttpOnly:** One XSS bug cannot read the cookie and send it away.
- **Secure:** HTTPS only. The `__Secure-` prefix makes the browser enforce it.
- **SameSite=Strict:** Not sent on requests that start from other sites.
- **Path=/auth/refresh:** Attached only to the refresh route and never to ordinary API calls.
- **Origin check:** Still needed because a forged post could burn a token.

Crash reporters and request loggers must also mask every `refresh_token` field.

---

## 8. Many Tabs and Parallel Requests

With rotation two refreshes that carry the same token look exactly like theft. Busy screens and open tabs cause this daily.

1. **Single flight:** The first 401 starts a refresh. Every other failed call waits on that promise and retries.
2. **Web Locks:** One tab holds a lock while it refreshes. The next tab finds a fresh cookie and uses that.
3. **Grace window:** For 10 to 30 seconds after rotation a repeat of the old token gets the same new pair. Later it counts as reuse.

```js
let inflight = null;

async function apiCall(path) {
  const sentWith = session.accessToken;
  const first = await fetch(path, { headers: { authorization: `Bearer ${sentWith}` } });
  if (first.status !== 401) return first;
  if (session.accessToken === sentWith) {
    inflight ??= refreshTokens().finally(() => { inflight = null; });
    await inflight;
  }
  return fetch(path, { headers: { authorization: `Bearer ${session.accessToken}` } });
}
```

Accept a repeat only from the same client and device so a thief elsewhere still trips the alarm.

---

## 9. Logout and Session Limits

Revocation happens on the server or it does not happen at all.

| Event | Server Action | Old Access Token |
|---|---|---|
| Logout | Revoke the family of this device | Lives until exp unless the API checks a deny list |
| Log out of all devices | Revoke every family of the user | Still valid for up to 15 minutes |
| Password or PIN change | Revoke every family except the current device | Bump a token version that the API compares |
| Account blocked | Revoke all families and set a blocked flag | Refused at once if the API reads the flag |

> **Golden Rule**
> 
> Logout must reach the server. Deleting a token from the phone only hides it while every copy stays alive.

- **Sliding idle expiry:** Each refresh pushes the deadline 14 days ahead so active users stay in.
- **Absolute lifetime:** Counted from login and never moved. After 60 days everyone logs in again.
- **Use both:** Sliding alone lets a busy thief stay forever.

---

## 10. A Real Story: The Logouts That Changed Nothing

Silchar in southern Assam sends grocery trucks every night to Mizoram and Tripura.

A startup there ran an ordering app for about 2,400 grocery shops on 15 day credit. Orders could be collected at the depot with a QR code. Founder Sanghamitra Purkayastha had run a wholesale shop for twelve years. Developer Arindam Laskar built the app and API.

Refresh tokens lived 90 days with no rotation and sat in plain text. Logout only cleared the token from the phone. The Android crash reporter also attached the body of every failed call.

A freelancer who built the first version still had a crash dashboard login. He copied refresh tokens of eleven shops with high credit limits. For three weeks he booked depot pickups of oil tins and rice bags worth ₹6.4 lakh. Logging out or changing the PIN stopped nothing because neither touched the server.

> 💡 **Step by Step**
> 
> - Arindam masked token fields in crash reports and removed the freelancer's access.
> - He ended every old refresh token and all 2,400 shops logged in again with an OTP.
> - The table kept only a SHA256 hash with shop and device and family and expiry.
> - Each refresh rotated the token. A returning used token revoked its family and sent the shop an SMS.
> - Logout revoked on the server. A new button ended every device and a PIN change ended all others.
> - Idle expiry became 14 days with a 60 day absolute limit.

On release morning 1,870 shops were logged out before 9 AM. The home screen loaded the catalogue and dues and offers at once with an expired access token.

![Three calls leave at 7 AM and all get 401 and refresh with R7. The first rotates R7 to R8 and the other two look like reuse so the family is revoked](../images/access-and-refresh-tokens/race.png)

*Uncoordinated refreshes looked exactly like theft.*

Arindam added single flight to the app and a 15 second grace window for the same device. Surprise logouts fell to about three a day. Police traced the freelancer through depot CCTV.

---

## 11. Run a Rotating Token Server in Node.js

This demo runs a token server on `node:http` and `node:crypto` with a fake clock so the output never changes.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHash, createHmac, randomBytes, timingSafeEqual } from "node:crypto";

const ACCESS_TTL = 15 * 60;
const IDLE_TTL = 14 * 86400;
const SESSION_TTL = 60 * 86400;
const GRACE = 15;
const ORIGIN = "https://shop.barakmart.example";
const KEY = randomBytes(32);
const START = 1790000000;
let now = START;

const users = new Map([["shop_118", { pin: "4321" }]]);
const families = new Map();
const rows = new Map();
const lastAnswer = new Map();
let refreshCalls = 0;

const sha256 = (text) => createHash("sha256").update(text).digest("hex");
const mac = (text) => createHmac("sha256", KEY).update(text).digest("base64url");

const makeAccess = (fam) => {
  const body = Buffer.from(JSON.stringify({ sub: fam.user, fam: fam.id, exp: now + ACCESS_TTL, jti: randomBytes(6).toString("hex") })).toString("base64url");
  return `${body}.${mac(body)}`;
};

const readAccess = (token) => {
  const [body, sig = ""] = token.split(".");
  const want = Buffer.from(mac(body));
  const got = Buffer.from(sig);
  if (got.length !== want.length || !timingSafeEqual(got, want)) return null;
  const claims = JSON.parse(Buffer.from(body, "base64url").toString("utf8"));
  return now < claims.exp ? claims : null;
};

const makePair = (fam) => {
  const raw = randomBytes(32).toString("base64url");
  rows.set(sha256(raw), { family: fam.id, device: fam.device, usedAt: null, expiresAt: now + IDLE_TTL });
  return { access_token: makeAccess(fam), token_type: "Bearer", expires_in: ACCESS_TTL, refresh_token: raw };
};

const revoke = (fam, reason) => {
  if (!fam.revoked) fam.revoked = reason;
};

const refuse = (why) => ({ status: 400, body: { error: "invalid_grant", why } });

const refresh = (raw) => {
  refreshCalls++;
  const hash = sha256(raw ?? "");
  const row = rows.get(hash);
  if (!row) return refuse("unknown token");
  const fam = families.get(row.family);
  if (fam.revoked) return refuse(`session revoked by ${fam.revoked}`);
  if (row.usedAt !== null) {
    if (now - row.usedAt < GRACE) return { status: 200, body: lastAnswer.get(hash) };
    revoke(fam, "reuse");
    return refuse(`reuse detected so family ${fam.id} revoked`);
  }
  if (now > row.expiresAt) return refuse("idle for more than 14 days");
  if (now > fam.createdAt + SESSION_TTL) return refuse("session passed its 60 day limit");
  row.usedAt = now;
  const pair = makePair(fam);
  lastAnswer.set(hash, pair);
  return { status: 200, body: pair };
};

const send = (res, status, body, headers = {}) => {
  res.writeHead(status, { "content-type": "application/json", ...headers });
  res.end(body ? JSON.stringify(body) : "");
};

const reply = (res, fam, pair) => {
  if (!fam.web) return send(res, 200, pair);
  const { refresh_token, ...rest } = pair;
  send(res, 200, rest, { "set-cookie": `__Secure-rt=${refresh_token}; Path=/auth/refresh; Max-Age=${IDLE_TTL}; HttpOnly; Secure; SameSite=Strict` });
};

const server = http.createServer(async (req, res) => {
  let text = "";
  for await (const chunk of req) text += chunk;
  const input = text ? JSON.parse(text) : {};
  const cookie = /__Secure-rt=([^;]+)/.exec(req.headers.cookie ?? "")?.[1];
  const claims = readAccess(/^Bearer (.+)$/.exec(req.headers.authorization ?? "")?.[1] ?? "");

  if (req.url === "/auth/login") {
    if (users.get(input.user)?.pin !== input.pin) return send(res, 401, { error: "wrong pin" });
    const fam = { id: `f${families.size + 1}`, user: input.user, device: input.device, web: Boolean(input.web), createdAt: now, revoked: null };
    families.set(fam.id, fam);
    return reply(res, fam, makePair(fam));
  }
  if (req.url === "/auth/refresh") {
    if (cookie && req.headers.origin !== ORIGIN) return send(res, 403, { error: "origin not allowed" });
    const out = refresh(input.refresh_token ?? cookie);
    if (out.status !== 200) return send(res, out.status, out.body);
    return reply(res, families.get(rows.get(sha256(out.body.refresh_token)).family), out.body);
  }
  if (!claims) return send(res, 401, { error: "invalid_token" }, { "www-authenticate": 'Bearer error="invalid_token"' });
  if (req.url === "/orders") return send(res, 200, { shop: claims.sub, orders: 3 });
  if (req.url === "/auth/password") {
    for (const fam of families.values()) if (fam.user === claims.sub && fam.id !== claims.fam) revoke(fam, "password change");
    return send(res, 204);
  }
  if (req.url === "/auth/logout-all") {
    for (const fam of families.values()) if (fam.user === claims.sub) revoke(fam, "logout of all devices");
    return send(res, 204);
  }
  send(res, 404, { error: "not found" });
});

await new Promise((resolve) => server.listen(0, resolve));
const base = `http://localhost:${server.address().port}`;

const names = new Map();
const tag = (raw) => {
  if (!names.has(raw)) names.set(raw, `R${names.size + 1}`);
  return names.get(raw);
};

const call = async (path, { body, token, headers = {} } = {}) => {
  const res = await fetch(base + path, {
    method: path.startsWith("/auth") ? "POST" : "GET",
    headers: { "content-type": "application/json", ...(token ? { authorization: `Bearer ${token}` } : {}), ...headers },
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  return { status: res.status, data: text ? JSON.parse(text) : null, cookie: res.headers.get("set-cookie") };
};

const login = async (device, web = false) => call("/auth/login", { body: { user: "shop_118", pin: "4321", device, web } });
const useToken = async (raw) => call("/auth/refresh", { body: { refresh_token: raw } });
const minutes = (n) => (now += n * 60);
const days = (n) => (now += n * 86400);
const why = (out) => `${out.status} ${out.data.why ?? out.data.error}`;

console.log("1. Login on the phone");
let phone = (await login("Redmi Note 12")).data;
const row = rows.get(sha256(phone.refresh_token));
console.log(`   access token lives ${phone.expires_in} s and refresh token ${tag(phone.refresh_token)} lives ${(row.expiresAt - now) / 86400} days idle`);
console.log(`   server row: ${sha256(phone.refresh_token).length} char hash, family ${row.family}, device ${row.device}`);
console.log(`   raw token kept on the server: ${rows.has(phone.refresh_token)}`);

console.log("2. Access token expires and gets refreshed");
console.log(`   GET /orders: ${(await call("/orders", { token: phone.access_token })).status}`);
minutes(16);
console.log(`   16 minutes later: ${(await call("/orders", { token: phone.access_token })).status} invalid_token`);
const stolen = phone.refresh_token;
let out = await useToken(stolen);
phone = out.data;
console.log(`   refresh with ${tag(stolen)}: ${out.status} and the app now holds ${tag(phone.refresh_token)}`);

console.log("3. Home screen fires three calls after a night away");
minutes(600);
let inflight = null;
const refreshOnce = (failedWith) => {
  if (phone.access_token !== failedWith) return null;
  inflight ??= useToken(phone.refresh_token).then((res) => {
    phone = res.data;
    inflight = null;
  });
  return inflight;
};
const before = refreshCalls;
const screen = await Promise.all(["/orders", "/orders", "/orders"].map(async (path) => {
  const sentWith = phone.access_token;
  const first = await call(path, { token: sentWith });
  if (first.status !== 401) return `${first.status}`;
  await refreshOnce(sentWith);
  return `401 then ${(await call(path, { token: phone.access_token })).status}`;
}));
console.log(`   ${screen.join(" | ")}`);
console.log(`   refresh calls the server saw: ${refreshCalls - before} and the app now holds ${tag(phone.refresh_token)}`);

console.log("4. Laptop browser logs in and two tabs refresh together");
const web = await login("Chrome on laptop", true);
console.log(`   Set-Cookie: ${web.cookie.replace(/=[^;]+/, "=<hidden>")}`);
const jar = web.cookie.split(";")[0];
const [tabA, tabB] = await Promise.all([1, 2].map(() => call("/auth/refresh", { headers: { cookie: jar, origin: ORIGIN } })));
console.log(`   tab A ${tabA.status} | tab B ${tabB.status} | same new cookie: ${tabA.cookie === tabB.cookie}`);
const evil = await call("/auth/refresh", { headers: { cookie: jar, origin: "https://free-offers.example" } });
console.log(`   post from another site: ${evil.status} ${evil.data.error}`);

console.log("5. A copied old token comes back an hour later");
minutes(60);
console.log(`   attacker sends ${tag(stolen)}: ${why(await useToken(stolen))}`);
console.log(`   phone sends ${tag(phone.refresh_token)}: ${why(await useToken(phone.refresh_token))}`);

console.log("6. Sliding idle expiry and the absolute limit");
let raw = (await login("Redmi Note 12")).data.refresh_token;
const steps = [];
for (let i = 1; i <= 4; i++) {
  days(13);
  out = await useToken(raw);
  raw = out.data.refresh_token;
  steps.push(`day ${13 * i} ${out.status}`);
}
console.log(`   refresh every 13 days: ${steps.join(", ")}`);
days(13);
console.log(`   day 65: ${why(await useToken(raw))}`);
raw = (await login("Redmi Note 12")).data.refresh_token;
days(15);
console.log(`   new login then 15 quiet days: ${why(await useToken(raw))}`);

console.log("7. Password change and log out of all devices");
phone = (await login("Redmi Note 12")).data;
let laptop = (await login("Chrome on laptop", true)).cookie.split(";")[0];
console.log(`   change password from the phone: ${(await call("/auth/password", { token: phone.access_token })).status}`);
console.log(`   laptop refresh: ${why(await call("/auth/refresh", { headers: { cookie: laptop, origin: ORIGIN } }))}`);
out = await useToken(phone.refresh_token);
phone = out.data;
console.log(`   phone refresh: ${out.status}`);
console.log(`   log out of all devices: ${(await call("/auth/logout-all", { token: phone.access_token })).status}`);
console.log(`   phone refresh: ${why(await useToken(phone.refresh_token))}`);
console.log(`   old access token right after: ${(await call("/orders", { token: phone.access_token })).status}`);
minutes(16);
console.log(`   old access token 16 minutes later: ${(await call("/orders", { token: phone.access_token })).status}`);

server.close();
```

Save the file as refresh_tokens.mjs and run `node refresh_tokens.mjs` in a terminal.

```plaintext
1. Login on the phone
   access token lives 900 s and refresh token R1 lives 14 days idle
   server row: 64 char hash, family f1, device Redmi Note 12
   raw token kept on the server: false
2. Access token expires and gets refreshed
   GET /orders: 200
   16 minutes later: 401 invalid_token
   refresh with R1: 200 and the app now holds R2
3. Home screen fires three calls after a night away
   401 then 200 | 401 then 200 | 401 then 200
   refresh calls the server saw: 1 and the app now holds R3
4. Laptop browser logs in and two tabs refresh together
   Set-Cookie: __Secure-rt=<hidden>; Path=/auth/refresh; Max-Age=1209600; HttpOnly; Secure; SameSite=Strict
   tab A 200 | tab B 200 | same new cookie: true
   post from another site: 403 origin not allowed
5. A copied old token comes back an hour later
   attacker sends R1: 400 reuse detected so family f1 revoked
   phone sends R3: 400 session revoked by reuse
6. Sliding idle expiry and the absolute limit
   refresh every 13 days: day 13 200, day 26 200, day 39 200, day 52 200
   day 65: 400 session passed its 60 day limit
   new login then 15 quiet days: 400 idle for more than 14 days
7. Password change and log out of all devices
   change password from the phone: 204
   laptop refresh: 400 session revoked by password change
   phone refresh: 200
   log out of all devices: 204
   phone refresh: 400 session revoked by logout of all devices
   old access token right after: 200
   old access token 16 minutes later: 401
```

Here is what each part of the code does.

1. **makeAccess and readAccess.** An HMAC signed access token checked with no lookup.
2. **makePair.** Creates 32 random bytes and stores only their SHA256 hash with family and device and idle expiry.
3. **refresh.** Runs the checks in order. A used token inside the grace window gets the saved answer and a later one revokes the family.
4. **reply.** Phones get JSON and browsers get the cookie on the refresh path.
5. **refreshOnce.** Shares one refresh among calls that failed with the same access token.

Notice that three failed calls caused one refresh and both tabs got the same cookie. A replayed R1 killed R3 too. Day 65 failed despite steady use because the absolute limit never moves. The old access token worked right after logging out everywhere and that window is the price of local checks.

Try these changes yourself.

1. Set `GRACE` to 0 and watch tab B kill the laptop family.
2. Let each failed call refresh on its own and count the calls.
3. Make `readAccess` check a set of revoked family ids so logout stops access tokens at once.

---

## 12. Common Mistakes

These mistakes keep thieves in or throw honest users out.

- Refresh tokens that never rotate and live for months.
- Raw refresh tokens in the database.
- Logout that only clears the device.
- Refresh tokens in localStorage or sent with every call.
- Rotation with no single flight and no grace window.
- Resetting the absolute deadline on each refresh.

---

## 13. Interview Questions

These questions test whether you can run token based login in production.

| Question | Short Answer |
|---|---|
| Why two tokens instead of one? | Access tokens are checked locally everywhere so they must be short. Refresh tokens are checked by one server on each use. |
| What lifetimes are typical? | Access 5 to 15 minutes. Refresh days or weeks with an absolute limit. |
| How does reuse detection work? | A used token that returns means two holders. Revoke the family and force a login. |
| How do you store refresh tokens? | As a SHA256 hash with user and device and family and expiry. |
| Where does a web app keep its refresh token? | In an HttpOnly Secure SameSite cookie scoped to the refresh path. |
| How do you stop parallel refreshes from logging users out? | Single flight on the client and a short grace window on the server. |
| Does logout end the access token? | No. It lives until exp unless the API checks a deny list. |
| What status does a bad refresh token get? | 400 with invalid_grant in OAuth. An access token past its exp gets 401. |

---

## 14. Quick Revision

Here is the lesson in short.

- Access tokens are short and go everywhere while refresh tokens are long and go to one endpoint.
- Rotation issues a fresh token each time and reuse revokes the whole family.
- Servers keep only hashes with device and family and expiry.
- Phones use secure storage and browsers use an HttpOnly cookie.
- Single flight and a grace window prevent false alarms.
- Logout and password changes revoke on the server within idle and absolute limits.

The next lesson **Session-Based Authentication** keeps the whole login on the server behind one cookie and compares that older model with tokens.
