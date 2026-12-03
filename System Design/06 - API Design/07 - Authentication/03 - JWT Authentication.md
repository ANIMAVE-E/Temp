# JWT Authentication

*API Design › Authentication*

Source: https://algorithmxlr8.io/api-design/jwt-authentication

An API key names a program. Most APIs also need to know which person is calling and they need to know it fast on many servers. A **JSON Web Token** or JWT does that job. After login the auth service hands the app a small signed string that says who the user is and when it stops working. Any service holding the right key checks the signature locally and trusts the claims inside. The catch is that every check must be done right.

![After an OTP login the auth service signs a short lived JWT that the app sends as a Bearer token. A failed check gives 401 and a good token needs no database lookup](../images/jwt-authentication/overview.png)

*One login and then a local check on every request.*

This lesson opens up the three parts of a token and the standard claims. You will compare HS256 with RS256 and see how a JWKS lets many services verify. Then come the checks every server must run and the two classic attacks. Lifetimes and revocation and browser storage follow. A story from Ankleshwar shows an admin token forged with a public key.

---

## 1. Understanding the Words

These terms appear in every JWT discussion.

- **JWT:** A compact token made of three base64url parts joined by dots. It carries claims and a signature.
- **Claim:** One fact inside the token such as the user id or the expiry time.
- **base64url:** Base64 that uses `-` and `_` and drops `=` padding so the text is safe in URLs and headers.
- **HS256:** A signature made with HMAC SHA256 and one shared secret.
- **RS256 and ES256:** Signatures made with a private key and checked with a public key.
- **JWKS:** A JSON Web Key Set. A public URL listing the keys that verify tokens.
- **kid:** The key id in the token header that says which key signed it.
- **Bearer token:** A token that works for whoever holds it, much like cash.

> 💡 **Think of It Like This**
> 
> Think about a special darshan pass at a big temple during a festival. The trust prints its own name and your name and the date and the gate number on the card. Anyone in the queue can read it. A hologram that only the trust's press can make proves it is genuine. Guards at every gate carry a sample hologram and never phone the office.
> 
> A pass for Gate 3 is refused at Gate 5 and yesterday's pass is refused today. A stolen pass can only be stopped by handing guards a list of cancelled serial numbers. When fakes appear the trust changes the hologram design and every old pass dies.
> 
> **The pass is the JWT and the printed lines are claims anyone can read. The trust name is iss. The hologram is the signature and the press is the private key. The sample at the gate is the public key. Gate and date are aud and exp. The cancelled list is a deny list of jti values and the new design is key rotation.**

---

## 2. The Three Parts of a Token

A JWT is plain text in the shape `header.payload.signature`. The first two parts decode to plain JSON.

```json
{"alg":"HS256","typ":"JWT","kid":"k1"}

{"iss":"https://auth.drumbook.example","sub":"buyer_4417","aud":"orders-api",
 "iat":1790000000,"nbf":1790000000,"exp":1790000900,"jti":"t_0001","role":"buyer"}
```

![The header holds alg and typ and kid while the payload holds claims such as sub and exp. Both are readable base64url text. The signature covers both and only a key holder can produce it](../images/jwt-authentication/anatomy.png)

*Two readable parts and one tamper seal.*

- **Header:** Names the algorithm and the key that signed the token.
- **Payload:** Holds the claims. Encoding is not encryption so anyone holding the token can read them.
- **Signature:** Covers the exact text of the first two parts. Change one character and it no longer matches.

> **Golden Rule**
> 
> A JWT is signed and not encrypted. Never put a password or an Aadhaar number or anything secret in the payload.

---

## 3. The Standard Claims

RFC 7519 defines seven registered claims. Each has a short name to keep tokens small.

| Claim | Meaning | Example |
|---|---|---|
| iss | Who issued the token | https://auth.drumbook.example |
| sub | Who the token is about | buyer_4417 |
| aud | Which API may accept it | orders-api |
| exp | Time after which it is dead | iat plus 900 seconds |
| nbf | Time before which it is not valid yet | Usually equal to iat |
| iat | When it was issued | 1790000000 |
| jti | A unique id for this one token | t_0001 |

Times are whole seconds since 1970 in UTC and not milliseconds. Custom claims such as `role` sit beside these and should stay few.

---

## 4. Signing Algorithms and Who Can Verify

The choice of algorithm decides who can check a token and who can make one.

- **HS256 With a Shared Secret**: One secret signs and verifies so every verifier can also mint tokens. Fine when one backend does both.
- **RS256 or ES256 With a Key Pair**: Only the auth service holds the private key. Any service verifies with the public key. ES256 keys and signatures are much smaller.

With a key pair the auth service publishes its public keys as a JWKS at a URL such as `/.well-known/jwks.json`.

![The auth service signs with its private key. Orders and credit and dispatch services fetch and cache the public keys from a JWKS URL](../images/jwt-authentication/jwks.png)

*Many services verify and only one can sign.*

```json
{
  "keys": [
    { "kty": "RSA", "kid": "k7", "use": "sig", "alg": "RS256", "n": "u1SU1LfVLPHCozMxH2Mo4lgOEePzNm0t...", "e": "AQAB" }
  ]
}
```

A service reads the kid from the token header and picks the matching key from the list it cached. It fetches the list again only when it meets an unknown kid. A leaked public key harms nobody.

---

## 5. Every Check a Server Must Run

Checking only the signature is not enough. Run these checks in order and answer 401 at the first failure.

![A Bearer token needs three parts and an allowed alg and a known kid and a valid signature. Then exp and nbf must pass with 30 seconds of skew and iss and aud must match before the claims are used](../images/jwt-authentication/checks.png)

*Four gates and each failure gets its own 401.*

1. Split the token into exactly three parts and decode the header.
2. Accept only algorithms on your own list for that key. The `alg` field comes from the caller and is never an instruction.
3. Find the key by kid and compare the signature in constant time.
4. Check `exp` and `nbf` with about 30 to 60 seconds of skew because server clocks drift.
5. Check that `iss` is your auth service and `aud` names this API.

Two famous attacks target servers that skip the second step.

| Attack | How It Works | What Stops It |
|---|---|---|
| alg none | The header says none and the signature is empty. A careless verifier skips the check | An allow list that never holds none |
| Algorithm confusion | An RS256 server gets a token marked HS256 and runs HMAC with its public key as the secret. The attacker knows that key | Bind each key to one algorithm |

> **Golden Rule**
> 
> The server chooses the algorithm. Never let the token tell your code how to check that token.

The token travels in the `Authorization` header with the Bearer scheme. A failure answers 401 and says why.

```plaintext
GET /orders HTTP/1.1
Host: api.drumbook.example
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCIsImtpZCI6ImsxIn0...

HTTP/1.1 401 Unauthorized
WWW-Authenticate: Bearer error="invalid_token", error_description="expired"
```

Whoever holds a bearer token is treated as its owner. Send it only over HTTPS and never in a URL.

---

## 6. Short Lifetimes and Why Revocation Is Hard

A server that verifies locally never asks whether a token is still wanted. That gives JWT its speed and also its weakness. A stolen token works until its exp and so does the token of a blocked user.

| Defence | How It Works | Cost |
|---|---|---|
| Short exp | Access tokens live 5 to 15 minutes | Apps need fresh tokens often |
| jti deny list | Revoked jti values sit in Redis until their exp passes | One fast lookup on each request |
| Key rotation with kid | Sign with a new kid and later remove the old public key | Every token from that key dies together |
| Token version per user | A version claim must match a counter in the database | Brings back a lookup and some state |

Routine rotation publishes the new public key first and then signs with it. The old key stays until its tokens expire. After a leak it goes at once. Refresh tokens let apps get new access tokens quietly and the lesson on Access and Refresh Tokens covers them.

---

## 7. Where Browsers Keep Tokens and How Big They Get

Storage decides what one XSS bug can steal.

| Where | Risk | Verdict |
|---|---|---|
| localStorage | Every script on the page can read it so one XSS bug sends tokens away | Avoid |
| A JavaScript variable | Gone on reload and harder for injected scripts to reach | Good for short access tokens |
| HttpOnly cookie | Scripts cannot read it. Needs Secure and SameSite and CSRF care | Good and common |

Mobile apps use the iOS Keychain or the Android Keystore. Size matters too because the token rides on every request. The demo token is 307 bytes and forty permission names push it to 1,334. Many proxies cap headers near 8 KB and browsers cap a cookie at 4 KB. Keep a role or a few scopes in the token and look up the rest.

---

## 8. A Real Story: The Admin Token Signed With a Public Key

Ankleshwar in Bharuch district has one of the largest chemical estates in Asia. Hundreds of small units there make dyes for textile mills.

A startup there ran an ordering platform where about 600 dye units bought solvent drums from traders on 30 day credit. Founder Bhumika Vasava had sold solvents door to door for nine years. Developer Nimesh Kapadia split the backend into orders and credit and dispatch services.

Nimesh moved login to RS256 tokens that each service checked locally. Tokens lived 30 days so buyers rarely typed an OTP. He wrote the verify function himself. It read alg from the header and ran HMAC for HS256 or RSA for RS256 with the same key text.

A buyer at one dye unit who could code decoded his own token and saw `"role":"buyer"`. He copied the public key PEM from a partner page meant for transporters. He changed his role to admin and signed with HS256 using that PEM as the secret. The verifier ran HMAC with the very same text and it matched.

![A public key copied from the partner page signs an admin payload with HS256. The verifier reads alg from the header and its HMAC matches so the credit limit rises to ₹18 lakh](../images/jwt-authentication/attack.png)

*The server let the token pick its own check.*

Over one weekend he raised his unit's credit limit from ₹75,000 to ₹18 lakh and ordered 140 drums worth ₹16.8 lakh. Accounts noticed on Monday because the limit change named no staff member. Nothing could cancel his forged tokens.

> 💡 **Step by Step**
> 
> - Nimesh bound each key to RS256 and refused every other alg.
> - He rotated to a new key with a new kid and removed the old one so every 30 day token ended. All 2,300 users logged in again.
> - Access tokens now lived 15 minutes and refresh tokens kept people signed in.
> - Each service checked iss and its own aud so a dispatch token could not touch credit.
> - Logouts and blocked accounts went into a Redis deny list keyed by jti.
> - Every release tested alg none and HS256 and expired and wrong audience tokens.

Police found most of the drums in a rented godown. Five months on a security researcher tried the same trick and got back `alg HS256 not allowed`.

---

## 9. Build and Break a JWT in Node.js

This demo signs an HS256 token with `node:crypto` alone. Then it attacks the token and puts the checks behind a Bearer header.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHmac, timingSafeEqual } from "node:crypto";

const NOW = 1790000000;
const SKEW = 30;
const ISSUER = "https://auth.drumbook.example";
const ALLOWED = new Set(["HS256"]);
const keys = new Map([["k1", "k1_demo_secret_with_at_least_32_bytes"]]);
const denied = new Set();

const b64url = (text) => Buffer.from(text).toString("base64url");
const readPart = (part) => JSON.parse(Buffer.from(part, "base64url").toString("utf8"));
const hmac = (secret, input) => createHmac("sha256", secret).update(input).digest("base64url");

const claims = (extra = {}) => ({ iss: ISSUER, sub: "buyer_4417", aud: "orders-api", iat: NOW, nbf: NOW, exp: NOW + 900, jti: "t_0001", role: "buyer", ...extra });

const sign = (payload, kid = "k1") => {
  const head = b64url(JSON.stringify({ alg: "HS256", typ: "JWT", kid }));
  const body = b64url(JSON.stringify(payload));
  return `${head}.${body}.${hmac(keys.get(kid), `${head}.${body}`)}`;
};

const verify = (token, audience, now = NOW) => {
  const parts = token.split(".");
  if (parts.length !== 3) return { ok: false, reason: "not three parts" };
  const [head, body, sig] = parts;
  let header;
  let payload;
  try {
    header = readPart(head);
    payload = readPart(body);
  } catch {
    return { ok: false, reason: "bad encoding" };
  }
  if (!ALLOWED.has(header.alg)) return { ok: false, reason: `alg ${header.alg} not allowed` };
  const secret = keys.get(header.kid);
  if (!secret) return { ok: false, reason: `unknown kid ${header.kid}` };
  const expected = Buffer.from(hmac(secret, `${head}.${body}`));
  const given = Buffer.from(sig);
  if (expected.length !== given.length || !timingSafeEqual(expected, given)) return { ok: false, reason: "bad signature" };
  if (now >= payload.exp + SKEW) return { ok: false, reason: "expired" };
  if (now + SKEW < payload.nbf) return { ok: false, reason: "not valid yet" };
  if (payload.iss !== ISSUER) return { ok: false, reason: "wrong issuer" };
  if (![].concat(payload.aud).includes(audience)) return { ok: false, reason: "wrong audience" };
  if (denied.has(payload.jti)) return { ok: false, reason: "revoked" };
  return { ok: true, payload };
};

const naiveVerify = (token) => {
  const [head, body, sig] = token.split(".");
  const header = readPart(head);
  if (header.alg === "none") return { ok: true, payload: readPart(body) };
  return { ok: hmac(keys.get(header.kid), `${head}.${body}`) === sig, payload: readPart(body) };
};

const show = (label, result) => {
  const text = result.ok ? `accepted for ${result.payload.sub} as ${result.payload.role}` : `rejected: ${result.reason}`;
  console.log(`${label.padEnd(26)}-> ${text}`);
};

console.log("1. Building a token");
const token = sign(claims());
const [head, body, sig] = token.split(".");
console.log(`Header part    : ${head}`);
console.log(`Payload part   : ${body.slice(0, 32)}... (${body.length} chars)`);
console.log(`Signature part : ${sig}`);
console.log(`Whole token    : ${Buffer.byteLength(token)} bytes and ${token.split(".").length} parts`);
console.log("");

console.log("2. Anyone can read the payload without the secret");
console.log(JSON.stringify(readPart(head)));
console.log(JSON.stringify(readPart(body)));
console.log("");

console.log("3. The strict verifier");
const forged = `${head}.${b64url(JSON.stringify(claims({ role: "admin" })))}.${sig}`;
const noneToken = `${b64url(JSON.stringify({ alg: "none", typ: "JWT" }))}.${b64url(JSON.stringify(claims({ role: "admin" })))}.`;
show("good token", verify(token, "orders-api"));
show("role changed to admin", verify(forged, "orders-api"));
show("expired 20 s ago", verify(sign(claims({ exp: NOW - 20 })), "orders-api"));
show("expired 2 min ago", verify(sign(claims({ exp: NOW - 120 })), "orders-api"));
show("starts in 5 min", verify(sign(claims({ nbf: NOW + 300 })), "orders-api"));
show("alg none and no signature", verify(noneToken, "orders-api"));
show("made for credit-api", verify(sign(claims({ aud: "credit-api" })), "orders-api"));
show("issuer is a copy site", verify(sign(claims({ iss: "https://auth.drumb00k.example" })), "orders-api"));
console.log("");

console.log("4. A naive verifier that trusts the header");
show("alg none and no signature", naiveVerify(noneToken));
console.log("");

console.log("5. The same checks behind a Bearer header");
const server = http.createServer((req, res) => {
  const match = /^Bearer (\S+)$/.exec(req.headers.authorization ?? "");
  if (!match) {
    res.writeHead(401, { "WWW-Authenticate": "Bearer" });
    return res.end();
  }
  const result = verify(match[1], "orders-api");
  if (!result.ok) {
    res.writeHead(401, { "WWW-Authenticate": `Bearer error="invalid_token", error_description="${result.reason}"` });
    return res.end();
  }
  res.writeHead(200, { "Content-Type": "application/json" });
  res.end(JSON.stringify({ buyer: result.payload.sub, openOrders: 2 }));
});
await new Promise((resolve) => server.listen(0, resolve));
const url = `http://localhost:${server.address().port}/orders`;
const call = async (label, auth) => {
  const res = await fetch(url, { headers: auth ? { Authorization: auth } : {} });
  const detail = res.status === 200 ? await res.text() : res.headers.get("www-authenticate");
  console.log(`${label.padEnd(26)}-> ${res.status} ${detail}`);
};
await call("no header", null);
await call("good token", `Bearer ${token}`);
await call("role changed to admin", `Bearer ${forged}`);
console.log("");

console.log("6. Revoking before exp");
denied.add("t_0001");
await call("after logout of t_0001", `Bearer ${token}`);
const older = sign(claims({ jti: "t_0002" }));
keys.set("k2", "k2_demo_secret_with_at_least_32_bytes");
keys.delete("k1");
show("k1 token after rotation", verify(older, "orders-api"));
show("new token signed with k2", verify(sign(claims({ jti: "t_0003" }), "k2"), "orders-api"));
server.close();
console.log("");

console.log("7. Token size");
const perms = Array.from({ length: 40 }, (_, i) => `orders:action_${String(i + 1).padStart(2, "0")}`);
console.log(`Small claims   : ${Buffer.byteLength(token)} bytes on every request`);
console.log(`40 permissions : ${Buffer.byteLength(sign(claims({ perms }), "k2"))} bytes on every request`);
```

Save the file as jwt_auth.mjs and run `node jwt_auth.mjs` in a terminal.

```plaintext
1. Building a token
Header part    : eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCIsImtpZCI6ImsxIn0
Payload part   : eyJpc3MiOiJodHRwczovL2F1dGguZHJ1... (211 chars)
Signature part : -244Vod98Gtxh0NeetMzE7rQCHkQGuuTpTz29WgDIwM
Whole token    : 307 bytes and 3 parts

2. Anyone can read the payload without the secret
{"alg":"HS256","typ":"JWT","kid":"k1"}
{"iss":"https://auth.drumbook.example","sub":"buyer_4417","aud":"orders-api","iat":1790000000,"nbf":1790000000,"exp":1790000900,"jti":"t_0001","role":"buyer"}

3. The strict verifier
good token                -> accepted for buyer_4417 as buyer
role changed to admin     -> rejected: bad signature
expired 20 s ago          -> accepted for buyer_4417 as buyer
expired 2 min ago         -> rejected: expired
starts in 5 min           -> rejected: not valid yet
alg none and no signature -> rejected: alg none not allowed
made for credit-api       -> rejected: wrong audience
issuer is a copy site     -> rejected: wrong issuer

4. A naive verifier that trusts the header
alg none and no signature -> accepted for buyer_4417 as admin

5. The same checks behind a Bearer header
no header                 -> 401 Bearer
good token                -> 200 {"buyer":"buyer_4417","openOrders":2}
role changed to admin     -> 401 Bearer error="invalid_token", error_description="bad signature"

6. Revoking before exp
after logout of t_0001    -> 401 Bearer error="invalid_token", error_description="revoked"
k1 token after rotation   -> rejected: unknown kid k1
new token signed with k2  -> accepted for buyer_4417 as buyer

7. Token size
Small claims   : 307 bytes on every request
40 permissions : 1334 bytes on every request
```

Here is what each part of the code does.

1. **sign.** Encodes the header and payload with base64url and adds an HMAC SHA256 over `head.body`.
2. **verify.** Checks the parts and the allow list and the kid. It compares signatures with `timingSafeEqual` and then checks the times and iss and aud and the deny list.
3. **naiveVerify.** Trusts the alg in the header the way some early libraries did.
4. **The server.** Reads `Authorization: Bearer` and answers 401 with a `WWW-Authenticate` header that names the reason.
5. **The rotation block.** Adds k2 and removes k1 so every token signed with k1 fails at once.

Notice that changing buyer to admin kept the old signature so it failed. A token expired 20 seconds ago passed because of the skew while one two minutes old did not. The strict verifier refused the alg none token and the naive one accepted it as admin.

Try these changes yourself.

1. Set `SKEW` to 0 and watch the 20 second case fail.
2. Send a good token from the orders API to a second server that expects `credit-api`.
3. Switch to ES256 with `generateKeyPairSync` and `crypto.sign` using `dsaEncoding: "ieee-p1363"` and keep the private key on one server only.

---

## 10. Common Mistakes

These mistakes turn a signed token into an open door.

- Letting the alg in the header choose the check.
- Decoding the payload and trusting it without verifying.
- Skipping the aud check so a token for one service works on another.
- Giving access tokens a lifetime of days or weeks.
- Keeping tokens in localStorage on a site with user content.

---

## 11. Interview Questions

These come up in almost every backend round on authentication.

| Question | Short Answer |
|---|---|
| What are the three parts of a JWT? | Header and payload and signature as base64url text joined by dots. |
| Is the payload encrypted? | No. It is only encoded so anyone can read it. |
| HS256 versus RS256? | HS256 uses one shared secret for both. RS256 signs with a private key and verifies with a public key. |
| What is a JWKS? | A public JSON list of verification keys. The kid in the header picks one. |
| What must a server check? | An allowed alg and the signature. Then exp and nbf with small skew and iss and aud. |
| What is the alg none attack? | An unsigned token that claims alg none. An allow list stops it. |
| How do you revoke a JWT early? | Keep exp short and add a jti deny list. Rotate the key to end every token at once. |
| Where should a browser keep a JWT? | In memory or an HttpOnly cookie and never in localStorage. |

---

## 12. Quick Revision

Here is the whole lesson in a few lines.

- A JWT is header and payload and signature in base64url joined by dots.
- The payload is readable by anyone so it never holds secrets.
- The standard claims are iss and sub and aud and exp and nbf and iat and jti.
- HS256 shares one secret while RS256 and ES256 publish public keys in a JWKS.
- Check the allowed alg and the signature and the times with small skew and iss and aud.
- Short lifetimes plus a deny list or key rotation end tokens early.
- Browsers keep tokens in memory or HttpOnly cookies.

The next lesson **OAuth 2.0** shows how an app gets a token to act for a user without ever seeing that user's password.
