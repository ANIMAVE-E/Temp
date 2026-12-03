# Secure Cookie Flags

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/secure-cookie-flags

In **CSRF and SameSite Cookies** you controlled when a cookie joins a cross site request. That is one flag out of many. The rest decide who can read the cookie and where it travels and how long it lives.

![Flow of a cookie from the server header through browser checks to storage and matching requests](../images/secure-cookie-flags/overview.png)

*Every flag is a rule the browser enforces before and after it stores the cookie.*

This lesson walks through each part of a `Set-Cookie` header. It also covers the name prefixes and size costs and partitioned cookies. You finish with a Node script that audits cookies the way a browser would.

---

## 1. Understanding the Terms

Learn these words first.

- **Cookie attribute:** A rule written after the name and value that tells the browser how to treat the cookie.
- **Host only cookie:** A cookie with no `Domain` attribute. Only the exact host that set it gets it back.
- **Session cookie:** A cookie with no expiry. The browser drops it when the session ends.
- **Cookie prefix:** A special start to the cookie name like `__Host-` that makes the browser enforce strict rules.
- **Cookie tossing:** A sibling subdomain plants a cookie with the same name so your app reads the wrong value.

> 💡 **Think of It Like This**
> 
> Think of the dhobi who collects clothes from every flat in a housing society.
> 
> Each bundle carries a tag. One tag says hand it over only at the door and never through the gate grill. Another says give it to the owner and not to the children. A third names the flat number or the whole wing. A fourth says return it by Sunday.
> 
> **The bundle is the cookie and the tags are its flags.** A careless tag that says the whole wing lets any neighbour collect your shirts.

---

## 2. Anatomy of the Header

One header carries the name and value and then a list of attributes.

```plaintext
Set-Cookie: __Host-sid=a91f2c; Path=/; Secure; HttpOnly; SameSite=Lax; Max-Age=1800
Set-Cookie: theme=dark; Path=/; Secure; Max-Age=31536000
Set-Cookie: widget=w7; Path=/; Secure; SameSite=None; Partitioned
```

![Five cookie attributes with what each one controls in the browser](../images/secure-cookie-flags/anatomy.png)

*Each attribute narrows who sees the cookie or how long it lasts.*

`Secure` means the browser sends the cookie only over HTTPS. Without it a single plain HTTP request on cafe WiFi leaks the session. It is also required when you use `SameSite=None` and browsers reject the cookie otherwise.

`HttpOnly` hides the cookie from `document.cookie` and every other script API. An XSS bug can no longer copy the session value to another server. It can still send requests as the user from inside the page. So HttpOnly limits the damage and does not replace fixing XSS.

---

## 3. Domain and Path Scope

These two attributes decide which URLs get the cookie.

![How leaving out Domain or setting it to the parent site changes which hosts receive the cookie](../images/secure-cookie-flags/scope.png)

*Leaving out Domain is the safer choice.*

Leave out `Domain` and the cookie is host only. Set `Domain=busfare.example` and every subdomain receives it. That includes a staging box and a subdomain whose DNS points at a deleted bucket. One weak sibling exposes your session.

`Path` only filters which URLs get the cookie. It is not a security boundary. A page on `/blog` shares the origin with `/admin` and can open an iframe to read its cookies.

---

## 4. Lifetime of a Cookie

Decide how long each cookie should live.

- **Session cookie:** No `Expires` and no `Max-Age`. Restored sessions can keep it for days.
- **Max-Age:** Seconds from now. It wins over `Expires` when both are present.
- **Expires:** A fixed date that depends on the user clock.
- **Sensitive cookies:** Keep them short like 30 minutes with refresh on activity.

Short values limit theft. A theme preference can live for a year but an admin cookie should not.

---

## 5. Cookie Prefixes

Prefixes move rules from your server code into the browser.

![Rules the browser demands for the Secure prefix and the Host prefix cookie names](../images/secure-cookie-flags/prefixes.png)

*The browser rejects any prefixed cookie that breaks its rules.*

A name starting with `__Secure-` must carry `Secure`. A name starting with `__Host-` must carry `Secure` and `Path=/` and no `Domain`. That locks it to one host.

This stops cookie tossing. A sibling like `promo.busfare.example` can set `sid` for the parent domain and your app may read it first. It cannot set `__Host-sid` for your host because a Domain makes the browser drop it.

> **Golden Rule**
> 
> Golden Rule: Name the session cookie with the Host prefix and give it Secure and HttpOnly with a short lifetime.

---

## 6. Size and Third Party Cookies

Cookies cost bytes on every request.

- **Size limits:** About 4 KB per cookie and a cap per domain. Extra cookies are silently dropped.
- **Sent everywhere:** Each image and script and font request on that host carries every matching cookie.
- **Cookieless assets:** Serve static files from a separate domain or a CDN host so they carry none.
- **Partitioned:** The CHIPS attribute keys a third party cookie by the top level site. A chat widget keeps a separate jar on each embedding site.
- **No secrets:** Never put tokens or phone numbers or emails in a readable cookie. Store an opaque id and keep the data on the server.

Check all of this in the DevTools Application tab where each flag is a column.

---

## 7. A Real Story: The Bus Ticket App

A small bus ticket startup in Bongaigaon in lower Assam sells seats on routes to Guwahati and Siliguri.

Frontend lead Moushumi Swargiary owned the booking app. Developer Hiren Basumatary built the login. Kongkona Pathak ran security reviews.

> 💡 **Step by Step**
> 
> - A rider said she was signed in as a stranger after opening a festival offer link.
> - Kongkona found the session set with `Domain=busfare.example` and an old promo subdomain still live.
> - That promo page had tossed its own `sid` cookie that the app read first.
> - Hiren renamed the session to `__Host-sid` with `Secure` and `HttpOnly` and a 30 minute lifetime.
> - Moushumi moved bus photos to a cookieless CDN host and removed the promo subdomain.

![Three cookie findings at the Bongaigaon bus ticket app with what was found and what changed](../images/secure-cookie-flags/story.png)

*Three flag changes fixed the session and made images lighter.*

---

## 8. Auditing Cookies in Node

This Node.js 18 script uses no packages. It parses headers and checks them like a browser. Then it shows which cookies scripts can read and which travel with each request.

```js
const RESPONSE_URL = "https://app.busfare.example/login";

const headers = [
  "__Host-sid=a91f2c; Path=/; Secure; HttpOnly; SameSite=Lax; Max-Age=1800",
  "sid=a91f2c; Domain=busfare.example; Path=/",
  "__Host-pref=dark; Domain=busfare.example; Path=/; Secure",
  "__Host-csrf=k3p9; Path=/api; Secure",
  "__Secure-cart=c22; Path=/checkout",
  "track=t1; Path=/; SameSite=None",
  "widget=w7; Path=/; Secure; SameSite=None; Partitioned",
  "theme=dark; Path=/; Secure; Max-Age=31536000",
];

function parse(header) {
  const [pair, ...attrs] = header.split(";").map((s) => s.trim());
  const eq = pair.indexOf("=");
  const cookie = { name: pair.slice(0, eq), value: pair.slice(eq + 1), secure: false, httpOnly: false, partitioned: false };
  for (const a of attrs) {
    const [k, v] = a.split("=");
    const key = k.toLowerCase();
    if (key === "secure") cookie.secure = true;
    else if (key === "httponly") cookie.httpOnly = true;
    else if (key === "partitioned") cookie.partitioned = true;
    else if (key === "domain") cookie.domain = v.replace(/^\./, "").toLowerCase();
    else if (key === "path") cookie.path = v;
    else if (key === "samesite") cookie.sameSite = v;
    else if (key === "max-age") cookie.maxAge = Number(v);
  }
  return cookie;
}

function domainMatch(host, domain) {
  return host === domain || host.endsWith("." + domain);
}

function pathMatch(reqPath, cookiePath) {
  if (reqPath === cookiePath) return true;
  if (!reqPath.startsWith(cookiePath)) return false;
  return cookiePath.endsWith("/") || reqPath[cookiePath.length] === "/";
}

function validate(c, url) {
  const { protocol, hostname, pathname } = new URL(url);
  if (c.domain && !domainMatch(hostname, c.domain)) return "Domain does not match host";
  if (c.secure && protocol !== "https:") return "Secure set over http";
  if (c.name.startsWith("__Secure-") && !c.secure) return "Secure prefix without Secure";
  if (c.name.startsWith("__Host-")) {
    if (!c.secure) return "Host prefix without Secure";
    if (c.domain) return "Host prefix with Domain";
    if (c.path !== "/") return "Host prefix without Path=/";
  }
  if (c.sameSite === "None" && !c.secure) return "SameSite=None without Secure";
  c.host = c.domain || hostname;
  c.hostOnly = !c.domain;
  c.path = c.path || pathname.slice(0, pathname.lastIndexOf("/") + 1) || "/";
  return null;
}

function advice(c) {
  const tips = [];
  if (!c.secure) tips.push("add Secure");
  if (!c.httpOnly && /sid|session/.test(c.name)) tips.push("add HttpOnly");
  if (!c.hostOnly) tips.push("drop Domain");
  if (/sid/.test(c.name) && !c.name.startsWith("__Host-")) tips.push("use __Host- prefix");
  if (c.maxAge > 86400 * 30) tips.push("long lifetime, fine only for prefs");
  if (c.partitioned) tips.push("partitioned per top site");
  return tips.length ? tips.join(", ") : "ok";
}

const jar = [];
console.log("SET-COOKIE AUDIT for " + RESPONSE_URL);
console.log("cookie".padEnd(15) + "result".padEnd(40) + "JS can read".padEnd(13) + "advice");
for (const h of headers) {
  const c = parse(h);
  const error = validate(c, RESPONSE_URL);
  if (error) {
    console.log(c.name.padEnd(15) + ("REJECTED: " + error).padEnd(40) + "-".padEnd(13) + "fix the attributes");
    continue;
  }
  jar.push(c);
  const scope = c.hostOnly ? "stored host only" : "stored for *." + c.domain;
  console.log(c.name.padEnd(15) + scope.padEnd(40) + (c.httpOnly ? "no" : "yes").padEnd(13) + advice(c));
}

const docCookie = jar.filter((c) => !c.httpOnly).map((c) => `${c.name}=${c.value}`).join("; ");
console.log("");
console.log("document.cookie on app page: " + docCookie);

const requests = [
  "https://app.busfare.example/",
  "https://app.busfare.example/checkout/pay",
  "http://app.busfare.example/",
  "https://promo.busfare.example/offer",
  "https://app.busfare.example/img/bus.png",
  "https://static.busfarecdn.example/img/bus.png",
];

console.log("");
console.log("COOKIES SENT PER REQUEST");
for (const r of requests) {
  const { protocol, hostname, pathname } = new URL(r);
  const sent = jar.filter((c) => {
    if (c.secure && protocol !== "https:") return false;
    if (c.hostOnly ? hostname !== c.host : !domainMatch(hostname, c.host)) return false;
    return pathMatch(pathname, c.path);
  });
  const header = sent.map((c) => `${c.name}=${c.value}`).join("; ");
  console.log(r.padEnd(46) + (header || "(no cookies)") + ` [${header.length} bytes]`);
}

const TOSS_URL = "https://promo.busfare.example/offer";
console.log("");
console.log("COOKIE TOSSING from " + TOSS_URL);
for (const h of ["sid=evil; Domain=busfare.example; Path=/; Secure", "__Host-sid=evil; Domain=busfare.example; Path=/; Secure"]) {
  const c = parse(h);
  const error = validate(c, TOSS_URL);
  const result = error ? "REJECTED: " + error : "accepted and reaches app.busfare.example";
  console.log(c.name.padEnd(15) + result);
}
```

Save it as cookies.mjs and run `node cookies.mjs` to see this output.

```plaintext
SET-COOKIE AUDIT for https://app.busfare.example/login
cookie         result                                  JS can read  advice
__Host-sid     stored host only                        no           ok
sid            stored for *.busfare.example            yes          add Secure, add HttpOnly, drop Domain, use __Host- prefix
__Host-pref    REJECTED: Host prefix with Domain       -            fix the attributes
__Host-csrf    REJECTED: Host prefix without Path=/    -            fix the attributes
__Secure-cart  REJECTED: Secure prefix without Secure  -            fix the attributes
track          REJECTED: SameSite=None without Secure  -            fix the attributes
widget         stored host only                        yes          partitioned per top site
theme          stored host only                        yes          long lifetime, fine only for prefs

document.cookie on app page: sid=a91f2c; widget=w7; theme=dark

COOKIES SENT PER REQUEST
https://app.busfare.example/                  __Host-sid=a91f2c; sid=a91f2c; widget=w7; theme=dark [52 bytes]
https://app.busfare.example/checkout/pay      __Host-sid=a91f2c; sid=a91f2c; widget=w7; theme=dark [52 bytes]
http://app.busfare.example/                   sid=a91f2c [10 bytes]
https://promo.busfare.example/offer           sid=a91f2c [10 bytes]
https://app.busfare.example/img/bus.png       __Host-sid=a91f2c; sid=a91f2c; widget=w7; theme=dark [52 bytes]
https://static.busfarecdn.example/img/bus.png (no cookies) [0 bytes]

COOKIE TOSSING from https://promo.busfare.example/offer
sid            accepted and reaches app.busfare.example
__Host-sid     REJECTED: Host prefix with Domain
```

Four cookies are rejected outright. The old `sid` leaks to plain HTTP and to the promo host. Images on the cookieless domain carry zero bytes and the tossed `__Host-sid` is refused.

---

## 9. Common Mistakes

These show up in most cookie reviews.

- **Setting Domain by habit.** It shares the session with every subdomain you own.
- **Forgetting HttpOnly on the session.** Any XSS can then copy it.
- **Trusting Path for isolation.** Pages on one origin can read each other.
- **Year long session cookies.** A stolen value stays useful for months.
- **Data in readable cookies.** Anyone can see and edit it.

---

## 10. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| What does HttpOnly protect against? | Scripts reading the value so XSS cannot steal it. XSS can still act as the user. |
| Why avoid the Domain attribute on a session? | It sends the cookie to every subdomain so one weak host exposes it. |
| What does the Host prefix enforce? | Secure and a root path and no Domain so the cookie stays on one host. |
| Is Path a security boundary? | No because pages on the same origin can read each other. |
| Why serve images from another domain? | So asset requests do not carry kilobytes of cookies each time. |

---

## 11. Quick Revision

Here is the lesson in a few lines.

- Secure keeps cookies off plain HTTP and is required with SameSite None.
- HttpOnly hides the cookie from scripts but does not stop XSS actions.
- No Domain means host only and that is the safer choice.
- Path filters URLs and gives no isolation.
- Keep sensitive cookies short lived.
- Host prefix cookies are locked to one host and resist tossing.
- Keep assets cookieless and secrets out of readable cookies.

Later lessons **Storing Tokens on the Client** and **Session Handling in SPAs** build on these flags. The next lesson is **Clickjacking and iframe Sandboxing**.
