# Security Headers for Frontends

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/security-headers-for-frontends

In **Content Security Policy** you limited which scripts may run. A few more response headers switch on browser guards that your HTML cannot request. They force HTTPS and hide private URLs.

![Five common security headers with the browser protection each one switches on](../images/security-headers-for-frontends/overview.png)

*Each header is one line on the response and one guard in the browser.*

This lesson covers the headers worth sending today and the ones to drop. It also shows where to set them and how to check them with a small Node grader.

---

## 1. Understanding the Terms

These words come up in every header review.

- **Response header:** A name and value the server sends before the body. The browser reads it before it renders anything.
- **HSTS:** A header that tells the browser to use only HTTPS for your site for a set time.
- **MIME sniffing:** The browser guessing a file type from its bytes instead of trusting the declared type.
- **Referer:** The request header that tells another site which page sent the visitor.
- **Browsing context group:** A set of windows that can hold references to each other such as a page and its popup.

> 💡 **Think of It Like This**
> 
> Picture a bank branch with a locker room in a small town.
> 
> Every morning the manager hands the guard a short slip. It says lockers open only through the main door and phones stay outside.
> 
> **The lockers are your HTML and the slip is the set of headers.** Nothing kept inside a locker can give orders to the guard. Only the slip from the manager can.

---

## 2. HSTS and the Preload Trap

The first visit over plain HTTP is the weak moment on public Wi Fi.

![Flow of HSTS from the first secure visit to local upgrades of plain links](../images/security-headers-for-frontends/hsts.png)

*After one secure visit the browser upgrades every later request on its own.*

Send `Strict-Transport-Security` with `max-age` of at least one year. Add `includeSubDomains` when every subdomain serves HTTPS. The `preload` flag lets you join a list built into browsers.

Preload is slow to undo. Removal takes months. If one old subdomain still runs plain HTTP it simply stops loading for everyone. Move every subdomain to HTTPS first and then preload.

---

## 3. Type Sniffing and Referrer Policy

Two small headers close two quiet leaks.

Without `X-Content-Type-Options: nosniff` a browser may run an uploaded text file as script because its bytes look like code. With it the browser trusts the declared type. Scripts and styles with the wrong type are refused. This only works when the server sends the correct `Content-Type` for every file.

`Referrer-Policy` decides how much of your URL travels to other sites. `strict-origin-when-cross-origin` is a good starting value. Other sites see only your origin while your own pages see the full path. Use `no-referrer` on pages whose URL holds a token like a password reset link. Otherwise that token can leak to every image host and analytics script the page loads.

| Policy value | What another site sees |
|---|---|
| `unsafe-url` | The full URL with path and query |
| `strict-origin-when-cross-origin` | Only the origin and nothing on a downgrade to HTTP |
| `same-origin` | Nothing at all |
| `no-referrer` | Nothing even for your own pages |

---

## 4. Permissions Policy

This header turns off powerful browser features for the page and its iframes.

`Permissions-Policy: camera=(), microphone=(), geolocation=()` blocks those features everywhere on the page. An empty list means no origin may use them. A feature you need can name its origins like `payment=(self)`. An iframe still needs an `allow` attribute to receive a feature.

```plaintext
Strict-Transport-Security: max-age=63072000; includeSubDomains
X-Content-Type-Options: nosniff
Referrer-Policy: strict-origin-when-cross-origin
Permissions-Policy: camera=(), microphone=(), geolocation=(), payment=(self)
Cross-Origin-Opener-Policy: same-origin
```

> **Golden Rule**
> 
> Golden Rule: Keep every powerful feature switched off. Turn one on only for the exact origin that needs it.

---

## 5. Opener and Embedder Policies

These headers control how your window relates to windows from other sites.

![COOP and COEP and CORP with what each header does and what they enable together](../images/security-headers-for-frontends/isolation.png)

*COOP and COEP together give the page cross origin isolation.*

A popup you open gets `window.opener` and can send your tab to a fake login page. This is called tabnabbing. `Cross-Origin-Opener-Policy: same-origin` puts your page in its own group so cross origin windows lose that handle. For plain links add `rel="noopener"`.

```html
<a href="https://partner.example/offer" target="_blank" rel="noopener noreferrer">See the offer</a>
```

`Cross-Origin-Embedder-Policy` makes every embedded resource opt in. `Cross-Origin-Resource-Policy` is how a resource opts in or refuses. With COOP and COEP both set the page becomes cross origin isolated. Only then do `SharedArrayBuffer` and precise timers turn on.

```plaintext
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: require-corp
Cross-Origin-Resource-Policy: same-origin
```

Framing is a separate job. `X-Frame-Options` and the CSP rule `frame-ancestors` come in a later lesson on clickjacking.

---

## 6. Headers to Drop

Some headers from older guides now do harm or nothing.

- **X XSS Protection:** The old filter could be abused to hide parts of a page. Send `X-XSS-Protection: 0` or leave it out.
- **Expect CT:** Certificate checks are now built into browsers. Drop `Expect-CT`.
- **Powered by:** `X-Powered-By` only tells attackers your framework. Remove it.

---

## 7. Where to Set Them

Headers live wherever the response is made.

![Setting headers at the CDN edge compared with setting them in the app server](../images/security-headers-for-frontends/where.png)

*Static sites set headers at the edge while dynamic routes often need the app server.*

Many static hosts read a rules file like this one. A path rule can add or override headers for one route.

```plaintext
/*
  Strict-Transport-Security: max-age=63072000; includeSubDomains
  X-Content-Type-Options: nosniff
  Referrer-Policy: strict-origin-when-cross-origin
  Permissions-Policy: camera=(), microphone=(), geolocation=()

/account/reset/*
  Referrer-Policy: no-referrer

/checkout/*
  Cross-Origin-Opener-Policy: same-origin-allow-popups
```

Check with the DevTools network panel or a quick `curl` call. Mozilla Observatory and similar scanners give a graded report.

```bash
curl -sI https://shop.example/ | grep -iE "strict-transport|nosniff|referrer|permissions|cross-origin"
```

---

## 8. A Real Story: The Saree Shop Scan

A small online store in Pudukkottai in Tamil Nadu sells Chettinad cotton sarees across India.

Frontend lead Thenmozhi Palaniappan owned the storefront. Developer Vairavan Meyyappan built the account and checkout pages. Sivagami Kathiresan handled security.

> 💡 **Step by Step**
> 
> - A free scanner gave the site an F before the Pongal sale.
> - Sivagami found reset links with a token in the URL. The token reached the analytics host through the Referer header.
> - Vairavan added a `no-referrer` rule for the reset pages and kept the safe default elsewhere.
> - Thenmozhi wanted to preload HSTS. An old offers subdomain still ran plain HTTP so she moved it to HTTPS first.
> - Strict COOP broke the reply from the UPI payment popup. The team used `same-origin-allow-popups` on checkout only.
> - A month later the scan showed an A and every page still worked.

![Three header findings at the Pudukkottai saree site with what the scan found and what changed](../images/security-headers-for-frontends/story.png)

*Per route rules fixed the leaks without breaking payments.*

---

## 9. Grading Headers in Node

This Node.js 18 script uses no packages. It grades a weak and a hardened set of headers against simple rules.

```js
const ONE_YEAR = 31536000;
const SAFE_REFERRER = ["no-referrer", "same-origin", "strict-origin", "strict-origin-when-cross-origin"];

const weak = {
  "content-type": "text/html; charset=utf-8",
  "strict-transport-security": "max-age=86400",
  "referrer-policy": "unsafe-url",
  "x-xss-protection": "1; mode=block",
  "x-powered-by": "Express",
};

const hardened = {
  "content-type": "text/html; charset=utf-8",
  "strict-transport-security": "max-age=63072000; includeSubDomains",
  "x-content-type-options": "nosniff",
  "referrer-policy": "strict-origin-when-cross-origin",
  "permissions-policy": "camera=(), microphone=(), geolocation=(), payment=(self)",
  "cross-origin-opener-policy": "same-origin",
  "x-xss-protection": "0",
};

function hstsRule(value) {
  if (!value) return { ok: false, note: "missing" };
  const match = /max-age=(\d+)/i.exec(value);
  const age = match ? Number(match[1]) : 0;
  if (age < ONE_YEAR) return { ok: false, note: `max-age ${age} is under one year` };
  return { ok: true, note: `max-age ${age}` };
}

function nosniffRule(value) {
  if (!value) return { ok: false, note: "missing" };
  return value.trim().toLowerCase() === "nosniff" ? { ok: true, note: "nosniff" } : { ok: false, note: `bad value ${value}` };
}

function referrerRule(value) {
  if (!value) return { ok: false, note: "missing" };
  const last = value.split(",").map((v) => v.trim().toLowerCase()).pop();
  return SAFE_REFERRER.includes(last) ? { ok: true, note: last } : { ok: false, note: `${last} is not in the safe list` };
}

function permissionsRule(value) {
  if (!value) return { ok: false, note: "missing" };
  const off = (name) => new RegExp(`(^|,)\\s*${name}=\\(\\)`).test(value);
  const missing = ["camera", "microphone"].filter((f) => !off(f));
  return missing.length === 0 ? { ok: true, note: "camera and microphone off" } : { ok: false, note: `${missing.join(" and ")} still allowed` };
}

function coopRule(value) {
  if (!value) return { ok: false, note: "missing" };
  return value.trim() === "same-origin" ? { ok: true, note: "same-origin" } : { ok: false, note: `${value} is weaker` };
}

function xssRule(value) {
  if (value === undefined) return { ok: true, note: "absent" };
  return value.trim().startsWith("1") ? { ok: false, note: "old filter switched on" } : { ok: true, note: `set to ${value}` };
}

const RULES = [
  ["strict-transport-security", hstsRule],
  ["x-content-type-options", nosniffRule],
  ["referrer-policy", referrerRule],
  ["permissions-policy", permissionsRule],
  ["cross-origin-opener-policy", coopRule],
  ["x-xss-protection", xssRule],
];

function grade(passed, total) {
  const score = Math.round((passed / total) * 100);
  if (score === 100) return { score, letter: "A" };
  if (score >= 80) return { score, letter: "B" };
  if (score >= 60) return { score, letter: "C" };
  if (score >= 40) return { score, letter: "D" };
  return { score, letter: "F" };
}

function report(name, headers) {
  console.log(`Report for ${name} headers`);
  let passed = 0;
  for (const [header, rule] of RULES) {
    const result = rule(headers[header]);
    if (result.ok) passed += 1;
    console.log(`  ${result.ok ? "PASS" : "FAIL"}  ${header.padEnd(27)} ${result.note}`);
  }
  const { score, letter } = grade(passed, RULES.length);
  console.log(`  Passed ${passed} of ${RULES.length}  score ${score}  grade ${letter}`);
  console.log("");
}

report("weak", weak);
report("hardened", hardened);
```

Save it as headers.mjs and run `node headers.mjs` to see this output.

```plaintext
Report for weak headers
  FAIL  strict-transport-security   max-age 86400 is under one year
  FAIL  x-content-type-options      missing
  FAIL  referrer-policy             unsafe-url is not in the safe list
  FAIL  permissions-policy          missing
  FAIL  cross-origin-opener-policy  missing
  FAIL  x-xss-protection            old filter switched on
  Passed 0 of 6  score 0  grade F

Report for hardened headers
  PASS  strict-transport-security   max-age 63072000
  PASS  x-content-type-options      nosniff
  PASS  referrer-policy             strict-origin-when-cross-origin
  PASS  permissions-policy          camera and microphone off
  PASS  cross-origin-opener-policy  same-origin
  PASS  x-xss-protection            set to 0
  Passed 6 of 6  score 100  grade A
```

The weak set fails every rule. Its HSTS lasts one day and the XSS filter is on. The hardened set passes all six.

---

## 10. Common Mistakes

These show up in most header audits.

- **Preloading too early.** One plain HTTP subdomain goes dark for months.
- **Wrong content types.** Nosniff then blocks your own scripts.
- **Tokens in URLs.** The Referer header carries them to other hosts.
- **Headers only on the home page.** Error pages and assets need them too.
- **Keeping the XSS filter on.** It adds risk and no protection.

---

## 11. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| Why use headers and not HTML? | They reach the browser first and switch on protections markup cannot request. |
| What is the risk of HSTS preload? | Any subdomain without HTTPS breaks and removal takes months. |
| What does nosniff prevent? | Files running as a type other than the declared one. |
| When would you use no referrer? | On pages whose URL carries a token or private data. |
| What does COOP same origin stop? | Cross origin popups keeping a handle on your window. |
| What does SharedArrayBuffer need? | Cross origin isolation from COOP and COEP together. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- Headers switch on browser protections that HTML cannot.
- HSTS needs a long max age and preload comes last.
- Nosniff needs correct content types.
- Use a strict referrer default and no referrer on token pages.
- Permissions Policy turns off unused device features.
- COOP isolates your window and COEP completes isolation.
- Drop the old XSS filter and Expect CT.

The next lesson is **CSRF and SameSite Cookies**.
