# Third Party Script Risks

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/third-party-script-risks

**Client Side Input Validation Limits** showed that the server must never trust what the browser sends. This lesson looks at code inside your own page that you did not write. **Third Party Script Impact** covered what vendor tags cost in speed. Here the question is what they can steal or leak.

![A vendor script tag runs with full page power so teams keep vendors off sensitive pages and add inventory and CSP and monitoring](../images/third-party-script-risks/overview.png)

*A vendor tag is trusted code with the same rights as yours.*

You will see what a script tag can reach and the incident types that hit real sites. Then come the privacy laws and the controls that keep vendors in check. A Node script then audits a small inventory and suggests a CSP.

---

## 1. Understanding the Terms

Learn these words first.

- **Third party script:** JavaScript loaded from an origin your team does not control such as `chat.vendor.example`.
- **Supply chain attack:** An attacker breaks into a vendor and reaches every site that loads its code.
- **Skimmer:** Code that copies card or login fields and sends them to the attacker.
- **Session replay:** A tool that records clicks and typing so a team can watch a visit later.
- **Tag manager:** A dashboard that injects scripts into pages without a code release.
- **Script inventory:** A list of every outside script with its owner and purpose and the pages it runs on.

> 💡 **Think of It Like This**
> 
> A family gives the laundry man a spare house key. He only needs to pick up clothes from the balcony on Tuesdays.
> 
> The key opens every room and every cupboard though. If he copies it or a stranger steals it from his bag then the whole house is open.
> 
> **A script tag is that spare key.** Smart families give the laundry man a bag at the gate instead.

---

## 2. What a Script Tag Can Reach

The browser does not care who wrote a script. It cares where it runs.

A classic `script` tag runs in your origin. The **Same Origin Policy** guards you from other sites but this code is inside your page.

![What a third party script can read beside what it can do once it runs in your origin](../images/third-party-script-risks/power.png)

*Inside your origin a vendor script can do anything your own code can.*

It sees the DOM and every form field. Cookies without `HttpOnly` and `localStorage` are open to it. It can call your APIs with the user's session because the browser attaches cookies for it.

> **Golden Rule**
> 
> Golden Rule: Every third party script is code your users run on your behalf. Trust it only as much as you trust the vendor's worst day.

---

## 3. Incident Types to Know

Most incidents fit one of four shapes.

![Four incident types such as vendor takeover and checkout skimmers beside what went wrong in each](../images/third-party-script-risks/incidents.png)

*The script tag stays the same while the code behind it changes.*

- **Compromised vendor or CDN.** In 2024 the `polyfill.io` domain changed hands. It began serving harmful code to many sites that still loaded it.
- **Magecart style skimmers.** Attackers slip a few lines into a checkout script. Card fields are copied as the user types.
- **Replay and analytics by accident.** A replay tool with masking turned off records passwords and phone numbers.
- **Tag managers.** Marketing can add code with no review on every page.

---

## 4. Privacy and the Law

Leaking data through a vendor is still your leak.

India's Digital Personal Data Protection Act 2023 asks for clear consent and a stated purpose for personal data. The GDPR asks the same in Europe. A tracking pixel that sends emails to an ad network needs consent first.

| Practice | Why it matters |
|---|---|
| Load tracking only after consent | No data leaves before the user agrees |
| Name each vendor in the privacy notice | Users know who receives their data |
| Send the least data needed | Less to leak and less to explain |
| Honour withdrawal at once | Stop loading the tag on the next page view |

---

## 5. Controls That Work

No single control is enough so teams layer them.

![Controls before a script loads such as inventory and consent beside controls while it runs such as CSP and masking](../images/third-party-script-risks/controls.png)

*Decide what may load and then limit its reach.*

- **Inventory.** Every script gets an owner and a purpose and a list of pages. No owner means it goes.
- **Sensitive pages stay clean.** Login and payment pages load only your own code. Card fields come from the payment provider's hosted iframe.
- **Self host and pin.** A URL with `latest` in it can change under you. **Subresource Integrity and npm Supply Chain** covers hashes next.
- **Strict CSP.** Allow only listed script and connect origins as **Content Security Policy** showed.
- **Sandboxed iframes and Permissions Policy.** A widget in an iframe cannot read your DOM. An `allow` list keeps camera and payment off for embeds.
- **Masking and monitoring.** Mask every input in replay tools. Watch CSP reports and use a client side script inventory tool in production.
- **Tag review.** A short form and a frontend reviewer before any new tag goes live.

Here is a payment page that loads no vendor script at all.

```html
<!doctype html>
<html lang="en">
<head>
  <meta http-equiv="Content-Security-Policy"
    content="script-src 'self'; connect-src 'self' https://api.payments.example; frame-src https://checkout.payments.example">
</head>
<body>
  <form id="pay">
    <iframe
      src="https://checkout.payments.example/card-fields"
      sandbox="allow-scripts allow-forms allow-same-origin"
      allow="payment"
      title="Card details"></iframe>
    <button type="submit">Pay now</button>
  </form>
  <script src="/static/checkout.4f1c.js"></script>
</body>
</html>
```

Your code never touches the card number and the CSP blocks any script you did not ship.

---

## 6. A Real Story: The Login Page Recording

A small online store in Mudhol in Karnataka sells dog food and kennel supplies across India.

Frontend lead Anusuya Inamdar owned the web app. Growth analyst Gaurang Jagtap ran the tag manager. Support head Savitri Kadapatti picked the chat vendor.

> 💡 **Step by Step**
> 
> - Gaurang added a session replay tool to study why buyers left the cart.
> - Anusuya watched one recording and saw a password typed on the login page.
> - She removed replay from login and turned on masking for every input.
> - Savitri's chat widget loaded from a `latest` URL so it was pinned and taken off checkout.
> - An old test tag with no owner was deleted and a review form now guards the tag manager.

![Three findings at the Mudhol pet store with what was found and what changed](../images/third-party-script-risks/story.png)

*Each fix gave a script an owner or took it off a sensitive page.*

---

## 7. Audit Scripts in Node

This Node.js 18 script uses no packages. It checks five vendor scripts against a page map and a CSP allow list.

```js
const sensitivePages = ["/login", "/checkout"];

const pages = {
  "/": ["analytics", "chat", "reviews"],
  "/product": ["analytics", "reviews", "replay"],
  "/login": ["analytics", "replay"],
  "/checkout": ["analytics", "chat", "ab-test"],
};

const cspAllow = {
  script: ["'self'", "https://cdn.analytics.example", "https://chat.vendor.example"],
  connect: ["'self'", "https://collect.analytics.example", "https://chat.vendor.example"],
};

const inventory = [
  {
    id: "analytics",
    url: "https://cdn.analytics.example/tag@4.2.1/tag.js",
    sends: "https://collect.analytics.example",
    owner: "Growth team",
    purpose: "Page view counts",
    hasSri: true,
    data: ["page url", "device type"],
  },
  {
    id: "chat",
    url: "https://chat.vendor.example/widget/latest/chat.js",
    sends: "https://chat.vendor.example",
    owner: "Support team",
    purpose: "Live help chat",
    hasSri: false,
    data: ["name", "email"],
  },
  {
    id: "replay",
    url: "https://rec.replay.example/v2/record.js",
    sends: "https://ingest.replay.example",
    owner: "",
    purpose: "Session replay",
    hasSri: false,
    data: ["clicks", "input values"],
  },
  {
    id: "reviews",
    url: "https://reviews.widget.example/embed@1.8.0/stars.js",
    sends: "https://reviews.widget.example",
    owner: "Catalogue team",
    purpose: "Star ratings",
    hasSri: true,
    data: ["product id"],
  },
  {
    id: "ab-test",
    url: "https://cdn.split.example/latest/split.js",
    sends: "https://events.split.example",
    owner: "",
    purpose: "Checkout button test",
    hasSri: false,
    data: ["clicks"],
  },
];

const weight = { high: 3, medium: 2, low: 1 };

function originOf(url) {
  return new URL(url).origin;
}

function isPinned(url) {
  return !/\/latest\//.test(url) && /\d+\.\d+/.test(url);
}

function audit(script) {
  const found = [];
  const loadedOn = Object.keys(pages).filter((p) => pages[p].includes(script.id));
  const risky = loadedOn.filter((p) => sensitivePages.includes(p));
  if (risky.length) found.push({ level: "high", text: "runs on sensitive page " + risky.join(" ") });
  if (script.data.includes("input values")) found.push({ level: "high", text: "collects input values" });
  if (!script.owner) found.push({ level: "medium", text: "no owner on record" });
  if (!isPinned(script.url)) found.push({ level: "medium", text: "version not pinned" });
  if (!script.hasSri && isPinned(script.url)) found.push({ level: "low", text: "pinned but no SRI hash" });
  if (!cspAllow.script.includes(originOf(script.url))) found.push({ level: "medium", text: "script origin not in CSP" });
  if (!cspAllow.connect.includes(script.sends)) found.push({ level: "medium", text: "sends to origin not in CSP" });
  const score = found.reduce((s, f) => s + weight[f.level], 0);
  let action = "keep";
  if (!script.owner || script.data.includes("input values")) action = "remove";
  else if (risky.length) action = "take off " + risky.join(" ");
  else if (found.length) action = "fix then keep";
  return { script, loadedOn, found, score, action };
}

const results = inventory.map(audit).sort((a, b) => b.score - a.score || a.script.id.localeCompare(b.script.id));

console.log("Third party risk report");
console.log("=======================");
for (const r of results) {
  console.log("");
  console.log(`${r.script.id.padEnd(10)} score ${String(r.score).padStart(2)}  owner: ${r.script.owner || "none"}`);
  console.log(`  pages   ${r.loadedOn.join(" ")}`);
  for (const f of r.found) console.log(`  ${f.level.padEnd(7)} ${f.text}`);
  console.log(`  action  ${r.action}`);
}

const kept = results.filter((r) => r.action !== "remove");
const scriptSrc = ["'self'", ...new Set(kept.map((r) => originOf(r.script.url)))];
const connectSrc = ["'self'", ...new Set(kept.map((r) => r.script.sends))];

console.log("");
console.log("Suggested CSP for public pages");
console.log("script-src " + scriptSrc.join(" "));
console.log("connect-src " + connectSrc.join(" "));
console.log("");
console.log("Suggested CSP for /login and /checkout");
console.log("script-src 'self'");
console.log("connect-src 'self' https://api.payments.example");
console.log("frame-src https://checkout.payments.example");
```

Save it as audit.mjs and run `node audit.mjs` to see this output.

```plaintext
Third party risk report
=======================

replay     score 14  owner: none
  pages   /product /login
  high    runs on sensitive page /login
  high    collects input values
  medium  no owner on record
  medium  version not pinned
  medium  script origin not in CSP
  medium  sends to origin not in CSP
  action  remove

ab-test    score 11  owner: none
  pages   /checkout
  high    runs on sensitive page /checkout
  medium  no owner on record
  medium  version not pinned
  medium  script origin not in CSP
  medium  sends to origin not in CSP
  action  remove

chat       score  5  owner: Support team
  pages   / /checkout
  high    runs on sensitive page /checkout
  medium  version not pinned
  action  take off /checkout

reviews    score  4  owner: Catalogue team
  pages   / /product
  medium  script origin not in CSP
  medium  sends to origin not in CSP
  action  fix then keep

analytics  score  3  owner: Growth team
  pages   / /product /login /checkout
  high    runs on sensitive page /login /checkout
  action  take off /login /checkout

Suggested CSP for public pages
script-src 'self' https://chat.vendor.example https://reviews.widget.example https://cdn.analytics.example
connect-src 'self' https://chat.vendor.example https://reviews.widget.example https://collect.analytics.example

Suggested CSP for /login and /checkout
script-src 'self'
connect-src 'self' https://api.payments.example
frame-src https://checkout.payments.example
```

Replay and the split test had no owner and touched sensitive pages so they go. Chat and analytics stay but only on public pages. The login and checkout policy allows your own scripts and the payment iframe only.

---

## 8. Common Mistakes

These show up in many security reviews.

- **Loading analytics on the payment page.** Use only the provider's hosted fields.
- **Trusting a vendor because it is famous.** Big vendors get breached too.
- **Leaving replay masking at its defaults.** Check the settings and test with a fake password.
- **Giving everyone tag manager publish rights.** Publishing needs a reviewer.
- **Firing trackers before consent.** The law counts the first request too.

---

## 9. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| What can a third party script access? | Everything your own code can in that origin. |
| How do you protect a checkout page? | No vendor scripts and hosted card fields in an iframe. |
| What did the polyfill.io case teach? | A trusted URL can start serving harmful code. |
| How do you stop replay tools leaking data? | Mask inputs and keep them off login and payment. |
| How does CSP help here? | It blocks scripts and calls to unlisted origins. |
| How do you find new scripts in production? | CSP reports plus a script inventory tool. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- A vendor script runs with full power in your origin.
- Watch for vendor takeovers and skimmers and unmasked replay and open tag managers.
- Get consent before tracking under the DPDP Act and the GDPR.
- Keep an inventory with owners and keep sensitive pages free of vendors.
- Pin versions and use a strict CSP and sandboxed iframes and monitoring.

The next lesson is **Subresource Integrity and npm Supply Chain**.
