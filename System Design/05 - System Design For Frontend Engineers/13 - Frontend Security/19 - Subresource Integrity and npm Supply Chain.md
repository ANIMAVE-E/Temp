# Subresource Integrity and npm Supply Chain

*System Design For Frontend Engineers › Frontend Security*

Source: https://algorithmxlr8.io/frontend-system-design/subresource-integrity-and-npm-supply-chain

**Third Party Script Risks** looked at vendor code that loads while the page runs. This lesson covers two quieter paths. One is a file from a CDN that changes under you. The other is the npm packages your build pulls in before any user visits.

![Outside code reaches users in two ways so SRI pins CDN files while review and pinning and script limits guard npm packages](../images/subresource-integrity-and-npm-supply-chain/overview.png)

*Two doors for outside code and a lock for each.*

First you will see how Subresource Integrity makes the browser refuse a changed file and where it stops helping. Then come the main npm attack classes and the defences teams use. A Node script ties both halves together.

---

## 1. Understanding the Terms

Learn these words first.

- **Subresource Integrity (SRI):** A hash on a script or link tag. The browser runs the file only if its bytes match.
- **Hash:** A short fingerprint of a file. Change one byte and the fingerprint changes.
- **Transitive dependency:** A package your packages depend on.
- **Typosquatting:** Publishing a package whose name is one letter away from a popular one.
- **Dependency confusion:** A public package that takes the name of your private one and gets installed by mistake.
- **Provenance:** A signed record that links a published package to the source and build that made it.

> 💡 **Think of It Like This**
> 
> A paddy farmer near Thanjavur buys certified seed before the monsoon. Each bag carries a lot number and the agriculture office keeps a list of approved lots. He matches the number before he sows anything.
> 
> One season a bag on the shelf carries a brand name one letter off from the famous one. Another bag comes from the right brand but the company changed hands last month.
> 
> **The lot number check is SRI. The shop shelf is the npm registry. The fake brand is a typosquat and the sold company is an account takeover.**

---

## 2. How Subresource Integrity Works

SRI turns a URL into a promise about exact bytes.

![The build hashes the file and writes it into the tag and the browser hashes the download again and runs it only on a match](../images/subresource-integrity-and-npm-supply-chain/sri-check.png)

*One changed byte and the browser refuses the file.*

You add an `integrity` attribute holding a base64 SHA 384 hash. It works on `script` tags and on stylesheet `link` tags. A file from another origin also needs `crossorigin="anonymous"` so the browser can read its bytes. Without it the request fails.

```html
<script
  src="https://cdn.example.com/chart-kit@3.4.1/chart.min.js"
  integrity="sha384-12cg4LOoJZVRWVZgM6/SYvjRGHGoWMG+6O/X216GM0GiG+0MByeg+peHO36ZOl/5"
  crossorigin="anonymous"></script>
<link
  rel="stylesheet"
  href="https://cdn.example.com/chart-kit@3.4.1/chart.min.css"
  integrity="sha384-oqVuAfXRKap7fdgcCY5uykM6+R9GqQ8K/uxy9rx7HNQlGYl1kPzQho1wx4JwY8wC"
  crossorigin="anonymous">
```

- **Generate hashes in the build.** Vite and webpack plugins can write them for every emitted file.
- **Use versioned URLs only.** A URL with `3.4.1` in it never changes. A URL with `latest` breaks the moment the vendor ships.
- **Dynamic loaders do not fit.** A vendor tag that pulls more scripts at runtime escapes your hash.
- **No page wide rule exists.** The old `require-sri-for` CSP directive never shipped in browsers. Use CSP to limit origins and code review to keep hashes present.

> **Golden Rule**
> 
> Golden Rule: SRI proves the file is the one you reviewed. It says nothing about whether that file was safe to begin with.

SRI also skips your own bundle from your own server and the npm packages inside it. Those need the second half of this lesson.

---

## 3. The npm Supply Chain

A small React app often installs over a thousand packages.

You pick maybe forty. The rest arrive as transitive dependencies written by strangers. Any of them can run code on your laptop at install time and ship code to every user in the bundle.

![Four attack classes such as typosquatting and account takeover beside how each one reaches a project](../images/subresource-integrity-and-npm-supply-chain/attacks.png)

*Most attacks ride on trust you already gave.*

- **Account takeover.** In 2018 a new maintainer added harmful code to `event-stream`. In 2021 a hijacked account published bad `ua-parser-js` versions. In September 2025 phished maintainers pushed bad releases of `chalk` and `debug`. The Shai Hulud worm then spread by stealing tokens and publishing itself into more packages.
- **Protestware.** A real maintainer adds code that harms some users on purpose.
- **Install scripts.** A `postinstall` hook runs on every machine that installs the package. Build servers hold tokens worth stealing.

---

## 4. Defences That Work

Layer cheap habits so one slip does not reach users.

![Defences before install such as maintainer checks and a waiting period beside defences in builds such as lockfiles and disabled install scripts](../images/subresource-integrity-and-npm-supply-chain/defences.png)

*Slow down what enters and tighten what runs.*

| Defence | What it stops |
|---|---|
| Lockfile with exact versions | A bad release slipping in on the next install |
| Review popularity and maintainers and owner changes | Typosquats and freshly sold packages |
| `npm ci --ignore-scripts` in CI | Install hooks running on build servers |
| Scoped names like `@acme/ui` and a set registry in `.npmrc` | Dependency confusion |
| npm provenance and Sigstore signatures | Packages built outside the real source |
| Wait three days before new versions | Most takeovers are found and pulled by then |
| 2FA and trusted publishing | Your own package becoming the next victim |

Some packages need their install script to build native code. Allow those few by name and keep the rest off.

---

## 5. A Real Story: The Date Picker With One Extra Letter

A small travel startup in Mayiladuthurai in Tamil Nadu books temple tours for families across India.

Frontend lead Nithila Sundaresan owned the booking app. Developer Vetrivel Pandiyan built the calendar screen. Ezhil Ramanathan ran the build servers.

> 💡 **Step by Step**
> 
> - Vetrivel typed a date picker name with one extra letter and installed it.
> - His laptop firewall flagged a call to an unknown server during the install.
> - Ezhil traced it to an install script and rotated every npm and cloud token.
> - Nithila removed the package and found the chart file on a CDN tag with no hash.
> - The team pinned that file with SRI and added a review rule and a three day wait.

![Three findings at the Mayiladuthurai travel startup with what was found and what changed](../images/subresource-integrity-and-npm-supply-chain/story.png)

*Each fix added a check before outside code could run.*

---

## 6. Check Integrity and Packages in Node

This Node.js 18 script uses only `node:crypto`. It builds an SRI string and screens six made up dependencies.

```js
import { createHash } from "node:crypto";

const sri = (content) => "sha384-" + createHash("sha384").update(content).digest("base64");

const original = "export const formatPrice = (n) => 'Rs ' + n.toFixed(2);\n";
const tampered = original.replace("toFixed(2)", "toFixed(0)");
const expected = sri(original);

console.log("Part 1: Subresource Integrity");
console.log("integrity value: " + expected);
for (const [label, body] of [["original file", original], ["tampered file", tampered]]) {
  const ok = sri(body) === expected;
  console.log(`  ${label.padEnd(14)} ${ok ? "PASS  browser runs it" : "FAIL  browser blocks it"}`);
}

const popular = ["react", "lodash", "axios", "express", "chalk", "debug", "dayjs"];

const distance = (a, b) => {
  const dp = Array.from({ length: a.length + 1 }, (_, i) => [i, ...Array(b.length).fill(0)]);
  for (let j = 1; j <= b.length; j++) dp[0][j] = j;
  for (let i = 1; i <= a.length; i++) {
    for (let j = 1; j <= b.length; j++) {
      const cost = a[i - 1] === b[j - 1] ? 0 : 1;
      dp[i][j] = Math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1, dp[i - 1][j - 1] + cost);
    }
  }
  return dp[a.length][b.length];
};

const today = new Date("2026-11-20T00:00:00Z");
const daysOld = (iso) => Math.floor((today - new Date(iso)) / 86400000);

const deps = [
  { name: "react", version: "19.2.0", published: "2026-10-01", installScript: false },
  { name: "reactt", version: "1.0.3", published: "2026-11-18", installScript: true },
  { name: "lodsh", version: "4.17.22", published: "2026-09-12", installScript: false },
  { name: "dayjs", version: "1.11.19", published: "2026-11-19", installScript: false },
  { name: "chart-kit", version: "3.4.1", published: "2026-08-30", installScript: true },
  { name: "axios", version: "1.13.2", published: "2026-10-22", installScript: false },
];

console.log("");
console.log("Part 2: dependency check on " + today.toISOString().slice(0, 10));
let flagged = 0;
for (const d of deps) {
  const notes = [];
  const near = popular.find((p) => p !== d.name && distance(p, d.name) === 1);
  if (near) notes.push(`typosquat of ${near}`);
  if (d.installScript) notes.push("has install script");
  const age = daysOld(d.published);
  if (age < 3) notes.push(`published ${age}d ago`);
  if (notes.length) flagged++;
  console.log(`  ${(d.name + "@" + d.version).padEnd(18)} ${notes.length ? "REVIEW  " + notes.join(", ") : "ok"}`);
}
console.log("");
console.log(`${flagged} of ${deps.length} packages need a human review before install`);
```

Save it as check.mjs and run `node check.mjs` to see this output.

```plaintext
Part 1: Subresource Integrity
integrity value: sha384-12cg4LOoJZVRWVZgM6/SYvjRGHGoWMG+6O/X216GM0GiG+0MByeg+peHO36ZOl/5
  original file  PASS  browser runs it
  tampered file  FAIL  browser blocks it

Part 2: dependency check on 2026-11-20
  react@19.2.0       ok
  reactt@1.0.3       REVIEW  typosquat of react, has install script, published 2d ago
  lodsh@4.17.22      REVIEW  typosquat of lodash
  dayjs@1.11.19      REVIEW  published 1d ago
  chart-kit@3.4.1    REVIEW  has install script
  axios@1.13.2       ok

4 of 6 packages need a human review before install
```

The tampered copy changed one number and failed the hash. Two names sit one edit away from `react` and `lodash`. One real package was a day old so it waits. The chart package runs an install script and needs a look.

---

## 7. Common Mistakes

These show up in many security reviews.

- **SRI on a latest URL.** The page breaks on the next vendor release.
- **Forgetting the crossorigin attribute.** The browser cannot check the file and blocks it.
- **Thinking SRI covers npm.** It only checks files fetched by tags.
- **Installing straight from a chat message.** Copy names from the official docs.
- **Leaving install scripts on everywhere.** Build servers hold the most valuable tokens.
- **Publishing with a plain password.** Turn on 2FA and trusted publishing.

---

## 8. Interview Questions

Expect these in a frontend security round.

| Question | Short Answer |
|---|---|
| What does the integrity attribute do? | The browser runs the file only if its hash matches. |
| Why add crossorigin anonymous? | Cross origin files need CORS so the browser can hash them. |
| When does SRI not fit? | Files that change at the same URL and runtime loaders. |
| What is dependency confusion? | A public package wins over a private one with the same name. |
| How do you limit install script risk? | Ignore scripts in CI and allow a short list by name. |
| What did the September 2025 attacks teach? | Trusted maintainers can be phished so wait and verify. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

- SRI pins CDN files to a SHA 384 hash generated in the build.
- Cross origin SRI needs the anonymous crossorigin value and a versioned URL.
- npm risks are typosquats and takeovers and confusion and install scripts.
- Review new packages and limit scripts and use scoped names and provenance.
- Wait a few days on new versions and secure your own publishing.

The next lesson is **Dependency Audits and Lockfiles**.
