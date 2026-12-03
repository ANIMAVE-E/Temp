# Automated Accessibility Testing

*System Design For Frontend Engineers › Accessibility and i18n*

Source: https://algorithmxlr8.io/frontend-system-design/automated-accessibility-testing

Manual testing finds the deep problems but nobody can listen to every page on every pull request. Automated checks run on each commit and catch the simple mistakes before a human ever sees them.

![Five issue types tools catch on the left with five questions only a human can judge on the right](../images/automated-accessibility-testing/overview.png)

*Tools check rules and people check meaning.*

We cover what automation finds and what it misses. Then come the layers of checks from lint to production and the basics of axe results. We finish with a CI policy that teams keep switched on and a Node script that compares a scan with a baseline.

---

## 1. Understanding the Terms

These words show up in every accessibility test report.

- **axe core:** The open source rules engine behind most tools. It scans the DOM and returns results per rule.
- **Rule:** One check such as `image-alt` or `color-contrast` with a list of failing nodes.
- **Impact:** How badly a failure hurts users. It can be minor or moderate or serious or critical.
- **Violation:** A node that clearly fails a rule.
- **Incomplete:** A node the engine could not decide on. It needs a human review.
- **Baseline:** A saved list of known issues so CI blocks only new ones.

> 💡 **Think of It Like This**
> 
> Think about a blood test at a pathology lab near your home. The machine prints a report and marks sugar or haemoglobin in red when a value is out of range.
> 
> The doctor still asks how you feel and checks you herself. She also compares the report with last year and worries most about what changed.
> 
> **The lab machine is your automated scan. The doctor is manual testing. Comparing with last year is the baseline that shows what changed.**

---

## 2. What Automation Can and Cannot Judge

A tool reads markup and computed styles but it cannot read intent.

It sees an image with no alt and flags it. It cannot tell that alt says image123 or describes the wrong photo. A button with no name gets flagged too. The tool cannot tell that focus jumps to the footer or that a live region shouts the same toast five times. The **Screen Reader Testing** lesson covers that second half.

---

## 3. Layers of Automation

Each layer catches issues at a different cost.

![Six layers of checks from lint rules at the top down to scheduled production scans at the bottom](../images/automated-accessibility-testing/layers.png)

*Earlier layers are cheaper and later layers see more.*

| Layer | Tool | Best at |
|---|---|---|
| Lint | `eslint-plugin-jsx-a11y` | Missing alt and click handlers on a div |
| Component test | `jest-axe` or `vitest-axe` | Each state of one component |
| Storybook | a11y addon and test runner | Every story in the library |
| Page scan | `@axe-core/playwright` | Real pages with real data |
| Lighthouse CI | Accessibility score | Trends across releases |
| Production | Scheduled scans | Content added by editors |

Testing Library helps in a quiet way. When tests find elements with `getByRole` and a name your markup must expose that role and name. A div button simply cannot be found. The **Building a Component Library** and **Documenting Components with Storybook** lessons showed where the Storybook addon sits.

Here is a page scan in Playwright that checks only WCAG A and AA rules.

```typescript
import { test, expect } from "@playwright/test";
import AxeBuilder from "@axe-core/playwright";

test("booking page has no serious issues", async ({ page }) => {
  await page.goto("/book");
  await page.getByRole("button", { name: "Choose dates" }).click();
  const results = await new AxeBuilder({ page })
    .withTags(["wcag2a", "wcag2aa", "wcag22aa"])
    .analyze();
  const blocking = results.violations.filter((v) =>
    ["serious", "critical"].includes(v.impact ?? "")
  );
  expect(blocking).toEqual([]);
});
```

---

## 4. Reading axe Results

Every result names a rule and an impact and a list of nodes.

![Four axe impact levels from minor to critical with what each usually means for users](../images/automated-accessibility-testing/impact.png)

*Serious and critical are where CI should draw the line.*

Results come in two main lists. Violations are clear failures. Incomplete items need review because the engine could not decide. Contrast over a background image is a typical example. Tags like `wcag2aa` and `wcag22aa` let you pick which standard to check.

> **Golden Rule**
> 
> Golden Rule: A Lighthouse score of 100 means no automated rule failed. It does not mean the page is accessible.

---

## 5. Making CI Useful

A check that fails on day one for old reasons gets switched off by day three.

![Scan pages then compare with the baseline and fail only when a new serious or critical issue appears](../images/automated-accessibility-testing/policy.png)

*Block new damage and let old debt shrink slowly.*

- **Fail on serious and critical only.** Report minor and moderate without blocking.
- **Keep a baseline.** Match by rule and selector and block only new entries.
- **Scan states and not just pages.** Open menus and dialogs and error states and dark mode.
- **Pair with manual checks.** Add a keyboard pass and a screen reader pass to the definition of done.

---

## 6. A Real Story: The Stay Booking Site

A small travel startup in Deoghar runs a site where pilgrims book guest houses during the Shravani Mela.

Frontend lead Ritambhara Kujur wanted accessibility checks in CI. Engineer Shubhankar Minz wrote the scans and QA lead Kanak Lakra owned the manual checks.

> 💡 **Step by Step**
> 
> - The first scan found 140 issues on old pages. Every pull request went red and people asked to turn it off.
> - Ritambhara saved those issues as a baseline. CI now failed only when fresh blocking issues appeared.
> - Shubhankar noticed the date picker was never scanned open. He made the tests open it and submit an empty form.
> - That scan caught a nameless next month button and a guest phone field with no label.
> - Lighthouse showed 100 on the booking page. Kanak still found that Tab could not leave the open picker.
> - The team added a keyboard pass to the definition of done and fixed twenty old issues each sprint.

![Three problems on the Deoghar booking site with what went wrong and what the team changed](../images/automated-accessibility-testing/story.png)

*The baseline kept CI on and manual checks found the trap.*

---

## 7. Comparing a Scan with a Baseline in Node

This Node.js 18 script needs no packages. It takes axe style results for a current scan and a stored baseline. It keys each node by rule and selector and sorts them into new and kept and fixed. Then it applies the CI policy.

```js
const baseline = [
  { id: "color-contrast", impact: "serious", tags: ["wcag2aa"], nodes: [".footer a.terms", ".promo .badge"] },
  { id: "image-alt", impact: "critical", tags: ["wcag2a"], nodes: ["img.hero"] },
  { id: "aria-valid-attr-value", impact: "critical", tags: ["wcag2a"], nodes: ["#room-tabs"] },
  { id: "region", impact: "moderate", tags: ["best-practice"], nodes: [".cookie-bar"] },
];

const current = [
  { id: "color-contrast", impact: "serious", tags: ["wcag2aa"], nodes: [".footer a.terms", ".date-picker .muted"] },
  { id: "image-alt", impact: "critical", tags: ["wcag2a"], nodes: ["img.hero"] },
  { id: "label", impact: "critical", tags: ["wcag2a"], nodes: ["#guest-phone"] },
  { id: "button-name", impact: "critical", tags: ["wcag2a"], nodes: [".date-picker .next"] },
  { id: "region", impact: "moderate", tags: ["best-practice"], nodes: [".cookie-bar", ".chat-bubble"] },
  { id: "html-has-lang", impact: "serious", tags: ["wcag2a"], nodes: ["html"] },
];

const BLOCKING = new Set(["serious", "critical"]);
const WANTED_TAGS = new Set(["wcag2a", "wcag2aa", "wcag22aa", "best-practice"]);

const flatten = (results) => {
  const map = new Map();
  for (const r of results) {
    if (!r.tags.some((t) => WANTED_TAGS.has(t))) continue;
    for (const selector of r.nodes) map.set(`${r.id}|${selector}`, { id: r.id, impact: r.impact, selector });
  }
  return map;
};

const base = flatten(baseline);
const now = flatten(current);

const fresh = [...now.keys()].filter((k) => !base.has(k)).map((k) => now.get(k));
const fixed = [...base.keys()].filter((k) => !now.has(k)).map((k) => base.get(k));
const existing = [...now.keys()].filter((k) => base.has(k)).map((k) => now.get(k));

const rules = [...new Set([...base.values(), ...now.values()].map((v) => v.id))].sort();
const impactOf = (id) => [...now.values(), ...base.values()].find((v) => v.id === id).impact;
const count = (list, id) => list.filter((v) => v.id === id).length;

const pad = (s, n) => String(s).padEnd(n);
console.log(pad("rule", 24) + pad("impact", 10) + pad("new", 5) + pad("kept", 6) + "fixed");
for (const id of rules) {
  console.log(pad(id, 24) + pad(impactOf(id), 10) + pad(count(fresh, id), 5) + pad(count(existing, id), 6) + count(fixed, id));
}
console.log("");
console.log(`totals  new ${fresh.length}  kept ${existing.length}  fixed ${fixed.length}`);
console.log("");
console.log("new violations");
for (const v of fresh) console.log(`  ${pad(v.impact, 9)} ${pad(v.id, 22)} ${v.selector}`);
console.log("fixed since baseline");
for (const v of fixed) console.log(`  ${pad(v.impact, 9)} ${pad(v.id, 22)} ${v.selector}`);

const blockers = fresh.filter((v) => BLOCKING.has(v.impact));
console.log("");
if (blockers.length) {
  console.log(`CI decision: FAIL with ${blockers.length} new serious or critical violations`);
  process.exitCode = 1;
} else {
  console.log("CI decision: PASS and baseline can shrink by the fixed items");
}
```

Save it as baseline.mjs and run `node baseline.mjs` to see this output.

```plaintext
rule                    impact    new  kept  fixed
aria-valid-attr-value   critical  0    0     1
button-name             critical  1    0     0
color-contrast          serious   1    1     1
html-has-lang           serious   1    0     0
image-alt               critical  0    1     0
label                   critical  1    0     0
region                  moderate  1    1     0

totals  new 5  kept 3  fixed 2

new violations
  serious   color-contrast         .date-picker .muted
  critical  label                  #guest-phone
  critical  button-name            .date-picker .next
  moderate  region                 .chat-bubble
  serious   html-has-lang          html
fixed since baseline
  serious   color-contrast         .promo .badge
  critical  aria-valid-attr-value  #room-tabs

CI decision: FAIL with 4 new serious or critical violations
```

The old hero image and footer contrast are kept and do not block. Two old issues are fixed. Four new high impact issues fail the build. The new moderate region issue is only reported.

---

## 8. Common Mistakes

These turn a good tool into noise.

- **Blocking on every old issue.** The team disables the check within a week.
- **Scanning only the closed page.** Menus and dialogs and errors hide most bugs.
- **Ignoring incomplete results.** They are the items that need a human.
- **Treating 100 as done.** Focus order and meaning are never scored.
- **Disabling a rule globally.** Exclude one selector with a reason instead.

---

## 9. Interview Questions

Expect these when a panel asks how you keep accessibility from regressing.

| Question | Short Answer |
|---|---|
| What can automated tools catch? | Missing alt and labels and names plus low contrast and invalid ARIA and a missing lang. |
| What can they not catch? | Alt quality and focus order and keyboard traps and whether names and announcements make sense. |
| Where would you add checks? | Lint and component tests and Storybook and page scans in CI and production scans. |
| What is an incomplete result? | A node axe could not decide on. A person must review it. |
| How do you add axe to an old app? | Save a baseline and fail only on new serious or critical issues. |
| Is a Lighthouse 100 proof? | No. It only means no automated rule failed. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

- Automation catches rule breaks and people judge meaning.
- Layer checks from lint to component tests to Storybook to page scans to production.
- Role queries in Testing Library push you toward accessible markup.
- axe returns rules with impact levels and violations and incomplete items.
- Block only new issues with serious or critical impact and keep a baseline for old ones.
- Scan open menus and error states and dark mode.
- Keep keyboard and screen reader passes in the definition of done.

The next lesson is **Internationalization, Plurals and RTL**.
