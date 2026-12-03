# PKCE Auth Flow in SPAs

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/pkce-auth-flow-in-spas

**Session Handling in SPAs** assumed the app already had its first tokens. Most SPAs get them through a redirect to a login server and that redirect happens in plain sight.

![The SPA keeps a secret verifier and sends only its hash then proves the secret when it trades the code](../images/pkce-auth-flow-in-spas/overview.png)

*The secret never travels until the final exchange.*

This lesson explains why SPAs need PKCE and walks the flow step by step. A Node script then runs the exchange with a right and a wrong verifier.

---

## 1. Understanding the Terms

Learn these words first.

- **Public client:** An app whose code users can read so it cannot keep a client secret.
- **Authorization code:** A short lived one time value the server sends back after login.
- **PKCE:** Proof Key for Code Exchange. It binds the code to the app that started the login.
- **Code verifier:** A random string of 43 to 128 characters that only the app knows.
- **Code challenge:** The base64url SHA256 hash of the verifier sent with method S256.
- **State:** A random value that ties the callback to the login this tab started.
- **Nonce:** A random value the server copies into the OpenID Connect ID token.

> 💡 **Think of It Like This**
> 
> Picture a watch repair shop near the bus stand. You hand over your watch and the owner asks you to whisper a secret word. He writes a scrambled form of it on the repair slip.
> 
> A stranger may pick up your slip from the counter. He cannot say the word behind that scramble so the owner keeps the watch.
> 
> **The slip is the authorization code and the word is the verifier.** Your scramble is the challenge.

---

## 2. Why SPAs Are Public Clients

Anything shipped to the browser is readable by anyone.

A server app can hold a `client_secret` and send it when it trades a code. An SPA bundle sits on every laptop so any secret inside it can be read by anyone. The server needs another way to know who started the login.

The old implicit flow put the access token straight into the URL fragment. That token sat in browser history and leaked through referrers and extensions. The OAuth 2.0 Security Best Current Practice deprecates it and OAuth 2.1 removes it.

![Implicit flow compared with code flow plus PKCE across four rows](../images/pkce-auth-flow-in-spas/implicit.png)

*Only a useless one time code ever touches the URL.*

---

## 3. The Flow Step by Step

Each step has one job and skipping any of them opens a hole.

![Browser steps beside auth server steps from verifier creation to token issue](../images/pkce-auth-flow-in-spas/steps.png)

*The browser proves at the end what it promised at the start.*

The app makes a random `code_verifier` and a random `state`. It hashes the verifier into a `code_challenge` and keeps both values in sessionStorage for the round trip.

```js
export async function startLogin() {
  const bytes = crypto.getRandomValues(new Uint8Array(32));
  const verifier = toBase64Url(bytes);
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(verifier));
  const challenge = toBase64Url(new Uint8Array(digest));
  const state = toBase64Url(crypto.getRandomValues(new Uint8Array(16)));
  sessionStorage.setItem("pkce", JSON.stringify({ verifier, state }));
  const params = new URLSearchParams({
    response_type: "code",
    client_id: "fake-spa-client-01",
    redirect_uri: "https://app.example.in/callback",
    scope: "openid profile",
    state,
    code_challenge: challenge,
    code_challenge_method: "S256",
  });
  location.assign("https://auth.example.in/authorize?" + params);
}

function toBase64Url(bytes) {
  return btoa(String.fromCharCode(...bytes)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}
```

The user logs in and consents. The server then redirects to the registered `redirect_uri` with `code` and `state` in the query. The app checks the state first. A mismatch means someone forged the callback to log the victim into the wrong account. That is CSRF on the login itself.

```js
export async function finishLogin() {
  const query = new URLSearchParams(location.search);
  const saved = JSON.parse(sessionStorage.getItem("pkce") || "{}");
  sessionStorage.removeItem("pkce");
  history.replaceState(null, "", "/callback");
  if (!saved.state || query.get("state") !== saved.state) throw new Error("state mismatch");
  const res = await fetch("https://auth.example.in/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "authorization_code",
      code: query.get("code"),
      redirect_uri: "https://app.example.in/callback",
      client_id: "fake-spa-client-01",
      code_verifier: saved.verifier,
    }),
  });
  if (!res.ok) throw new Error("token exchange failed");
  return res.json();
}
```

The server hashes the posted verifier and compares it with the stored challenge. It issues tokens only on a match. The code works once and expires within a minute or so.

---

## 4. Why a Stolen Code Is Useless

PKCE assumes the code can leak and makes the leak harmless.

![An attacker posts a copied code without the verifier and the server returns invalid grant](../images/pkce-auth-flow-in-spas/stolen.png)

*The attacker has the slip but not the word.*

Codes leak through proxy logs and history and lookalike apps on phones. A hash cannot be reversed into the verifier. The verifier travels only in the final POST body to the token endpoint.

> **Golden Rule**
> 
> Golden Rule: Always use S256. The plain method sends the verifier itself as the challenge and protects nothing.

---

## 5. Redirect URI and Nonce

PKCE does not replace the other checks around the redirect.

- **Exact redirect URI.** Register the full callback and let the server compare it character by character. **Open Redirects** showed how prefix matching sends codes to an attacker.
- **Nonce for ID tokens.** Reject any ID token that does not echo your random `nonce`.
- **Short storage.** Keep verifier and state in sessionStorage and delete them in the callback.
- **Clean URL.** Replace the callback URL so the code does not stay in history.

---

## 6. Where the Tokens Go and Which Library

The flow ends with tokens and they still need a safe home.

**Storing Tokens on the Client** made the case for a BFF. In the BFF variant the server runs this flow as a confidential client with a real secret plus PKCE. The browser gets only an HttpOnly cookie. With no server keep the access token in memory.

A full page redirect works everywhere. A popup keeps app state but needs the origin checks from **postMessage Security** and often gets blocked. Do not hand roll the flow. Use `oidc-client-ts` or the `Auth0 SPA SDK` in browsers and `AppAuth` for native apps.

---

## 7. A Real Story: The Clinic Booking Login

A small company in Sitapur in Uttar Pradesh builds a booking web app for small clinics and their patients.

Frontend lead Mukund Agnihotri owned login. Developer Vaishnavi Kanaujia maintained the auth module. Prakhar Pattanaik ran the security review.

> 💡 **Step by Step**
> 
> - Prakhar found access tokens in the browser history of a reception desk PC.
> - The app used the implicit flow so every login put a token in the URL fragment.
> - Vaishnavi moved to code flow with PKCE and S256 through a tested library.
> - Prakhar saw the redirect URI was matched by prefix and the team registered one exact URI.
> - Mukund moved the verifier to sessionStorage and deleted it after the callback.

![Three login findings at the Sitapur clinic booking app with what was found and what changed](../images/pkce-auth-flow-in-spas/story.png)

*Each fix closed one gap in the redirect flow.*

---

## 8. Running the PKCE Exchange in Node

This Node.js 18 script uses only `node:crypto`. It uses a fixed sample verifier from the PKCE spec so the output stays stable. Real verifiers must come from a secure random source.

```js
import { createHash } from "node:crypto";

const sampleVerifier = "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk";
const sampleState = "st-9f2c41";

function challengeFor(verifier) {
  return createHash("sha256").update(verifier).digest("base64url");
}

function buildAuthorizeUrl(challenge, state) {
  const params = new URLSearchParams({
    response_type: "code",
    client_id: "fake-spa-client-01",
    redirect_uri: "https://app.example.in/callback",
    scope: "openid profile",
    state,
    code_challenge: challenge,
    code_challenge_method: "S256",
  });
  return "https://auth.example.in/authorize?" + params.toString();
}

const authServer = {
  codes: new Map(),
  issueCode(challenge) {
    const code = "code-" + challenge.slice(0, 8);
    this.codes.set(code, { challenge, used: false });
    return code;
  },
  redeem(code, verifier) {
    const entry = this.codes.get(code);
    if (!entry || entry.used) return { error: "invalid_grant", reason: "unknown or used code" };
    if (challengeFor(verifier) !== entry.challenge) return { error: "invalid_grant", reason: "verifier does not match challenge" };
    entry.used = true;
    return { access_token: "at-demo-" + code.slice(5), token_type: "Bearer", expires_in: 600 };
  },
};

function handleCallback(query, saved, verifier) {
  if (query.get("state") !== saved.state) return { rejected: "state mismatch so no token call was made" };
  return authServer.redeem(query.get("code"), verifier);
}

console.log("Step 1 verifier length:", sampleVerifier.length);
const challenge = challengeFor(sampleVerifier);
console.log("Step 2 S256 challenge:", challenge);
console.log("Step 2 padding present:", challenge.includes("="));

const saved = { state: sampleState, verifier: sampleVerifier };
const url = buildAuthorizeUrl(challenge, saved.state);
console.log("Step 3 authorize URL:");
console.log(url);

const code = authServer.issueCode(challenge);
console.log("Step 4 server issued code:", code);

const goodQuery = new URLSearchParams({ code, state: sampleState });
console.log("Step 5 wrong verifier:", JSON.stringify(handleCallback(goodQuery, saved, "attacker-guess-without-the-real-verifier-0000")));
console.log("Step 6 right verifier:", JSON.stringify(handleCallback(goodQuery, saved, saved.verifier)));
console.log("Step 7 same code again:", JSON.stringify(handleCallback(goodQuery, saved, saved.verifier)));

const forgedQuery = new URLSearchParams({ code, state: "st-forged" });
console.log("Step 8 wrong state:", JSON.stringify(handleCallback(forgedQuery, saved, saved.verifier)));
```

Save it as pkce.mjs and run `node pkce.mjs` to see this output.

```plaintext
Step 1 verifier length: 43
Step 2 S256 challenge: E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM
Step 2 padding present: false
Step 3 authorize URL:
https://auth.example.in/authorize?response_type=code&client_id=fake-spa-client-01&redirect_uri=https%3A%2F%2Fapp.example.in%2Fcallback&scope=openid+profile&state=st-9f2c41&code_challenge=E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM&code_challenge_method=S256
Step 4 server issued code: code-E9Melhoa
Step 5 wrong verifier: {"error":"invalid_grant","reason":"verifier does not match challenge"}
Step 6 right verifier: {"access_token":"at-demo-E9Melhoa","token_type":"Bearer","expires_in":600}
Step 7 same code again: {"error":"invalid_grant","reason":"unknown or used code"}
Step 8 wrong state: {"rejected":"state mismatch so no token call was made"}
```

The challenge has no padding. A copied code with a guessed verifier failed and the real verifier got a token. Replaying the used code failed. The forged state never reached the token call.

---

## 9. Common Mistakes

These show up in most login reviews.

- **Still using the implicit flow.** Tokens end up in history and logs.
- **Using the plain method.** The challenge then equals the verifier.
- **Skipping the state check.** PKCE alone does not stop login CSRF in every setup.
- **Keeping the verifier in localStorage.** It should live for one round trip only.
- **Shipping a client secret in the bundle.** Everyone can read it.

---

## 10. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| Why can an SPA not use a client secret? | Its code is public so any secret inside it is readable. |
| Why was the implicit flow deprecated? | Tokens in the URL fragment leak through history and logs. |
| How does PKCE stop a stolen code? | The server needs the verifier whose hash matches the challenge. |
| What does state protect against? | Forged callbacks that cause CSRF on the login flow. |
| What is the nonce for? | It binds the ID token to this login and blocks replay. |
| What does the BFF variant change? | The server does the exchange and the browser gets only a cookie. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- SPAs are public clients and cannot hold secrets.
- The implicit flow is deprecated and OAuth 2.1 drops it.
- Send an S256 challenge first and the verifier only at the token endpoint.
- Check state on the callback and nonce in the ID token.
- Register one exact redirect URI.
- Keep verifier and state in sessionStorage for one round trip.
- Prefer a BFF and else keep tokens in memory.

PKCE removes the need for a client secret in the browser. The next lesson is **Secrets That Must Never Ship to the Client**.
