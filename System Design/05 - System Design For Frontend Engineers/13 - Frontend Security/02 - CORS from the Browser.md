# CORS from the Browser

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/cors-from-the-browser

In **Same Origin Policy** you saw that a page can send a request to another origin but cannot read the answer. Your React app on one origin calls an API on another and reads the JSON. The server makes that possible with a set of response headers called CORS. The browser is the one that checks them.

![Four parties in a cross origin call and the part each plays in CORS](../images/cors-from-the-browser/overview.png)

*The server writes the rules and only the browser enforces them.*

This lesson covers simple requests and preflights and how credentials change the rules. It then shows the risky server setups and how to read CORS errors. It ends with fixes for dev and prod and a Node demo that plays the browser.

---

## 1. Understanding the Terms

Keep these words handy for the rest of the lesson.

- **CORS:** Cross Origin Resource Sharing. A server tells the browser which other origins may read its responses.
- **Simple request:** A GET or HEAD or POST with a form or plain text body and no custom headers.
- **Preflight:** An `OPTIONS` request the browser sends first to ask if the real call is allowed.
- **Credentials:** Cookies and HTTP auth that ride along once `credentials: "include"` is on the call.
- **Opaque response:** A response the script holds but cannot read at all.

> 💡 **Think of It Like This**
> 
> Picture the dismissal bell at a primary school.
> 
> Parents give the office a list of people who may pick up their child. The watchman at the gate checks every adult against that list. An uncle not on the list waits outside even though the child is right there.
> 
> **The parents are the server and the list is the CORS headers. The watchman is the browser.** The list only works at that gate. Someone who meets the child at the tuition centre never sees the watchman. That is curl talking to your API.

---

## 2. CORS Relaxes SOP and Nothing More

CORS is an opt in that lets chosen origins read.

The browser adds an `Origin` header to every cross origin call. The server replies with `Access-Control-Allow-Origin` naming who may read. If it matches the page the script gets the body. CORS never stops anyone from calling your API. Curl and Postman and other servers skip it. So your API still needs real auth on every route.

> **Golden Rule**
> 
> Golden Rule: CORS protects your users inside a browser. It does not protect your API. Auth and rate limits do that.

---

## 3. Simple Requests and Preflights

The browser picks one of two paths before sending.

A simple request goes out at once and the browser checks the allow origin header on the reply. Anything else needs a preflight. That covers PUT and DELETE and PATCH and a JSON content type. It also covers custom headers like `Authorization`. Most API calls send JSON with a token so most get a preflight.

![How the browser decides between a simple request and a preflight and then checks the response](../images/cors-from-the-browser/flow.png)

*A failed preflight means the real request never leaves the browser.*

The preflight carries `Access-Control-Request-Method` and `Access-Control-Request-Headers`. The server answers with `Access-Control-Allow-Methods` and `Access-Control-Allow-Headers`. It also sends `Access-Control-Max-Age` so the browser caches the answer and skips later preflights.

![What the browser asks in a preflight and what the server must answer for each](../images/cors-from-the-browser/preflight.png)

*Each question in the preflight needs a matching answer.*

---

## 4. Credentials and Exposed Headers

Cookies make the rules stricter.

By default `fetch` sends no cookies across origins. With `credentials: "include"` the server must also send `Access-Control-Allow-Credentials: true`. The allow origin header must then be the exact origin and the `*` wildcard is rejected. When the server echoes the origin it must add `Vary: Origin`. A CDN would otherwise cache one origin header and serve it to everyone.

| Header | Job |
|---|---|
| `Access-Control-Allow-Origin` | Names the one origin that may read or `*` for public data |
| `Access-Control-Allow-Credentials` | Allows reading when cookies were sent |
| `Vary: Origin` | Keeps caches apart for each origin |
| `Access-Control-Expose-Headers` | Lets the script read custom response headers |
| `Access-Control-Max-Age` | Caches the preflight answer in seconds |

Without the expose header a script can read only a few safe response headers. A header like `X-Total-Count` reads as empty.

---

## 5. Dangerous Setups

Most CORS bugs come from a server trying to be helpful.

![Four risky server setups for CORS and what an attacker gains from each](../images/cors-from-the-browser/danger.png)

*Every one of these lets the wrong site read real user data.*

The worst one copies any `Origin` back with credentials on. Any site can then read the data of your logged in users. Trusting `null` is just as bad because any sandboxed frame sends it. A check like `origin.endsWith("example.in")` also lets `evilexample.in` through. Compare against a fixed list of full origins.

---

## 6. Reading CORS Errors and Fixing Them

The browser hides the details from your code on purpose.

Your script only sees `TypeError: Failed to fetch`. The real reason sits in the DevTools console and the request row in the network panel. Often the server returned 200 and the browser threw the body away. In dev a proxy in your dev server sends API calls through your own origin. In prod a reverse proxy can serve the app and API from one origin. If not then fix the headers on the API.

Setting `mode: "no-cors"` is not a fix. It gives an opaque response with status 0 and an empty body that you cannot read.

---

## 7. A Real Story: The Tea Auction App

A tea auction software team in Golaghat in Assam runs a bidding portal for estates and buyers.

Frontend lead Nilutpal Bordoloi owned the portal. Developer Chayanika Tamuli built a new buyer app on its own subdomain and backend engineer Debajit Chetia ran the bids API.

> 💡 **Step by Step**
> 
> - Chayanika shipped the buyer app and every bid call failed with a TypeError.
> - Nilutpal opened the console and saw that `Authorization` was missing from the allowed headers in the preflight.
> - Debajit added it and set a max age of ten minutes.
> - A rushed patch had echoed any origin with credentials. A security audit showed any site could read live bids.
> - Debajit replaced it with an exact match against two full origins.
> - Some buyers then got the wrong origin header from the CDN. Adding `Vary: Origin` fixed it.

![Three CORS problems at the Golaghat tea portal with what broke and what the team changed](../images/cors-from-the-browser/story.png)

*Every fix made the server more exact about who may read.*

---

## 8. Playing the Browser in Node

This Node.js 18 script uses no packages. It decides if a preflight is needed and checks the preflight and the real response like a browser would.

```js
const SIMPLE_METHODS = ["GET", "HEAD", "POST"];
const SIMPLE_TYPES = ["application/x-www-form-urlencoded", "multipart/form-data", "text/plain"];
const SAFE_HEADERS = ["accept", "accept-language", "content-language", "content-type"];

function needsPreflight(req) {
  if (!SIMPLE_METHODS.includes(req.method)) return "method " + req.method;
  const custom = req.headers.filter((h) => !SAFE_HEADERS.includes(h.toLowerCase()));
  if (custom.length) return "header " + custom.join(" ");
  if (req.contentType && !SIMPLE_TYPES.includes(req.contentType)) return "content type " + req.contentType;
  return "";
}

const buggyMatch = (origin, allowed) => allowed.some((a) => origin.endsWith(a.replace("https://", "")));
const exactMatch = (origin, allowed) => allowed.includes(origin);

function serverHeaders(req, policy, preflight) {
  const ok = policy.match(req.origin, policy.origins);
  const h = {};
  if (ok) {
    h.allowOrigin = policy.star ? "*" : req.origin;
    if (!policy.star) h.vary = "Origin";
    if (policy.credentials) h.allowCredentials = "true";
    if (preflight) {
      h.allowMethods = policy.methods.join(" ");
      h.allowHeaders = policy.headers.join(" ");
      h.maxAge = String(policy.maxAge);
    }
  }
  return h;
}

function checkOrigin(req, h) {
  if (!h.allowOrigin) return "no Access-Control-Allow-Origin header";
  if (req.credentials && h.allowOrigin === "*") return "wildcard origin not allowed with credentials";
  if (h.allowOrigin !== "*" && h.allowOrigin !== req.origin) return "origin " + h.allowOrigin + " does not match";
  if (req.credentials && h.allowCredentials !== "true") return "Access-Control-Allow-Credentials is not true";
  return "";
}

function browser(req, policy) {
  const lines = [];
  const reason = needsPreflight(req);
  if (reason) {
    lines.push("  preflight OPTIONS because of " + reason);
    const pre = serverHeaders(req, policy, true);
    const err = checkOrigin(req, pre);
    if (err) return [...lines, "  BLOCKED at preflight: " + err];
    if (!SIMPLE_METHODS.includes(req.method) && !pre.allowMethods.split(" ").includes(req.method)) {
      return [...lines, "  BLOCKED at preflight: method " + req.method + " not in Allow-Methods"];
    }
    const missing = req.headers.filter((x) => !SAFE_HEADERS.includes(x.toLowerCase()) && !pre.allowHeaders.toLowerCase().split(" ").includes(x.toLowerCase()));
    if (missing.length) return [...lines, "  BLOCKED at preflight: header " + missing.join(" ") + " not in Allow-Headers"];
    lines.push("  preflight passed and cached for " + pre.maxAge + " seconds");
  } else {
    lines.push("  simple request sent directly");
  }
  const res = serverHeaders(req, policy, false);
  const err = checkOrigin(req, res);
  if (err) return [...lines, "  server answered 200 but JS gets TypeError: " + err];
  return [...lines, "  ALLOWED and JS can read the body" + (res.vary ? " with Vary Origin" : "")];
}

const base = {
  origins: ["https://shop.example.in"],
  methods: ["GET", "POST", "PUT"],
  headers: ["Authorization", "Content-Type"],
  credentials: true,
  star: false,
  maxAge: 600,
  match: exactMatch,
};

const cases = [
  ["simple GET from the shop", { origin: "https://shop.example.in", method: "GET", headers: [], credentials: false }, base],
  ["JSON POST with a token", { origin: "https://shop.example.in", method: "POST", headers: ["Authorization"], contentType: "application/json", credentials: true }, base],
  ["DELETE not in the list", { origin: "https://shop.example.in", method: "DELETE", headers: [], credentials: true }, base],
  ["custom header not allowed", { origin: "https://shop.example.in", method: "GET", headers: ["X-Trace-Id"], credentials: false }, base],
  ["star with credentials", { origin: "https://shop.example.in", method: "GET", headers: [], credentials: true }, { ...base, star: true }],
  ["evil origin with buggy endsWith", { origin: "https://evilexample.in", method: "GET", headers: [], credentials: true }, { ...base, origins: ["https://example.in"], match: buggyMatch }],
  ["evil origin with exact match", { origin: "https://evilexample.in", method: "GET", headers: [], credentials: true }, { ...base, origins: ["https://example.in"] }],
  ["null origin from a sandbox", { origin: "null", method: "GET", headers: [], credentials: false }, base],
];

for (const [name, req, policy] of cases) {
  console.log(name + " (" + req.origin + " " + req.method + ")");
  for (const line of browser(req, policy)) console.log(line);
}
```

Save it as cors.mjs and run `node cors.mjs` to see this output.

```plaintext
simple GET from the shop (https://shop.example.in GET)
  simple request sent directly
  ALLOWED and JS can read the body with Vary Origin
JSON POST with a token (https://shop.example.in POST)
  preflight OPTIONS because of header Authorization
  preflight passed and cached for 600 seconds
  ALLOWED and JS can read the body with Vary Origin
DELETE not in the list (https://shop.example.in DELETE)
  preflight OPTIONS because of method DELETE
  BLOCKED at preflight: method DELETE not in Allow-Methods
custom header not allowed (https://shop.example.in GET)
  preflight OPTIONS because of header X-Trace-Id
  BLOCKED at preflight: header X-Trace-Id not in Allow-Headers
star with credentials (https://shop.example.in GET)
  simple request sent directly
  server answered 200 but JS gets TypeError: wildcard origin not allowed with credentials
evil origin with buggy endsWith (https://evilexample.in GET)
  simple request sent directly
  ALLOWED and JS can read the body with Vary Origin
evil origin with exact match (https://evilexample.in GET)
  simple request sent directly
  server answered 200 but JS gets TypeError: no Access-Control-Allow-Origin header
null origin from a sandbox (null GET)
  simple request sent directly
  server answered 200 but JS gets TypeError: no Access-Control-Allow-Origin header
```

The JSON call with a token needs a preflight and passes. The wildcard fails once credentials are on. The buggy suffix check lets the evil origin read while the exact match blocks it.

---

## 9. Common Mistakes

These show up in many code reviews.

- **Treating CORS as API security.** Curl ignores it so auth is still needed.
- **Using the wildcard with cookies.** The browser rejects it.
- **Forgetting Vary on echoed origins.** Caches then mix up users.
- **Reaching for no cors mode.** The response becomes unreadable.
- **Matching origins by suffix or loose regex.** Lookalike domains slip through.

---

## 10. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| Who enforces CORS? | The browser using headers the server sends. |
| When is a preflight sent? | For methods beyond GET HEAD and POST or JSON or custom headers. |
| Why can the wildcard not go with credentials? | Any site could then read user data with cookies attached. |
| Why add Vary Origin? | So caches keep a separate copy for each origin. |
| How do you fix CORS in dev? | Proxy API calls through the dev server origin. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- CORS lets a server relax SOP for chosen origins.
- Only browsers enforce it so it is not API auth.
- Simple requests go out and the reply is checked.
- JSON and custom headers and other methods need a preflight.
- Credentials need the exact origin and the allow credentials header.
- Echoed origins need Vary and an exact match list.
- JS sees only a TypeError while DevTools shows the reason.

The next lesson is **XSS and Sanitization**.
