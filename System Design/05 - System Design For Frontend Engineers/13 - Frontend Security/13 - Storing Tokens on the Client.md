# Storing Tokens on the Client

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/storing-tokens-on-the-client

**Open Redirects** showed how a bad link can carry a token to an attacker. The other half of that risk is where your app keeps the token after login. That choice decides how much damage one injected script can cause.

![Login gives the app tokens and the app keeps them either in script readable storage or out of script reach](../images/storing-tokens-on-the-client/overview.png)

*The storage choice sets the blast radius of every future XSS bug.*

This lesson covers the kinds of tokens and the threat model of each storage place. A Node script then decodes a fake JWT and prints a threat matrix.

---

## 1. Understanding the Terms

Learn these words first.

- **Opaque session id:** A random string the server looks up to find the user.
- **JWT access token:** A signed JSON token an API can check without a lookup.
- **Refresh token:** A longer lived token that the client trades for a fresh access token.
- **ID token:** An OpenID Connect token that tells the app who logged in.
- **BFF:** A Backend for Frontend that holds tokens on the server and gives the browser only a session cookie.

![Four token kinds with what each one is for](../images/storing-tokens-on-the-client/kinds.png)

*Each token kind answers a different question for the server.*

> 💡 **Think of It Like This**
> 
> Picture your flat key in a big housing society. Hide it under the doormat and anyone passing can copy it and return next month.
> 
> Keep it in your shirt pocket and a pickpocket in the lift can use it only while you stand there. You also lose it whenever you change clothes.
> 
> **Or leave it with the society office that opens the door only when it sees your face.** The doormat is localStorage and the pocket is memory and the office is a BFF.

---

## 2. The Storage Options and Their Threats

Every option assumes some script on your page might turn hostile one day.

![Four storage places with what an injected script gets from each one](../images/storing-tokens-on-the-client/options.png)

*Script readable storage turns one bug into stolen tokens.*

**localStorage and sessionStorage** are readable by any script on your origin. That includes a bug from **XSS and Sanitization** and a compromised third party tag. The attacker copies the token and replays it from anywhere. localStorage also persists for weeks.

**A memory variable** vanishes on reload. XSS can use it while the page is open but cannot keep it. Each load needs a silent refresh.

```js
let accessToken = null;

export async function api(path, init = {}) {
  if (!accessToken) accessToken = await silentRefresh();
  const res = await fetch(path, {
    ...init,
    headers: { ...init.headers, Authorization: "Bearer " + accessToken },
  });
  if (res.status === 401) {
    accessToken = null;
    return api(path, init);
  }
  return res;
}

async function silentRefresh() {
  const res = await fetch("/auth/refresh", { method: "POST", credentials: "include" });
  if (!res.ok) throw new Error("login needed");
  return (await res.json()).accessToken;
}
```

**An HttpOnly cookie** cannot be read by JavaScript and the browser sends it on its own. That automatic sending is why **CSRF and SameSite Cookies** still applies. Use the flags from **Secure Cookie Flags**.

```plaintext
Set-Cookie: sid=fake-session-7f3a; Path=/; Secure; HttpOnly; SameSite=Lax; Max-Age=28800
```

**IndexedDB** is as readable as localStorage. A service worker can hide a token from page code but injected script can still ask the worker to use it.

---

## 3. The Backend for Frontend Pattern

The safest place for a token is somewhere the browser never sees it.

![Browser sends a cookie to the BFF which holds the tokens and calls the API](../images/storing-tokens-on-the-client/bff.png)

*The browser holds a cookie and the server holds the real keys.*

A BFF runs on your own domain. It stores the access and refresh tokens in its session store. The browser gets one HttpOnly Secure SameSite cookie. XSS can still act as the user while the tab is open but it cannot walk away with a token. The OAuth guidance for browser based apps prefers this design. **Shared Authentication and Session** showed a shell auth service doing the same job for micro frontends.

> **Golden Rule**
> 
> Golden Rule: A token that never reaches the browser cannot be stolen from the browser.

---

## 4. Refresh Tokens and Short Lifetimes

Lifetimes limit how long a stolen token stays useful.

- **Short access tokens.** Five to fifteen minutes keeps a stolen copy nearly worthless.
- **Rotate refresh tokens.** Each use returns a new one and kills the old one.
- **Detect reuse.** An old refresh token coming back revokes the whole family.
- **Avoid them in the browser.** With a BFF the refresh token stays on the server.

---

## 5. JWT Pitfalls

JWTs look secret but they are only signed.

- **Signed is not encrypted.** Anyone can decode the base64url payload so keep secrets and personal data out.
- **Hard to revoke.** A JWT stays valid until expiry unless the server keeps a deny list or session state.
- **Never authorise on the client.** A decoded `role` may pick a menu but the server decides access.
- **Check the algorithm.** Servers must pin the expected algorithm and reject `none`.

---

## 6. A Real Story: The Farm Supply Tokens

A small company in Washim in Maharashtra runs a web app where farmers order seeds and fertiliser.

Frontend lead Kshitija Pardeshi owned login. Developer Harshad Ghatge maintained the API client. Sanket Joglekar handled security reviews.

> 💡 **Step by Step**
> 
> - Farmers saw orders they never placed from foreign IP addresses.
> - Sanket found a tampered chat widget script reading localStorage on every page.
> - The stolen refresh tokens lasted ninety days so blocking one session did nothing.
> - Harshad moved token handling into a small BFF and the browser kept only an HttpOnly cookie.
> - Kshitija removed phone numbers from the JWT payload and the fake orders stopped within a day.

![Three token storage findings at the Washim farm supply app with what was found and what changed](../images/storing-tokens-on-the-client/story.png)

*Moving tokens to the server closed every finding at once.*

---

## 7. Reading and Verifying a JWT in Node

This Node.js 18 script uses only `node:crypto`. It decodes a fake JWT without a key and verifies it with a fixed clock.

```js
import { createHmac, timingSafeEqual } from "node:crypto";

const RIGHT_KEY = "demo-key-not-real-0001";
const WRONG_KEY = "guessed-key-9999";
const NOW = 1767225600;

const b64url = (obj) => Buffer.from(JSON.stringify(obj)).toString("base64url");
const sign = (data, key) => createHmac("sha256", key).update(data).digest("base64url");

function makeToken(payload, key) {
  const head = b64url({ alg: "HS256", typ: "JWT" });
  const body = b64url(payload);
  return head + "." + body + "." + sign(head + "." + body, key);
}

function decodeOnly(token) {
  const [head, body] = token.split(".");
  return {
    header: JSON.parse(Buffer.from(head, "base64url").toString()),
    payload: JSON.parse(Buffer.from(body, "base64url").toString()),
  };
}

function verify(token, key, now) {
  const [head, body, sig] = token.split(".");
  const expected = Buffer.from(sign(head + "." + body, key));
  const given = Buffer.from(sig);
  if (expected.length !== given.length || !timingSafeEqual(expected, given)) return "rejected: bad signature";
  const { payload } = decodeOnly(token);
  if (payload.exp <= now) return "rejected: expired " + (now - payload.exp) + "s ago";
  return "accepted for " + payload.sub;
}

const fresh = makeToken({ sub: "user-42", role: "member", exp: NOW + 300 }, RIGHT_KEY);
const old = makeToken({ sub: "user-42", role: "member", exp: NOW - 60 }, RIGHT_KEY);

console.log("Token parts:", fresh.split(".").map((p) => p.length + " chars").join(" | "));
console.log("Decoded without any key:", JSON.stringify(decodeOnly(fresh)));
console.log("");
console.log("Fresh token, right key:", verify(fresh, RIGHT_KEY, NOW));
console.log("Fresh token, wrong key:", verify(fresh, WRONG_KEY, NOW));
console.log("Old token, right key:  ", verify(old, RIGHT_KEY, NOW));

const { payload } = decodeOnly(fresh);
const forged = b64url({ alg: "HS256", typ: "JWT" }) + "." + b64url({ ...payload, role: "admin" }) + "." + fresh.split(".")[2];
console.log("Payload edited to admin:", verify(forged, RIGHT_KEY, NOW));
console.log("");

const threats = ["XSS reads token", "XSS acts as user", "CSRF risk", "Survives reload", "Token leaves device"];
const options = [
  ["localStorage", ["yes", "yes", "no", "yes", "yes"]],
  ["Memory variable", ["hard", "yes", "no", "no", "only while open"]],
  ["HttpOnly cookie", ["no", "yes", "needs SameSite", "yes", "no"]],
  ["BFF session", ["no token", "yes", "needs SameSite", "yes", "never in browser"]],
];

const w0 = 18;
const w = 19;
console.log("Storage".padEnd(w0) + threats.map((t) => t.padEnd(w)).join("").trimEnd());
for (const [name, cells] of options) {
  console.log(name.padEnd(w0) + cells.map((c) => c.padEnd(w)).join("").trimEnd());
}
```

Save it as tokens.mjs and run `node tokens.mjs` to see this output.

```plaintext
Token parts: 36 chars | 67 chars | 43 chars
Decoded without any key: {"header":{"alg":"HS256","typ":"JWT"},"payload":{"sub":"user-42","role":"member","exp":1767225900}}

Fresh token, right key: accepted for user-42
Fresh token, wrong key: rejected: bad signature
Old token, right key:   rejected: expired 60s ago
Payload edited to admin: rejected: bad signature

Storage           XSS reads token    XSS acts as user   CSRF risk          Survives reload    Token leaves device
localStorage      yes                yes                no                 yes                yes
Memory variable   hard               yes                no                 no                 only while open
HttpOnly cookie   no                 yes                needs SameSite     yes                no
BFF session       no token           yes                needs SameSite     yes                never in browser
```

Anyone can print the payload with no key. A wrong key and an edited admin payload both fail the signature check. An old token fails on expiry even with the right key. Only the BFF keeps the token off the device.

---

## 8. Choosing a Storage Option

Use this table when an interviewer asks where the token should live.

| Situation | Good Choice |
|---|---|
| Browser app with its own server | BFF with an HttpOnly SameSite cookie |
| Pure SPA calling a third party API | Memory variable plus silent refresh |
| Same site API you control | HttpOnly Secure cookie with CSRF defences |
| Any app with third party scripts | Never localStorage for tokens |

---

## 9. Common Mistakes

These show up in most auth reviews.

- **Putting tokens in localStorage.** One XSS bug leaks every user.
- **Long lived refresh tokens in the browser.** A stolen copy works for months.
- **Personal data inside the JWT.** Anyone with the token can decode it.
- **Trusting the decoded role on the client.** Users can edit what the client reads.
- **HttpOnly cookies without CSRF checks.** The browser still sends them for the attacker.

---

## 10. Interview Questions

Expect these in a security round.

| Question | Short Answer |
|---|---|
| Why is localStorage risky for tokens? | Any script on the origin can copy the token and replay it elsewhere. |
| Does an in memory token stop XSS? | No. It stops theft after the tab closes but XSS can use it while open. |
| What does an HttpOnly cookie add? | Script cannot read it but you still need SameSite and CSRF checks. |
| What is the BFF pattern? | A server on your domain holds tokens and the browser holds a session cookie. |
| Is a JWT payload secret? | No. It is signed and not encrypted so anyone can decode it. |
| How do you limit a stolen refresh token? | Rotate on every use and revoke the family on reuse. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Session ids and access tokens and refresh tokens and ID tokens do different jobs.
- localStorage and IndexedDB are readable by every script on the page.
- Memory tokens die on reload and need a silent refresh.
- HttpOnly cookies hide tokens from script but need CSRF defences.
- A BFF keeps tokens on the server and is the current best practice.
- JWTs are signed and not encrypted and are hard to revoke.
- The server decides access and never the decoded payload.

Storing a token is only the start of a login. The next lesson is **Session Handling in SPAs**.
