# Content Security Policy

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/content-security-policy

In **Trusted Types** you used two CSP directives to guard DOM sinks. Content Security Policy tells the browser which sources may load and run on your page. When an XSS bug slips through it decides whether the attacker gets a working script or a blocked one.

![Comparison of a page without CSP and a page with a strict CSP when an XSS bug exists](../images/content-security-policy/overview.png)

*CSP does not remove the bug but it limits the damage.*

This lesson covers the main directives and why host lists fail. It then explains strict policies and a safe rollout with a Node demo.

---

## 1. Understanding the Terms

These words come up in every CSP review.

- **Directive:** One rule in the header such as `script-src` followed by its allowed sources.
- **Nonce:** A random value made fresh for each response and placed on every script tag you trust.
- **Hash source:** The SHA256 digest of an inline script so the browser can match its exact text.
- **Strict CSP:** A policy that trusts nonces or hashes and ignores host names.
- **Violation report:** A message the browser sends when the policy blocks something.

> 💡 **Think of It Like This**
> 
> Picture a primary school at closing time in a small town.
> 
> The old rule let in anyone who said a family name from the register. Any stranger who knew a surname walked in. So the principal now gives real parents a new coloured pickup card each morning.
> 
> **The register of surnames is a host allow list and the daily card is a nonce.** The guard is the browser. A card from yesterday is useless because it changes every day.

---

## 2. The Directives You Will Use

Each directive covers one kind of load or one risky feature.

![Groups of CSP directives with what each group controls in the page](../images/content-security-policy/directives.png)

*Fetch directives fall back to the default source rule when they are missing.*

The fetch directives are `script-src` and `style-src` and `img-src` and `connect-src`. Add `font-src` and `frame-src` and `media-src` to that list. If one is missing the browser uses `default-src` instead.

| Directive | Why it matters |
|---|---|
| base uri | Stops an injected base tag from moving relative script paths |
| form action | Limits where forms may submit |
| object src set to none | Turns off old plugin content that can run code |
| frame ancestors | Decides which sites may frame your page |
| upgrade insecure requests | Rewrites plain http asset links to https |

**Iframe Based Integration** and **Third Party Script Impact** touched on framing and vendor tags. Here the focus is the script rules.

---

## 3. Why Host Lists Fail

Most early policies listed every trusted host by name.

![Host allow list policy compared with a strict nonce policy](../images/content-security-policy/strict.png)

*Host lists trust whole domains while a nonce trusts exact tags.*

Google research found most host based policies could be bypassed. Big CDNs host old libraries and JSONP endpoints that echo a callback name back as code. An attacker points a script tag there and the browser runs it because the host is allowed. Lists also grow huge.

---

## 4. Strict CSP With Nonces or Hashes

A strict policy trusts only the tags you mark.

```plaintext
Content-Security-Policy:
  script-src 'nonce-r4nd0mN0nce2026' 'strict-dynamic' https:;
  object-src 'none';
  base-uri 'none';
  frame-ancestors 'self';
  report-to csp-endpoint
```

The server makes a fresh random nonce for every response and puts it in the header and on each script tag.

```html
<script nonce="r4nd0mN0nce2026" src="/static/app.js"></script>
<script nonce="r4nd0mN0nce2026">
  window.__BOOT__ = { city: "Bagalkot" };
</script>
```

`'strict-dynamic'` lets a trusted script add its own child scripts. Modern browsers then ignore hosts and `https:` which only help old browsers. Static pages that cannot change per request use hash sources instead. Always pair it with `object-src 'none'` and `base-uri 'none'`.

> **Golden Rule**
> 
> Golden Rule: Never add `'unsafe-inline'` or `'unsafe-eval'` to script rules. Either one turns the policy into a sign with no guard behind it.

---

## 5. Inline Handlers and Caching

Two things break most often when a team goes strict.

Attributes like onclick in markup are inline code with no nonce. A strict policy blocks them. Move each one into a listener inside a nonce script.

```html
<button id="book">Book this tour</button>
<script nonce="r4nd0mN0nce2026">
  document.getElementById("book").addEventListener("click", openBooking);
</script>
```

Caching is the second trap. If a CDN caches nonce HTML every visitor gets the same nonce and an attacker can reuse it. Serve nonce pages as private or uncached. For pages that must be shared cached use hashes.

---

## 6. Report Only Mode and Rollout

Test a strict policy on real traffic first.

```plaintext
Reporting-Endpoints: csp-endpoint="https://tours.example/csp-reports"
Content-Security-Policy-Report-Only: script-src 'nonce-r4nd0mN0nce2026' 'strict-dynamic'; object-src 'none'; base-uri 'none'; report-to csp-endpoint
```

The `Content-Security-Policy-Report-Only` header blocks nothing. It only reports. The `report-to` directive names an endpoint from the Reporting API. The older `report-uri` still works in more browsers so many teams send both.

![CSP rollout from report only mode through fixes to enforcement and ongoing monitoring](../images/content-security-policy/rollout.png)

*Reports keep flowing after enforcement so new breaks show up fast.*

---

## 7. Meta Tags and Framework Helpers

A policy can also sit in a meta tag but with limits.

A meta tag policy cannot use `frame-ancestors` or report only mode. Prefer the header. Frameworks help with nonces. In Next.js middleware creates the nonce for each request and passes it to the page.

```typescript
import { NextResponse } from "next/server";

export function middleware(request: Request) {
  const nonce = Buffer.from(crypto.randomUUID()).toString("base64");
  const csp = [
    "script-src 'nonce-" + nonce + "' 'strict-dynamic'",
    "object-src 'none'",
    "base-uri 'none'",
  ].join("; ");
  const headers = new Headers(request.headers);
  headers.set("x-nonce", nonce);
  const response = NextResponse.next({ request: { headers } });
  response.headers.set("Content-Security-Policy", csp);
  return response;
}
```

CSP is one layer among three. Sanitization cleans the HTML you render. **Trusted Types** makes sinks refuse plain strings. CSP blocks whatever script still gets in.

---

## 8. A Real Story: The Temple Tour Reviews

A small startup in Bagalkot in north Karnataka sells guided tours of Badami and Aihole and Pattadakal.

Frontend lead Pranesh Kotian owned the booking site. Developer Supriya Shanbhag built the tour and review pages. Lohith Mahale handled security.

> 💡 **Step by Step**
> 
> - A bug bounty report showed review text running script through a JSONP endpoint on an allowed CDN.
> - Lohith shipped a nonce policy with strict dynamic in report only mode.
> - Reports showed every Book button would break because each one used an inline handler.
> - Supriya moved the handlers into listeners inside the nonce script.
> - Pranesh noticed the edge cache served one nonce to every visitor. He marked booking HTML private and used hashes for the static landing pages.
> - After two quiet weeks the team switched to the enforcing header and kept reports on.

![Three CSP findings at the Bagalkot tour site with what went wrong and what changed](../images/content-security-policy/story.png)

*A nonce policy with private HTML closed the bypass without breaking bookings.*

---

## 9. Checking Loads in Node

This Node.js 18 script uses no packages. It parses a header and decides each load with the same fallback rules a browser uses.

```js
const NONCE = "r4nd0mN0nce2026";

const FALLBACK = {
  "script-src": "default-src",
  "style-src": "default-src",
  "img-src": "default-src",
  "connect-src": "default-src",
  "font-src": "default-src",
  "frame-src": "default-src",
  "media-src": "default-src",
  "object-src": "default-src",
};

function parsePolicy(header) {
  const directives = new Map();
  for (const part of header.split(";")) {
    const [name, ...sources] = part.trim().split(/\s+/);
    if (name && !directives.has(name)) directives.set(name.toLowerCase(), sources);
  }
  return directives;
}

function sourcesFor(policy, directive) {
  if (policy.has(directive)) return { used: directive, sources: policy.get(directive) };
  const fallback = FALLBACK[directive];
  if (fallback && policy.has(fallback)) return { used: fallback, sources: policy.get(fallback) };
  return { used: "none", sources: ["*"] };
}

function hostMatches(source, url) {
  if (source === "*") return true;
  if (source === "'self'") return url.startsWith("https://shop.example/");
  if (source.startsWith("https://")) return url.startsWith(source);
  return false;
}

function check(policy, load) {
  const { used, sources } = sourcesFor(policy, load.directive);
  if (sources.includes("'none'")) return { ok: false, used };
  if (load.directive !== "script-src") return { ok: sources.some((s) => hostMatches(s, load.url)), used };
  const strictDynamic = sources.includes("'strict-dynamic'");
  const unsafeInline = sources.includes("'unsafe-inline'");
  const hasNonce = sources.some((s) => s.startsWith("'nonce-"));
  if (load.kind === "handler") return { ok: unsafeInline && !hasNonce && !strictDynamic, used };
  if (load.nonce && sources.includes(`'nonce-${load.nonce}'`)) return { ok: true, used };
  if (load.parentTrusted && strictDynamic) return { ok: true, used };
  if (load.kind === "inline") return { ok: unsafeInline && !hasNonce && !strictDynamic, used };
  if (strictDynamic) return { ok: false, used };
  return { ok: sources.some((s) => hostMatches(s, load.url)), used };
}

const strictHeader = [
  "default-src 'self'",
  `script-src 'nonce-${NONCE}' 'strict-dynamic' https://cdn.partner.example`,
  "img-src 'self' https://img.cdn.example",
  "connect-src 'self' https://api.shop.example",
  "object-src 'none'",
  "base-uri 'none'",
  "frame-ancestors 'none'",
].join("; ");

const loads = [
  { label: "external script on allowed host", directive: "script-src", kind: "external", url: "https://cdn.partner.example/widget.js" },
  { label: "inline script with nonce", directive: "script-src", kind: "inline", nonce: NONCE },
  { label: "inline script without nonce", directive: "script-src", kind: "inline" },
  { label: "inline onclick handler", directive: "script-src", kind: "handler" },
  { label: "child script from trusted loader", directive: "script-src", kind: "external", url: "https://maps.vendor.example/tiles.js", parentTrusted: true },
  { label: "product image from CDN", directive: "img-src", kind: "image", url: "https://img.cdn.example/kurta.jpg" },
  { label: "fetch to API host", directive: "connect-src", kind: "fetch", url: "https://api.shop.example/cart" },
  { label: "fetch to unknown host", directive: "connect-src", kind: "fetch", url: "https://collect.evil.example/steal" },
  { label: "font from own origin", directive: "font-src", kind: "font", url: "https://shop.example/fonts/body.woff2" },
  { label: "plugin object embed", directive: "object-src", kind: "object", url: "https://shop.example/old.swf" },
];

const policy = parsePolicy(strictHeader);
console.log("Policy directives");
for (const [name, sources] of policy) console.log(`  ${name.padEnd(16)} ${sources.join(" ")}`);
console.log("");
console.log("Load decisions");
for (const load of loads) {
  const result = check(policy, load);
  const verdict = result.ok ? "ALLOWED" : "BLOCKED";
  console.log(`  ${verdict}  ${load.label.padEnd(34)} decided by ${result.used}`);
}

function audit(header) {
  const p = parsePolicy(header);
  const findings = [];
  const script = sourcesFor(p, "script-src").sources;
  if (script.includes("'unsafe-inline'")) findings.push("script-src allows 'unsafe-inline' so injected inline script runs");
  if (script.includes("'unsafe-eval'")) findings.push("script-src allows 'unsafe-eval' so strings can become code");
  for (const [name, sources] of p) {
    if (sources.includes("*")) findings.push(`${name} uses a wildcard so any host is allowed`);
  }
  const hosts = script.filter((s) => s.startsWith("https://"));
  if (hosts.length && !script.includes("'strict-dynamic'")) findings.push(`script-src trusts ${hosts.length} hosts by name and any JSONP endpoint there is a bypass`);
  if (!p.has("object-src") && !(p.get("default-src") ?? []).includes("'none'")) findings.push("object-src is missing so plugin content falls back to default-src");
  if (!p.has("base-uri")) findings.push("base-uri is missing so an injected base tag can redirect relative scripts");
  if (!p.has("frame-ancestors")) findings.push("frame-ancestors is missing so any site can frame the page");
  return findings;
}

const weakHeader = "default-src *; script-src 'self' 'unsafe-inline' 'unsafe-eval' https://cdn.example.com https://www.google.com; style-src 'self' 'unsafe-inline'";
console.log("");
console.log("Audit of weak policy");
console.log(`  ${weakHeader}`);
const findings = audit(weakHeader);
findings.forEach((f, i) => console.log(`  ${i + 1}. ${f}`));
console.log(`  ${findings.length} findings`);
console.log("");
console.log("Audit of strict policy");
const strictFindings = audit(strictHeader);
console.log(`  ${strictFindings.length} findings`);
```

Save it as csp.mjs and run `node csp.mjs` to see this output.

```plaintext
Policy directives
  default-src      'self'
  script-src       'nonce-r4nd0mN0nce2026' 'strict-dynamic' https://cdn.partner.example
  img-src          'self' https://img.cdn.example
  connect-src      'self' https://api.shop.example
  object-src       'none'
  base-uri         'none'
  frame-ancestors  'none'

Load decisions
  BLOCKED  external script on allowed host    decided by script-src
  ALLOWED  inline script with nonce           decided by script-src
  BLOCKED  inline script without nonce        decided by script-src
  BLOCKED  inline onclick handler             decided by script-src
  ALLOWED  child script from trusted loader   decided by script-src
  ALLOWED  product image from CDN             decided by img-src
  ALLOWED  fetch to API host                  decided by connect-src
  BLOCKED  fetch to unknown host              decided by connect-src
  ALLOWED  font from own origin               decided by default-src
  BLOCKED  plugin object embed                decided by object-src

Audit of weak policy
  default-src *; script-src 'self' 'unsafe-inline' 'unsafe-eval' https://cdn.example.com https://www.google.com; style-src 'self' 'unsafe-inline'
  1. script-src allows 'unsafe-inline' so injected inline script runs
  2. script-src allows 'unsafe-eval' so strings can become code
  3. default-src uses a wildcard so any host is allowed
  4. script-src trusts 2 hosts by name and any JSONP endpoint there is a bypass
  5. object-src is missing so plugin content falls back to default-src
  6. base-uri is missing so an injected base tag can redirect relative scripts
  7. frame-ancestors is missing so any site can frame the page
  7 findings

Audit of strict policy
  0 findings
```

The listed host script fails because strict dynamic ignores hosts. A child added by a trusted loader passes. Fonts fall back to the default rule. Seven findings flag the weak policy while the strict one has none.

---

## 10. Common Mistakes

These show up in most CSP reviews.

- **Keeping unsafe inline in script rules.** It lets injected inline script run.
- **Reusing one nonce.** A static or cached nonce is as good as none.
- **Forgetting object src and base uri.** Both open known bypasses.
- **Enforcing on day one.** Use report only mode first.
- **Turning reports off after launch.** New code breaks the policy quietly.

---

## 11. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| What does CSP protect against? | It limits what injected script can load and run after an XSS bug. |
| Why do host allow lists fail? | Allowed CDNs host JSONP and old libraries that attackers can call. |
| What makes a CSP strict? | Nonces or hashes with strict dynamic and object src none and base uri none. |
| Why must the nonce change per response? | A reused nonce can be read once and copied into an attack. |
| How do you roll out CSP? | Report only first then fix and enforce and keep monitoring. |
| What can a meta tag policy not do? | It cannot set frame ancestors or use report only mode. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- CSP tells the browser which sources may load and run.
- Fetch directives fall back to the default source rule.
- Host lists fail because allowed hosts carry bypasses.
- Strict CSP uses a fresh nonce or a hash with strict dynamic.
- Inline handlers must move to listeners.
- Nonce HTML must never be shared cached.
- Roll out in report only mode and keep reports on.

The next lesson is **Security Headers for Frontends**.
