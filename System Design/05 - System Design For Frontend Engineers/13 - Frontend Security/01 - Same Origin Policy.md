# Same Origin Policy

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/same-origin-policy

Your banking site and some shady quiz site can sit in two tabs of the same browser. Both run JavaScript and both can send requests carrying your cookies. One quiet browser rule keeps the quiz page from reading your bank balance. That rule is the Same Origin Policy and it opens the Frontend Security module.

![Four things a page tries on another origin with what the policy says for each](../images/same-origin-policy/overview.png)

*Sending is mostly allowed but reading across origins is blocked.*

This lesson covers what an origin is and why the browser guards it. It shows what the policy blocks and what it allows and how origin differs from site. It ends with storage partitioning and opaque origins and a Node demo that checks pairs of URLs.

---

## 1. Understanding the Terms

Every later security lesson builds on these words.

- **Origin:** The scheme and host and port of a URL taken together.
- **Same origin:** Two URLs whose scheme and host and port all match.
- **Site:** The scheme plus the registrable domain such as `example.in`.
- **Public suffix:** A part under which anyone can register names such as `co.in` or `github.io`.
- **Opaque origin:** A unique origin that equals no other origin and serializes as `null`.

> 💡 **Think of It Like This**
> 
> Picture the row of letter boxes in the lobby of a housing society.
> 
> Anyone walking in can drop a letter into any box. Only the family holding the key can open their own box and read what is inside. The guard does not stop letters going in. He stops strangers from opening boxes.
> 
> **Each box is an origin. Dropping a letter is sending a request and opening the box is reading the response.**

---

## 2. What Counts as an Origin

The browser compares three parts and all three must match.

Take `https://shop.example.in` as your page. Writing `:443` changes nothing because 443 is the default for https and 80 is the default for http. Changing the scheme or the host or the port gives a new origin. The path and query never matter.

![Four URLs compared with shop example in over https and whether each is the same origin](../images/same-origin-policy/origin.png)

*Scheme and host and port decide the origin while the path is ignored.*

---

## 3. Why the Browser Enforces It

Cookies travel with requests no matter which page started them.

Without the policy an evil page could call `fetch` on your bank. The browser would attach your bank cookies and hand the evil script your account page. The policy lets the request go out but hides the response from a script on a different origin.

![An evil page fetches the bank site and the browser hides the response because the origins differ](../images/same-origin-policy/tabs.png)

*The request leaves the browser but the answer never reaches the evil script.*

> **Golden Rule**
> 
> Golden Rule: The Same Origin Policy limits reading and not sending. Anything that changes state on a plain request is still exposed.

---

## 4. What Is Blocked and What Is Allowed

The split is between reading data and embedding or sending.

| Action across origins | Result |
|---|---|
| Read a response from `fetch` or XHR | Blocked unless CORS allows it |
| Read the DOM of a cross origin iframe or popup | Blocked |
| Read localStorage or IndexedDB of another origin | Blocked |
| Submit a form or load an img or iframe | Allowed |
| Run a script or apply a stylesheet from a CDN | Allowed |

Sending is allowed and cookies can go along with it. That is why cross site request forgery exists and **CSRF and SameSite Cookies** covers it. A script tag from a CDN runs inside your origin with full access to your page. That is the risk behind **Third Party Script Risks**.

---

## 5. Origin Versus Site

Site is a looser group than origin.

Two URLs are same site when they share the scheme and the registrable domain. So `shop.example.in` and `pay.example.in` are same site but different origins. The registrable domain is one label above the public suffix. That is why `alice.github.io` and `bob.github.io` are different sites. SameSite cookies use this looser check.

---

## 6. Storage Partitioning and document.domain

Browser storage follows the same walls.

- Each origin gets its own localStorage and IndexedDB and Cache Storage.
- Code on `pay.example.in` cannot read what `shop.example.in` saved.
- Modern browsers also partition third party storage by the top level site. An embedded widget gets separate storage on each site that embeds it.
- Setting `document.domain` once let two subdomains share access. It is deprecated and new browser versions ignore it unless a page opts back in.

---

## 7. Opaque Origins and Controlled Crossings

Some documents get no real origin at all.

A sandboxed iframe without `allow-same-origin` gets an opaque origin. So do `data:` URLs and most `file:` pages. They send the `Origin` header as `null`. Never trust a null origin in a server allow list because any sandboxed page can produce it.

![Three controlled ways to cross the origin boundary and the opaque origin case](../images/same-origin-policy/cross.png)

*Every crossing needs one side to agree on purpose.*

A backend proxy on your own origin also works because the server to server call has no SOP. **CORS from the Browser** and **postMessage Security** cover the first two in detail.

---

## 8. A Real Story: The Dairy Dashboard That Lost Its Data

A dairy cooperative software team in Ongole in Andhra Pradesh runs an order portal for milk collection centres.

Frontend lead Ramya Sunkara owned the portal. Developer Gopichand Mallela built a new reports dashboard and backend engineer Dharani Chilukuri ran the orders API.

> 💡 **Step by Step**
> 
> - Gopichand moved the dashboard to its own reports subdomain.
> - Every chart came up empty and the console showed a cross origin read error.
> - Ramya saw that the network tab showed a 200 response. The browser had only hidden the body.
> - Dharani planned a CORS header for that one exact origin with no wildcard.
> - Users were logged out on the new subdomain because localStorage is per origin. Ramya moved login to a cookie flow.
> - Old frame code that set `document.domain` was replaced with postMessage and origin checks.

![Three problems at the Ongole dairy portal with what broke and what the team changed](../images/same-origin-policy/story.png)

*Each fix respected the origin wall instead of fighting it.*

---

## 9. Checking Origins in Node

This Node.js 18 script uses nothing beyond the built in URL parser. It compares URL pairs and prints what a page may do to another origin.

```js
const SUFFIXES = ["com", "in", "co.in", "github.io"];
const DEFAULT_PORTS = { "https:": "443", "http:": "80" };

function originOf(href) {
  const u = new URL(href);
  const port = u.port || DEFAULT_PORTS[u.protocol];
  return { scheme: u.protocol.replace(":", ""), host: u.hostname, port };
}

function siteOf(host) {
  const labels = host.split(".");
  let best = "";
  for (const s of SUFFIXES) {
    if (host === s || host.endsWith("." + s)) {
      if (s.length > best.length) best = s;
    }
  }
  const suffixLabels = best.split(".").length;
  return labels.slice(-(suffixLabels + 1)).join(".");
}

function compare(a, b) {
  const A = originOf(a);
  const B = originOf(b);
  const reasons = [];
  if (A.scheme !== B.scheme) reasons.push("scheme differs");
  if (A.host !== B.host) reasons.push("host differs");
  if (A.port !== B.port) reasons.push("port differs");
  const sameSite = A.scheme === B.scheme && siteOf(A.host) === siteOf(B.host);
  return { sameOrigin: reasons.length === 0, sameSite, reasons };
}

const pairs = [
  ["https://shop.example.in/cart", "https://shop.example.in:443/orders"],
  ["https://shop.example.in", "http://shop.example.in"],
  ["https://shop.example.in", "https://pay.example.in"],
  ["https://shop.example.in", "https://shop.example.in:8443"],
  ["https://shop.example.co.in", "https://pay.example.co.in"],
  ["https://alice.github.io", "https://bob.github.io"],
  ["http://localhost:3000", "http://localhost:5173"],
];

console.log("Origin and site checks");
for (const [a, b] of pairs) {
  const r = compare(a, b);
  console.log(`${a}  vs  ${b}`);
  console.log(`  same origin: ${r.sameOrigin ? "yes" : "no"}  same site: ${r.sameSite ? "yes" : "no"}  why: ${r.reasons.length ? r.reasons.join(", ") : "scheme host and port match"}`);
}

const ACTIONS = [
  { name: "send GET with img tag", kind: "send" },
  { name: "POST a form", kind: "send" },
  { name: "fetch and read the body", kind: "read" },
  { name: "read iframe DOM", kind: "read" },
  { name: "read localStorage", kind: "read" },
];

function decide(from, to, action) {
  if (compare(from, to).sameOrigin) return "allowed";
  return action.kind === "send" ? "allowed (request goes out)" : "blocked by SOP";
}

const scenarios = [
  ["https://shop.example.in", "https://shop.example.in/api"],
  ["https://evil.example.com", "https://bank.example.in"],
];

for (const [from, to] of scenarios) {
  console.log("");
  console.log(`Page on ${originOf(from).host} acting on ${to}`);
  for (const action of ACTIONS) {
    console.log(`  ${action.name.padEnd(26)} ${decide(from, to, action)}`);
  }
}
```

Save it as origins.mjs and run `node origins.mjs` to see this output.

```plaintext
Origin and site checks
https://shop.example.in/cart  vs  https://shop.example.in:443/orders
  same origin: yes  same site: yes  why: scheme host and port match
https://shop.example.in  vs  http://shop.example.in
  same origin: no  same site: no  why: scheme differs, port differs
https://shop.example.in  vs  https://pay.example.in
  same origin: no  same site: yes  why: host differs
https://shop.example.in  vs  https://shop.example.in:8443
  same origin: no  same site: yes  why: port differs
https://shop.example.co.in  vs  https://pay.example.co.in
  same origin: no  same site: yes  why: host differs
https://alice.github.io  vs  https://bob.github.io
  same origin: no  same site: no  why: host differs
http://localhost:3000  vs  http://localhost:5173
  same origin: no  same site: yes  why: port differs

Page on shop.example.in acting on https://shop.example.in/api
  send GET with img tag      allowed
  POST a form                allowed
  fetch and read the body    allowed
  read iframe DOM            allowed
  read localStorage          allowed

Page on evil.example.com acting on https://bank.example.in
  send GET with img tag      allowed (request goes out)
  POST a form                allowed (request goes out)
  fetch and read the body    blocked by SOP
  read iframe DOM            blocked by SOP
  read localStorage          blocked by SOP
```

Port 443 written out still matches. The two github.io pages are different sites because `github.io` is a public suffix. The evil page can send but never read.

---

## 10. Common Mistakes

These come up in many first security reviews.

- **Thinking SOP stops requests.** It stops reading and the request still reaches the server.
- **Treating subdomains as one origin.** Storage and DOM access are split between them.
- **Trusting a null origin.** Any sandboxed frame can send it.
- **Relying on document.domain.** New browser versions ignore it.

---

## 11. Interview Questions

Panels open security rounds with these.

| Question | Short Answer |
|---|---|
| What makes up an origin? | Scheme and host and port with default ports normalised. |
| What does SOP block? | Reading cross origin responses and DOM and storage. |
| Why does CSRF exist with SOP in place? | SOP allows sending and cookies ride along. |
| Origin versus site? | Site groups subdomains under one registrable domain. |
| What is an opaque origin? | A unique origin for sandboxed or data documents sent as null. |

---

## 12. Quick Revision

Here is the lesson in a few lines.

- An origin is scheme and host and port.
- SOP blocks reading across origins but allows sending.
- Scripts embedded from a CDN run in your own origin.
- Same site means the same registrable domain.
- Storage is per origin and third party storage is partitioned.
- Cross the wall only with CORS or postMessage or a proxy.

The next lesson is **CORS from the Browser**.
