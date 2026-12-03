# CSRF and SameSite Cookies

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/csrf-and-samesite-cookies

In **Same Origin Policy** you saw that any page may send a request to another origin. Cross site request forgery abuses that gap. The browser attaches your cookies and the server cannot tell who started the request.

![Flow of a forged request from another site that carries the user session cookie to the shop](../images/csrf-and-samesite-cookies/overview.png)

*The attacker never sees the reply but the action still happens.*

This lesson covers the attack and the `SameSite` attribute. It also covers the other layers a real app adds and how an SPA sends its token.

---

## 1. Understanding the Terms

Keep these words straight.

- **CSRF:** A page on another site makes your browser send a state changing request to a site where you are signed in.
- **State changing request:** Any request that moves money or edits data or changes settings.
- **SameSite:** A cookie attribute that decides if the cookie rides along on cross site requests.
- **CSRF token:** A secret value tied to the session that a forged request cannot know.

> 💡 **Think of It Like This**
> 
> Picture a family with a monthly account at the flour mill at the end of their lane.
> 
> The owner knows their son by face and bills the family for whatever the boy asks. One evening a stranger gives the boy a tin and asks him to order ten kilos ground. The owner sees a familiar face and bills the family.
> 
> **The boy is the browser and his face is the cookie.** SameSite is the owner asking if the boy came straight from home. A CSRF token is a slip with a number only the family writes.

---

## 2. How the Attack Works

The classic version needs no bug in your frontend code.

A signed in user opens a prize page on another site. It holds a hidden form aimed at the shop email route and submits it on load. Here is a harmless example.

```html
<form id="f" method="POST" action="https://app.shop.example/account/email">
  <input type="hidden" name="email" value="someone@example.com">
</form>
<script>document.getElementById("f").submit();</script>
```

The browser sends the POST with the shop session cookie. A valid session means the email changes. The prize page never sees the response and does not need to.

This only works with cookie sessions. A bearer token that your own script puts in an `Authorization` header is never added by the browser on its own. Such tokens have other risks since any XSS can read them.

---

## 3. The SameSite Attribute

SameSite tells the browser when a cookie may join a cross site request.

![The three SameSite values and the missing attribute with when each cookie is sent](../images/csrf-and-samesite-cookies/modes.png)

*Lax is the browser default and covers most apps.*

`Strict` never sends the cookie on a cross site request. Even a top level link from an email app arrives signed out. Users clicking a link in an email see a login page.

`Lax` sends the cookie only on top level GET navigations from other sites. Cross site posts and iframes and fetch calls go without it. Modern browsers apply Lax to cookies that have no attribute.

`None` sends the cookie everywhere and requires `Secure`. Use it only for real third party embeds like a chat widget on a partner page.

```plaintext
Set-Cookie: sid=9c1e77; Path=/; Secure; HttpOnly; SameSite=Lax
Set-Cookie: widget=a41f; Path=/; Secure; SameSite=None
```

---

## 4. What Same Site Really Means

SameSite compares sites and not origins.

![Pairs of URLs showing which ones count as same site and which count as cross site](../images/csrf-and-samesite-cookies/site.png)

*Two subdomains under one registrable domain are the same site.*

A site is the scheme plus the registrable domain such as `https://shop.example`. So `blog.shop.example` and `app.shop.example` are the same site. A post from the blog to the app carries the cookie in every mode. If one subdomain hosts user content then SameSite gives you nothing there. Plain HTTP and HTTPS on one domain now count as different sites.

> **Golden Rule**
> 
> Golden Rule: SameSite is a strong first layer. It is never the only layer for money or account changes.

---

## 5. Defence Layers on the Server

Stack a few cheap checks.

![Layers a state changing request passes through from SameSite to a fresh sign in](../images/csrf-and-samesite-cookies/layers.png)

*Each layer catches a case the one before it misses.*

- **Never change state on GET.** Lax lets GET links through on purpose.
- **Check fetch metadata.** Reject a POST whose `Sec-Fetch-Site` is `cross-site`. Fall back to the `Origin` header and an allow list of your own origins.
- **Synchronizer token.** The server stores a random token in the session and compares it on every write.
- **Double submit cookie.** The server signs a token with the session id and puts it in a cookie. The client copies it into a header and the server checks the signature.
- **Sign in again.** Ask for a password or OTP before payouts and email changes.

---

## 6. Tokens in an SPA

The app reads the token once and adds it to every write.

The server puts the token in a meta tag or a readable cookie and the app copies it into an `X-CSRF-Token` header. Another site cannot set custom headers on a form post or read your page to learn the token.

```js
const token = document.querySelector('meta[name="csrf-token"]').content;

export async function changeEmail(email) {
  const res = await fetch("/account/email", {
    method: "POST",
    credentials: "same-origin",
    headers: { "Content-Type": "application/json", "X-CSRF-Token": token },
    body: JSON.stringify({ email }),
  });
  if (!res.ok) throw new Error("Email change failed");
  return res.json();
}
```

Do not forget **login CSRF**. Another site posts its own username and password to your login form. The victim lands in the attacker account and saves card details there. Put a token on the login form and check the `Origin` header too.

---

## 7. A Real Story: The Gold Loan Portal

A small gold loan firm in Machilipatnam on the Andhra coast runs a customer portal.

Frontend lead Varalakshmi Tummala owned the portal. Developer Sudheer Vemuri built the account pages. Vijetha Kantamneni handled security.

> 💡 **Step by Step**
> 
> - A customer said her payout email changed while she browsed a festival offers page.
> - Vijetha found the session cookie set to `SameSite=None` for an old gold rate widget.
> - Sudheer saw that the email route accepted a plain form post with no token.
> - Varalakshmi moved the session to `Lax` and gave the widget its own cookie.
> - Sudheer added a token header and an `Origin` allow list on every write.
> - Payout account edits now ask for an OTP.

![Three CSRF findings at the Machilipatnam gold loan portal with what was found and what changed](../images/csrf-and-samesite-cookies/story.png)

*Three small changes closed the hole without breaking the widget.*

---

## 8. Simulating Cookies and Checks in Node

This Node.js 18 script uses no packages. It plays a cookie jar and two servers. The naive one trusts the cookie alone and the checked one adds fetch metadata and a token.

```js
const APP = "https://app.shop.example";
const SESSION_TOKEN = "tok-7f3a";
const ALLOWED_ORIGINS = [APP];

function siteOf(url) {
  const { protocol, hostname } = new URL(url);
  return `${protocol}//${hostname.split(".").slice(-2).join(".")}`;
}

function fetchSite(from, to) {
  if (new URL(from).origin === new URL(to).origin) return "same-origin";
  return siteOf(from) === siteOf(to) ? "same-site" : "cross-site";
}

function cookieSent(sameSite, req) {
  const site = fetchSite(req.from, APP);
  if (site !== "cross-site") return true;
  if (sameSite === "Strict") return false;
  if (sameSite === "Lax") return req.kind === "top level link" && req.method === "GET";
  return true;
}

function readOnly(hasCookie) {
  return hasCookie ? "page shown, no change" : "login page shown";
}

function naiveServer(req, hasCookie) {
  if (req.method === "GET") return readOnly(hasCookie);
  return hasCookie ? "ACCEPTED" : "blocked: no session";
}

function checkedServer(req, hasCookie) {
  if (req.method === "GET") return readOnly(hasCookie);
  if (!hasCookie) return "blocked: no session";
  const site = fetchSite(req.from, APP);
  if (site === "cross-site") return "blocked: Sec-Fetch-Site cross-site";
  if (!ALLOWED_ORIGINS.includes(new URL(req.from).origin)) return `blocked: Origin ${new URL(req.from).origin} not allowed`;
  if (req.token !== SESSION_TOKEN) return "blocked: CSRF token missing";
  return "ACCEPTED";
}

const scenarios = [
  { name: "same site fetch POST", from: "https://app.shop.example/cart", method: "POST", kind: "fetch", token: SESSION_TOKEN },
  { name: "cross site top level GET link", from: "https://mail.example/inbox", method: "GET", kind: "top level link" },
  { name: "cross site form POST", from: "https://prize.example/win", method: "POST", kind: "form" },
  { name: "cross site iframe GET", from: "https://widget.example/embed", method: "GET", kind: "iframe" },
  { name: "subdomain to subdomain POST", from: "https://blog.shop.example/post", method: "POST", kind: "form" },
];

for (const s of scenarios) {
  console.log(`${s.name} (from ${new URL(s.from).origin}, ${fetchSite(s.from, APP)})`);
  for (const mode of ["Strict", "Lax", "None"]) {
    const sent = cookieSent(mode, s);
    const cookie = sent ? "sent" : "not sent";
    console.log(`  ${mode.padEnd(6)} cookie ${cookie.padEnd(8)} | naive: ${naiveServer(s, sent).padEnd(21)} | checked: ${checkedServer(s, sent)}`);
  }
}
```

Save it as csrf.mjs and run `node csrf.mjs` to see this output.

```plaintext
same site fetch POST (from https://app.shop.example, same-origin)
  Strict cookie sent     | naive: ACCEPTED              | checked: ACCEPTED
  Lax    cookie sent     | naive: ACCEPTED              | checked: ACCEPTED
  None   cookie sent     | naive: ACCEPTED              | checked: ACCEPTED
cross site top level GET link (from https://mail.example, cross-site)
  Strict cookie not sent | naive: login page shown      | checked: login page shown
  Lax    cookie sent     | naive: page shown, no change | checked: page shown, no change
  None   cookie sent     | naive: page shown, no change | checked: page shown, no change
cross site form POST (from https://prize.example, cross-site)
  Strict cookie not sent | naive: blocked: no session   | checked: blocked: no session
  Lax    cookie not sent | naive: blocked: no session   | checked: blocked: no session
  None   cookie sent     | naive: ACCEPTED              | checked: blocked: Sec-Fetch-Site cross-site
cross site iframe GET (from https://widget.example, cross-site)
  Strict cookie not sent | naive: login page shown      | checked: login page shown
  Lax    cookie not sent | naive: login page shown      | checked: login page shown
  None   cookie sent     | naive: page shown, no change | checked: page shown, no change
subdomain to subdomain POST (from https://blog.shop.example, same-site)
  Strict cookie sent     | naive: ACCEPTED              | checked: blocked: Origin https://blog.shop.example not allowed
  Lax    cookie sent     | naive: ACCEPTED              | checked: blocked: Origin https://blog.shop.example not allowed
  None   cookie sent     | naive: ACCEPTED              | checked: blocked: Origin https://blog.shop.example not allowed
```

With `None` the naive server accepts the cross site form post. The subdomain post carries the cookie in all three modes and only the `Origin` check stops it.

---

## 9. Common Mistakes

These turn up in most CSRF reviews.

- **Writes on GET routes.** A link in an email is enough to trigger them.
- **SameSite None on the session.** Usually left over from one old embed.
- **Trusting every subdomain.** SameSite treats them all as one site.
- **Tokens only on some forms.** One forgotten route is all an attacker needs.

---

## 10. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| Why can another site trigger an action on yours? | The browser attaches your cookies to any request it sends. |
| Do bearer tokens in headers suffer CSRF? | No because the browser never adds them on its own. XSS can still steal them. |
| Strict or Lax for a session cookie? | Lax for most apps because Strict signs users out on links from email. |
| Why does SameSite not stop subdomain attacks? | Subdomains under one registrable domain count as the same site. |
| How does an SPA send its token? | It reads it from a meta tag or cookie and sends it in a custom header. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- CSRF makes the browser send your cookies with a forged request.
- The attacker sees no response but the action happens.
- Lax is the default and blocks cross site posts and iframes.
- Strict also blocks links and None needs Secure.
- Same site means scheme plus registrable domain.
- Add fetch metadata checks and tokens and fresh sign in.
- Never change state on GET and protect the login form.

The next lesson is **Secure Cookie Flags**. It covers `Secure` and `HttpOnly` and prefixes like `__Host-`.
