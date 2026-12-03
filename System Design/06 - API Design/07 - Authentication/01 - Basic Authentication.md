# Basic Authentication

*API Design › Authentication*

Source: https://algorithmxlr8.io/api-design/basic-authentication

Every API that holds private data must first ask who is calling. The oldest answer built into HTTP is **Basic authentication**. The client puts a username and password in the Authorization header of each request. It takes ten lines to build and every HTTP tool understands it. It is also easy to get badly wrong because the real password travels on every call.

![The client gets 401 with a WWW-Authenticate challenge and resends with a Basic header. The server checks a slow hash. A wrong password gets 401 again and a right one reaches a permission check that answers 403 or 200](../images/basic-authentication/overview.png)

*Identity is checked first and permission second.*

This lesson separates authentication from authorization and walks through the RFC 7617 header and its 401 challenge. It covers HTTPS and password storage and guessing attacks. You will see where Basic still fits and why logout is hard. A story from Kurnool shows what one leaked password list did to 41 chemist shops.

---

## 1. Understanding the Words

These terms come up in every login design.

- **Authentication:** Proving who the caller is.
- **Authorization:** Deciding which actions a known caller is allowed.
- **Credentials:** The secret a caller presents such as a password or key or token.
- **Basic authentication:** An HTTP scheme that sends a username and password with each request.
- **Base64:** A way to write any bytes with 64 safe characters. Anyone can reverse it without a key.
- **Challenge:** A 401 response whose `WWW-Authenticate` header says how to log in.
- **`realm`:** A label in the challenge that names the protected area.
- **Salt:** Random bytes stored with each password hash so equal passwords hash differently.
- **Credential stuffing:** Trying username and password pairs leaked from other sites.

> 💡 **Think of It Like This**
> 
> Think about calling the phone banking number of your cooperative bank. A recorded voice says the bank's name and asks for your customer ID and telephone PIN. The bank keeps no memory of your last call so it asks every time.
> 
> Your keypad turns each digit into a beep. The beeps sound like noise but any machine turns them straight back into digits. So you never make this call on speaker in a crowded bus.
> 
> Once the bank knows it is you it checks what your account allows. A balance enquiry works but a large transfer may still be refused.
> 
> **The ID and PIN check is authentication and what your account allows is authorization. Being asked on every call is Basic sending credentials with each request. That recorded greeting is the 401 challenge and the bank name in it is the `realm`. Beeps anyone can decode are base64. A closed room is HTTPS.**

---

## 2. Who Are You and What May You Do

These two words sound alike but they are separate steps that run in a fixed order.

![Authentication asks who are you and checks a password or token. It runs first and fails with 401. Authorization asks what you may change and checks roles and rules. It runs next and fails with 403](../images/basic-authentication/authn-authz.png)

*Two questions asked in a fixed order.*

A viewer who logs in correctly and then tries to change a price is authenticated but not authorized. That request gets 403 and not 401. Basic answers only the first question. Module 8 covers authorization models such as RBAC.

---

## 3. How Basic Authentication Works

RFC 7617 defines the Basic scheme. The client joins the username and password with a colon and encodes the UTF-8 bytes as base64.

```plaintext
GET /admin/stock HTTP/1.1
Host: stock.internal.example
Authorization: Basic YXVkaXQ6TWFuZ29AUmFpbjc3
```

- The username cannot contain a colon but the password can. Split at the first colon only.
- Letter case in the scheme name does not matter so `basic` and `Basic` both count.
- The challenge can add `charset="UTF-8"` so both sides encode letters outside English alike.
- The old `https://user:pass@host` URL form is deprecated and the fetch standard refuses it.

![The text audit colon Mango at Rain77 becomes a scrambled looking base64 string with no key. On plain HTTP anyone on the WiFi decodes it. On HTTPS only the server reads it](../images/basic-authentication/encoding.png)

*Base64 changes how the password looks and not who can read it.*

> **Golden Rule**
> 
> Base64 is encoding and not encryption. Treat a Basic header exactly like the password itself.

---

## 4. The 401 Challenge

A client that sends no credentials gets a challenge instead of data.

```plaintext
HTTP/1.1 401 Unauthorized
WWW-Authenticate: Basic realm="Stock Admin", charset="UTF-8"
Content-Type: application/json

{"error":"login required"}
```

HTTP requires `WWW-Authenticate` on every 401. The `realm` names the protected area in words a person can read. A browser shows it in a login pop up and then reuses those credentials for every URL in that area. Scripts usually skip the challenge and send the header up front.

| Situation | Status | What to Send |
|---|---|---|
| No credentials | 401 | The challenge with scheme and `realm` |
| Wrong username or password | 401 | The same challenge and one message for both |
| Known user without permission | 403 | A reason and no challenge |
| Too many failed tries | 429 | `Retry-After` in seconds |

---

## 5. Why Basic Only Works Over HTTPS

A login token can expire in minutes. A Basic header is the real password and stays valid until someone changes it.

- One captured request gives an attacker the account for months.
- On plain HTTP every router and hotspot on the path can read the header.
- A redirect from port 80 comes too late because the password already crossed the network. Refuse plain HTTP outright.
- HTTPS protects only the wire. Mask Authorization in proxy logs and app logs and error trackers.

---

## 6. Storing Passwords on the Server

The server checks the password on every call without ever keeping the password itself.

![Plain text exposes every password and unsalted SHA256 falls to one lookup table. Salted SHA256 still allows billions of guesses a second. bcrypt or scrypt or Argon2id makes each guess slow and per user](../images/basic-authentication/hashing.png)

*Only the last row makes a leaked table expensive.*

SHA256 is fine for files but bad for passwords because it is fast. One gaming GPU tries around 20 billion SHA256 guesses a second. Password hashes are slow on purpose and have a cost setting you raise as hardware improves.

| Choice | Notes | Use It? |
|---|---|---|
| Plain text or SHA256 | A leak exposes everything or guessing is cheap | Never |
| bcrypt | Salt built in. Use cost 10 or more. Reads only 72 bytes | Yes |
| scrypt | Slow and memory hungry. Built into Node.js | Yes |
| Argon2id | From the winner of the Password Hashing Competition | First choice |

- **Constant time comparison.** Use `crypto.timingSafeEqual`. A normal comparison stops at the first wrong byte and its timing leaks information.
- **Same work for unknown users.** Hash against a dummy record when the username is missing. A fast reply would reveal which usernames are real.

> **Golden Rule**
> 
> Store only a slow salted hash. If your database leaked tonight every password should still cost an attacker real time.

---

## 7. Stopping Guessing Attacks

With Basic every endpoint is a login because every request carries a password.

| Attack | What It Looks Like | Main Defence |
|---|---|---|
| Brute force | Many passwords against one account | Failure limits per account |
| Credential stuffing | Leaked pairs tried once each from many IPs | Breached password checks and IP limits |

- **Two rate limits.** Count failures for each account and for each IP and answer 429 with `Retry-After`. Stuffing spreads across thousands of addresses while brute force hammers one account.
- **Careful lockouts.** A hard lock lets an attacker lock out real users on purpose. Prefer growing delays and short locks and notify the owner.
- **Breached password checks.** Refuse passwords found in breach lists. The Pwned Passwords range API needs only the first five characters of the SHA1 hash.
- **Alerts.** A jump in 401 responses at 2 AM is rarely your own users.

---

## 8. Where Basic Fits and Where It Does Not

Basic is simple and supported everywhere. That makes it fine for a few jobs and wrong for the rest.

- **Fits: Internal Tools**: A stock admin page used by a few staff behind the office VPN and HTTPS.
- **Fits: Server to Server**: A nightly job calling a service inside a private network with the secret in a vault.
- **Poor Fit: Browsers and Apps**: The real password sits on the device and goes out on every call with no expiry.
- **Poor Fit: Third Parties**: A partner would hold your user's password and only a password change could stop it.

The next lessons cover what replaces Basic in those places.

| Need | Better Option | Lesson |
|---|---|---|
| Partners and scripts | Revocable keys | API Key Authentication |
| Stateless checks on many servers | Signed tokens | JWT Authentication |
| A third party acting for a user | Delegated access | OAuth 2.0 |
| Logged in browser users | A session cookie | Session Based Authentication |

---

## 9. The Logout Problem

Basic has no session so it has no real logout.

- A browser caches the credentials for the `realm` and resends them until it fully closes.
- No cookie is involved so a Logout button that clears cookies does nothing.
- Tricks that send fake credentials to overwrite the cache behave differently in each browser.
- Revoking one device is impossible. A password change logs out every client including your scripts.

On a shared office computer the next person simply walks into the admin page.

---

## 10. A Real Story: 41 Chemist Logins in One Night

Kurnool on the Tungabhadra river is a trading town for medicine wholesalers.

A distributor there supplied 640 chemist shops. Founder Madhavi Pothireddy had an order API built for the shops' billing software. The software sent the owner's portal email and password with Basic on every call and polled order status every 30 seconds.

One Sunday at 2 AM developer Sekhar Chilukuri got an alert. In four hours about 2,10,000 requests came from 1,900 IP addresses. Each tried an email and password pair from a list leaked by another website. 41 owners had reused their passwords and those accounts opened. The attacker downloaded six months of invoices with GST and phone numbers. Within a week some chemists got fake calls asking them to pay dues into a new account.

Sekhar also found every password stored as SHA256 without any salt.

> 💡 **Step by Step**
> 
> - Failed logins were capped at 5 per account in 15 minutes and 30 per address in an hour with 429 and Retry-After.
> - Growing delays replaced hard locks so an attacker could not shut out all 640 shops on a Monday.
> - Passwords were checked against the Pwned Passwords range API at login. The 41 owners and 96 others had to reset.
> - Hashes moved to bcrypt at cost 10. Old SHA256 values were wrapped in bcrypt the same day.
> - bcrypt on every poll cost about 70 ms of CPU and kept one and a half cores busy. A successful check was cached for 60 seconds under an HMAC of the header.
> - Each shop's software got its own key. Basic stayed only on the internal stock admin behind the VPN.

![Before there were no login limits and unsalted SHA256 and breached passwords and owner passwords in the software. After there were 5 failures per account and 30 per IP and bcrypt at cost 10 with breached passwords reset and a key per shop](../images/basic-authentication/before-after.png)

*The same shops on the same API with far less to steal.*

Six weeks later another leaked list arrived. About 60,000 attempts came in before the worst IP ranges were blocked and not one account opened.

---

## 11. Build a Basic Protected API in Node.js

This demo reverses a Basic header and attacks a leaked table. Then it runs a small stock admin API.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHash, randomBytes, scryptSync, timingSafeEqual } from "node:crypto";

const REALM = "Stock Admin";
const MAX_FAILS = 5;
const LOCK_SECONDS = 900;

const encode = (user, pass) => Buffer.from(`${user}:${pass}`, "utf8").toString("base64");
const decode = (b64) => Buffer.from(b64, "base64").toString("utf8");
const sha256 = (text) => createHash("sha256").update(text).digest("hex");

const hashPassword = (password) => {
  const salt = randomBytes(16);
  return { salt, key: scryptSync(password, salt, 64) };
};
const verifyPassword = (password, record) => timingSafeEqual(scryptSync(password, record.salt, 64), record.key);

console.log("1. Base64 is encoding and not encryption");
const header = `Basic ${encode("audit", "Mango@Rain77")}`;
console.log(`Header sent  : Authorization: ${header}`);
console.log(`Anyone reads : ${decode(header.slice(6))}`);
const tricky = decode(encode("svc", "blue:sky:55"));
const cut = tricky.indexOf(":");
console.log(`First colon  : user=${tricky.slice(0, cut)} password=${tricky.slice(cut + 1)}`);
console.log("");

console.log("2. A leaked users table");
const shops = { shop101: "Kurnool@123", shop102: "Password@1", shop103: "Tamarind#Rasam#19" };
const dictionary = ["123456", "Password@1", "Kurnool@123", "qwerty", "Welcome@1"];
const lookup = new Map(dictionary.map((word) => [sha256(word), word]));
const shaTable = Object.entries(shops).map(([user, pass]) => ({ user, hash: sha256(pass) }));
const scryptTable = Object.entries(shops).map(([user, pass]) => ({ user, ...hashPassword(pass) }));
const fromSha = shaTable.filter((row) => lookup.has(row.hash)).length;
const fromTable = scryptTable.filter((row) => lookup.has(row.key.toString("hex"))).length;
let slowHashes = 0;
const fromGuessing = scryptTable.filter((row) => dictionary.some((word) => {
  slowHashes++;
  return verifyPassword(word, row);
})).length;
console.log(`SHA256 rows cracked by one lookup table   : ${fromSha} of ${shaTable.length}`);
console.log(`scrypt rows cracked by the same table     : ${fromTable} of ${scryptTable.length}`);
console.log(`scrypt rows cracked by guessing each salt : ${fromGuessing} of ${scryptTable.length} after ${slowHashes} slow hashes`);
console.log(`Same password and two salts give one key  : ${hashPassword("Neem@Tree42").key.equals(hashPassword("Neem@Tree42").key)}`);
console.log("");

const users = new Map([
  ["ops", { role: "admin", ...hashPassword("Neem@Tree42") }],
  ["audit", { role: "viewer", ...hashPassword("Mango@Rain77") }],
]);
const dummy = hashPassword("nobody has this password");
const fails = new Map();
const challenge = { "WWW-Authenticate": `Basic realm="${REALM}", charset="UTF-8"` };

const server = http.createServer((req, res) => {
  const send = (status, body, headers = {}) => {
    res.writeHead(status, { "Content-Type": "application/json", ...headers });
    res.end(JSON.stringify(body));
  };
  const match = /^Basic\s+([A-Za-z0-9+/=]+)$/i.exec(req.headers.authorization ?? "");
  if (!match) return send(401, { error: "login required" }, challenge);
  const pair = decode(match[1]);
  const at = pair.indexOf(":");
  const user = at < 0 ? "" : pair.slice(0, at);
  const pass = at < 0 ? "" : pair.slice(at + 1);
  const failed = fails.get(user) ?? 0;
  if (failed >= MAX_FAILS) return send(429, { error: "too many failed logins" }, { "Retry-After": String(LOCK_SECONDS) });
  const record = users.get(user);
  const passwordOk = verifyPassword(pass, record ?? dummy);
  if (!record || !passwordOk) {
    fails.set(user, failed + 1);
    return send(401, { error: "wrong username or password" }, challenge);
  }
  fails.delete(user);
  if (req.method === "GET" && req.url === "/admin/stock") return send(200, { items: 412 });
  if (req.method === "POST" && req.url === "/admin/price") {
    if (record.role !== "admin") return send(403, { error: "viewer cannot change prices" });
    return send(200, { updated: "Paracetamol 500 mg" });
  }
  return send(404, { error: "not found" });
});

await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
const base = `http://127.0.0.1:${server.address().port}`;

const call = async (method, path, who) => {
  const headers = who ? { Authorization: `Basic ${encode(...who)}` } : {};
  const res = await fetch(base + path, { method, headers });
  const body = await res.json();
  const extra = res.headers.get("www-authenticate") ?? (res.headers.get("retry-after") ? `Retry-After ${res.headers.get("retry-after")}` : JSON.stringify(body));
  return { status: res.status, extra };
};

console.log("3. Calls to the stock admin API");
const show = async (label, method, path, who) => {
  const { status, extra } = await call(method, path, who);
  console.log(`${method.padEnd(4)} ${path.padEnd(13)} ${label.padEnd(16)} ${status}  ${extra}`);
};
await show("no header", "GET", "/admin/stock");
await show("audit right", "GET", "/admin/stock", ["audit", "Mango@Rain77"]);
await show("audit right", "POST", "/admin/price", ["audit", "Mango@Rain77"]);
await show("ops right", "POST", "/admin/price", ["ops", "Neem@Tree42"]);
const codes = [];
for (let i = 0; i < 6; i++) codes.push((await call("GET", "/admin/stock", ["ops", `guess${i}`])).status);
console.log(`${"GET".padEnd(4)} ${"/admin/stock".padEnd(13)} ${"ops wrong x6".padEnd(16)} ${codes.join(" ")}`);
await show("ops right", "GET", "/admin/stock", ["ops", "Neem@Tree42"]);
await show("ghost any", "GET", "/admin/stock", ["ghost", "Neem@Tree42"]);

server.close();
```

Save the file as basic_auth.mjs and run `node basic_auth.mjs` in a terminal.

```plaintext
1. Base64 is encoding and not encryption
Header sent  : Authorization: Basic YXVkaXQ6TWFuZ29AUmFpbjc3
Anyone reads : audit:Mango@Rain77
First colon  : user=svc password=blue:sky:55

2. A leaked users table
SHA256 rows cracked by one lookup table   : 2 of 3
scrypt rows cracked by the same table     : 0 of 3
scrypt rows cracked by guessing each salt : 2 of 3 after 10 slow hashes
Same password and two salts give one key  : false

3. Calls to the stock admin API
GET  /admin/stock  no header        401  Basic realm="Stock Admin", charset="UTF-8"
GET  /admin/stock  audit right      200  {"items":412}
POST /admin/price  audit right      403  {"error":"viewer cannot change prices"}
POST /admin/price  ops right        200  {"updated":"Paracetamol 500 mg"}
GET  /admin/stock  ops wrong x6     401 401 401 401 401 429
GET  /admin/stock  ops right        429  Retry-After 900
GET  /admin/stock  ghost any        401  Basic realm="Stock Admin", charset="UTF-8"
```

Here is what each part of the code does.

1. **encode and decode.** Build the Basic value and reverse it with no key.
2. **hashPassword and verifyPassword.** Use scrypt with a fresh 16 byte salt and `timingSafeEqual`.
3. **The leaked table block.** Attacks SHA256 rows and scrypt rows for three shops with a five word list.
4. **The server.** Sends the challenge and splits at the first colon. It checks the failure count before hashing and uses a dummy record for unknown users.
5. **The role check.** Runs after the password passes and gives the viewer 403.

In block two one lookup table cracked two SHA256 rows but no scrypt row. Guessing per salt found the weak passwords after 10 slow hashes. With real cost settings and ten million words that is days per user on one core. In block three the real password also got 429 during the lock. That is why lockouts need care. The unknown user got the same 401 as a wrong password.

Try these changes yourself.

1. Add a failure counter per IP address that blocks after 20 failures.
2. Cache a successful check for 60 seconds under an HMAC of the header and count the scrypt calls saved.
3. Remove the dummy record and compare how fast ghost and ops with a wrong password are answered.

---

## 12. Common Mistakes

These mistakes turn a simple scheme into an open door.

- Calling base64 encryption and sending Basic over plain HTTP.
- Storing passwords as plain text or SHA256.
- Answering 401 when a known user lacks permission.
- Hard locking accounts so attackers can lock out real users.
- Giving partner software the user's own password.
- Sending a Basic challenge to a browser app so the native pop up appears.

---

## 13. Interview Questions

These questions open many interview rounds on API security.

| Question | Short Answer |
|---|---|
| What is the difference between authentication and authorization? | Authentication proves who the caller is. Authorization decides what that caller may change. Failures are 401 and 403. |
| How does HTTP Basic authentication work? | Each request carries Authorization: Basic with the base64 of username colon password. Base64 has no key so it needs HTTPS. |
| What does WWW-Authenticate do? | It comes with a 401 and names the scheme. For Basic it also names the `realm`. |
| Why not store passwords with SHA256? | It is fast so attackers try billions of guesses a second. Use Argon2id or bcrypt. |
| What is a salt for? | Equal passwords hash differently so one precomputed table cannot crack everyone. |
| How do you stop credential stuffing? | Breached password checks plus failure limits on accounts and addresses. |
| When is Basic acceptable? | Internal tools and server to server calls over HTTPS inside a private network. |
| Why is logout hard with Basic? | Browsers cache the credentials and resend them. There is no session to end. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- Authentication asks who you are and authorization asks what you may change.
- Basic sends base64 of username and password with each request.
- Base64 is not encryption so Basic needs HTTPS and masked logs.
- A 401 must carry WWW-Authenticate with the scheme and `realm`.
- Store passwords with Argon2id or bcrypt or scrypt and compare in constant time.
- Limit failures per account and per IP and refuse breached passwords.
- Basic fits internal tools and private server calls but not apps or third parties.

The next lesson **API Key Authentication** gives each partner and script its own revocable key so nobody has to share a password.
