# API Key Authentication

*API Design › Authentication*

Source: https://algorithmxlr8.io/api-design/api-key-authentication

When a partner's server calls your API at 3 AM nobody is typing a password. The usual answer is an **API key**. It is a long random string that the program sends in a header on every call. The server looks it up and learns which integration is calling and which actions it may take. Keys are easy to start with and easy to leak. Good key design limits the damage when one escapes.

![A partner server sends its key in a header. Unknown keys get 401 and keys over their limit get 429. Missing scopes get 403 and good calls run and are counted](../images/api-key-authentication/overview.png)

*Three checks run before any work starts.*

This lesson covers what a key identifies and where to send it. You will make keys that scanners can spot and store them as hashes. Scopes and test keys and limits and rotation follow. It ends with where keys fall short and how request signing helps. A story from Gopalganj shows a live recharge key hidden inside an Android app.

---

## 1. Understanding the Words

These terms come up whenever keys are designed or reviewed.

- **API key:** A long random secret a program sends with each request so the server knows which application is calling.
- **Key prefix:** Fixed letters at the start such as `rcg_live_` that name the issuer and the environment.
- **Lookup id:** A few characters of the key kept in plain text to find its row quickly.
- **Scope:** One permission attached to a key such as `balance:read`.
- **Rotation and revocation:** Replacing a key on a schedule and switching a leaked one off at once.
- **HMAC signature:** A code made from the request and a shared secret that never travels.

> 💡 **Think of It Like This**
> 
> Think about a private hospital that hires a laundry firm to wash its bedsheets. The firm gets a few entry cards and whichever worker carries one gets in. The card names the firm and not the person.
> 
> A card opens only the laundry room. Its printed number starts with LND so a guard who finds one knows whose it is. Security keeps a fingerprint of each chip and not the chip code. Trainees get a green card for the practice room. Every tap is logged. During a card swap old and new cards both work for a week and a lost card is blocked within the hour. The medicine store also asks for a PIN.
> 
> **The card is the API key and the firm is the application. LND is the prefix and the fingerprint is the stored hash. Rooms are scopes and the green card is a test key. The tap log is usage tracking. The overlap week is rotation and blocking is revocation. That PIN is request signing.**

---

## 2. What an API Key Identifies

An API key answers one question. Which program is calling? It says nothing about the human behind it.

| Point | API Key | User Login |
|---|---|---|
| Names | A program or integration | A person |
| Held by | A server or a script | A human on a phone or browser |
| Lives for | Months until rotated | Minutes to days |

Give each integration its own key. A partner with a billing server and a nightly reports job should hold two keys with different permissions. Either can then be switched off alone. When an action must be tied to a person you need user authentication such as JWT or OAuth 2.0 later in this module.

---

## 3. Where to Send the Key

The key travels on every request. Where you put it decides who else sees it.

```plaintext
POST /v1/recharges HTTP/1.1
Host: api.recharge.example
X-Api-Key: rcg_live_K7mQ2xPa9TzR4vLbN8cWd3FgH6jY1sUe
Content-Type: application/json

{"account":"9934012345","amount":199}
```

| Option | Example | Verdict |
|---|---|---|
| Authorization header | `Authorization: Bearer rcg_live_...` | Good. The standard home for credentials |
| Custom header | `X-Api-Key: rcg_live_...` | Good. Very common and clear |
| Query string | `?api_key=rcg_live_...` | Never |

![A header key stays out of access logs and browser history and the Referer header and shared links. A URL key lands in all four](../images/api-key-authentication/where.png)

*The URL is the most copied part of any request.*

Refuse keys that arrive anywhere except your chosen header with a clear 400 so partners fix the habit on day one.

> **Golden Rule**
> 
> A key in a URL is a key in a log file. Send keys only in headers and only over HTTPS.

---

## 4. Making a Good Key

A key must be impossible to guess and easy to recognise.

- **Cryptographic source.** Build keys from `crypto.randomBytes` and never from `Math.random` or a timestamp.
- **Enough length.** 32 letters and digits give about 190 bits. Nobody can guess that at any speed.
- **Readable prefix.** `rcg_live_` names the issuer and the environment so support staff tell test from live.
- **Scanner friendly.** A fixed prefix lets secret scanners flag leaked keys in code with almost no false alarms.

![A key split into four parts. A company tag for scanners and the environment and an eight character lookup id kept in plain text and 24 random characters never stored as plain text](../images/api-key-authentication/anatomy.png)

*Each part of the key has one job.*

Stripe secret keys start with `sk_live_` or `sk_test_`. GitHub personal tokens start with `ghp_` and end with a checksum so scanners can reject lookalikes offline. GitHub also scans public repositories and alerts the provider when a matching key is pushed.

---

## 5. Storing Keys on the Server

Treat a stored key like a stored password. If the table leaks no key in it should work.

![A random key is shown once. Storage holds only a lookup id and a SHA256 hash. Each call finds its row and compares hashes in constant time](../images/api-key-authentication/storage.png)

*The plain key exists only at creation and in the partner's vault.*

- **Only a hash.** SHA256 is enough because 190 random bits cannot be guessed. The slow password hashes from the last lesson are not needed.
- **A lookup id.** The server finds the row by a few plain characters and then compares hashes with `crypto.timingSafeEqual`.
- **Shown once.** After creation the dashboard shows only `rcg_live_K7mQ...`. A lost key is replaced and never recovered.

```sql
CREATE TABLE api_keys (
  id           BIGSERIAL PRIMARY KEY,
  partner_id   BIGINT NOT NULL,
  name         TEXT NOT NULL,
  env          TEXT NOT NULL CHECK (env IN ('live', 'test')),
  lookup_id    CHAR(8) NOT NULL UNIQUE,
  key_hash     BYTEA NOT NULL,
  scopes       TEXT[] NOT NULL,
  last_used_at TIMESTAMPTZ,
  revoked_at   TIMESTAMPTZ
);
```

> **Golden Rule**
> 
> Store a hash and show the key once. A key you can read back is a key an attacker can read back too.

---

## 6. Scopes and Test Keys and Limits

A key should do only what its integration needs and nothing in testing should touch real money.

| Scope | Allows | Typical Holder |
|---|---|---|
| `balance:read` | Reading the wallet balance | An accounts dashboard |
| `recharge:create` | Starting a recharge that spends money | The billing server |

A call outside the key's scopes gets 403 because the key is known but not allowed. Module 8 covers permissions in depth.

- **Test Key**: Starts with rcg_test_ and reaches a sandbox with fake wallets. Safe on a laptop and in CI.
- **Live Key**: Starts with rcg_live_ and moves real money. Lives only in a secret manager on production servers.

The server reads the environment from the key row and never from the request. Limits and tracking also work per key.

- **Rate limit per key.** Answer 429 with `Retry-After` when one key uses up its window. Module 9 covers the algorithms.
- **Spend caps.** Keys that move money get an amount cap per day chosen by the partner.
- **Usage per key.** Record calls and errors and the last used time. Calls at a usually quiet hour often mean a leak.

---

## 7. Rotating and Revoking Keys

Keys leak through laptops and logs and staff who leave. Plan their replacement before you need it.

![Key B is created and deployed while key A still works. Key A is revoked once its usage hits zero or at once after a leak](../images/api-key-authentication/rotation.png)

*Overlap makes rotation a routine with no downtime.*

- Let each integration hold two active keys so the new one rolls out while the old one still works.
- Revoke a leaked key at once and accept a short outage. A live leak costs far more.
- Revocation must apply on the next call so keep any key cache to a few seconds.

Module 9 has a full lesson on API Key Management.

---

## 8. Where API Keys Fall Short

An API key is a bearer secret. Whoever holds it is treated as the application.

| Where the Key Lives | Stays Secret? | What to Do |
|---|---|---|
| A partner's backend server | Yes | Keep it in a secret manager |
| An Android or iOS app | No. Anyone can unpack it | Call your own backend and log users in |
| JavaScript in a browser | No. Developer tools show it | Use a publishable read only key or your backend |

For the highest value calls many payment APIs add **request signing**. The client computes an HMAC over the timestamp and method and path and body with a separate signing secret. It sends only the result.

```js
const ts = Math.floor(Date.now() / 1000);
const body = JSON.stringify({ account: "9934012345", amount: 1499 });
const signature = createHmac("sha256", signingSecret)
  .update(`${ts}.POST./v1/recharges.${body}`)
  .digest("hex");
headers["X-Timestamp"] = String(ts);
headers["X-Signature"] = signature;
```

- The signing secret never travels and one changed rupee breaks the signature.
- A timestamp lets the server refuse requests older than about five minutes.
- To check signatures the server must read the secret so it sits encrypted in a vault and not as a hash.

---

## 9. A Real Story: The Recharge Key Inside an App

Gopalganj in north west Bihar sends many young men to jobs in the Gulf. Families back home top up phones at small mobile shops.

A startup there ran a recharge platform for about 2,600 such shops. Distributors called its API from their own apps and paid from prepaid wallets. Founder Nikhat Perween had run a mobile shop at the bus stand for eleven years. Developer Dhiraj Chaubey built the API.

Keys were 16 character strings stored in plain text and sent as `?apikey=` in the URL. One distributor built an Android app for its 300 retailers with its live key inside.

Two nights before Chhath someone unpacked that app and found the key. Between 1 AM and 5 AM it fired 2,140 recharges. The wallet held ₹6.2 lakh for the festival rush and about ₹5.9 lakh was gone by morning. That key normally spent ₹45,000 on a busy day and never called at night.

Keys also sat in logs a support contractor could read and one key served testing and real money.

> 💡 **Step by Step**
> 
> - He revoked the leaked key minutes after the distributor called at 7 AM.
> - Retailers now logged in to the distributor's own server and only that server held the key.
> - New keys used `rcg_live_` or `rcg_test_` and 32 random characters. Only a lookup id and hash were stored and test keys reached a sandbox.
> - Each key got scopes and 60 recharges a minute. Partners chose a cap in rupees per day and night calls raised an alert.
> - Keys in the URL got 400 and logs masked the key header.
> - Partners could hold two live keys and all 85 rotated within a month.
> - Recharges above ₹1,000 needed an HMAC signature.
> - He joined the GitHub secret scanning partner program with the `rcg_` pattern.

![Before the live key sat in the app and the URL as plain text with no limits. After it stayed on the distributor server in a masked header and was stored hashed with caps and alerts and a sandbox](../images/api-key-authentication/before-after.png)

*Same partners on the same API with far less to lose.*

Four months later an intern at another partner pushed a live key to a public repository. GitHub reported it within minutes. Dhiraj revoked it and that partner kept running on its second key.

---

## 10. Build a Key Protected API in Node.js

This demo makes keys and scans a leaked file. Then it calls a recharge API and rotates a key and signs a big recharge.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHash, createHmac, randomBytes, timingSafeEqual } from "node:crypto";

const ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
const KEY_PATTERN = /^rcg_(live|test)_([A-Za-z0-9]{32})$/;
const LIMIT_PER_MINUTE = 5;
const SIGN_ABOVE = 1000;
const NOW = 1790000000;

const randomChars = (n) => {
  let out = "";
  while (out.length < n) {
    for (const b of randomBytes(n)) if (b < 248 && out.length < n) out += ALPHABET[b % 62];
  }
  return out;
};
const sha256 = (text) => createHash("sha256").update(text).digest();
const sign = (secret, ts, method, path, body) => createHmac("sha256", secret).update(`${ts}.${method}.${path}.${body}`).digest("hex");
const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;

const keys = new Map();
const wallet = { live: 50000, test: 10000 };
let minute = 0;

const issueKey = (name, env, scopes) => {
  const body = randomChars(32);
  const key = `rcg_${env}_${body}`;
  const signingSecret = randomChars(32);
  keys.set(body.slice(0, 8), { name, env, scopes, hash: sha256(key), signingSecret, revoked: false, window: -1, count: 0, calls: 0, limited: 0, moved: 0 });
  return { key, signingSecret };
};
const listKeys = () => [...keys.entries()].map(([id, k]) => ({ name: k.name, hint: `rcg_${k.env}_${id.slice(0, 4)}...`, scopes: k.scopes }));

console.log("1. Making a key");
const billing = issueKey("billing-server", "live", ["recharge:create", "balance:read"]);
const laptop = issueKey("dev-laptop", "test", ["recharge:create", "balance:read"]);
const reports = issueKey("reports", "live", ["balance:read"]);
const row = keys.get(billing.key.slice(9, 17));
console.log(`Live key looks like    : rcg_live_ + ${billing.key.length - 9} random characters`);
console.log(`Bits of randomness     : ${Math.floor((billing.key.length - 9) * Math.log2(62))}`);
console.log(`Server keeps           : lookup id of 8 chars + sha256 hash of ${row.hash.length} bytes`);
console.log(`Plain key in the store : ${JSON.stringify([...keys.values()]).includes(billing.key)}`);
console.log(`Key list shows the key : ${JSON.stringify(listKeys()).includes(billing.key)}`);
console.log("");

console.log("2. A secret scanner reads a leaked config file");
const leaked = [
  `RECHARGE_KEY=${billing.key}`,
  `SANDBOX_KEY=${laptop.key}`,
  "OLD_KEY=9f2c7a41d08be6539c1f4e7ab2d60c85",
  "LOGO_MD5=3b5d5c3712955042212316173ccf37be",
].join("\n");
const withPrefix = leaked.match(/\brcg_(live|test)_[A-Za-z0-9]{32}\b/g) ?? [];
const generic = leaked.match(/\b[0-9a-f]{32}\b/g) ?? [];
console.log(`Prefix rule finds      : ${withPrefix.length} keys (${withPrefix.filter((k) => k.startsWith("rcg_live_")).length} live and ${withPrefix.filter((k) => k.startsWith("rcg_test_")).length} test)`);
console.log(`Generic hex rule finds : ${generic.length} strings and ${generic.length - 1} of them is a logo checksum`);
console.log("");

const server = http.createServer(async (req, res) => {
  const send = (status, body, headers = {}) => {
    res.writeHead(status, { "Content-Type": "application/json", ...headers });
    res.end(JSON.stringify(body));
  };
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const url = new URL(req.url, "http://localhost");
  if ([...url.searchParams.keys()].some((k) => /key/i.test(k))) return send(400, { error: "send the key in a header and not in the URL" });
  const presented = req.headers["x-api-key"] ?? "";
  const match = KEY_PATTERN.exec(presented);
  if (!match) return send(401, { error: "missing or malformed key" });
  const rec = keys.get(match[2].slice(0, 8));
  if (!rec || !timingSafeEqual(rec.hash, sha256(presented))) return send(401, { error: "unknown key" });
  if (rec.revoked) return send(401, { error: "key revoked" });
  rec.calls++;
  if (rec.window !== minute) {
    rec.window = minute;
    rec.count = 0;
  }
  if (++rec.count > LIMIT_PER_MINUTE) {
    rec.limited++;
    return send(429, { error: "too many calls for this key" }, { "Retry-After": "60" });
  }
  const need = req.method === "POST" ? "recharge:create" : "balance:read";
  if (!rec.scopes.includes(need)) return send(403, { error: `key lacks ${need}` });
  if (req.method === "GET" && url.pathname === "/v1/balance") return send(200, { wallet: rupees(wallet[rec.env]) });
  if (req.method === "POST" && url.pathname === "/v1/recharges") {
    const { amount } = JSON.parse(raw);
    if (amount > SIGN_ABOVE) {
      const ts = Number(req.headers["x-timestamp"]);
      const given = Buffer.from(req.headers["x-signature"] ?? "");
      if (!given.length) return send(401, { error: `signature needed above ${rupees(SIGN_ABOVE)}` });
      const expected = Buffer.from(sign(rec.signingSecret, ts, req.method, url.pathname, raw));
      if (Math.abs(NOW - ts) > 300 || given.length !== expected.length || !timingSafeEqual(given, expected)) return send(401, { error: "bad signature" });
    }
    if (rec.env === "test") return send(201, { status: "success", sandbox: true, wallet: rupees(wallet.live) });
    wallet.live -= amount;
    rec.moved += amount;
    return send(201, { status: "success", wallet: rupees(wallet.live) });
  }
  return send(404, { error: "not found" });
});

await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
const base = `http://127.0.0.1:${server.address().port}`;

const call = async (method, path, key, amount, extra = {}) => {
  const body = amount ? JSON.stringify({ account: "9934012345", amount }) : undefined;
  const headers = { "Content-Type": "application/json", ...(key ? { "X-Api-Key": key } : {}), ...extra };
  const res = await fetch(base + path, { method, headers, body });
  const data = await res.json();
  return { status: res.status, note: data.error ?? (data.sandbox ? `sandbox and wallet still ${data.wallet}` : `wallet ${data.wallet}`) };
};
const show = async (label, method, path, key, amount, extra) => {
  const { status, note } = await call(method, path, key, amount, extra);
  console.log(`${method.padEnd(4)} ${path.replace(/=.*/, "=...").padEnd(23)} ${label.padEnd(18)} ${status}  ${note}`);
};

console.log("3. Calls to the recharge API");
await show("no key", "POST", "/v1/recharges", null, 199);
await show("key in the URL", "GET", `/v1/balance?api_key=${billing.key}`, null);
await show("made up key", "POST", "/v1/recharges", `rcg_live_${"A".repeat(32)}`, 199);
await show("test key ₹199", "POST", "/v1/recharges", laptop.key, 199);
await show("reports key", "GET", "/v1/balance", reports.key);
await show("reports key ₹199", "POST", "/v1/recharges", reports.key, 199);
await show("live key ₹199", "POST", "/v1/recharges", billing.key, 199);
const burst = [];
for (let i = 0; i < 6; i++) burst.push((await call("POST", "/v1/recharges", billing.key, 239)).status);
console.log(`${"POST".padEnd(4)} ${"/v1/recharges".padEnd(23)} ${"live key ₹239 x6".padEnd(18)} ${burst.join(" ")}`);
console.log("");

console.log("4. Rotating and revoking");
minute++;
const second = issueKey("billing-server-2", "live", ["recharge:create", "balance:read"]);
console.log(`Active live keys for recharges : ${[...keys.values()].filter((k) => k.env === "live" && !k.revoked && k.scopes.includes("recharge:create")).length}`);
await show("old key ₹149", "POST", "/v1/recharges", billing.key, 149);
await show("new key ₹149", "POST", "/v1/recharges", second.key, 149);
keys.get(billing.key.slice(9, 17)).revoked = true;
await show("old key revoked", "POST", "/v1/recharges", billing.key, 149);
await show("new key ₹149", "POST", "/v1/recharges", second.key, 149);
console.log("");

console.log("5. Signing a big recharge");
const bigBody = JSON.stringify({ account: "9934012345", amount: 1499 });
const signature = sign(second.signingSecret, NOW, "POST", "/v1/recharges", bigBody);
await show("₹1,499 key only", "POST", "/v1/recharges", second.key, 1499);
await show("₹1,499 signed", "POST", "/v1/recharges", second.key, 1499, { "X-Timestamp": String(NOW), "X-Signature": signature });
await show("changed to ₹4,999", "POST", "/v1/recharges", second.key, 4999, { "X-Timestamp": String(NOW), "X-Signature": signature });
console.log("");

console.log("6. Usage per key");
for (const k of keys.values()) {
  const state = k.revoked ? "revoked" : "active";
  console.log(`${k.name.padEnd(17)} ${k.env.padEnd(5)} ${String(k.calls).padStart(2)} ${k.calls === 1 ? "call " : "calls"}  ${k.limited} limited  ${rupees(k.moved).padStart(7)} moved  ${state}`);
}

server.close();
```

Save the file as key_auth.mjs and run `node key_auth.mjs` in a terminal.

```plaintext
1. Making a key
Live key looks like    : rcg_live_ + 32 random characters
Bits of randomness     : 190
Server keeps           : lookup id of 8 chars + sha256 hash of 32 bytes
Plain key in the store : false
Key list shows the key : false

2. A secret scanner reads a leaked config file
Prefix rule finds      : 2 keys (1 live and 1 test)
Generic hex rule finds : 2 strings and 1 of them is a logo checksum

3. Calls to the recharge API
POST /v1/recharges           no key             401  missing or malformed key
GET  /v1/balance?api_key=... key in the URL     400  send the key in a header and not in the URL
POST /v1/recharges           made up key        401  unknown key
POST /v1/recharges           test key ₹199      201  sandbox and wallet still ₹50,000
GET  /v1/balance             reports key        200  wallet ₹50,000
POST /v1/recharges           reports key ₹199   403  key lacks recharge:create
POST /v1/recharges           live key ₹199      201  wallet ₹49,801
POST /v1/recharges           live key ₹239 x6   201 201 201 201 429 429

4. Rotating and revoking
Active live keys for recharges : 2
POST /v1/recharges           old key ₹149       201  wallet ₹48,696
POST /v1/recharges           new key ₹149       201  wallet ₹48,547
POST /v1/recharges           old key revoked    401  key revoked
POST /v1/recharges           new key ₹149       201  wallet ₹48,398

5. Signing a big recharge
POST /v1/recharges           ₹1,499 key only    401  signature needed above ₹1,000
POST /v1/recharges           ₹1,499 signed      201  wallet ₹46,899
POST /v1/recharges           changed to ₹4,999  401  bad signature

6. Usage per key
billing-server    live   8 calls  2 limited   ₹1,304 moved  revoked
dev-laptop        test   1 call   0 limited       ₹0 moved  active
reports           live   2 calls  0 limited       ₹0 moved  active
billing-server-2  live   5 calls  0 limited   ₹1,797 moved  active
```

Here is what each part of the code does.

1. **randomChars and issueKey.** Build 32 characters from random bytes and skip bytes of 248 and above so no character is favoured. Only the lookup id and hash are saved.
2. **The scanner block.** Runs a prefix rule and a generic hex rule over one leaked file.
3. **The server.** Refuses keys in the URL and compares hashes with `timingSafeEqual`. Then it checks revocation and the minute window and the scope.
4. **The signing check.** Recharges above ₹1,000 need `X-Timestamp` and `X-Signature` made with HMAC SHA256.
5. **The rotation block.** Adds a second live key and uses both before revoking the old one.

Notice that the test key got 201 while the wallet stayed at ₹50,000. The reports key got 403 on a recharge. Only four burst calls passed because the first ₹199 call used one of five slots. Changing the amount after signing broke the signature.

Try these changes yourself.

1. Add a cap per key that answers 429 once a key moves more than ₹1,000 in a day.
2. Accept the key from an `Authorization: Bearer` header too.
3. Send the signed ₹1,499 call twice and watch both pass. Then remember signatures for five minutes and refuse repeats.

---

## 11. Common Mistakes

These mistakes turn a simple key into an open wallet.

- Sending keys in the query string where logs and history keep them.
- Storing keys in plain text or showing them again in the dashboard.
- Shipping a live key inside a mobile app or a browser bundle.
- Using one key for test and live work.
- Giving one key every permission.
- Tracking no usage so a leak runs all night unnoticed.

---

## 12. Interview Questions

These questions come up whenever partner APIs are discussed.

| Question | Short Answer |
|---|---|
| What does an API key identify? | An application or integration and not a person. |
| Where should a client send an API key? | In a header such as Authorization or X-Api-Key over HTTPS. |
| Why not put the key in the query string? | URLs land in logs and browser history and Referer headers. |
| How should a server store API keys? | Only a hash plus a short lookup id. The full key is shown once. |
| Why is SHA256 fine for keys but not passwords? | Random keys are too long to guess. Passwords are guessable and need slow hashes. |
| Why give keys a prefix like sk_live_? | People and scanners can spot leaked keys and tell test from live. |
| How do you rotate a key without downtime? | Keep two keys active and revoke the old one once its usage hits zero. |
| Can a mobile app keep an API key secret? | No. Anyone can unpack the app so the key belongs on your backend. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- An API key names a program and not a person.
- Send it in a header over HTTPS and never in the URL.
- Make keys from a cryptographic source with a prefix such as `rcg_live_`.
- Store a hash and a lookup id and show the key once.
- Use narrow scopes and keep test keys away from real money.
- Limit and track each key and rotate with two active keys.
- Keys leak from apps and browsers and big calls can add HMAC signing.

The next lesson **JWT Authentication** moves from keys that name an app to signed tokens that name a user and expire on their own.
