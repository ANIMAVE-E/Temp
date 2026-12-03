# Open Redirects

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/open-redirects

**postMessage Security** showed how a message from another window can push your page around. A URL can do the same thing. Many sites send users back to where they were after login with a link like `yoursite.in/login?next=/cart` and some of them follow any value placed in that parameter.

![A link on the real domain carries a next value and the login page either sends the user anywhere or keeps them on its own pages](../images/open-redirects/overview.png)

*The same link is harmless or dangerous based on one check.*

This lesson explains what an open redirect is and why it matters. You will see the inputs that fool simple checks and the patterns that hold up. A Node script then runs a naive check and a safe check against the same list.

---

## 1. Understanding the Terms

Learn these words first.

- **Open redirect:** A page on a trusted domain that sends the user to any address given in a parameter.
- **Return path:** The page a user should land on after login or checkout.
- **Client side redirect:** Script that sets `location.href` or calls `location.assign` with a value.
- **Server side redirect:** A 302 response whose `Location` header is built from a parameter.
- **Origin:** The scheme plus host plus port of a URL such as `https://yoursite.in`.
- **Interstitial page:** A small page that says you are leaving the site and asks the user to confirm.

> 💡 **Think of It Like This**
> 
> Picture a college office that prints letters on its official letterhead. A visitor asks the clerk for a letter that says to report to an address he writes on a slip.
> 
> A lazy clerk prints whatever is on the slip. The visitor now hands students a signed college letter that sends them to his own coaching shop. Students trust the letterhead and never read the address closely.
> 
> **The letterhead is your domain and the slip is the next parameter.** A careful clerk prints only rooms inside the college or refuses the request.

---

## 2. Why an Open Redirect Matters

The redirect itself steals nothing. It lends your good name to a stranger.

![Four ways attackers use an open redirect with what each one gains](../images/open-redirects/harm.png)

*Your trusted domain becomes the first hop of the attack.*

Phishing is the common case because the link starts with your real domain. The worse case is a login flow that forwards an auth code or token to the redirect target. **PKCE Auth Flow in SPAs** covers the `redirect_uri` side of that later. If the value can hold a `javascript:` URL then **XSS and Sanitization** and **DOM Based XSS and Dangerous Sinks** already explained what follows. The redirect becomes script running on your origin.

---

## 3. Where Redirects Happen

You will find them on both the client and the server.

On the client a login page often looks like the snippet below.

```js
const params = new URLSearchParams(location.search);
const next = params.get("next");
if (next && next.includes("yoursite.in")) {
  location.href = next;
}
```

On the server the same mistake reads the parameter and sends a 302 with that value in the `Location` header. Both forms deserve one shared rule. Search your code for `next` and `returnTo` and `redirect` and `continue` parameters to find them all.

---

## 4. Inputs That Fool Naive Checks

Checks built on string tests break because browsers parse URLs in ways people forget.

![Six tricky input styles with the reason a string based check lets each one through](../images/open-redirects/tricks.png)

*Each of these passes a startsWith or includes test.*

Concrete examples are `//evil.example` and `https://yoursite.in.evil.example` and `https://yoursite.in@evil.example`. A path like `/\evil.example` also leaves the site because browsers treat the backslash as a forward slash. Encoded forms such as `%2F%2F` fool checks that decode twice. Never judge a URL by its text. Parse it first.

> **Golden Rule**
> 
> Golden Rule: A redirect parameter should name a page on your site and never a full address.

---

## 5. Safe Redirect Patterns

Pick the strictest pattern your product can live with.

![Safe redirect flow that rejects odd characters and requires a single slash path before an exact origin match](../images/open-redirects/safe.png)

*Every step that fails sends the user home.*

- **Allow only relative paths.** The value must start with one slash and not two.
- **Parse and compare.** Resolve with `new URL(value, origin)` and require an exact origin match.
- **Reject odd characters.** Backslashes and control characters mean someone is testing you.
- **Prefer an id map.** Send a short id and look up a fixed path in your code.
- **Keep the return path on the server.** Store it in the session before login so the address never carries it.
- **Warn on external links.** Show a leaving page when you truly must send users to another host.

```js
const SITE = location.origin;

export function safeReturnPath(raw, fallback = "/") {
  if (typeof raw !== "string") return fallback;
  if (/[\\\u0000-\u001f\u007f]/.test(raw)) return fallback;
  if (!raw.startsWith("/") || raw.startsWith("//")) return fallback;
  const url = new URL(raw, SITE);
  if (url.origin !== SITE) return fallback;
  return url.pathname + url.search + url.hash;
}

location.assign(safeReturnPath(new URLSearchParams(location.search).get("next")));
```

The id map is the cleanest choice because nothing from the address ever becomes a URL.

```js
const RETURN_TO = {
  cart: "/cart",
  orders: "/account/orders",
  course: "/courses/current",
};

const id = new URLSearchParams(location.search).get("to");
location.assign(RETURN_TO[id] ?? "/");
```

Then lock the behaviour in with unit tests that feed every tricky input you know.

```js
import { test } from "node:test";
import assert from "node:assert";
import { safeReturnPath } from "./safeReturnPath.js";

const bad = ["//evil.example", "https://yoursite.in.evil.example", "/\\evil.example", "/\t/evil.example", "javascript:alert(1)"];

test("tricky inputs fall back home", () => {
  for (const input of bad) assert.strictEqual(safeReturnPath(input), "/");
});
```

---

## 6. A Real Story: The Bus Ticket Login Link

A small startup in Rajnandgaon in Chhattisgarh sells intercity bus tickets through a web app.

Frontend lead Vaibhavi Tamrakar owned the login flow. Developer Anirudh Devangan built the return path logic. Shreyansh Bhandarkar ran security reviews.

> 💡 **Step by Step**
> 
> - Riders reported an SMS with a login link on the real domain that opened a fake ticket refund page.
> - Shreyansh found the login page checked the next value with a contains test before setting the location.
> - Anirudh switched to single slash paths with an exact origin check after parsing.
> - Vaibhavi moved the return path into the server session so links no longer carried it.
> - The team added twenty tricky inputs to the unit tests and the fake refund links stopped working.

![Three open redirect findings at the Rajnandgaon bus ticket app with what was found and what changed](../images/open-redirects/story.png)

*One parser check and one server session closed the hole.*

---

## 7. Testing Both Checks in Node

This Node.js 18 script uses no packages. It runs a naive string check and a safe parser check against thirteen inputs and prints where each one lands.

```js
const SITE = "https://yoursite.in";

const inputs = [
  ["good", "/dashboard"],
  ["good", "/courses?id=7#top"],
  ["good", "/search?q=a%20b"],
  ["trick", "//evil.example"],
  ["trick", "https://yoursite.in.evil.example"],
  ["trick", "https://evil.example/?yoursite.in"],
  ["trick", "https://yoursite.in@evil.example"],
  ["trick", "/\\evil.example"],
  ["trick", "/\t/evil.example"],
  ["trick", "/%2F%2Fevil.example"],
  ["trick", "javascript:alert(1)//yoursite.in"],
  ["trick", "data:text/html,yoursite.in"],
  ["trick", "https://yoursite.in/account"],
];

function whereBrowserGoes(input) {
  try {
    const url = new URL(input, SITE);
    if (url.protocol !== "https:" && url.protocol !== "http:") return url.protocol + " runs as a script or page";
    return url.origin === SITE ? "stays on yoursite.in" : "leaves to " + url.host;
  } catch {
    return "invalid";
  }
}

function naiveCheck(input) {
  return input.startsWith("/") || input.startsWith(SITE) || input.includes("yoursite.in");
}

function safeCheck(input) {
  if (/[\\\u0000-\u001f\u007f]/.test(input)) return { ok: false, why: "backslash or control char" };
  if (!input.startsWith("/") || input.startsWith("//")) return { ok: false, why: "not a single slash path" };
  let url;
  try {
    url = new URL(input, SITE);
  } catch {
    return { ok: false, why: "cannot parse" };
  }
  if (url.origin !== SITE) return { ok: false, why: "other origin" };
  return { ok: true, target: url.pathname + url.search + url.hash };
}

const show = (s) => JSON.stringify(s).slice(1, -1);
let naiveEscapes = 0;
let safeEscapes = 0;

console.log("input".padEnd(36) + "naive".padEnd(8) + "safe".padEnd(8) + "final target or reason");
console.log("-".repeat(90));
for (const [kind, input] of inputs) {
  const naive = naiveCheck(input);
  const safe = safeCheck(input);
  const dest = whereBrowserGoes(input);
  if (naive && dest !== "stays on yoursite.in") naiveEscapes++;
  if (safe.ok && whereBrowserGoes(safe.target) !== "stays on yoursite.in") safeEscapes++;
  const finalText = safe.ok ? safe.target : "/ (" + safe.why + ")";
  console.log(show(input).padEnd(36) + (naive ? "allow" : "block").padEnd(8) + (safe.ok ? "allow" : "block").padEnd(8) + finalText);
  if (naive && dest !== "stays on yoursite.in") console.log("".padEnd(36) + "naive result: " + dest);
}
console.log("-".repeat(90));
console.log("inputs tested: " + inputs.length);
console.log("naive check sent the user off site: " + naiveEscapes);
console.log("safe check sent the user off site: " + safeEscapes);
```

Save it as redirects.mjs and run `node redirects.mjs` to see this output.

```plaintext
input                               naive   safe    final target or reason
------------------------------------------------------------------------------------------
/dashboard                          allow   allow   /dashboard
/courses?id=7#top                   allow   allow   /courses?id=7#top
/search?q=a%20b                     allow   allow   /search?q=a%20b
//evil.example                      allow   block   / (not a single slash path)
                                    naive result: leaves to evil.example
https://yoursite.in.evil.example    allow   block   / (not a single slash path)
                                    naive result: leaves to yoursite.in.evil.example
https://evil.example/?yoursite.in   allow   block   / (not a single slash path)
                                    naive result: leaves to evil.example
https://yoursite.in@evil.example    allow   block   / (not a single slash path)
                                    naive result: leaves to evil.example
/\\evil.example                     allow   block   / (backslash or control char)
                                    naive result: leaves to evil.example
/\t/evil.example                    allow   block   / (backslash or control char)
                                    naive result: leaves to evil.example
/%2F%2Fevil.example                 allow   allow   /%2F%2Fevil.example
javascript:alert(1)//yoursite.in    allow   block   / (not a single slash path)
                                    naive result: javascript: runs as a script or page
data:text/html,yoursite.in          allow   block   / (not a single slash path)
                                    naive result: data: runs as a script or page
https://yoursite.in/account         allow   block   / (not a single slash path)
------------------------------------------------------------------------------------------
inputs tested: 13
naive check sent the user off site: 8
safe check sent the user off site: 0
```

The naive check allows all thirteen and eight of them leave the site or run a script. The safe check allows only the three good paths plus the encoded one. That encoded value stays a harmless path on your own site. Backslashes print in escaped form so the fifth trick shows two of them.

---

## 8. Common Mistakes

These show up in most redirect reviews.

- **Testing the text with includes or startsWith.** Lookalike hosts pass both.
- **Allowing any value that starts with a slash.** Two slashes or a backslash leave the site.
- **Accepting full URLs from a parameter.** Even your own full URL invites tricks.
- **Decoding twice before checking.** Encoded slashes then sneak past.
- **Forgetting server side 302 handlers.** They need the same rule as the client.
- **Skipping tests for odd inputs.** A refactor brings the bug back.

---

## 9. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| What is an open redirect? | A trusted page that forwards users to any address given in a parameter. |
| Why is it dangerous if nothing is stolen directly? | It powers phishing on your domain and can leak auth codes in login flows. |
| Why does a startsWith check fail? | A host like yoursite.in.evil.example starts with the same text. |
| What is the safest design? | Map short ids to fixed paths or keep the return path in the session. |
| How do you validate a free form path? | Require one leading slash and parse it against your origin and compare origins exactly. |
| How do you keep it fixed? | Unit tests with a list of tricky inputs that must all fall back home. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- An open redirect lends your domain to an attacker link.
- It powers phishing and token leaks and can become XSS.
- Client redirects and server 302s need the same rule.
- String checks fail on lookalike hosts and odd characters.
- Allow single slash paths and compare the parsed origin exactly.
- Prefer an id map or a return path in the session.
- Show a leaving page for real external links.
- Keep a list of tricky inputs in your unit tests.

Redirects can leak tokens and so can the place where you keep them. The next lesson is **Storing Tokens on the Client**.
