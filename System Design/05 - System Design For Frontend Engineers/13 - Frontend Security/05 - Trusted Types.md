# Trusted Types

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/trusted-types

In **DOM Based XSS and Dangerous Sinks** you found sinks by grep and lint and review. That works until one person misses one line. Trusted Types flips the job around. The browser itself refuses plain strings at DOM XSS sinks and only accepts values made by code you approved.

![Comparison of a page without Trusted Types and a page with Trusted Types enforced](../images/trusted-types/overview.png)

*Review moves from every sink in the app to a few small policies.*

This lesson covers the types and policies and the directives that turn them on. It ends with a Node demo of an enforcing browser.

---

## 1. Understanding the Terms

These words appear in every guide.

- **Trusted type:** A special object the browser accepts at a sink where it would refuse a plain string.
- **Policy:** A named object made with `trustedTypes.createPolicy` that turns strings into trusted values.
- **Enforcement:** The state where sinks throw on plain strings. The directive `require-trusted-types-for 'script'` turns it on.
- **Default policy:** A policy named `default` that the browser calls for any leftover plain string.
- **Violation report:** A message the browser sends when a string hits a protected sink.

> 💡 **Think of It Like This**
> 
> Picture a passport office counter that only accepts photocopies attested by a gazetted officer.
> 
> The clerk does not read every page to judge it. She checks for the stamp and pushes back any plain copy. Only a few officers can stamp and each one checks the original first.
> 
> **The counter is the sink and the officer is the policy.** The clerk is the browser. A plain photocopy is a plain string and the stamped copy is a trusted value.

---

## 2. The Three Trusted Types

Each sink family wants its own kind of trusted value.

![Each trusted type with the policy method that makes each one and the sinks that demand it](../images/trusted-types/types.png)

*HTML sinks want TrustedHTML while code and script URL sinks want the other two.*

Markup sinks such as `insertAdjacentHTML` want `TrustedHTML`. Places where a string becomes code want `TrustedScript`. URLs that load script such as the `Worker` constructor want `TrustedScriptURL`. Plain links like `a.href` are not covered so keep the URL parsing from the last lesson.

---

## 3. Turning It On

Enforcement comes from one Content Security Policy header.

```plaintext
Content-Security-Policy: require-trusted-types-for 'script'; trusted-types reviews dompurify
```

The first directive makes the browser demand trusted values at all script related sinks. The `trusted-types` directive lists the policy names your app is allowed to use. Any other name is refused. Add `'allow-duplicates'` only when two bundles must create the same name. Without it a second policy with a taken name fails. That stops anyone from swapping in a loose policy under your name. The next lesson covers CSP in depth.

---

## 4. Writing Policies

A policy is the only place in your app that can mint trusted values.

![Flow of untrusted text through a named policy into a sink compared with a plain string that the browser blocks](../images/trusted-types/flow.png)

*Text reaches the sink only after a policy has cleaned it.*

You pass a name and up to three rules to `createPolicy`. The HTML rule usually wraps DOMPurify. The script URL rule usually checks an allow list of hosts.

```js
import DOMPurify from "dompurify";

const SCRIPT_HOSTS = ["https://cdn.example.com"];

export const reviewPolicy = trustedTypes.createPolicy("reviews", {
  createHTML: (input) => DOMPurify.sanitize(input),
});

export const loaderPolicy = trustedTypes.createPolicy("loader", {
  createScriptURL: (input) => {
    const url = new URL(input, location.origin);
    if (SCRIPT_HOSTS.includes(url.origin)) return url.href;
    throw new TypeError("script host not allowed: " + url.origin);
  },
});

reviewBox.innerHTML = reviewPolicy.createHTML(userReview);
script.src = loaderPolicy.createScriptURL("https://cdn.example.com/map.js");
```

Keep policies few and in one folder. A policy whose rule returns its input untouched brings back every bug you were trying to stop.

> **Golden Rule**
> 
> Golden Rule: A policy is a security boundary. Keep the count small and give every change to a policy file a security review.

---

## 5. The Default Policy

The default policy is a migration tool for code you cannot fix yet.

```js
trustedTypes.createPolicy("default", {
  createHTML: (input, sink) => {
    console.warn("leftover string sink", sink);
    return DOMPurify.sanitize(input);
  },
});
```

When a plain string reaches a sink the browser calls this policy instead of throwing. The risk is that it quietly accepts strings forever and teams stop fixing sinks. A careless rule that returns input untouched turns protection off for the whole page. Treat it as temporary.

---

## 6. Rolling It Out Safely

Never switch on enforcement for a large app in one step.

![Rollout steps from report only mode through fixes and a default policy to full enforcement](../images/trusted-types/rollout.png)

*Reports show every sink before any user sees a broken page.*

```plaintext
Content-Security-Policy-Report-Only: require-trusted-types-for 'script'; report-uri /csp-reports
```

Start with the `Content-Security-Policy-Report-Only` header. Nothing breaks but every violation is reported with the sink and a sample. Fix each one by using a safe API or routing it through a named policy. When the reports go quiet switch to the enforcing header.

---

## 7. Frameworks and Browsers

Support differs across tools and engines.

| Tool or browser | What to expect |
|---|---|
| Angular | Built in support with its own policy for templates |
| React | Works when you avoid dangerouslySetInnerHTML or pass it a trusted value |
| Lit and similar libraries | Many ship a policy or document how to name one |
| Older widgets and jQuery plugins | Often write raw strings and break under enforcement |
| Chromium browsers | Supported for years |
| Safari and Firefox | Support arrived later |

Where the API is missing the header is ignored and code still runs. A small polyfill or tinyfill can define `trustedTypes` so your policy code works everywhere.

---

## 8. What It Does Not Cover

Trusted Types guards DOM sinks only.

- **Server side XSS:** Markup your server prints into the HTML response never passes through a JavaScript sink.
- **Handler attributes in markup:** An onclick written in the original HTML is parsed before any policy runs.
- **CSS injection:** Style sinks are outside the three types.

---

## 9. A Real Story: The Homestay Reviews

A small startup in Pithoragarh in Uttarakhand runs a homestay booking site for Kumaon treks.

Frontend lead Kailash Dhami owned the web app. Developer Diksha Khati built the review and map pages. Bhupesh Samant handled security for the team.

> 💡 **Step by Step**
> 
> - Bhupesh shipped the Trusted Types header in report only mode on a Monday.
> - Within a week reports showed review text going into `innerHTML` on every homestay page.
> - Diksha created a reviews policy that wrapped DOMPurify and passed its output to the sink.
> - Reports also showed the trek map script URL built from a string. Kailash added a loader policy with a single CDN host.
> - A vendor weather widget kept writing raw markup. The team added a default policy that logged and cleaned its strings.
> - When the vendor shipped a fixed widget they removed the default policy and turned on enforcement.

![Three Trusted Types findings at the Pithoragarh homestay site with what reports showed and what changed](../images/trusted-types/story.png)

*Two named policies and one short lived default policy covered every sink.*

---

## 10. Simulating Enforcement in Node

This Node.js 18 script uses no packages. It builds a fake element whose `innerHTML` setter accepts only values minted by a registered policy.

```js
const minted = new WeakSet();

class TrustedHTML {
  #value;
  constructor(value) {
    this.#value = value;
    minted.add(this);
  }
  toString() {
    return this.#value;
  }
}

function makeBrowser({ allowedNames, allowDuplicates = false, mode = "enforce" }) {
  const policies = new Map();
  const reports = [];
  let defaultPolicy = null;

  const trustedTypes = {
    createPolicy(name, rules) {
      if (!allowedNames.includes(name)) {
        throw new TypeError(`policy "${name}" is not in the allow list`);
      }
      if (policies.has(name) && !allowDuplicates) {
        throw new TypeError(`policy "${name}" already exists`);
      }
      const policy = {
        name,
        createHTML: (input) => new TrustedHTML(rules.createHTML(input)),
      };
      policies.set(name, policy);
      if (name === "default") defaultPolicy = policy;
      return policy;
    },
    isHTML: (value) => minted.has(value),
  };

  function makeElement(id) {
    let html = "";
    return {
      id,
      get innerHTML() {
        return html;
      },
      set innerHTML(value) {
        if (trustedTypes.isHTML(value)) {
          html = value.toString();
          return;
        }
        const text = String(value);
        if (defaultPolicy) {
          reports.push(`default policy cleaned a string for #${id}`);
          html = defaultPolicy.createHTML(text).toString();
          return;
        }
        const message = `#${id}.innerHTML got a plain string`;
        if (mode === "report") {
          reports.push(`report only: ${message}`);
          html = text;
          return;
        }
        throw new TypeError(`blocked: ${message}`);
      },
    };
  }

  return { trustedTypes, makeElement, reports };
}

function cleanHTML(input) {
  return input
    .replace(/<script[\s\S]*?<\/script>/gi, "")
    .replace(/\son\w+\s*=\s*("[^"]*"|'[^']*'|[^\s>]+)/gi, "");
}

const review = `<b>Great stay</b><script>alert(1)</script><img src="x.png" onerror="alert(2)">`;
let step = 0;
const log = (text) => console.log(`${String(++step).padStart(2, "0")} ${text}`);

console.log("== enforce mode ==");
const enforced = makeBrowser({ allowedNames: ["reviews", "default"] });
const box = enforced.makeElement("review");

try {
  box.innerHTML = review;
} catch (error) {
  log(`${error.constructor.name}: ${error.message}`);
}

try {
  enforced.trustedTypes.createPolicy("analytics", { createHTML: (s) => s });
} catch (error) {
  log(`${error.constructor.name}: ${error.message}`);
}

const reviews = enforced.trustedTypes.createPolicy("reviews", { createHTML: cleanHTML });
log(`policy "${reviews.name}" created`);

try {
  enforced.trustedTypes.createPolicy("reviews", { createHTML: (s) => s });
} catch (error) {
  log(`${error.constructor.name}: ${error.message}`);
}

box.innerHTML = reviews.createHTML(review);
log(`trusted value accepted: ${box.innerHTML}`);

const fake = { toString: () => review };
try {
  box.innerHTML = fake;
} catch (error) {
  log(`look alike object rejected: ${error.message}`);
}

console.log("== report only mode ==");
const watching = makeBrowser({ allowedNames: ["reviews"], mode: "report" });
const banner = watching.makeElement("banner");
banner.innerHTML = "<i>Snowfall today</i>";
log(`page kept working: ${banner.innerHTML}`);
log(watching.reports[0]);

console.log("== default policy ==");
const migrating = makeBrowser({ allowedNames: ["default"] });
migrating.trustedTypes.createPolicy("default", { createHTML: cleanHTML });
const legacy = migrating.makeElement("legacy-widget");
legacy.innerHTML = review;
log(migrating.reports[0]);
log(`stored html: ${legacy.innerHTML}`);
```

Save it as trusted.mjs and run `node trusted.mjs` to see this output.

```plaintext
== enforce mode ==
01 TypeError: blocked: #review.innerHTML got a plain string
02 TypeError: policy "analytics" is not in the allow list
03 policy "reviews" created
04 TypeError: policy "reviews" already exists
05 trusted value accepted: <b>Great stay</b><img src="x.png">
06 look alike object rejected: blocked: #review.innerHTML got a plain string
== report only mode ==
07 page kept working: <i>Snowfall today</i>
08 report only: #banner.innerHTML got a plain string
== default policy ==
09 default policy cleaned a string for #legacy-widget
10 stored html: <b>Great stay</b><img src="x.png">
```

Steps two and four show the allow list and the duplicate check. Step six proves a look alike object fails because only a policy can mint real values. Report only mode logs instead of throwing and the default policy cleans the leftover string.

---

## 11. Common Mistakes

These show up during most migrations.

- **Writing a pass through policy.** It makes the header useless.
- **Enforcing on day one.** Use report only mode first.
- **Keeping the default policy forever.** Remove it once reports go quiet.
- **Allowing duplicates by habit.** It lets a second policy take a trusted name.
- **Treating it as full XSS cover.** Server output still needs encoding.

---

## 12. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| What problem does Trusted Types solve? | It makes the browser block plain strings at DOM XSS sinks. |
| How do you turn it on? | Send the require trusted types for script directive in CSP. |
| Where can trusted values come from? | Only from policies made with createPolicy. |
| Why is the default policy risky? | It accepts leftover strings and a weak rule disables protection. |
| How do you roll it out? | Report only mode first and then enforce. |
| What does it not protect? | Server rendered XSS and markup handlers and CSS injection. |

---

## 13. Quick Revision

Here is the lesson in a few lines.

- Trusted Types makes sinks refuse plain strings.
- The types are TrustedHTML and TrustedScript and TrustedScriptURL.
- Policies are the only places that mint trusted values.
- The trusted types directive lists allowed policy names.
- The default policy is a temporary migration aid.
- Roll out with report only mode and then enforce.
- Server side XSS and CSS injection are out of scope.

The next lesson is **Content Security Policy**.
