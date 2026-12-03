# OpenID Connect

*API Design › Authentication*

Source: https://algorithmxlr8.io/api-design/openid-connect

The last lesson gave an app an access token so it could act for a user. Many teams reuse that flow for **Login with Google** and assume the token says who signed in. It does not. **OpenID Connect** is a thin identity layer on top of OAuth 2.0. It adds an **ID token** that tells the app who the user is and when they logged in.

![The token call returns an access token and an ID token. A failed ID token check refuses the login and a pass finds the account by iss and sub](../images/openid-connect/overview.png)

*OAuth carries the flow and the ID token carries the identity.*

This lesson shows what OpenID Connect adds and every check a client must run on an ID token. Then come discovery and UserInfo and the right account key. A story from Malda shows a price alert app that broke into 52 growers' accounts.

---

## 1. Understanding the Words

OpenID Connect reuses OAuth words and adds a few.

- **OpenID Connect:** An identity layer on top of OAuth 2.0 often shortened to OIDC.
- **OpenID provider:** The service that logs the user in and issues ID tokens. Also called the IdP.
- **Relying party:** The app that trusts the provider to say who the user is. OAuth calls it the client.
- **ID token:** A signed JWT about one login made for the relying party.
- **sub:** A stable user id that the provider never changes or reassigns.
- **nonce:** A random value sent when login starts that must come back in the ID token.

> 💡 **Think of It Like This**
> 
> Think about applying for an education loan. The bank prints a reference number on your form and asks your college for a bonafide certificate. Your hostel mess coupon is useless because it feeds whoever holds it.
> 
> The college writes it on letterhead with its seal. It names the branch and quotes the reference number and adds the date and your enrolment number. The bank matches the seal against a sample and files the loan under your enrolment number. It never uses your hostel room because that room goes to a new student next year.
> 
> **The college is the OpenID provider and the bank is the relying party. The mess coupon is an access token and the certificate is the ID token. Letterhead and seal are iss and the signature checked against the JWKS. Branch and reference number are aud and the nonce. Your enrolment number is sub while the hostel room is the email address.**

---

## 2. Why OAuth Alone Is Not a Login

OAuth answers what an app may do at an API. A login asks who this person is and whether they just signed in here.

Before OpenID Connect many apps faked a login by calling a profile endpoint such as `/me` with any access token. But a token the user gave some other app works there just as well. A shady app can collect tokens from its own users and replay them at your login.

![The access token is for the API and lists allowed actions. The ID token is for the client named in aud and says who logged in and when](../images/openid-connect/tokens.png)

*Two tokens from one login with two different readers.*

OpenID Connect fixes this with a token that names its reader. The aud of an ID token is the client_id of one app and every other app must refuse it.

---

## 3. What OpenID Connect Adds

The authorization code flow with PKCE stays the same. A few things are added.

- The scope must include `openid`. That word makes it an OpenID Connect request.
- `profile` and `email` ask for standard claims about the user.
- A fresh `nonce` travels next to `state`.
- The token response carries an `id_token` beside the access token.

```plaintext
GET /authorize?response_type=code&client_id=orchardline-web
    &redirect_uri=https%3A%2F%2Forchardline.example%2Fcallback
    &scope=openid%20email%20profile&state=Qw7fT2...&nonce=n4ZpL9...
    &code_challenge=E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM&code_challenge_method=S256 HTTP/1.1
Host: login.idp.example

POST /token HTTP/1.1
Host: login.idp.example
Content-Type: application/x-www-form-urlencoded

grant_type=authorization_code&code=SplxlOBeZQQYbYS6WxSbIA&client_id=orchardline-web
&redirect_uri=https%3A%2F%2Forchardline.example%2Fcallback&code_verifier=dBjftJeZ4CVP...

HTTP/1.1 200 OK
Content-Type: application/json
Cache-Control: no-store

{"access_token":"eyJhbGciOiJSUzI1NiIsInR5cCI6ImF0K2p3dCIsImtpZCI6ImstMjAyNi0xMSJ9...",
 "token_type":"Bearer","expires_in":600,
 "id_token":"eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCIsImtpZCI6ImstMjAyNi0xMSJ9..."}
```

The redirect and the code exchange work as in the last lesson. With `offline_access` in the scope many providers also return a refresh token and the next lesson covers it.

---

## 4. Inside the ID Token

Decode the middle part of the demo's ID token and you get plain JSON.

```json
{
  "iss": "https://login.idp.example",
  "sub": "248289761001",
  "aud": "orchardline-web",
  "iat": 1790000000,
  "exp": 1790003600,
  "auth_time": 1789989200,
  "nonce": "n4ZpL9...",
  "email": "shyamal@example.com",
  "email_verified": true,
  "name": "Shyamal Barman"
}
```

| Claim | Meaning | What the Client Does |
|---|---|---|
| iss | Who issued it | Must equal the discovery issuer exactly |
| sub | Stable user id at that provider | Forms the account key with iss |
| aud | The client_id it was made for | Must contain your client_id |
| exp and iat | Expiry and issue time | Refuse expired or future dated tokens |
| nonce | Value the app sent at login | Must equal the saved value |
| auth_time | When the user last proved who they are | Compare with max_age for risky actions |
| email | An address at the provider | Contact detail only |
| email_verified | Whether the provider confirmed it | Trust email only when it is true |

If aud holds several values the token also carries `azp` which must be your client_id.

> **Golden Rule**
> 
> An ID token is for the client that asked for it. Read it once to start your own session and never send it to an API as a Bearer token.

---

## 5. Every Check the Client Must Run

A valid signature proves only that the provider wrote the token and not that it was written for you or this login.

![Signature first and then iss and aud. Then exp and iat with 60 seconds of skew and finally the nonce](../images/openid-connect/checks.png)

*Four gates and only then the account lookup.*

1. **Signature:** Pick the key by kid from the cached JWKS and never accept `none`.
2. **Issuer and audience:** iss must equal the discovery issuer exactly and aud must contain your client_id.
3. **Time:** exp lies ahead and iat does not. Allow about a minute of clock skew.
4. **Nonce:** It must equal the value saved for this login. Delete that copy after one use.
5. **auth_time:** When you sent `max_age` the login must be recent enough.

Only then trust the email and only if `email_verified` is `true`. The spec lets a client skip the signature check when the token came straight from the token endpoint over TLS. A token posted to your backend by a mobile app needs every check.

- **state**: Checked at the callback. It proves this browser started the login.
- **nonce**: Checked inside the ID token. It proves the token belongs to this login and not an older one.

A token lifted from a log or forwarded by another site carries some other nonce and fails.

---

## 6. Discovery and Keys and UserInfo

Apps should not hard code a provider's URLs or keys. The provider publishes them under its issuer at `/.well-known/openid-configuration`.

![From the issuer URL the app fetches discovery and then the public keys which it caches by kid](../images/openid-connect/discovery.png)

*One known URL leads to every endpoint and key.*

```json
{
  "issuer": "https://login.idp.example",
  "authorization_endpoint": "https://login.idp.example/authorize",
  "token_endpoint": "https://login.idp.example/token",
  "userinfo_endpoint": "https://login.idp.example/userinfo",
  "jwks_uri": "https://login.idp.example/jwks",
  "end_session_endpoint": "https://login.idp.example/logout",
  "id_token_signing_alg_values_supported": ["RS256"]
}
```

The issuer inside must equal the URL you fetched and the iss in every token. Cache the keys for hours and fetch again on an unknown kid because providers rotate keys.

Claims that are large or change often come from the UserInfo endpoint for an access token.

```plaintext
GET /userinfo HTTP/1.1
Host: login.idp.example
Authorization: Bearer eyJhbGciOiJSUzI1NiIsInR5cCI6ImF0K2p3dCIsImtpZCI6ImstMjAyNi0xMSJ9...

HTTP/1.1 200 OK
Content-Type: application/json

{"sub":"248289761001","email":"shyamal@example.com","email_verified":true,"name":"Shyamal Barman"}
```

Its sub must equal the sub in the ID token before you store anything.

---

## 7. The Account Key Is iss and sub

The most common OpenID Connect bug has nothing to do with crypto. It is using email as the primary key.

- People change addresses and a new one opens an empty account.
- Companies hand an old work address to a new hire.
- A lapsed domain can be bought by a stranger who recreates the address.

sub is never reassigned but is unique only inside one issuer. So the key is the pair.

```sql
CREATE TABLE user_identities (
  issuer     TEXT NOT NULL,
  subject    TEXT NOT NULL,
  user_id    BIGINT NOT NULL REFERENCES users(id),
  email_seen TEXT,
  linked_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (issuer, subject)
);
```

![An email key breaks on a changed address or a reused one or a second provider. Keying by iss and sub survives all three](../images/openid-connect/identity.png)

*Three ordinary events and three different outcomes.*

> **Golden Rule**
> 
> Key accounts on iss and sub together. Store email as a contact detail that can change and never look a user up by it at login.

---

## 8. Real Providers and Single Sign On

The big providers all speak OpenID Connect so one set of checks covers them.

| Provider | Issuer | Worth Knowing |
|---|---|---|
| Google | `https://accounts.google.com` | Mobile SDKs hand the app an ID token for the backend to verify |
| Microsoft Entra ID | `https://login.microsoftonline.com/{tenant}/v2.0` | One key set signs for many tenants so iss tells companies apart |
| Apple | `https://appleid.apple.com` | May share a private relay address and sends the name only once |

Single sign on falls out of this design. A company runs one provider for its HR and payroll apps. The provider keeps a session cookie after the first login. So the next app gets a code with no password prompt and its own ID token.

Logging out of your app ends only your session. Send the browser to the provider's `end_session_endpoint` with `id_token_hint` to end the provider session too. Back channel logout lets the provider tell every app's server.

---

## 9. Account Linking

One person often arrives two ways. They sign up with a phone OTP in March and tap Sign in with Google in May.

- Never merge on an email match the provider has not verified. Anyone can claim an address.
- Even with a verified email ask the user to sign in to the existing account first.
- Link from inside a logged in session with one user_identities row per method.

---

## 10. A Real Story: The Alert App That Opened 52 Accounts

Malda in north Bengal is famous for its mangoes. Every summer its orchards send Himsagar and Fazli to markets across eastern India.

A startup in English Bazar ran a marketplace where about 1,400 orchard owners sold to wholesale buyers. After each delivery it paid the grower at the UPI ID on his profile. Founder Poulami Chowdhury grew up on her family's orchard and developer Sayantan Debnath built the app and API.

Growers kept forgetting passwords so Sayantan added Sign in with Google. The app posted the ID token from the Google SDK to `/auth/google`. The backend checked the signature and exp but never aud. Then it found the grower by email.

In May a free mango price alert app spread through grower chat groups. It asked growers to sign in with Google and forwarded every ID token to the marketplace within seconds. Each token was genuine but made for the alert app.

![A price alert app collects real Google ID tokens made for itself. The marketplace never reads aud and finds growers by email so ₹18.6 lakh reaches the attacker](../images/openid-connect/attack.png)

*A genuine token in the wrong hands with no aud check.*

Over nine days at the peak of the Himsagar harvest the attacker changed the payout UPI ID on 52 accounts. Payments of ₹18.6 lakh went to his IDs before a grower in Ratua called Poulami about a missing ₹86,000.

All 52 saved login tokens carried one aud that was not Sayantan's client ID. The review found a second hole. Phone signups could type any email unchecked and Google logins matched on email. So anyone could plant a grower's address in an account before he joined.

> 💡 **Step by Step**
> 
> - The backend checked signature and iss and exp and required aud to be its client ID.
> - The app sent a fresh nonce with each sign in and the server accepted each nonce once.
> - Accounts moved to an identities table keyed by iss and sub.
> - A payout UPI change needed an auth_time under five minutes old plus a phone OTP.
> - Every release tested a foreign audience and a replayed nonce and an expired token.

Poulami repaid all 52 growers. The next May the alert app returned under a new name and every forwarded token got 401 wrong audience.

---

## 11. Run an OpenID Login in Node.js

This demo runs an OpenID provider and a payouts API in one file while the rest plays the relying party. A helper points the made up issuer domain at the local server and a fake clock keeps the output fixed.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHash, createPublicKey, generateKeyPairSync, randomBytes, sign, verify } from "node:crypto";

const clock = { now: 1790000000 };
const ISSUER = "https://login.idp.example";
const API = "https://api.orchardline.example";
const CLIENT = "orchardline-web";
const CALLBACK = "https://orchardline.example/callback";
const SKEW = 60;
const KID = "k-2026-11";

const rand = () => randomBytes(32).toString("base64url");
const part = (obj) => Buffer.from(JSON.stringify(obj)).toString("base64url");
const readPart = (text) => JSON.parse(Buffer.from(text, "base64url").toString("utf8"));
const s256 = (text) => createHash("sha256").update(text).digest("base64url");

const signer = generateKeyPairSync("rsa", { modulusLength: 2048 });
const stranger = generateKeyPairSync("rsa", { modulusLength: 2048 });
const mint = (typ, claims, privateKey = signer.privateKey, alg = "RS256") => {
  const input = `${part({ alg, typ, kid: KID })}.${part(claims)}`;
  const sig = alg === "none" ? "" : sign("sha256", Buffer.from(input), privateKey).toString("base64url");
  return `${input}.${sig}`;
};

const clients = new Map([
  [CLIENT, CALLBACK],
  ["greetings-app", "https://greetings.example/done"],
]);
const people = new Map([
  ["248289761001", { email: "shyamal@example.com", email_verified: true, name: "Shyamal Barman" }],
  ["248289761777", { email: "shyamal@example.com", email_verified: true }],
  ["248289761555", { email: "tapas@example.com", email_verified: false }],
  ["248289761888", { email: "tapas@example.com", email_verified: true }],
]);
const sessions = new Map([
  ["sid_1", { sub: "248289761001", authTime: clock.now - 10800 }],
  ["sid_2", { sub: "248289761777", authTime: clock.now }],
  ["sid_3", { sub: "248289761555", authTime: clock.now }],
  ["sid_4", { sub: "248289761888", authTime: clock.now }],
]);
const codes = new Map();

const json = (res, status, body, headers = {}) => {
  res.writeHead(status, { "Content-Type": "application/json", "Cache-Control": "no-store", ...headers });
  res.end(JSON.stringify(body));
};

const verifyJwt = (token, keyFor) => {
  const pieces = token.split(".");
  if (pieces.length !== 3) return { error: "not a JWT" };
  const [head, body, sig] = pieces;
  const header = readPart(head);
  if (header.alg !== "RS256") return { error: `alg ${header.alg} not allowed` };
  const key = keyFor(header.kid);
  if (!key) return { error: `unknown kid ${header.kid}` };
  if (!verify("sha256", Buffer.from(`${head}.${body}`), key, Buffer.from(sig, "base64url"))) return { error: "bad signature" };
  return { header, claims: readPart(body) };
};

const bearerCheck = (req, keyFor, audience) => {
  const token = /^Bearer (\S+)$/.exec(req.headers.authorization ?? "")?.[1];
  if (!token) return { error: "no token" };
  const result = verifyJwt(token, keyFor);
  if (result.error) return result;
  const { header, claims } = result;
  if (claims.iss !== ISSUER) return { error: "wrong issuer" };
  if (audience && ![].concat(claims.aud).includes(audience)) return { error: "wrong audience" };
  if (header.typ !== "at+jwt") return { error: "not an access token" };
  if (clock.now >= claims.exp + SKEW) return { error: "expired" };
  return { claims };
};

const denied = (res, error) => json(res, 401, { error: "invalid_token" }, { "WWW-Authenticate": `Bearer error="invalid_token", error_description="${error}"` });

const idpServer = http.createServer(async (req, res) => {
  const url = new URL(req.url, ISSUER);
  if (url.pathname === "/.well-known/openid-configuration") {
    return json(res, 200, {
      issuer: ISSUER,
      authorization_endpoint: `${ISSUER}/authorize`,
      token_endpoint: `${ISSUER}/token`,
      userinfo_endpoint: `${ISSUER}/userinfo`,
      jwks_uri: `${ISSUER}/jwks`,
      end_session_endpoint: `${ISSUER}/logout`,
      response_types_supported: ["code"],
      scopes_supported: ["openid", "email", "profile"],
      id_token_signing_alg_values_supported: ["RS256"],
      code_challenge_methods_supported: ["S256"],
    });
  }
  if (url.pathname === "/jwks") {
    const { kty, n, e } = signer.publicKey.export({ format: "jwk" });
    return json(res, 200, { keys: [{ kty, kid: KID, use: "sig", alg: "RS256", n, e }] });
  }
  if (url.pathname === "/authorize") {
    const q = url.searchParams;
    if (clients.get(q.get("client_id")) !== q.get("redirect_uri")) return json(res, 400, { error: "invalid_request" });
    const back = new URL(q.get("redirect_uri"));
    const session = sessions.get(/sid=(\S+)/.exec(req.headers.cookie ?? "")?.[1]);
    const scopes = (q.get("scope") ?? "").split(" ");
    if (!session || !scopes.includes("openid") || q.get("code_challenge_method") !== "S256") back.searchParams.set("error", "invalid_request");
    else {
      const code = rand();
      codes.set(code, { clientId: q.get("client_id"), challenge: q.get("code_challenge"), nonce: q.get("nonce"), scopes, ...session });
      back.searchParams.set("code", code);
    }
    back.searchParams.set("state", q.get("state"));
    res.writeHead(302, { Location: back.href });
    return res.end();
  }
  if (url.pathname === "/token" && req.method === "POST") {
    let raw = "";
    for await (const chunk of req) raw += chunk;
    const form = new URLSearchParams(raw);
    const entry = codes.get(form.get("code"));
    codes.delete(form.get("code"));
    if (!entry || entry.clientId !== form.get("client_id") || s256(form.get("code_verifier") ?? "") !== entry.challenge) return json(res, 400, { error: "invalid_grant" });
    const person = people.get(entry.sub);
    const base = { iss: ISSUER, sub: entry.sub };
    const idClaims = { ...base, aud: entry.clientId, iat: clock.now, exp: clock.now + 3600, auth_time: entry.authTime, nonce: entry.nonce };
    if (entry.scopes.includes("email")) Object.assign(idClaims, { email: person.email, email_verified: person.email_verified });
    if (entry.scopes.includes("profile") && person.name) idClaims.name = person.name;
    return json(res, 200, {
      access_token: mint("at+jwt", { ...base, aud: API, client_id: entry.clientId, scope: entry.scopes.join(" "), iat: clock.now, exp: clock.now + 600 }),
      token_type: "Bearer",
      expires_in: 600,
      id_token: mint("JWT", idClaims),
    });
  }
  if (url.pathname === "/userinfo") {
    const result = bearerCheck(req, (kid) => (kid === KID ? signer.publicKey : null));
    if (result.error) return denied(res, result.error);
    const person = people.get(result.claims.sub);
    const scopes = result.claims.scope.split(" ");
    return json(res, 200, {
      sub: result.claims.sub,
      ...(scopes.includes("email") ? { email: person.email, email_verified: person.email_verified } : {}),
      ...(scopes.includes("profile") && person.name ? { name: person.name } : {}),
    });
  }
  json(res, 404, { error: "not_found" });
});

let rpKeys = new Map();
const apiServer = http.createServer((req, res) => {
  const result = bearerCheck(req, (kid) => rpKeys.get(kid), API);
  if (result.error) return denied(res, result.error);
  json(res, 200, { grower: result.claims.sub, pendingPayout: "₹1,86,400" });
});

await new Promise((resolve) => idpServer.listen(0, resolve));
await new Promise((resolve) => apiServer.listen(0, resolve));
const idpBase = `http://localhost:${idpServer.address().port}`;
const apiBase = `http://localhost:${apiServer.address().port}`;
const idp = (url, options = {}) => fetch(url.replace(ISSUER, idpBase), { redirect: "manual", ...options });
const line = (label, text) => console.log(`${label.padEnd(36)}-> ${text}`);

console.log("1. Discovery and keys");
const config = await (await idp(`${ISSUER}/.well-known/openid-configuration`)).json();
console.log(`issuer                 : ${config.issuer}`);
console.log(`issuer equals the URL  : ${config.issuer === ISSUER}`);
for (const name of ["authorization_endpoint", "token_endpoint", "userinfo_endpoint", "jwks_uri", "end_session_endpoint"]) {
  console.log(`${name.padEnd(23)}: ${new URL(config[name]).pathname}`);
}
console.log(`scopes_supported       : ${config.scopes_supported.join(" ")}`);
console.log(`ID token algorithms    : ${config.id_token_signing_alg_values_supported.join(" ")}`);
const jwks = await (await idp(config.jwks_uri)).json();
rpKeys = new Map(jwks.keys.map((k) => [k.kid, createPublicKey({ key: { kty: k.kty, n: k.n, e: k.e }, format: "jwk" })]));
console.log(`JWKS                   : ${jwks.keys.length} key, kid ${jwks.keys[0].kid}, ${jwks.keys[0].alg}`);
console.log("");

const login = async (sid, clientId = CLIENT, redirectUri = CALLBACK) => {
  const pending = { state: rand(), nonce: rand(), verifier: rand() };
  const query = new URLSearchParams({
    response_type: "code",
    client_id: clientId,
    redirect_uri: redirectUri,
    scope: "openid email profile",
    state: pending.state,
    nonce: pending.nonce,
    code_challenge: s256(pending.verifier),
    code_challenge_method: "S256",
  });
  const res = await idp(`${config.authorization_endpoint}?${query}`, { headers: { Cookie: `sid=${sid}` } });
  const back = new URL(res.headers.get("location"));
  if (back.searchParams.get("state") !== pending.state) throw new Error("state mismatch");
  const tokenRes = await idp(config.token_endpoint, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({ grant_type: "authorization_code", code: back.searchParams.get("code"), client_id: clientId, redirect_uri: redirectUri, code_verifier: pending.verifier }),
  });
  return { pending, back, status: res.status, tokens: await tokenRes.json() };
};

const checkIdToken = (token, expected) => {
  const result = verifyJwt(token, (kid) => rpKeys.get(kid));
  if (result.error) return result;
  const c = result.claims;
  const aud = [].concat(c.aud);
  if (c.iss !== config.issuer) return { error: "wrong issuer" };
  if (!aud.includes(CLIENT)) return { error: "wrong audience" };
  if (aud.length > 1 && c.azp !== CLIENT) return { error: "wrong azp" };
  if (clock.now >= c.exp + SKEW) return { error: "expired" };
  if (c.iat > clock.now + SKEW) return { error: "issued in the future" };
  if (!expected.nonce || c.nonce !== expected.nonce) return { error: "nonce mismatch" };
  if (expected.maxAge && clock.now - c.auth_time > expected.maxAge + SKEW) return { error: "login older than max_age" };
  return { claims: c };
};
const verdict = (result) => (result.error ? `rejected: ${result.error}` : `accepted for ${result.claims.iss}|${result.claims.sub}`);

console.log("2. Login with the code flow");
const first = await login("sid_1");
console.log(`GET /authorize with scope=openid email profile and state and nonce and PKCE`);
console.log(`${first.status} back to ${first.back.pathname} with a code and the same state`);
console.log(`POST /token returns ${Object.keys(first.tokens).join(" and ")}`);
const idToken = first.tokens.id_token;
console.log(`ID token header : ${JSON.stringify(readPart(idToken.split(".")[0]))}`);
const claims = readPart(idToken.split(".")[1]);
console.log("ID token claims");
for (const [k, v] of Object.entries(claims)) {
  console.log(`  ${k.padEnd(15)}: ${k === "nonce" ? `(43 chars) equals the saved nonce: ${v === first.pending.nonce}` : v}`);
}
console.log("");

console.log("3. Every check the client runs");
line("good ID token", verdict(checkIdToken(idToken, first.pending)));
line("signed with a stranger's key", verdict(checkIdToken(mint("JWT", claims, stranger.privateKey), first.pending)));
line("alg none and no signature", verdict(checkIdToken(mint("JWT", claims, null, "none"), first.pending)));
line("issuer is a look alike", verdict(checkIdToken(mint("JWT", { ...claims, iss: "https://login.idp-example.com" }), first.pending)));
const greetings = await login("sid_1", "greetings-app", "https://greetings.example/done");
line("ID token made for greetings-app", verdict(checkIdToken(greetings.tokens.id_token, first.pending)));
line("access token sent as a login", verdict(checkIdToken(first.tokens.access_token, first.pending)));
const second = await login("sid_1");
line("token from the earlier login", verdict(checkIdToken(idToken, second.pending)));
clock.now += 3700;
line("same token 1 hour 2 min later", verdict(checkIdToken(idToken, first.pending)));
clock.now -= 3700;
line("max_age=300 but login 3 hours old", verdict(checkIdToken(idToken, { ...first.pending, maxAge: 300 })));
console.log("");

console.log("4. Which token goes where");
const call = async (label, url, token) => {
  const res = await fetch(url, { headers: { Authorization: `Bearer ${token}` } });
  const body = await res.json();
  line(label, `${res.status} ${res.status === 200 ? JSON.stringify(body) : res.headers.get("www-authenticate").match(/description="(.*)"/)[1]}`);
  return body;
};
const info = await call("GET /userinfo with access token", `${idpBase}/userinfo`, first.tokens.access_token);
line("UserInfo sub equals ID token sub", String(info.sub === claims.sub));
await call("GET /userinfo with the ID token", `${idpBase}/userinfo`, idToken);
await call("GET /payouts with access token", `${apiBase}/payouts`, first.tokens.access_token);
await call("GET /payouts with the ID token", `${apiBase}/payouts`, idToken);
console.log("");

const accounts = new Map();
const identities = new Map();
const byEmail = new Map();
const createAccount = (email, way) => {
  const id = `acc_${accounts.size + 1}`;
  accounts.set(id, { email, ways: [way] });
  return id;
};
const providerSignIn = (c) => {
  const key = `${c.iss}|${c.sub}`;
  if (identities.has(key)) {
    const id = identities.get(key);
    accounts.get(id).email = c.email;
    return `${id} found`;
  }
  const match = [...accounts].find(([, a]) => a.email === c.email)?.[0];
  if (match) return c.email_verified ? `no auto link: sign in to ${match} first` : "refused: email_verified is false";
  const id = createAccount(c.email, "provider");
  identities.set(key, id);
  return `${id} created`;
};
const emailSignIn = (c) => {
  if (byEmail.has(c.email)) return `${byEmail.get(c.email)} found`;
  byEmail.set(c.email, `acc_${byEmail.size + 1}`);
  return `${byEmail.get(c.email)} created`;
};
const fullLogin = async (sid) => {
  const run = await login(sid);
  return checkIdToken(run.tokens.id_token, run.pending).claims;
};

console.log("5. The account key: iss plus sub against email");
console.log(`${"".padEnd(36)}   ${"iss + sub key".padEnd(15)}email key`);
const events = [
  ["first login", "sid_1"],
  ["email changed at the provider", "sid_1", () => (people.get("248289761001").email = "shyamal.barman@example.com")],
  ["old address given to a new person", "sid_2"],
];
for (const [label, sid, change] of events) {
  change?.();
  const c = await fullLogin(sid);
  line(label, `${providerSignIn(c).padEnd(15)}${emailSignIn(c)}`);
}
console.log("");

console.log("6. Account linking");
const phoneId = createAccount("tapas@example.com", "phone OTP");
line("phone OTP account", `${phoneId} with tapas@example.com`);
line("provider login, email not verified", providerSignIn(await fullLogin("sid_3")));
const tapas = await fullLogin("sid_4");
line("provider login, email verified", providerSignIn(tapas));
identities.set(`${tapas.iss}|${tapas.sub}`, phoneId);
accounts.get(phoneId).ways.push("provider");
line("after a phone OTP the user links it", `${phoneId} signs in with ${accounts.get(phoneId).ways.join(" or ")}`);
line("next provider login", providerSignIn(await fullLogin("sid_4")));

idpServer.close();
apiServer.close();
```

Save the file as oidc_login.mjs and run `node oidc_login.mjs` in a terminal.

```plaintext
1. Discovery and keys
issuer                 : https://login.idp.example
issuer equals the URL  : true
authorization_endpoint : /authorize
token_endpoint         : /token
userinfo_endpoint      : /userinfo
jwks_uri               : /jwks
end_session_endpoint   : /logout
scopes_supported       : openid email profile
ID token algorithms    : RS256
JWKS                   : 1 key, kid k-2026-11, RS256

2. Login with the code flow
GET /authorize with scope=openid email profile and state and nonce and PKCE
302 back to /callback with a code and the same state
POST /token returns access_token and token_type and expires_in and id_token
ID token header : {"alg":"RS256","typ":"JWT","kid":"k-2026-11"}
ID token claims
  iss            : https://login.idp.example
  sub            : 248289761001
  aud            : orchardline-web
  iat            : 1790000000
  exp            : 1790003600
  auth_time      : 1789989200
  nonce          : (43 chars) equals the saved nonce: true
  email          : shyamal@example.com
  email_verified : true
  name           : Shyamal Barman

3. Every check the client runs
good ID token                       -> accepted for https://login.idp.example|248289761001
signed with a stranger's key        -> rejected: bad signature
alg none and no signature           -> rejected: alg none not allowed
issuer is a look alike              -> rejected: wrong issuer
ID token made for greetings-app     -> rejected: wrong audience
access token sent as a login        -> rejected: wrong audience
token from the earlier login        -> rejected: nonce mismatch
same token 1 hour 2 min later       -> rejected: expired
max_age=300 but login 3 hours old   -> rejected: login older than max_age

4. Which token goes where
GET /userinfo with access token     -> 200 {"sub":"248289761001","email":"shyamal@example.com","email_verified":true,"name":"Shyamal Barman"}
UserInfo sub equals ID token sub    -> true
GET /userinfo with the ID token     -> 401 not an access token
GET /payouts with access token      -> 200 {"grower":"248289761001","pendingPayout":"₹1,86,400"}
GET /payouts with the ID token      -> 401 wrong audience

5. The account key: iss plus sub against email
                                       iss + sub key  email key
first login                         -> acc_1 created  acc_1 created
email changed at the provider       -> acc_1 found    acc_2 created
old address given to a new person   -> acc_2 created  acc_1 found

6. Account linking
phone OTP account                   -> acc_3 with tapas@example.com
provider login, email not verified  -> refused: email_verified is false
provider login, email verified      -> no auto link: sign in to acc_3 first
after a phone OTP the user links it -> acc_3 signs in with phone OTP or provider
next provider login                 -> acc_3 found
```

Here is what each part of the code does.

1. **idpServer.** Serves discovery and a JWKS and the code flow with PKCE. It signs both tokens.
2. **login.** Plays the relying party with a fresh state and nonce and verifier per login.
3. **checkIdToken.** Runs the section 5 checks in order and names the first failure.
4. **bearerCheck.** Guards UserInfo and the payouts API. Both want a token typed `at+jwt` and the API wants its own aud.
5. **providerSignIn.** Finds accounts by iss and sub and will not link on an email match. **emailSignIn** shows the email keyed way.

Notice that the greetings-app token passed the signature check and failed only on aud. That is the story's bug in one line. In part 5 the email keyed app handed Shyamal's old account to a stranger.

Try these changes yourself.

1. Remove the aud check and watch the greetings-app token log in.
2. Rotate to a new kid and make the client refetch the JWKS on an unknown kid.
3. Add a `/logout` route that ends the provider session named by `id_token_hint`.

---

## 12. Common Mistakes

These mistakes let the wrong person into the right account.

- Treating a working access token as proof of who the user is.
- Accepting an ID token posted by a mobile app without checking aud.
- Sending the ID token to your own API as a Bearer token.
- Skipping the nonce or reusing one nonce for many logins.
- Keying accounts on email instead of the issuer and subject pair.
- Merging accounts on an unverified email match.

---

## 13. Interview Questions

These come up whenever a round touches social login or single sign on.

| Question | Short Answer |
|---|---|
| Why is OAuth 2.0 alone not a login? | An access token says what an app may do and not who the user is. |
| What is an ID token? | A signed JWT about one login whose aud is the client. |
| Which ID token checks are needed? | Signature and iss and aud and exp and iat and nonce. |
| What does the nonce stop? | Replay of an ID token from another login. |
| How do state and nonce differ? | state guards the callback. nonce ties the ID token to one login. |
| Why not key users by email? | Emails change and get reused. The iss and sub pair never does. |
| Should an API accept ID tokens? | No. APIs take access tokens made for them. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- OpenID Connect adds identity to OAuth through the openid scope and an ID token.
- The ID token is for the client and never goes to an API.
- Check signature and iss and aud and exp and iat and nonce before trusting a claim.
- Discovery lists the endpoints and JWKS keys are cached by kid.
- Key accounts on iss and sub and link a method only after the user proves the old one.

The next lesson **Access and Refresh Tokens** shows how apps keep short lived access tokens fresh without a new login.
