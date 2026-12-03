# CSRF

*API Design › API Security*

Source: https://algorithmxlr8.io/api-design/csrf

Your user is logged in to your site in one tab. In another tab they open a harmless looking page. That page quietly submits a form to your API and the browser adds your session cookie as usual. Your server sees a valid session and does what the form asked. This is **Cross Site Request Forgery** or CSRF. The attacker never sees the cookie and only borrows the browser that holds it.

![A hidden form on dailyrates.example posts to arecatender.in with the grower's cookie and the server hands the payout to the attacker](../images/csrf/overview.png)

*The attacker borrows the browser and never touches the cookie.*

This lesson covers the attack and why only some credentials are at risk. It explains why CORS misses it and then builds the defences in layers. Login CSRF and JSON APIs that accept forms come next. A story from Sirsi shows one old GET link sending the money of 41 growers to a stranger. Then you will fire five requests at nine defences in Node.js.

---

## 1. Understanding the Words

These terms come up in every CSRF discussion.

- **CSRF:** A page on another site makes your user's browser send a request that changes data on your site.
- **Ambient credential:** Anything the browser attaches by itself such as a cookie or a saved Basic login.
- **Site:** The scheme plus the registered domain. `blog.arecatender.in` and `arecatender.in` are one site but two origins.
- **CSRF token:** A secret value the real page sends with each unsafe request.
- **Origin header:** The origin of the page that started a request. Page scripts cannot change it.
- **Fetch Metadata:** Headers like `Sec-Fetch-Site` that say whether a request came from your origin or your site or elsewhere.

> 💡 **Think of It Like This**
> 
> Think about a trading office whose office boy carries letters to the bank each afternoon. The manager knows his face and treats any letter he brings as the firm's own instruction.
> 
> One day a stranger outside the office asks him to drop off an envelope too. Inside is a letter asking the bank to pay ₹50,000 to the stranger. The manager sees the familiar face and pays.
> 
> The bank cannot stop trusting the office boy. So it asks for a code word inside genuine letters and checks which desk wrote each one.
> 
> **The office boy is the browser and his face is the session cookie. That stranger is the attacker's page. The code word is the CSRF token and checking the desk is the Origin check. An office boy who refuses envelopes from strangers is SameSite.**

---

## 2. How the Attack Works

CSRF needs a logged in victim and an endpoint that changes data. The attacker must also be able to guess every field.

Here is the classic attack page on the attacker's site.

```html
<body onload="document.forms[0].submit()">
  <h1>Today's arecanut rates</h1>
  <form action="https://arecatender.in/payout" method="POST" style="display:none">
    <input name="upi" value="quick77@fakebank">
  </form>
</body>
```

The browser sends this POST with the cookie whenever SameSite allows it. Attackers often hide the form in an invisible iframe. They never read the reply because the change already happened.

**A GET that changes data is the easiest target.** It needs no form at all.

```html
<img src="https://arecatender.in/payout/change?upi=quick77@fakebank" width="1" height="1">
<a href="https://arecatender.in/payout/change?upi=quick77@fakebank">See today's rates</a>
```

The image fires on page load. A link or redirect opens your site as a top level page and that slips past SameSite=Lax.

> **Golden Rule**
> 
> GET and HEAD must never change data. Every CSRF defence assumes it.

---

## 3. Why Bearer Tokens Are Not at Risk

CSRF works only because the browser adds the credential on its own. Take that away and the attacker has nothing to borrow.

- **Cookies and Other Ambient Credentials**: The browser attaches them no matter which page started the request. Saved Basic logins and client certificates and intranet IP allow lists work the same way.
- **Bearer Token in a Header**: Your own code adds the Authorization header. A page on another site can neither read the token nor make the browser add it. Mobile apps sit here too.

Two warnings apply. An API that also accepts the token from a cookie is a cookie API again. And a token kept in localStorage swaps CSRF for a worse risk from injected scripts.

---

## 4. Why CORS Misses It

A strict CORS policy does not stop CSRF for two reasons.

- **No preflight.** A form POST with a urlencoded or multipart or plain text body is a simple request. The browser sends it at once.
- **The reply is not needed.** CORS only decides whether a script may read the response. CSRF does its damage when the request runs.

![The form needs no preflight so it leaves at once with the cookie. The payout changes before CORS ever judges the reply](../images/csrf/cors-too-late.png)

*CORS guards reading while CSRF only needs writing.*

CORS does help with JSON. A cross origin call with a JSON body or a custom header needs a preflight. If your policy refuses that origin the real request never leaves the browser.

---

## 5. Defence One: SameSite Cookies and Their Gaps

SameSite tells the browser when to leave the cookie behind. It is the cheapest layer and every session cookie needs it.

![Lax and Strict keep the cookie off cross site form posts and fetches. Only Lax lets it ride a link from another site. Both send it with a form from a hacked subdomain](../images/csrf/samesite.png)

*Strict blocks a little more than Lax and costs some convenience.*

Lax is the usual choice and it has four gaps.

- **Top level GET.** Lax sends the cookie when another site links or redirects to you. Any GET that changes data is open.
- **Subdomains.** SameSite compares sites and not origins. A hacked blog subdomain counts as you.
- **No attribute.** Chrome treats the cookie as Lax yet lets it ride a top level POST for two minutes after it is stored. Older browsers send it everywhere.
- **SameSite=None.** Cookies shared between two sites or sent into embedded widgets get no help.

---

## 6. Defence Two: CSRF Tokens

A token is a secret the real page knows and other sites cannot see. The server refuses unsafe requests without it.

**Synchronizer token.** At login the server stores a random token in the session. The page gets it in a hidden field or meta tag and returns it in an `X-CSRF-Token` header. The server compares the two in constant time. Keep one token per session because a fresh one per request breaks the back button.

**Double submit cookie.** A stateless server puts the token in a readable cookie and the page copies it into a header. The server only checks that the two match.

**Why it must be signed.** Anyone who can write a cookie for your domain can plant a matching pair. A hacked subdomain does it with `Domain=arecatender.in` and this is called cookie tossing. So make the token an HMAC of the session id and a nonce and use the `__Host-` prefix.

```js
import { createHmac, randomBytes, timingSafeEqual } from "node:crypto";

const SECRET = process.env.CSRF_SECRET;
const mac = (sessionId, nonce) => createHmac("sha256", SECRET).update(`${sessionId}.${nonce}`).digest("hex");

export function issueCsrf(sessionId) {
  const nonce = randomBytes(16).toString("hex");
  return `${nonce}.${mac(sessionId, nonce)}`;
}

export function csrfOk(sessionId, cookieToken, headerToken) {
  if (!cookieToken || cookieToken !== headerToken) return false;
  const [nonce, sig = ""] = cookieToken.split(".");
  const want = mac(sessionId, nonce);
  return sig.length === want.length && timingSafeEqual(Buffer.from(sig), Buffer.from(want));
}
```

Send it as `Set-Cookie: __Host-csrf=...; Path=/; Secure; SameSite=Lax` without HttpOnly so the page can copy it.

![A synchronizer token sits in the session store. Any subdomain can plant an unsigned double submit pair. Signing ties the HMAC to the session id so a planted pair fails](../images/csrf/tokens.png)

*Signing ties the cookie to one session.*

---

## 7. Defence Three: Checking Where the Request Came From

The browser labels every request with where it came from. Page scripts cannot forge these labels.

| Check | How It Works | Watch Out For |
|---|---|---|
| Origin or Referer | Refuse unsafe requests whose Origin is not on your list | Refuse a null or missing value |
| Custom header or JSON only | Forms cannot send them and fetch must pass a preflight | Works only while CORS refuses other origins |
| Fetch Metadata | Allow only `same-origin` and `none` in `Sec-Fetch-Site` | Sent only over HTTPS so keep an Origin fallback |

One gate can run these checks in order.

```js
const SITE = "https://arecatender.in";
const SAFE = new Set(["GET", "HEAD", "OPTIONS"]);

export function csrfGate(req, res, next) {
  if (SAFE.has(req.method)) return next();
  const site = req.headers["sec-fetch-site"];
  if (site && site !== "same-origin" && site !== "none") return res.status(403).json({ error: "cross_site_request" });
  const referer = req.headers.referer ? new URL(req.headers.referer).origin : null;
  if ((req.headers.origin ?? referer) !== SITE) return res.status(403).json({ error: "bad_origin" });
  if (!csrfOk(req.sessionId, req.cookies["__Host-csrf"], req.get("x-csrf-token"))) return res.status(403).json({ error: "bad_csrf_token" });
  next();
}
```

![Safe methods reach a read only handler. Unsafe ones pass a Sec-Fetch-Site check and an Origin check and a token check or get 403](../images/csrf/layers.png)

*Each layer catches what the one before it misses.*

> **Golden Rule**
> 
> Layer your defences. Put SameSite on the cookie and run at least one server check on every unsafe method.

---

## 8. Login CSRF and Other Easy Misses

Some CSRF bugs hide in routes teams never check.

- **Login CSRF.** The attacker's page posts the attacker's own login to your site. Your user is now signed in as the attacker and any bank account they add lands there. SameSite cannot help because no cookie is needed. Check Origin on login or use a pre login token.
- **Logout CSRF.** An image pointing at `GET /logout` signs users out and can set up login CSRF. Make logout a POST behind the same checks.
- **JSON APIs that accept forms.** JSON endpoints are safe only because `application/json` triggers a preflight. Servers that also parse urlencoded bodies or read JSON out of `text/plain` let a plain form through. Answer 415 to any content type you never planned.

---

## 9. What Frameworks Do Out of the Box

Server rendered frameworks guard forms from day one. API frameworks usually expect Bearer tokens and add nothing.

| Framework | Out of the Box | Notes |
|---|---|---|
| Django | On through `CsrfViewMiddleware` | Token plus an Origin check |
| Rails | On in `ActionController::Base` | API mode leaves it out |
| Laravel | On for web routes | Sets `XSRF-TOKEN` for Axios and skips API routes |
| Spring Security | On for unsafe methods | Often disabled for APIs |
| Express | Nothing built in | The csurf package is deprecated |
| Go 1.25 net/http | `CrossOriginProtection` when you add it | Checks Sec-Fetch-Site with an Origin fallback |

The danger is disabling it for the API while the web app still uses cookies.

---

## 10. A Real Story: The Rates Link That Paid a Stranger

Sirsi in Uttara Kannada is one of the biggest arecanut markets in India. Growers from the Western Ghats sell dried nuts there by the quintal.

A startup there runs a tender portal where about 3,000 growers sell lots to 140 traders. Founder Shubha Bhagwat grew up on an areca garden and developer Keshav Hebbar built the API. Growers use phone browsers and each sale is paid the next morning to the UPI ID on their profile.

The cookie was SameSite=Lax and every POST carried a synchronizer token. But support staff had once asked for a one tap link to fix mistyped UPI IDs. It pointed at `GET /payout/change?upi=...` and the token middleware skipped GET.

One December evening a link to today's rates went round grower WhatsApp groups. The page showed real rates and then redirected to that old link with the attacker's UPI. Lax let the top level GET carry the cookie. In eight minutes 41 growers had a new payout UPI and the next morning ₹18.6 lakh went to the attacker.

![A rates link redirects growers to the old payout link. Lax lets that GET carry the cookie and the token check skips it so 41 payouts go astray](../images/csrf/story.png)

*Two layers looked solid and both skipped the same GET.*

The bank froze ₹11 lakh and Shubha paid the rest to growers from the company's reserve.

> 💡 **Step by Step**
> 
> - Keshav deleted the GET link and made UPI changes a POST with the token.
> - He audited every GET route and found two more that changed data.
> - He added a Fetch Metadata check with an Origin fallback.
> - A UPI change now needs an OTP and holds the next payout for 24 hours.
> - The blog left its subdomain because same site pages walk past SameSite.
> - A CI test fires a cross site form and link at every route.

The same trick came back the next season and changed nothing.

---

## 11. Watch the Attack and Every Defence in Node.js

This demo runs the tender API with node:http. A small function plays the browser and follows its real rules.

The code needs Node.js 18 or newer and uses no packages.

```js
import http from "node:http";
import { createHmac, timingSafeEqual } from "node:crypto";

const SITE = "https://arecatender.in";
const EVIL = "https://dailyrates.example";
const BLOG = "https://blog.arecatender.in";
const FORM = "application/x-www-form-urlencoded";
const SIMPLE_TYPES = [FORM, "multipart/form-data", "text/plain"];
const FRAUD = "quick77@fakebank";
const PINS = { G2207: "1180", G9001: "4417" };
const sessions = new Map();
const jar = [];
const flags = { defence: "none", getChanges: true, strictJson: false, loginOrigin: false };

const sign = (sid, nonce) => createHmac("sha256", "k4-server-secret").update(`${sid}.${nonce}`).digest("hex").slice(0, 16);
const same = (a, b) => typeof a === "string" && typeof b === "string" && a.length === b.length && timingSafeEqual(Buffer.from(a), Buffer.from(b));
const originOf = (url) => (url ? new URL(url).origin : undefined);

const cookiesOf = (header = "") => {
  const out = {};
  for (const part of header.split("; ").filter(Boolean)) {
    const [name, value] = part.split("=");
    out[name] ??= value;
  }
  return out;
};

const checks = {
  token: ({ s, sent }) => same(sent, s.csrf) || "bad_csrf_token",
  double: ({ cookies, sent }) => same(sent, cookies.csrf) || "bad_csrf_token",
  signed: ({ cookies, sent }) => {
    const [nonce, sig] = (cookies.csrf ?? "").split(".");
    return (same(sig, sign(cookies.sid, nonce)) && same(sent, cookies.csrf)) || "bad_csrf_token";
  },
  origin: ({ req }) => (req.headers.origin ?? originOf(req.headers.referer)) === SITE || "bad_origin",
  header: ({ req }) => "x-requested-with" in req.headers || "missing_header",
  fetchmeta: ({ req }) => ["same-origin", "none", undefined].includes(req.headers["sec-fetch-site"]) || "cross_site_request",
};

const server = http.createServer(async (req, res) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const reply = (status, data, extra = {}) => res.writeHead(status, { "content-type": "application/json", ...extra }).end(JSON.stringify(data));
  const url = new URL(req.url, SITE);
  if (req.method === "OPTIONS") {
    const ok = req.headers.origin === SITE;
    const allow = { "access-control-allow-origin": SITE, "access-control-allow-credentials": "true", "access-control-allow-headers": "content-type, x-csrf-token, x-requested-with" };
    return res.writeHead(204, ok ? allow : {}).end();
  }
  const type = (req.headers["content-type"] ?? "").split(";")[0];
  let body = {};
  try {
    body = JSON.parse(raw);
  } catch {
    body = Object.fromEntries(new URLSearchParams(raw));
  }
  if (req.method === "POST" && url.pathname === "/login") {
    if (flags.loginOrigin && req.headers.origin !== SITE) return reply(403, { error: "bad_origin" });
    if (PINS[body.user] !== body.pin) return reply(401, { error: "wrong_pin" });
    sessions.set(`s_${body.user}`, { user: body.user, upi: "not set", csrf: "t_new" });
    return reply(200, { user: body.user }, { "set-cookie": `sid=s_${body.user}; Path=/; Secure; HttpOnly; SameSite=Lax` });
  }
  const cookies = cookiesOf(req.headers.cookie);
  const s = sessions.get(cookies.sid);
  if (!s) return reply(401, { error: "login_required" });
  if (req.method === "GET" && url.pathname === "/me") return reply(200, { user: s.user, upi: s.upi, csrf: s.csrf });
  if (url.pathname === "/payout/change") {
    if (req.method !== "GET" || !flags.getChanges) return reply(405, { error: "use_post" });
    s.upi = url.searchParams.get("upi");
    return reply(200, { upi: s.upi });
  }
  if (req.method === "POST" && url.pathname === "/payout") {
    const verdict = checks[flags.defence]?.({ req, s, cookies, sent: req.headers["x-csrf-token"] ?? body._csrf }) ?? true;
    if (verdict !== true) return reply(403, { error: verdict });
    if (flags.strictJson && type !== "application/json") return reply(415, { error: "json_only" });
    s.upi = body.upi;
    return reply(200, { upi: s.upi });
  }
  reply(404, { error: "not_found" });
});

const send = (method, path, headers, body = "") =>
  new Promise((resolve, reject) => {
    const req = http.request({ port: server.address().port, method, path, headers }, (res) => {
      let data = "";
      res.on("data", (chunk) => (data += chunk));
      res.on("end", () => resolve({ status: res.statusCode, headers: res.headers, body: data }));
    });
    req.on("error", reject);
    req.end(body);
  });

const siteOf = (origin) => new URL(origin).hostname.split(".").slice(-2).join(".");
const relation = (page) => (page === SITE ? "same-origin" : siteOf(page) === siteOf(SITE) ? "same-site" : "cross-site");
const rides = (c, rel, nav, method) => rel !== "cross-site" || c.sameSite === "None" || (c.sameSite === "Lax" && nav && method === "GET");

async function browser(page, { kind, method = "GET", path, type, body = "", headers = {} }) {
  const rel = relation(page);
  const nav = kind !== "fetch";
  const h = { ...headers, ...(type ? { "content-type": type } : {}) };
  if (kind === "fetch" && rel !== "same-origin") {
    const custom = Object.keys(h).filter((name) => name !== "content-type" || !SIMPLE_TYPES.includes(h[name]));
    if (custom.length) {
      const pre = await send("OPTIONS", path, { origin: page, "access-control-request-method": method, "access-control-request-headers": custom.join(",") });
      if (pre.headers["access-control-allow-origin"] !== page) return { blocked: true };
    }
  }
  if (method !== "GET" || (kind === "fetch" && rel !== "same-origin")) h.origin = page;
  h["sec-fetch-site"] = rel;
  const riding = jar.filter((c) => path.startsWith(c.path) && rides(c, rel, nav, method)).sort((a, b) => b.path.length - a.path.length);
  if (riding.length) h.cookie = riding.map((c) => `${c.name}=${c.value}`).join("; ");
  const res = await send(method, path, h, body);
  for (const line of [res.headers["set-cookie"] ?? []].flat()) {
    const [pair, ...attrs] = line.split("; ");
    const [name, value] = pair.split("=");
    const sameSite = attrs.find((a) => a.startsWith("SameSite="))?.split("=")[1] ?? "Lax";
    jar.splice(0, jar.length, ...jar.filter((c) => c.name !== name), { name, value, path: "/", sameSite });
  }
  return res;
}

function reset(defence, sameSite) {
  Object.assign(flags, { defence, getChanges: true, strictJson: false, loginOrigin: false });
  sessions.clear();
  sessions.set("s_G2207", { user: "G2207", upi: "g2207@oksbi", csrf: "t_8Hq2" });
  const csrf = defence === "signed" ? `n41.${sign("s_G2207", "n41")}` : "d_51Kp";
  jar.splice(0, jar.length, { name: "sid", value: "s_G2207", path: "/", sameSite }, { name: "csrf", value: csrf, path: "/", sameSite });
}

const attacks = {
  real: async () => {
    const me = JSON.parse((await browser(SITE, { kind: "fetch", path: "/me" })).body);
    const token = flags.defence === "token" ? me.csrf : jar.find((c) => c.name === "csrf").value;
    const headers = { "x-csrf-token": token, "x-requested-with": "fetch" };
    return browser(SITE, { kind: "fetch", method: "POST", path: "/payout", type: "application/json", headers, body: JSON.stringify({ upi: "g2207.new@oksbi" }) });
  },
  form: () => browser(EVIL, { kind: "form", method: "POST", path: "/payout", type: FORM, body: `upi=${FRAUD}&_csrf=guess` }),
  link: () => browser(EVIL, { kind: "link", path: `/payout/change?upi=${FRAUD}` }),
  subdomain: () => {
    jar.unshift({ name: "csrf", value: "evil1", path: "/payout", sameSite: "None" });
    return browser(BLOG, { kind: "form", method: "POST", path: "/payout", type: FORM, body: `upi=${FRAUD}&_csrf=evil1` });
  },
  text: () => browser(EVIL, { kind: "fetch", method: "POST", path: "/payout", type: "text/plain", body: JSON.stringify({ upi: FRAUD }) }),
};

const rows = [
  ["no defence", "none", "None"],
  ["SameSite=Lax", "none", "Lax"],
  ["SameSite=Strict", "none", "Strict"],
  ["synchronizer token", "token", "None"],
  ["double submit", "double", "None"],
  ["signed double submit", "signed", "None"],
  ["Origin check", "origin", "None"],
  ["custom header", "header", "None"],
  ["Fetch Metadata", "fetchmeta", "None"],
];

await new Promise((resolve) => server.listen(0, resolve));

console.log(`HIT means the payout UPI of grower G2207 became ${FRAUD}`);
console.log("rows 4 to 9 keep SameSite=None so each server check stands alone\n");
console.log(["defence".padEnd(22), ...["real page", "evil form", "evil link", "subdomain", "text body"].map((s) => s.padEnd(11))].join("").trimEnd());
for (const [label, defence, sameSite] of rows) {
  let line = label.padEnd(22);
  for (const attack of Object.keys(attacks)) {
    reset(defence, sameSite);
    const res = await attacks[attack]();
    const hit = sessions.get("s_G2207").upi === FRAUD;
    line += (res.blocked ? "preflight" : hit ? "HIT" : String(res.status)).padEnd(11);
  }
  console.log(line.trimEnd());
}

console.log("\n== closing the gaps");
reset("none", "Lax");
flags.getChanges = false;
console.log(`evil link once the change needs POST    ${(await attacks.link()).status}`);
reset("none", "None");
flags.strictJson = true;
console.log(`text body once only JSON is accepted    ${(await attacks.text()).status}`);
reset("none", "None");
const json = await browser(EVIL, { kind: "fetch", method: "POST", path: "/payout", type: "application/json", body: JSON.stringify({ upi: FRAUD }) });
console.log(`JSON fetch from dailyrates.example      ${json.blocked ? "preflight refused so the POST never left" : json.status}`);

console.log("\n== login CSRF while the cookie is SameSite=Lax");
for (const check of [false, true]) {
  reset("none", "Lax");
  flags.loginOrigin = check;
  const res = await browser(EVIL, { kind: "form", method: "POST", path: "/login", type: FORM, body: "user=G9001&pin=4417" });
  const me = JSON.parse((await browser(SITE, { kind: "fetch", path: "/me" })).body);
  console.log(`${check ? "with" : "no"} Origin check on login`.padEnd(40) + `${res.status} and the browser is signed in as ${me.user}`);
}

server.close();
```

Save the file as csrf.mjs and run `node csrf.mjs` in a terminal.

```plaintext
HIT means the payout UPI of grower G2207 became quick77@fakebank
rows 4 to 9 keep SameSite=None so each server check stands alone

defence               real page  evil form  evil link  subdomain  text body
no defence            200        HIT        HIT        HIT        HIT
SameSite=Lax          200        401        HIT        HIT        401
SameSite=Strict       200        401        401        HIT        401
synchronizer token    200        403        HIT        403        403
double submit         200        403        HIT        HIT        403
signed double submit  200        403        HIT        403        403
Origin check          200        403        HIT        403        403
custom header         200        403        HIT        403        403
Fetch Metadata        200        403        HIT        403        403

== closing the gaps
evil link once the change needs POST    405
text body once only JSON is accepted    415
JSON fetch from dailyrates.example      preflight refused so the POST never left

== login CSRF while the cookie is SameSite=Lax
no Origin check on login                200 and the browser is signed in as G9001
with Origin check on login              403 and the browser is signed in as G2207
```

Here is what each part of the code does.

1. **checks.** Six server defences that guard only the POST route as real middleware does.
2. **The server.** Login and profile routes plus the old GET link and the POST. It reads JSON from any body unless `strictJson` is on.
3. **rides.** The SameSite rule for cross site requests.
4. **browser.** Sends any needed preflight and adds Origin and Sec-Fetch-Site and keeps cookies the reply sets.
5. **attacks.** The real page and four attacks where the subdomain first tosses its own `csrf` cookie.
6. **The last parts.** Close the gaps and run login CSRF.

Look at the evil link column. Only Strict stops it because every server check skips GET. The unsigned double submit falls to the subdomain while the signed one holds. The text body wins with no defence because the server read JSON from plain text. Login CSRF works even with Lax. The real page gets 200 in every row.

Try these changes yourself.

1. Combine SameSite=Lax with the synchronizer token in one row and see which column still shows HIT.
2. Send the evil form with `Origin: null` as a sandboxed frame would and confirm the Origin check refuses it.
3. Name the cookie `__Host-csrf` and teach the browser function that a subdomain cannot set it.

---

## 12. Common Mistakes

Most CSRF holes come from trusting one layer.

- Changing data on GET because a link was easy to share.
- Trusting SameSite=Lax alone and forgetting subdomains.
- Thinking a strict CORS policy stops form posts.
- Leaving the double submit cookie unsigned.
- Letting a JSON endpoint also parse forms or plain text.
- Leaving login and logout unguarded.

---

## 13. Interview Questions

CSRF questions test which credentials are at risk and why each defence works.

| Question | Short Answer |
|---|---|
| What is CSRF? | Another site makes a logged in browser send a state changing request that carries its cookies. |
| Why are Bearer token APIs safe from CSRF? | The browser never adds the token by itself. Only your own code puts it in the header. |
| Does CORS prevent CSRF? | No. Simple form posts skip the preflight and the attack never reads the reply. |
| Is SameSite=Lax enough? | No. Top level GETs and same site subdomains still carry the cookie. |
| Synchronizer token or double submit? | The synchronizer keeps the token in the session. Double submit is stateless and must be signed with the session id. |
| What is login CSRF? | The attacker signs the victim into the attacker's account to capture what they enter next. |
| How does Fetch Metadata help? | Sec-Fetch-Site says whether a request came from another site so the server can refuse it. |

---

## 14. Quick Revision

Here is the whole lesson in a few lines.

- CSRF borrows a logged in browser and never sees its cookies.
- Only ambient credentials are at risk while Bearer headers are not.
- Simple form posts skip the preflight so CORS gives no cover.
- SameSite is the first layer and it has gaps.
- Add a synchronizer token or signed double submit and check Origin or Sec-Fetch-Site.
- Guard login and logout and never change data on GET.

The next lesson **XSS** shows how a script injected into your own page can read tokens and walk past every CSRF defence.
