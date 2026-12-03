# OAuth 2.0

*API Design › Authentication*

Source: https://algorithmxlr8.io/api-design/oauth-2-0

A lending app wants to read a shop's dues ledger from the billing app the shop already uses. The old way was to ask for the billing app password. **OAuth 2.0** ended that habit. The user logs in only at the service that holds the data and approves a short list of permissions. The app gets an access token limited to that list and never sees the password.

![The user approves on the auth server and a one time code returns to the app. The app trades it with a verifier for a token that the API checks](../images/oauth-2-0/overview.png)

*The password stays with the service that owns the data.*

This lesson covers the problem OAuth solves and its four roles. You will follow the authorization code flow with PKCE and see how state and exact redirect URIs guard it. Then come client types and the other grants. A story from Bhimavaram shows a loan link that leaked 46 ledgers.

---

## 1. Understanding the Words

OAuth has its own names for familiar things.

- **Resource owner:** The user who owns the data.
- **Client:** The app that wants access.
- **Authorization server:** Logs the user in and asks for consent and issues tokens.
- **Resource server:** The API that holds the data and accepts tokens.
- **Access token:** A short lived credential sent to the API as a Bearer token.
- **Scope:** A named permission such as `ledger:read`.
- **Authorization code:** A one time code that the client trades for a token.
- **PKCE:** Proof Key for Code Exchange. It ties the code to the app that asked for it.

> 💡 **Think of It Like This**
> 
> Think about a monthly SIP that leaves your bank account on its own. The fund house never asks for your net banking password. It sends you to your bank's page where you approve a mandate for up to ₹5,000 a month until March 2030 with an OTP.
> 
> The fund house gets a mandate reference. Each month it quotes that reference and the bank checks the limit before paying. It cannot read your statement or send money to any other account. You can cancel the mandate from your banking app without changing your password.
> 
> **You are the resource owner and the fund house is the client. The bank's approval page is the authorization server and its payment system is the resource server. The mandate reference is the access token. The limit and end date are the scope and expiry and cancelling is revocation.**

---

## 2. The Problem OAuth Solves

Before OAuth an app that wanted your data elsewhere asked for your password there. That pattern has three flaws.

- The app gets every power you have with no expiry.
- The app stores your password and one breach there leaks it.
- Cutting off one app means a new password for every app and for you.

OAuth replaces this with **delegated authorization**. The user grants an app a few named rights at the service that holds the data.

- **Sharing the Password**: Full control of the account until the password changes. Every app breaks together.
- **An OAuth Access Token**: Only the approved scopes for a few minutes. One app can be removed on its own.

OAuth says which actions an app may take. It does not say who the user is. OpenID Connect adds that layer on top.

---

## 3. Roles and Tokens and Scopes

Every OAuth exchange has four parties. One company often plays two of them.

![Resource owner and client app in blue. The authorization server issues tokens and the resource server API accepts them](../images/oauth-2-0/roles.png)

*Four roles and only one of them ever sees the password.*

The client sends its access token in the `Authorization` header with the Bearer scheme. It usually lives 5 to 60 minutes and may be a random string or a signed JWT. Scopes are space separated names that the API checks on each route.

| Scope | Allows | Who Needs It |
|---|---|---|
| `ledger:read` | Read dues and payment history | A lending app |
| `farmers:read` | Read customer names and phones | A reminder service |
| `invoices:write` | Create invoices | An accounting tool |

The consent screen shows each scope in plain words. Ask only for what the feature needs today because a token with fewer scopes does less harm when it leaks.

---

## 4. The Authorization Code Flow With PKCE

This is the standard flow whenever an app acts for a user. OAuth 2.1 requires PKCE here for web apps and mobile apps and single page apps alike.

![Seven steps from making the verifier through consent and the redirect with code and state to the token exchange and the API call](../images/oauth-2-0/code-flow.png)

*The token never touches the browser address bar.*

The first half runs through the browser.

```plaintext
GET /authorize?response_type=code&client_id=creditbridge-app
    &redirect_uri=https%3A%2F%2Fapp.creditbridge.example%2Fcallback
    &scope=ledger%3Aread&state=k7Qx2...
    &code_challenge=E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM&code_challenge_method=S256 HTTP/1.1
Host: auth.feedledger.example

HTTP/1.1 302 Found
Location: https://app.creditbridge.example/callback?code=SplxlOBeZQQYbYS6WxSbIA&state=k7Qx2...
```

The second half is a direct call from the app.

```plaintext
POST /token HTTP/1.1
Host: auth.feedledger.example
Content-Type: application/x-www-form-urlencoded

grant_type=authorization_code&code=SplxlOBeZQQYbYS6WxSbIA&client_id=creditbridge-app
&redirect_uri=https%3A%2F%2Fapp.creditbridge.example%2Fcallback
&code_verifier=dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk

HTTP/1.1 200 OK
Content-Type: application/json
Cache-Control: no-store

{"access_token":"2YotnFZFEjr1zCsicMWpAA","token_type":"Bearer","expires_in":600,"scope":"ledger:read"}
```

Browser history and logs and other apps on the phone can all catch the code. So it lives under a minute and works once. PKCE makes a caught code useless.

![The challenge goes out on the front channel and the verifier on the back channel. A matching hash gives a token and a mismatch gives 400 invalid_grant](../images/oauth-2-0/pkce.png)

*Half the proof goes out first and the other half comes later.*

1. The app makes a random `code_verifier` of 43 to 128 characters and keeps it.
2. It sends `BASE64URL(SHA256(verifier))` as the challenge with method S256.
3. The server stores the challenge next to the code it issues.
4. At the token endpoint the app sends the verifier and the server hashes it and compares.

A thief with the code holds only half the proof and a hash cannot be reversed. Servers should refuse the `plain` method because it sends the verifier as the challenge.

> **Golden Rule**
> 
> Use PKCE with S256 for every client including server side apps that also hold a secret. It costs one hash and closes the stolen code attack.

---

## 5. State and Exact Redirect URIs

Two more checks guard the trip through the browser.

**state** is a random value the client saves in the user's session before the redirect. The server returns it unchanged and the client stops on any mismatch. Without it an attacker can make a victim's browser finish the attacker's own login. The victim's app then saves data into the attacker's account.

The **redirect URI** decides where the code goes. The server compares it with the registered list as exact strings.

| Requested Redirect URI | Prefix Check | Exact Check |
|---|---|---|
| `https://app.creditbridge.example/callback` | Passes | Passes |
| `https://app.creditbridge.example.dues-offer.example/callback` | Passes | Fails |
| `https://app.creditbridge.example/callback/../go?to=evil` | Passes | Fails |

For an unknown URI the server shows its own error page and never redirects.

> **Golden Rule**
> 
> Compare redirect URIs as exact strings. A prefix or pattern match turns every look alike host and open redirect into a code thief.

---

## 6. Confidential and Public Clients

OAuth sorts clients by one question. Can the client keep a secret?

- **Confidential Client**: Runs on a server you control. It proves itself at the token endpoint with a secret or a private key.
- **Public Client**: Runs on the user's device as a mobile app or a single page app. PKCE is its only proof.

A secret inside an APK or a JavaScript bundle can be read by anyone who unpacks it. Many single page apps add a small backend that acts as a confidential client and keeps tokens out of the browser.

---

## 7. Other Grants and the Retired Ones

Not every caller is a person in a browser.

**Client credentials** serve service to service calls with no user. The service logs in as itself and becomes the token's subject.

```plaintext
POST /token HTTP/1.1
Host: auth.feedledger.example
Authorization: Basic cmVtaW5kZXItc2VydmljZTpyc19kZW1vX3NlY3JldF85ZjRj
Content-Type: application/x-www-form-urlencoded

grant_type=client_credentials&scope=dues%3Aread
```

**Device code** serves smart TVs and command line tools. The device shows a short code and a URL and polls while the user approves on a phone.

![Use authorization code with PKCE for users and client credentials for services and device code for TVs. Implicit and password grants are dropped in OAuth 2.1](../images/oauth-2-0/grants.png)

*Three grants to use and two to retire.*

The **implicit grant** put the access token in the URL fragment where history and scripts could read it. The **password grant** had the client collect credentials which is what OAuth exists to stop. RFC 9700 advises against both and the OAuth 2.1 draft removes them.

---

## 8. How the API Checks a Token

The resource server must learn whether a token is live and what it allows.

| Design | How It Works | Trade Off |
|---|---|---|
| Opaque token with introspection | The API posts the token to the RFC 7662 endpoint and gets active and sub and scope | Instant revocation but a network call unless cached |
| Self contained JWT | The API verifies signed claims such as scope and aud locally | No call per request but revocation waits for exp |

A missing or dead token gets 401. A live token without the needed scope gets 403 with `error="insufficient_scope"`. Refresh tokens keep short tokens fresh and get their own lesson soon.

---

## 9. A Real Story: The Loan Link That Leaked 46 Ledgers

Bhimavaram in coastal Andhra Pradesh sits at the centre of India's biggest shrimp farming belt. Farmers buy feed on credit and pay after harvest.

A startup there ran a billing and dues app for about 900 feed dealers. Founder Sowjanya Vegesna grew up keeping credit books at her father's feed shop. Developer Vamsi Kalidindi built the API.

A lending startup's app asked dealers for their billing password to read their dues. Sowjanya refused to allow it and Vamsi built an OAuth server in two weeks. He stored only the lender's base URL and checked that each redirect URI started with it. PKCE was optional and the lender's mobile app skipped it. One scope called `all` covered everything and consent was remembered forever.

In February dealers got a chat message about a ₹5 lakh loan limit. The link opened the real login domain. Its redirect URI began with the lender's host name and ended in a domain the attacker owned. Dealers who had approved before never saw a consent screen.

![A chat link with a look alike redirect URI passed the prefix check and skipped consent. The code reached the attacker and bought a token with no PKCE](../images/oauth-2-0/attack.png)

*Four small shortcuts added up to one large leak.*

With no client secret and no PKCE each code bought a token. The attacker downloaded 46 ledgers with farmer names and phone numbers and dues. Two weeks later farmers got messages in their dealers' names asking them to pay dues to a new UPI ID. Twenty three farmers paid ₹9.6 lakh before one called his dealer about a ₹61,000 payment.

Vamsi found 46 code exchanges from one IP address and none used the registered redirect URI. The access logs also held every code in plain text.

> 💡 **Step by Step**
> 
> - Redirect URIs were matched as exact strings and an unknown one got an error page.
> - PKCE with S256 became mandatory for every client.
> - Codes lived 60 seconds and worked once. A replayed code revoked every token issued from it.
> - The scope all was split into ledger and farmer and invoice scopes. The lender kept only ledger reads.
> - Saved consent stopped skipping the screen when scopes or redirect URIs changed.
> - Every token of the lender was revoked and a Connected apps page let dealers remove any app.
> - Access logs stopped recording code and token values.

By the next season 410 dealers had connected the lender's app with ledger access only.

---

## 10. Run an OAuth Flow in Node.js

This demo runs an authorization server and a ledger API in one file while the rest of the code plays the lending app. The dealer counts as signed in and approving. Section 1 uses the RFC 7636 example verifier and later logins make fresh random ones.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHash, randomBytes, timingSafeEqual } from "node:crypto";

const clock = { now: 1790000000 };
const REDIRECT = "https://app.creditbridge.example/callback";
const rand = () => randomBytes(32).toString("base64url");
const s256 = (verifier) => createHash("sha256").update(verifier).digest("base64url");
const sameText = (a, b) => timingSafeEqual(createHash("sha256").update(String(a)).digest(), createHash("sha256").update(String(b)).digest());

const clients = new Map([
  ["creditbridge-app", { type: "public", redirectUris: [REDIRECT], scopes: ["ledger:read", "farmers:read"] }],
  ["reminder-service", { type: "confidential", secret: "rs_demo_secret_9f4c", scopes: ["dues:read"] }],
  ["ledger-api", { type: "confidential", secret: "api_demo_secret_71b2", scopes: [] }],
]);
const sessions = new Map([["sid_demo", "dealer_0412"]]);
const codes = new Map();
const tokens = new Map();

const json = (res, status, body, headers = {}) => {
  res.writeHead(status, { "Content-Type": "application/json", "Cache-Control": "no-store", ...headers });
  res.end(JSON.stringify(body));
};
const readForm = async (req) => {
  let body = "";
  for await (const chunk of req) body += chunk;
  return new URLSearchParams(body);
};
const basicClient = (req) => {
  const match = /^Basic (\S+)$/.exec(req.headers.authorization ?? "");
  if (!match) return null;
  const [id, secret] = Buffer.from(match[1], "base64").toString().split(":");
  const client = clients.get(id);
  return client?.secret && sameText(client.secret, secret) ? id : null;
};
const issue = (sub, clientId, scope, fromCode) => {
  const token = rand();
  tokens.set(token, { sub, clientId, scope, exp: clock.now + 600, fromCode, active: true });
  return { access_token: token, token_type: "Bearer", expires_in: 600, scope };
};
const grantError = (res, text) => json(res, 400, { error: "invalid_grant", error_description: text });

const authServer = http.createServer(async (req, res) => {
  const url = new URL(req.url, "http://auth.local");
  if (url.pathname === "/authorize") {
    const q = url.searchParams;
    const client = clients.get(q.get("client_id"));
    if (!client?.redirectUris) return json(res, 400, { error: "invalid_client" });
    if (!client.redirectUris.includes(q.get("redirect_uri"))) return json(res, 400, { error: "invalid_request", error_description: "redirect_uri not registered" });
    const back = new URL(q.get("redirect_uri"));
    const send = (params) => {
      for (const [k, v] of Object.entries({ ...params, state: q.get("state") })) back.searchParams.set(k, v);
      res.writeHead(302, { Location: back.href });
      res.end();
    };
    const scope = q.get("scope") ?? "";
    if (q.get("response_type") !== "code") return send({ error: "unsupported_response_type" });
    if (!q.get("code_challenge")) return send({ error: "invalid_request", error_description: "code_challenge required" });
    if (q.get("code_challenge_method") !== "S256") return send({ error: "invalid_request", error_description: "only S256 allowed" });
    if (!scope.split(" ").every((s) => client.scopes.includes(s))) return send({ error: "invalid_scope" });
    const sub = sessions.get(/sid=(\S+)/.exec(req.headers.cookie ?? "")?.[1]);
    const code = rand();
    codes.set(code, { clientId: q.get("client_id"), redirectUri: q.get("redirect_uri"), challenge: q.get("code_challenge"), scope, sub, exp: clock.now + 60, used: false });
    return send({ code });
  }
  if (url.pathname === "/token" && req.method === "POST") {
    const form = await readForm(req);
    const grant = form.get("grant_type");
    if (grant === "authorization_code") {
      const code = form.get("code");
      const entry = codes.get(code);
      if (!entry) return grantError(res, "unknown code");
      if (entry.used) {
        for (const t of tokens.values()) if (t.fromCode === code) t.active = false;
        return grantError(res, "code already used");
      }
      if (clock.now > entry.exp) return grantError(res, "code expired");
      if (form.get("client_id") !== entry.clientId) return grantError(res, "client mismatch");
      if (form.get("redirect_uri") !== entry.redirectUri) return grantError(res, "redirect_uri mismatch");
      const verifier = form.get("code_verifier");
      if (!verifier) return grantError(res, "code_verifier missing");
      if (!sameText(s256(verifier), entry.challenge)) return grantError(res, "PKCE check failed");
      entry.used = true;
      return json(res, 200, issue(entry.sub, entry.clientId, entry.scope, code));
    }
    if (grant === "client_credentials") {
      const id = basicClient(req);
      if (!id) return json(res, 401, { error: "invalid_client" }, { "WWW-Authenticate": "Basic" });
      const scope = form.get("scope") ?? "";
      if (!scope.split(" ").every((s) => clients.get(id).scopes.includes(s))) return json(res, 400, { error: "invalid_scope" });
      return json(res, 200, issue(id, id, scope, null));
    }
    return json(res, 400, { error: "unsupported_grant_type" });
  }
  if (url.pathname === "/introspect" && req.method === "POST") {
    if (basicClient(req) !== "ledger-api") return json(res, 401, { error: "invalid_client" });
    const t = tokens.get((await readForm(req)).get("token"));
    if (!t || !t.active || clock.now >= t.exp) return json(res, 200, { active: false });
    return json(res, 200, { active: true, sub: t.sub, client_id: t.clientId, scope: t.scope, exp: t.exp });
  }
  json(res, 404, { error: "not_found" });
});

await new Promise((resolve) => authServer.listen(0, resolve));
const AUTH = `http://localhost:${authServer.address().port}`;
const basic = (id, secret) => `Basic ${Buffer.from(`${id}:${secret}`).toString("base64")}`;
const post = async (path, form, headers = {}) => {
  const res = await fetch(`${AUTH}${path}`, { method: "POST", headers: { "Content-Type": "application/x-www-form-urlencoded", ...headers }, body: new URLSearchParams(form) });
  return { status: res.status, body: await res.json() };
};
const introspect = async (token) => (await post("/introspect", { token }, { Authorization: basic("ledger-api", "api_demo_secret_71b2") })).body;

const routes = {
  "GET /ledger": ["ledger:read", (info) => ({ dealer: info.sub, farmers: 3, due: "₹2,84,500" })],
  "POST /invoices": ["invoices:write", () => ({ created: true })],
  "GET /dues/summary": ["dues:read", (info) => ({ caller: info.sub, dealers: 912, dueToday: 37 })],
};
const apiServer = http.createServer(async (req, res) => {
  const [need, handler] = routes[`${req.method} ${req.url}`] ?? [];
  if (!need) return json(res, 404, { error: "not_found" });
  const match = /^Bearer (\S+)$/.exec(req.headers.authorization ?? "");
  if (!match) return json(res, 401, {}, { "WWW-Authenticate": "Bearer" });
  const info = await introspect(match[1]);
  if (!info.active) return json(res, 401, {}, { "WWW-Authenticate": 'Bearer error="invalid_token"' });
  if (!info.scope.split(" ").includes(need)) return json(res, 403, {}, { "WWW-Authenticate": `Bearer error="insufficient_scope", scope="${need}"` });
  json(res, 200, handler(info));
});
await new Promise((resolve) => apiServer.listen(0, resolve));
const API = `http://localhost:${apiServer.address().port}`;

const callApi = async (method, path, token) => {
  const res = await fetch(`${API}${path}`, { method, headers: { Authorization: `Bearer ${token}` } });
  return res.status === 200 ? `200 ${await res.text()}` : `${res.status} ${res.headers.get("www-authenticate")}`;
};
const authorize = async (params) => {
  const res = await fetch(`${AUTH}/authorize?${new URLSearchParams(params)}`, { redirect: "manual", headers: { Cookie: "sid=sid_demo" } });
  if (res.status !== 302) return { status: res.status, body: await res.json() };
  return { status: 302, back: new URL(res.headers.get("location")) };
};
const startLogin = (pair, extra = {}) => {
  const state = rand();
  const params = { response_type: "code", client_id: "creditbridge-app", redirect_uri: REDIRECT, scope: "ledger:read", state, code_challenge: pair.challenge, code_challenge_method: "S256", ...extra };
  return { state, params };
};
const newPair = () => {
  const verifier = rand();
  return { verifier, challenge: s256(verifier) };
};
const exchange = (code, verifier) => post("/token", { grant_type: "authorization_code", code, redirect_uri: REDIRECT, client_id: "creditbridge-app", ...(verifier ? { code_verifier: verifier } : {}) });
const shortBody = (body) => JSON.stringify(body.access_token ? { ...body, access_token: `(${body.access_token.length} chars)` } : body);
const tokenLine = (r) => (r.status === 200 ? `200 ${shortBody(r.body)}` : `${r.status} ${r.body.error}${r.body.error_description ? `: ${r.body.error_description}` : ""}`);
const show = (label, text) => console.log(`${label.padEnd(32)}-> ${text}`);
const codeFrom = async (pair = newPair()) => {
  const { params } = startLogin(pair);
  const r = await authorize(params);
  return { pair, code: r.back.searchParams.get("code") };
};

console.log("1. The PKCE pair (fixed example from RFC 7636)");
const rfc = { verifier: "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk" };
rfc.challenge = s256(rfc.verifier);
console.log(`code_verifier  : ${rfc.verifier}`);
console.log(`code_challenge : ${rfc.challenge}`);
console.log(`same as the RFC: ${rfc.challenge === "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM"}`);
console.log("");

console.log("2. Authorization code flow with PKCE");
const login = startLogin(rfc);
console.log("Browser opens /authorize with");
for (const [k, v] of Object.entries(login.params)) console.log(`  ${k}=${k === "state" ? `(${v.length} random chars saved by the app)` : v}`);
const reply = await authorize(login.params);
const code = reply.back.searchParams.get("code");
console.log(`Auth server answers ${reply.status} to ${reply.back.origin}${reply.back.pathname}`);
console.log(`  code=(${code.length} chars) and state matches: ${reply.back.searchParams.get("state") === login.state}`);
const first = await exchange(code, rfc.verifier);
show("POST /token with the verifier", tokenLine(first));
const token = first.body.access_token;
show("GET /ledger", await callApi("GET", "/ledger", token));
show("POST /invoices", await callApi("POST", "/invoices", token));
console.log("");

console.log("3. A stolen code without the verifier");
const stolen = await codeFrom();
show("attacker sends the code alone", tokenLine(await exchange(stolen.code)));
show("attacker guesses a verifier", tokenLine(await exchange(stolen.code, rand())));
const real = await exchange(stolen.code, stolen.pair.verifier);
show("real app sends code + verifier", tokenLine(real));
show("same code sent a second time", tokenLine(await exchange(stolen.code, stolen.pair.verifier)));
show("token issued from that code", await callApi("GET", "/ledger", real.body.access_token));
console.log("");

console.log("4. Redirect URI checks");
const naive = (uri) => uri.startsWith("https://app.creditbridge.example");
for (const [label, uri] of [["registered URI", REDIRECT], ["look alike host", "https://app.creditbridge.example.dues-offer.example/callback"], ["extra path and query", `${REDIRECT}/../go?to=https://dues-offer.example`]]) {
  const r = await authorize(startLogin(newPair(), { redirect_uri: uri }).params);
  const exact = r.status === 302 ? `302 with a code` : `${r.status} ${r.body.error_description}`;
  show(`${label} (prefix)`, naive(uri) ? "passes" : "fails");
  show(`${label} (exact)`, exact);
}
console.log("");

console.log("5. Rules at /authorize and at the callback");
const errorOf = async (extra) => {
  const r = await authorize(startLogin(newPair(), extra).params);
  const desc = r.back.searchParams.get("error_description");
  return `302 error=${r.back.searchParams.get("error")}${desc ? ` (${desc})` : ""}`;
};
show("no code_challenge", await errorOf({ code_challenge: "" }));
show("code_challenge_method=plain", await errorOf({ code_challenge_method: "plain" }));
show("response_type=token", await errorOf({ response_type: "token" }));
show("scope=invoices:write", await errorOf({ scope: "invoices:write" }));
const saved = startLogin(newPair());
const forged = new URL(`${REDIRECT}?code=code_from_attacker_account&state=guessed`);
show("callback with a forged state", forged.searchParams.get("state") === saved.state ? "app accepts" : "app refuses: state mismatch");
console.log("");

console.log("6. Client credentials for service to service calls");
const svc = await post("/token", { grant_type: "client_credentials", scope: "dues:read" }, { Authorization: basic("reminder-service", "rs_demo_secret_9f4c") });
show("reminder-service asks for token", tokenLine(svc));
show("GET /dues/summary", await callApi("GET", "/dues/summary", svc.body.access_token));
show("wrong client secret", tokenLine(await post("/token", { grant_type: "client_credentials", scope: "dues:read" }, { Authorization: basic("reminder-service", "guess") })));
show("grant_type=password", tokenLine(await post("/token", { grant_type: "password", username: "dealer_0412", password: "secret" })));
console.log("");

console.log("7. Introspection and expiry");
show("introspect the live token", JSON.stringify(await introspect(token)));
const late = await codeFrom();
clock.now += 90;
show("code redeemed after 90 s", tokenLine(await exchange(late.code, late.pair.verifier)));
clock.now += 570;
show("GET /ledger 11 minutes later", await callApi("GET", "/ledger", token));
show("introspect it again", JSON.stringify(await introspect(token)));

authServer.close();
apiServer.close();
```

Save the file as oauth_flow.mjs and run `node oauth_flow.mjs` in a terminal.

```plaintext
1. The PKCE pair (fixed example from RFC 7636)
code_verifier  : dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk
code_challenge : E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM
same as the RFC: true

2. Authorization code flow with PKCE
Browser opens /authorize with
  response_type=code
  client_id=creditbridge-app
  redirect_uri=https://app.creditbridge.example/callback
  scope=ledger:read
  state=(43 random chars saved by the app)
  code_challenge=E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM
  code_challenge_method=S256
Auth server answers 302 to https://app.creditbridge.example/callback
  code=(43 chars) and state matches: true
POST /token with the verifier   -> 200 {"access_token":"(43 chars)","token_type":"Bearer","expires_in":600,"scope":"ledger:read"}
GET /ledger                     -> 200 {"dealer":"dealer_0412","farmers":3,"due":"₹2,84,500"}
POST /invoices                  -> 403 Bearer error="insufficient_scope", scope="invoices:write"

3. A stolen code without the verifier
attacker sends the code alone   -> 400 invalid_grant: code_verifier missing
attacker guesses a verifier     -> 400 invalid_grant: PKCE check failed
real app sends code + verifier  -> 200 {"access_token":"(43 chars)","token_type":"Bearer","expires_in":600,"scope":"ledger:read"}
same code sent a second time    -> 400 invalid_grant: code already used
token issued from that code     -> 401 Bearer error="invalid_token"

4. Redirect URI checks
registered URI (prefix)         -> passes
registered URI (exact)          -> 302 with a code
look alike host (prefix)        -> passes
look alike host (exact)         -> 400 redirect_uri not registered
extra path and query (prefix)   -> passes
extra path and query (exact)    -> 400 redirect_uri not registered

5. Rules at /authorize and at the callback
no code_challenge               -> 302 error=invalid_request (code_challenge required)
code_challenge_method=plain     -> 302 error=invalid_request (only S256 allowed)
response_type=token             -> 302 error=unsupported_response_type
scope=invoices:write            -> 302 error=invalid_scope
callback with a forged state    -> app refuses: state mismatch

6. Client credentials for service to service calls
reminder-service asks for token -> 200 {"access_token":"(43 chars)","token_type":"Bearer","expires_in":600,"scope":"dues:read"}
GET /dues/summary               -> 200 {"caller":"reminder-service","dealers":912,"dueToday":37}
wrong client secret             -> 401 invalid_client
grant_type=password             -> 400 unsupported_grant_type

7. Introspection and expiry
introspect the live token       -> {"active":true,"sub":"dealer_0412","client_id":"creditbridge-app","scope":"ledger:read","exp":1790000600}
code redeemed after 90 s        -> 400 invalid_grant: code expired
GET /ledger 11 minutes later    -> 401 Bearer error="invalid_token"
introspect it again             -> {"active":false}
```

Here is what each part of the code does.

1. **authServer.** Serves `/authorize` and `/token` and `/introspect`. It checks the redirect URI before any other check.
2. **The token endpoint.** Checks that the code is known and unused and fresh. Then it matches the client and redirect URI and hashes the verifier.
3. **apiServer.** Introspects each Bearer token and checks the scope each route needs.
4. **startLogin and exchange.** Play the lending app with a new state and verifier per login.
5. **The clock.** A fake clock keeps expiry results the same on every run.

Notice that a real code without its verifier got nothing. The replayed code also killed the token issued from it. The prefix check passed both bad redirect URIs and the exact check stopped them.

Try these changes yourself.

1. Remove the PKCE check from the token endpoint and watch the attacker get a token in section 3.
2. Let `reminder-service` ask for `ledger:read` and read the error it gets.
3. Swap the opaque token for a signed JWT from the last lesson so the API never calls `/introspect`.

---

## 11. Common Mistakes

Most OAuth breaches come from shortcuts and not from broken cryptography.

- Asking users for their password on another service.
- Matching redirect URIs by prefix or pattern.
- Skipping PKCE because the client also has a secret.
- Leaving state out or using one fixed value.
- Letting codes live for minutes or work twice.
- Logging full callback URLs so codes reach log tools.
- Shipping a client secret inside a mobile app or SPA.

---

## 12. Interview Questions

These come up whenever a round touches third party access.

| Question | Short Answer |
|---|---|
| What problem does OAuth 2.0 solve? | An app acts for a user at another service with limited rights and no shared password. |
| Name the four roles. | Resource owner and client and authorization server and resource server. |
| Why return a code and not the token? | The code crosses the browser. The token comes back on a direct call. |
| How does PKCE work? | The client sends a verifier hash first and the verifier later. A stolen code alone fails. |
| What does state protect against? | CSRF where a victim's browser finishes the attacker's login. |
| Which grant fits service to service calls? | Client credentials because no user is involved. |
| Why are implicit and password grants retired? | Implicit leaks tokens in URLs. Password hands credentials to the client. |
| Opaque token or JWT access token? | Opaque needs introspection but revokes at once. JWT is checked locally but lives until exp. |

---

## 13. Quick Revision

Here is the whole lesson in a few lines.

- OAuth gives an app limited delegated access without the user's password.
- The four roles are the data owner and the app and the authorization server and the API.
- Scopes limit a token and consent should ask for the fewest needed.
- PKCE with S256 protects the code exchange in every user facing app.
- state stops callback CSRF and redirect URIs must match exactly.
- Client credentials serve services and device code serves TVs and CLIs.
- The implicit grant and the password grant are retired in OAuth 2.1.

The next lesson **OpenID Connect** adds an ID token on top of OAuth so an app can also learn who the user is.
